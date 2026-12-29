import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../import/import_plan.dart';
import '../import/other_apps.dart';
import '../models/body_weight.dart';
import '../models/common_exercises.dart';
import '../models/profile.dart';
import '../models/exercise.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../models/workout_prefs.dart';
import '../workout/routine_changes.dart';
import '../workout/resume.dart';
import '../workout/session_log.dart';
import 'backup_file.dart';
import 'exercise_catalog.dart';
import 'exercise_matcher.dart';
import 'health_sync.dart';
import 'local_store.dart';

/// The routines, weekly plan and custom exercises, kept in memory and saved
/// to the [LocalStore] after every change.
class AppState extends ChangeNotifier {
  AppState({
    required this.catalog,
    required this.store,
    StoredData? data,
    this.pendingWorkout,
    this.health = const NoHealthSync(),
  }) : _data = data ?? StoredData();

  final ExerciseCatalog catalog;
  final LocalStore store;
  StoredData _data;

  static Future<AppState> load({
    required ExerciseCatalog catalog,
    required LocalStore store,
    HealthSync health = const NoHealthSync(),
  }) async {
    final saved = await store.load();
    final data = linkToCatalog(saved, catalog);
    if (!identical(data, saved)) {
      try {
        await store.save(data);
      } catch (e) {
        // The next change saves it, or the next launch links it again.
        debugPrint('Could not save the linked exercises: $e');
      }
    }
    return AppState(
      catalog: catalog,
      store: store,
      data: data,
      pendingWorkout: await store.loadActiveWorkout(),
      health: health,
    );
  }

  final HealthSync health;

  bool get healthConnect => _data.healthConnect;

  /// Turns Health Connect on: asks for permission, then sends every workout
  /// already in the history. Turning it off only stops sending.
  Future<HealthConnectResult> setHealthConnect(bool on) async {
    if (!on) {
      await _update(_data.copyWith(healthConnect: false));
      return const HealthConnectResult(HealthConnectOutcome.off);
    }
    switch (await health.availability()) {
      case HealthAvailability.needsInstall:
        return const HealthConnectResult(HealthConnectOutcome.needsInstall);
      case HealthAvailability.unavailable:
        return const HealthConnectResult(HealthConnectOutcome.unavailable);
      case HealthAvailability.ready:
        break;
    }
    if (!await health.connect()) return const HealthConnectResult(HealthConnectOutcome.denied);
    await _update(_data.copyWith(healthConnect: true));
    var sent = 0;
    for (final s in sessions) {
      if (await health.writeSession(s)) sent++;
    }
    return HealthConnectResult(HealthConnectOutcome.connected, sent: sent);
  }

  void _sendToHealth(Iterable<SessionLog> logs) {
    if (!healthConnect) return;
    for (final s in logs) {
      unawaited(health.writeSession(s));
    }
  }

  /// A workout that was still running when the app was closed, saved with
  /// WorkoutEngine.toJson: offered for resuming on the next launch.
  Map<String, Object?>? pendingWorkout;

  /// Saves the running workout so it survives the app being closed; null
  /// once it ends.
  Future<void> saveActiveWorkout(Map<String, Object?>? json) {
    pendingWorkout = null;
    // One write at a time, in order, so a late save can never bring back a
    // workout that has just ended.
    final previous = _activeWrite;
    return _activeWrite = () async {
      if (previous != null) await previous;
      try {
        await store.saveActiveWorkout(json);
      } catch (e) {
        debugPrint('Could not save the running workout: $e');
      }
    }();
  }

  Future<void>? _activeWrite;

  WorkoutPrefs get workoutPrefs => _data.workoutPrefs;

  Future<void> saveWorkoutPrefs(WorkoutPrefs prefs) => _update(_data.copyWith(workoutPrefs: prefs));

  List<Routine> get routines => _data.routines;
  WeekPlan get weekPlan => _data.weekPlan;
  List<Exercise> get customExercises => _data.customExercises;
  List<SessionLog> get sessions => _data.sessions;

  /// The sets of [exerciseId] from the most recent workout that did it, for
  /// "Ultima volta".
  List<PerformedSet>? lastPerformance(String exerciseId) {
    for (final s in sessions.reversed) {
      final sets = [for (final p in s.sets) if (p.exerciseId == exerciseId && !p.isWarmUp) p];
      if (sets.isNotEmpty) return sets;
    }
    return null;
  }

  /// Everything saved, for "Esporta i dati".
  StoredData get storedData => _data;

  /// Replaces routines, plan, own exercises and history with [data], from a
  /// backup file. The Health Connect switch, the export dates and what the
  /// person has learned to swipe stay as
  /// they are on this phone.
  /// Exercises the catalog has gained since the backup are linked to it.
  /// [photos] are the exercise photos that came with it, by file name.
  Future<void> restore(StoredData data, {Map<String, Uint8List> photos = const {}}) async {
    final old = {for (final e in customExercises) ?e.photo};
    for (final MapEntry(key: name, value: bytes) in photos.entries) {
      await store.savePhoto(name, bytes);
    }
    await _update(linkToCatalog(data, catalog).copyWith(
      healthConnect: _data.healthConnect,
      lastExport: _data.lastExport,
      lastBackupReminder: _data.lastBackupReminder,
      swipesLearned: _data.swipesLearned,
      ringTurned: _data.ringTurned,
    ));
    for (final name in old.difference({for (final e in customExercises) ?e.photo})) {
      await store.deletePhoto(name);
    }
  }

  /// The photos of the person's own exercises, for the backup file.
  Map<String, Uint8List> readPhotos() {
    final photos = <String, Uint8List>{};
    for (final e in customExercises) {
      final name = e.photo;
      final bytes = name == null ? null : store.readPhoto(name);
      if (bytes != null) photos[name!] = bytes;
    }
    return photos;
  }

  /// The person's profile, set by the app: for calorie estimates, the
  /// drawings and exported files.
  Profile? profile;

  /// Keeps a changed profile, set by the app.
  Future<void> Function(Profile)? onProfileChanged;

  /// Changes the profile from a screen above the tabs, such as the workout.
  Future<void> saveProfile(Profile changed) async {
    profile = changed;
    await onProfileChanged?.call(changed);
  }

  /// Body weigh-ins, oldest first.
  List<WeightEntry> get weights => _data.weights;

  /// Saves the weight of [day], replacing one already logged that day.
  Future<void> logWeight(DateTime day, double kg) {
    final d = DateTime(day.year, day.month, day.day);
    return _update(_data.copyWith(
      weights: [
        for (final w in _data.weights)
          if (w.day != d) w,
        WeightEntry(day: d, kg: kg),
      ]..sort((a, b) => a.day.compareTo(b.day)),
    ));
  }

  Future<void> markExported(DateTime now) => _update(_data.copyWith(lastExport: now));

  /// See [StoredData.swipesLearned].
  bool swipeLearned(SwipeRow row) => _data.swipesLearned.contains(row);

  /// A [row] was deleted with a swipe.
  Future<void> markSwipeLearned(SwipeRow row) async {
    if (!swipeLearned(row)) await _update(_data.copyWith(swipesLearned: {..._data.swipesLearned, row}));
  }

  /// See [StoredData.ringTurned].
  bool get ringTurned => _data.ringTurned;

  Future<void> markRingTurned() async {
    if (!ringTurned) await _update(_data.copyWith(ringTurned: true));
  }

  /// See [StoredData.exerciseOrder].
  ExerciseOrder get exerciseOrder => _data.exerciseOrder;

  Future<void> saveExerciseOrder(ExerciseOrder order) => _update(_data.copyWith(exerciseOrder: order));

  /// The exercises in the person's routines and those done in the two months
  /// before [now], by id: they come first among the common ones.
  Set<String> usedExercises(DateTime now) => {
        for (final r in routines)
          for (final e in r.exercises) e.exerciseId,
        for (final s in sessions)
          if (now.difference(s.startedAt) < const Duration(days: 60))
            for (final p in s.sets) p.exerciseId,
      };

  static const backupReminderEvery = Duration(days: 30);

  /// Whether to remind the person to export: there are a few workouts, and
  /// neither an export nor the reminder happened in the last month.
  bool backupReminderDue(DateTime now) {
    if (sessions.length < 3) return false;
    bool recent(DateTime? t) => t != null && now.difference(t) < backupReminderEvery;
    return !recent(_data.lastExport) && !recent(_data.lastBackupReminder);
  }

  Future<void> dismissBackupReminder(DateTime now) => _update(_data.copyWith(lastBackupReminder: now));

  /// The best set ever done of an exercise: the longest for timed sets; the
  /// heaviest (then the most reps) when a weight was used; otherwise the
  /// most reps.
  PerformedSet? personalBest(String exerciseId) {
    PerformedSet? best;
    for (final s in sessions) {
      for (final p in s.sets) {
        if (p.exerciseId != exerciseId || p.isWarmUp) continue;
        if (best == null || p.beats(best)) best = p;
      }
    }
    return best;
  }

  /// The sets of [log] that beat the best set ever done of their exercise
  /// before it, one per exercise. An exercise done for the first time sets
  /// no record. [excluding] names an earlier save of the same workout,
  /// whose sets [log] already holds.
  List<PerformedSet> newRecords(SessionLog log, {String? excluding}) {
    final records = <PerformedSet>[];
    for (final id in {for (final p in log.sets) if (!p.isWarmUp) p.exerciseId}) {
      PerformedSet? before;
      for (final s in sessions) {
        if (s.id == log.id || s.id == excluding) continue;
        for (final p in s.sets) {
          if (p.exerciseId == id && !p.isWarmUp && (before == null || p.beats(before))) before = p;
        }
      }
      if (before == null) continue;
      PerformedSet? now;
      for (final p in log.sets) {
        if (p.exerciseId == id && !p.isWarmUp && (now == null || p.beats(now))) now = p;
      }
      if (now!.beats(before)) records.add(now);
    }
    return records;
  }

  /// Saves a finished workout. [replaces] names an earlier save of the same
  /// workout, when an extra round was added to it.
  Future<void> saveSession(SessionLog log, {String? replaces}) async {
    if (replaces != null && healthConnect) unawaited(health.deleteSession(replaces));
    await _update(_data.copyWith(sessions: [
      for (final s in sessions)
        if (s.id != replaces) s,
      log,
    ]));
    _sendToHealth([log]);
  }

  Future<void> deleteSession(String id) async {
    await _update(_data.copyWith(sessions: [for (final s in sessions) if (s.id != id) s]));
    if (healthConnect) unawaited(health.deleteSession(id));
  }

  DateTime? get lastRecapWeek => _data.lastRecapWeek;

  Future<void> markRecapShown(DateTime monday) => _update(_data.copyWith(lastRecapWeek: monday));

  /// Routines that run before the first session of every day.
  List<Routine> get prependedWarmUps => [for (final r in routines) if (r.isWarmUp && r.prependToEveryWorkout) r];

  /// Built-in and custom exercises together, for the picker.
  ExerciseCatalog get allExercises =>
      _allExercises ??= ExerciseCatalog([...customExercises, ...catalog.all]);
  ExerciseCatalog? _allExercises;

  Exercise? exerciseById(String id) => allExercises.byId(id);

  /// The name to show for a saved exercise: a catalog name follows the app's
  /// language, the person's own exercise its current name; a name typed for
  /// something else stays as it is.
  String exerciseName(String exerciseId, String stored, String languageCode) {
    final e = allExercises.byId(exerciseId);
    if (e != null && e.custom) return e.name;
    if (e == null || !e.isNamed(stored)) return stored;
    return e.nameFor(languageCode);
  }

  Routine? routineById(String id) {
    for (final r in routines) {
      if (r.id == id) return r;
    }
    return null;
  }

  static final _random = Random();

  /// A new unique id with a readable prefix.
  static String newId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_random.nextInt(1 << 20).toRadixString(36)}';

  /// Saves [routine]. Only one routine starts before every workout: making
  /// this one the warm-up stops the previous one from doing so.
  ///
  /// With [days], it is on those weekdays and on no other, beside what they
  /// already hold.
  Future<void> saveRoutine(Routine routine, {Set<int>? days}) {
    final list = [
      for (final r in routines)
        if (routine.prependToEveryWorkout && r.id != routine.id && r.prependToEveryWorkout)
          r.copyWith(prependToEveryWorkout: false)
        else
          r,
    ];
    final i = list.indexWhere((r) => r.id == routine.id);
    if (i >= 0) {
      list[i] = routine;
    } else {
      list.add(routine);
    }
    var week = weekPlan;
    if (days != null) {
      for (var d = 1; d <= 7; d++) {
        final plan = week.forWeekday(d);
        final has = plan.routineIds.contains(routine.id);
        if (has == days.contains(d)) continue;
        week = has
            ? week.setWeekday(d, plan.without(routine.id))
            : week.addToWeekday(d, DayPlan(routineIds: [routine.id]));
      }
    }
    return _update(_data.copyWith(routines: list, weekPlan: week));
  }

  /// Saves the note written during a workout on the exercise at [index] of
  /// the routine. If the routine was changed meanwhile, the note goes to the
  /// same exercise where it is now; if it is gone, nowhere.
  Future<void> saveNote(String routineId, int index, String exerciseId, String? note) async {
    final routine = routineById(routineId);
    if (routine == null) return;
    final i = findExercise(routine, index, exerciseId);
    if (i >= 0) await saveRoutine(routine.withNote(i, note));
  }

  /// Saves into its routine what a workout changed in one exercise, or takes
  /// it back with [undo]. An exercise that is no longer as expected stays as
  /// it is.
  Future<void> applyRoutineChange(RoutineChange change, {bool undo = false}) async {
    final routine = routineById(change.routineId);
    if (routine == null) return;
    final swap = change.swap;
    final (before, after) = switch (swap) {
      null => (change.exerciseId, change.exerciseId),
      (final from, final to) => (from.exerciseId, to.exerciseId),
    };
    final i = findExercise(routine, change.index, undo ? after : before);
    if (i < 0 || !listEquals(routine.exercises[i].sets, undo ? change.to : change.from)) return;
    final list = [...routine.exercises];
    list[i] = switch (swap) {
      null => list[i].copyWith(sets: undo ? change.from : change.to),
      (final from, final to) => undo ? from : to,
    };
    await saveRoutine(routine.copyWith(exercises: list));
  }

  /// Adds a copy of [routine] named [name] right after it. A copied warm-up
  /// is not added before every workout, so it never runs twice.
  Future<Routine> duplicateRoutine(Routine routine, {required String name}) async {
    final copy = Routine.fromJson({...routine.toJson(), 'id': newId('routine'), 'name': name})
        .copyWith(prependToEveryWorkout: false);
    final list = [...routines];
    final i = list.indexWhere((r) => r.id == routine.id);
    list.insert(i < 0 ? list.length : i + 1, copy);
    await _update(_data.copyWith(routines: list));
    return copy;
  }

  /// Deletes the routine and takes it out of every day it was assigned to.
  Future<void> deleteRoutine(String id) => _update(_data.copyWith(
        routines: [for (final r in routines) if (r.id != id) r],
        weekPlan: weekPlan.without(id),
      ));

  /// Sets what [date] holds: every week on that weekday, or only on that date.
  /// Choosing every week also drops any one-off change for [date].
  /// Puts [plan] on [date]: every week, or that week only. Every week it goes
  /// to the weekdays in [alsoOn] too, added to what they already hold.
  Future<void> assignDay(DateTime date, DayPlan plan, {required bool everyWeek, Iterable<int> alsoOn = const []}) {
    var updated = weekPlan;
    if (everyWeek) {
      updated = updated.clearDate(date).setWeekday(date.weekday, plan);
      for (final d in alsoOn) {
        updated = updated.addToWeekday(d, plan);
      }
    } else {
      updated = updated.setDate(date, plan);
    }
    return _update(_data.copyWith(weekPlan: updated));
  }

  /// The equipment typed by hand on the person's own exercises.
  List<String> get ownEquipment => {
        for (final e in customExercises)
          for (final q in e.equipment)
            if (Equipment.fromCatalog(q) == null) q,
      }.toList();

  Future<Exercise> addCustomExercise({
    required String name,
    required Muscle muscle,
    List<String> equipment = const [],
    List<ExerciseType> types = const [],
    Uint8List? photo,
  }) async {
    final exercise = Exercise(
      id: newId('custom'),
      name: name.trim(),
      primaryMuscles: [muscle],
      equipment: equipment,
      category: Exercise.categoryFor(types),
      ownTypes: types,
      custom: true,
      photo: await _storePhoto(photo),
    );
    await _update(_data.copyWith(customExercises: [...customExercises, exercise]));
    return exercise;
  }

  /// Changes one of the person's own exercises, by id. Its photo becomes
  /// [newPhoto] when given; one that [exercise] no longer names is deleted.
  Future<Exercise> updateCustomExercise(Exercise exercise, {Uint8List? newPhoto}) async {
    final old = exerciseById(exercise.id);
    final updated = newPhoto == null ? exercise : exercise.withPhoto(await _storePhoto(newPhoto));
    await _update(_data.copyWith(
      customExercises: [for (final e in customExercises) e.id == updated.id ? updated : e],
    ));
    if (old?.photo case final photo? when photo != updated.photo) await store.deletePhoto(photo);
    return updated;
  }

  /// Takes one of the person's own exercises out of the list. Routines and
  /// workouts that hold it keep it, with the name it had last.
  Future<void> deleteCustomExercise(Exercise exercise) async {
    Map<String, Object?> renamed(Map<String, Object?> json, String idKey) =>
        json[idKey] == exercise.id ? {...json, 'name': exercise.name} : json;
    await _update(_data.copyWith(
      customExercises: [for (final e in customExercises) if (e.id != exercise.id) e],
      routines: [
        for (final r in routines)
          r.copyWith(exercises: [
            for (final e in r.exercises)
              e.exerciseId == exercise.id ? e.copyWith(name: exercise.name) : e,
          ]),
      ],
      sessions: [
        for (final s in sessions)
          s.sets.any((p) => p.exerciseId == exercise.id)
              ? SessionLog.fromJson({
                  ...s.toJson(),
                  'sets': [for (final p in s.sets) renamed(p.toJson(), 'exercise_id')],
                })
              : s,
      ],
    ));
    if (exercise.photo case final photo?) await store.deletePhoto(photo);
  }

  /// The routines that hold [exerciseId].
  List<Routine> routinesWith(String exerciseId) =>
      [for (final r in routines) if (r.exercises.any((e) => e.exerciseId == exerciseId)) r];

  /// A new name for every photo, so a changed one never shows from a cache.
  Future<String?> _storePhoto(Uint8List? bytes) async {
    if (bytes == null) return null;
    final name = '${newId('photo')}.jpg';
    await store.savePhoto(name, bytes);
    return name;
  }

  /// "Metti in pausa", from today until it is taken away.
  Future<void> pause(DateTime now) => _update(_data.copyWith(weekPlan: weekPlan.pause(now)));

  Future<void> endPause(DateTime now) => _update(_data.copyWith(weekPlan: weekPlan.endPause(now)));

  /// "Riscaldamento + Petto · Core": the routines of [plan], the joined ones
  /// with a plus. Empty on a rest day.
  String planNames(DayPlan plan) => [
        for (final s in plan.sessions) [for (final id in s) ?routineById(id)?.name].join(' + '),
      ].where((s) => s.isNotEmpty).join(' · ');

  /// The workout today can pick up from; see [leftBehind].
  MissedDay? missed(DateTime now) => leftBehind(now, plan: weekPlan, sessions: sessions);

  /// Today takes the workout of [missed]. The days after stay as they are.
  Future<void> resumeFrom(MissedDay missed, {required DateTime now}) => _update(_data.copyWith(
        weekPlan: weekPlan.setDate(
          now,
          missed.plan.withReminder(weekPlan.forDate(now).reminder ?? missed.plan.reminder),
        ),
      ));

  /// The day left behind that today holds, by [resumeFrom], in place of its
  /// own workout.
  MissedDay? resumed(DateTime now) {
    if (!weekPlan.hasOverride(now)) return null;
    final behind = leftBehind(now, plan: weekPlan.clearDate(now), sessions: sessions);
    return behind != null && listEquals(behind.plan.routineIds, weekPlan.forDate(now).routineIds) ? behind : null;
  }

  /// Today takes its own workout back; undoes [resumeFrom].
  Future<void> backToPlanned(DateTime now) => _update(_data.copyWith(weekPlan: weekPlan.clearDate(now)));

  /// Works out what importing [data] would do, without saving anything.
  ImportPlan planImport(ImportedData data) =>
      ImportPlan.build(data, mine: _data, catalog: catalog.all, newId: newId);

  /// The same for a file of Stillset's own.
  ImportPlan planStillsetImport(BackupContents file) =>
      ImportPlan.fromStillset(file, mine: _data, profile: profile, catalog: catalog);

  /// Saves what [plan] does in one go, with the file's side of the conflicts
  /// in [fromFile]; [photos] are those in the file.
  Future<void> applyImport(
    ImportPlan plan, {
    Set<ImportConflict> fromFile = const {},
    Map<String, Uint8List> photos = const {},
  }) async {
    final (data, changed) = plan.resolve(fromFile);
    final old = {for (final e in customExercises) ?e.photo};
    final used = {for (final e in data.customExercises) ?e.photo};
    for (final MapEntry(key: name, value: bytes) in photos.entries) {
      if (used.contains(name) && !old.contains(name)) await store.savePhoto(name, bytes);
    }
    await _update(data);
    for (final name in old.difference(used)) {
      await store.deletePhoto(name);
    }
    if (changed != null && changed != profile) await saveProfile(changed);
    _sendToHealth(plan.sessions);
  }

  Future<void> _update(StoredData data) async {
    _data = data;
    _allExercises = null;
    notifyListeners();
    await store.save(data);
  }
}

enum HealthConnectOutcome { connected, off, needsInstall, unavailable, denied }

class HealthConnectResult {
  const HealthConnectResult(this.outcome, {this.sent = 0});

  final HealthConnectOutcome outcome;

  /// Workouts from the history sent when connecting.
  final int sent;
}

/// Gives the screens below it the [AppState] and rebuilds them on change.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
}

extension ExerciseNames on BuildContext {
  /// See [AppState.exerciseName].
  String exerciseName(String exerciseId, String stored) =>
      AppScope.maybeOf(this)?.exerciseName(exerciseId, stored, Localizations.localeOf(this).languageCode) ?? stored;
}
