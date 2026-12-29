import 'dart:convert';

import '../data/backup_file.dart';
import '../data/exercise_catalog.dart';
import '../data/exercise_matcher.dart';
import '../data/stored_data.dart';
import '../models/body_weight.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../workout/session_log.dart';
import 'common_names.dart';
import 'other_apps.dart';

/// What a file can say differently from the phone.
enum ImportConflictKind { profile, routine, weekday, exercise, weight }

/// Something the phone and the file both have, but not the same: the person
/// says which one to keep. The two sides are of the type of the [kind], the
/// file's with the ids it has on the phone.
class ImportConflict {
  const ImportConflict._(this.kind, this.id, this.mine, this.file, this.suggestFile);

  final ImportConflictKind kind;

  /// The routine's or exercise's id on the phone, the weekday or the day.
  final Object id;
  final Object mine;
  final Object file;

  /// What is proposed: the phone's own, or the file's on a new phone.
  final bool suggestFile;
}

/// What an import will do, worked out before anything is saved so the person
/// can see it first. It only adds: workouts, exercises, routines, weigh-ins
/// and weekdays that are still free. What is already there and the same is
/// left out, and what is there but different is in [conflicts].
class ImportPlan {
  ImportPlan._({
    required this.source,
    required this.sessions,
    required this.skippedWorkouts,
    required this.routines,
    required this.weekdays,
    required this.weights,
    required this.conflicts,
    required this.fileHasRoutines,
    required this.skippedExercises,
    required this.newPhone,
    required this._mine,
    required this._profile,
    required this._file,
    required this._fileProfile,
    required this._ownExercises,
    required this._photos,
    required this._now,
  });

  /// Null for a file of Stillset's own.
  final ImportSource? source;

  /// New workouts, oldest first.
  final List<SessionLog> sessions;

  /// Workouts already in the history.
  final int skippedWorkouts;
  final List<Routine> routines;

  /// Only weekdays that are rest days in the current plan.
  final Map<int, DayPlan> weekdays;

  /// Weigh-ins of days that have none.
  final List<WeightEntry> weights;

  final List<ImportConflict> conflicts;

  /// False for exports that hold only history, like GymMane's CSV: the
  /// screen then says where routines come from.
  final bool fileHasRoutines;

  /// See [ImportedData.skippedExercises].
  final int skippedExercises;

  /// The phone has no workouts yet and Stillset's file has: the person is
  /// moving in, so the file's side is proposed.
  final bool newPhone;

  final StoredData _mine;
  final Profile? _profile;

  /// The file's data, with the ids the same things have on the phone.
  final StoredData _file;
  final Profile? _fileProfile;

  /// The exercises of the file that the phone lacks.
  final List<Exercise> _ownExercises;

  /// Photos the file has for exercises that have none here, by exercise id.
  final Map<String, String> _photos;
  final DateTime _now;

  /// The exercises that will be added, unless a conflict brings in more.
  late final List<Exercise> newExercises = _exercisesToAdd([...routines]);

  /// Another app's exercise comes in only with something that uses it.
  List<Exercise> _exercisesToAdd(List<Routine> added) {
    if (source == null) return _ownExercises;
    final used = {
      for (final s in sessions)
        for (final p in s.sets) p.exerciseId,
      for (final r in added)
        for (final e in r.exercises) e.exerciseId,
    };
    return [for (final e in _ownExercises) if (used.contains(e.id)) e];
  }

  bool get isEmpty =>
      sessions.isEmpty &&
      routines.isEmpty &&
      weekdays.isEmpty &&
      weights.isEmpty &&
      newExercises.isEmpty &&
      conflicts.isEmpty;

  /// The conflicts settled as proposed.
  Set<ImportConflict> get proposal => {for (final c in conflicts) if (c.suggestFile) c};

  DateTime? get firstWorkout => sessions.isEmpty ? null : sessions.first.startedAt;
  DateTime? get lastWorkout => sessions.isEmpty ? null : sessions.last.startedAt;

  /// The data and the profile after the import, with the file's side of the
  /// conflicts in [fromFile] and the phone's of the others.
  (StoredData, Profile?) resolve(Set<ImportConflict> fromFile) {
    final taken = {for (final c in fromFile) (c.kind, c.id): c.file};
    T pick<T>(ImportConflictKind kind, Object id, T mine) => taken[(kind, id)] as T? ?? mine;

    var routinesNow = [for (final r in _mine.routines) pick(ImportConflictKind.routine, r.id, r), ...routines];
    // Only one routine starts before every workout: one just chosen from the
    // file, else the one that does now.
    final openers = [for (final r in routinesNow) if (r.prependToEveryWorkout) r.id];
    if (openers.length > 1) {
      final opener = openers.where((id) => taken.containsKey((ImportConflictKind.routine, id))).firstOrNull ?? openers.first;
      routinesNow = [
        for (final r in routinesNow)
          r.prependToEveryWorkout && r.id != opener ? r.copyWith(prependToEveryWorkout: false) : r,
      ];
    }

    var week = _mine.weekPlan;
    for (var d = 1; d <= 7; d++) {
      final day = weekdays[d] ?? taken[(ImportConflictKind.weekday, d)] as DayPlan?;
      if (day != null) week = week.setWeekday(d, day);
    }
    // One-off changes: the past ones, and those of days that now follow the
    // file's week.
    final today = DateTime(_now.year, _now.month, _now.day);
    for (final MapEntry(key: date, value: day) in _file.weekPlan.dates.entries) {
      if (week.hasOverride(date)) continue;
      if (date.isBefore(today) || week.forWeekday(date.weekday) == _file.weekPlan.forWeekday(date.weekday)) {
        week = week.setDate(date, day);
      }
    }
    // A pause still running in the file does not stop the training here.
    week = week.withPauses([for (final p in _file.weekPlan.pauses) if (newPhone || p.endedBy(today)) p]);

    final allWeights = [
      for (final w in _mine.weights) pick(ImportConflictKind.weight, w.day, w),
      ...weights,
    ]..sort((a, b) => a.day.compareTo(b.day));

    final useFileProfile = taken.containsKey((ImportConflictKind.profile, 0));
    var profile = useFileProfile ? _fileProfile ?? _profile : _profile;
    // The newest weigh-in is the weight used for calories.
    if (_mine.weights.isNotEmpty && allWeights.last.day.isAfter(_mine.weights.last.day)) {
      profile = profile?.copyWith(weightKg: allWeights.last.kg);
    }

    final added = [
      ...routines,
      for (final MapEntry(key: (kind, _), :value) in taken.entries)
        if (kind == ImportConflictKind.routine) value as Routine,
    ];
    final recaps = [?_mine.lastRecapWeek, ?_file.lastRecapWeek]..sort();
    final data = _mine.copyWith(
      routines: routinesNow,
      weekPlan: week,
      customExercises: [
        for (final e in _mine.customExercises)
          () {
            final now = pick(ImportConflictKind.exercise, e.id, e);
            return now.photo == null && _photos[e.id] != null ? now.withPhoto(_photos[e.id]) : now;
          }(),
        ..._exercisesToAdd(added),
      ],
      sessions: [..._mine.sessions, ...sessions]..sort((a, b) => a.startedAt.compareTo(b.startedAt)),
      weights: allWeights,
      workoutPrefs: useFileProfile ? _file.workoutPrefs : null,
      lastRecapWeek: recaps.lastOrNull,
    );
    return (data, profile);
  }

  /// The plan for a file of another app.
  static ImportPlan build(
    ImportedData data, {
    required StoredData mine,
    required List<Exercise> catalog,
    required String Function(String prefix) newId,
    DateTime? now,
  }) =>
      _merge(
        _convert(data, mine: mine, catalog: catalog, newId: newId),
        source: data.source,
        mine: mine,
        skippedExercises: data.skippedExercises,
        fileHasRoutines: data.routines.isNotEmpty,
        now: now ?? DateTime.now(),
      );

  /// The plan for a file exported by Stillset.
  static ImportPlan fromStillset(
    BackupContents file, {
    required StoredData mine,
    required Profile? profile,
    required ExerciseCatalog catalog,
    DateTime? now,
  }) =>
      _merge(
        linkToCatalog(file.data, catalog),
        mine: mine,
        profile: profile,
        fileProfile: file.profile,
        fileHasRoutines: file.data.routines.isNotEmpty,
        now: now ?? DateTime.now(),
      );

  /// To the minute, so a workout exported and read again is the same one.
  static String _sessionKey(SessionLog s) {
    final t = s.startedAt;
    return '${DateTime(t.year, t.month, t.day, t.hour, t.minute).toIso8601String()}|${s.title}';
  }

  static ImportPlan _merge(
    StoredData file, {
    ImportSource? source,
    required StoredData mine,
    Profile? profile,
    Profile? fileProfile,
    int skippedExercises = 0,
    required bool fileHasRoutines,
    required DateTime now,
  }) {
    final newPhone = source == null && mine.sessions.isEmpty && file.sessions.isNotEmpty;
    final conflicts = <ImportConflict>[];
    void conflict(ImportConflictKind kind, Object id, Object mine, Object file) =>
        conflicts.add(ImportConflict._(kind, id, mine, file, newPhone));

    // The person's own exercises: the same id, or the same name.
    final myExercises = {for (final e in mine.customExercises) e.id: e};
    final myNames = {for (final e in mine.customExercises.reversed) ExerciseMatcher.key(e.name): e};
    final exerciseIds = <String, String>{};
    final ownExercises = <Exercise>[];
    final photos = <String, String>{};
    final exerciseConflicts = <(Exercise, Exercise)>[];
    for (final e in file.customExercises) {
      final same = myExercises[e.id] ?? myNames[ExerciseMatcher.key(e.name)];
      if (same == null) {
        ownExercises.add(e);
        continue;
      }
      exerciseIds[e.id] = same.id;
      if (same.photo == null && e.photo != null) photos[same.id] = e.photo!;
      final theirs = Exercise.fromJson({...e.toJson(), 'id': same.id, if (e.id != same.id) 'name': same.name});
      String plain(Exercise e) => jsonEncode(e.withPhoto(null).toJson());
      if (plain(theirs) != plain(same) || (same.photo != null && e.photo != null && same.photo != e.photo)) {
        exerciseConflicts.add((same, theirs.photo == null ? theirs.withPhoto(same.photo) : theirs));
      }
    }

    // Routines: the same id, or the same name.
    String name(Routine r) => r.name.trim().toLowerCase();
    final fileIds = {for (final r in file.routines) r.id};
    final routineIds = <String, String>{};
    final newRoutines = <Routine>[];
    final matched = <String>{};
    for (final r in file.routines) {
      final same = mine.routines.where((m) => m.id == r.id).firstOrNull ??
          mine.routines
              .where((m) => name(m) == name(r) && !fileIds.contains(m.id) && !matched.contains(m.id))
              .firstOrNull;
      final theirs = Routine.fromJson({
        ...r.toJson(),
        'id': same?.id ?? r.id,
        'exercises': [
          for (final e in r.exercises) {...e.toJson(), 'exercise_id': exerciseIds[e.exerciseId] ?? e.exerciseId},
        ],
      });
      routineIds[r.id] = theirs.id;
      if (same == null) {
        newRoutines.add(theirs);
        continue;
      }
      matched.add(same.id);
      // Exercises are compared by id: their names are saved in the language
      // the app had.
      String plain(Routine r) => jsonEncode({
            ...r.toJson(),
            'name': name(r),
            'exercises': [for (final e in r.exercises) {...e.toJson()}..remove('name')],
          });
      if (plain(theirs) != plain(same)) conflict(ImportConflictKind.routine, same.id, same, theirs);
    }

    // The days, with the ids of the phone and without routines that are gone.
    DayPlan day(DayPlan plan) {
      var known = plan;
      for (final id in plan.routineIds) {
        if (!routineIds.containsKey(id)) known = known.without(id);
      }
      return DayPlan(
        routineIds: [for (final id in known.routineIds) routineIds[id]!],
        linkedToNext: known.linkedToNext,
        reminder: known.reminder,
      );
    }

    final week = WeekPlan(
      weekdays: {for (var d = 1; d <= 7; d++) d: day(file.weekPlan.forWeekday(d))},
      overrides: {for (final e in file.weekPlan.dates.entries) e.key: day(e.value)},
      pauses: file.weekPlan.pauses,
    );
    final weekdays = <int, DayPlan>{};
    for (var d = 1; d <= 7; d++) {
      final (here, there) = (mine.weekPlan.forWeekday(d), week.forWeekday(d));
      if (there.isRest || there == here) continue;
      if (here.isRest) {
        weekdays[d] = there;
      } else {
        conflict(ImportConflictKind.weekday, d, here, there);
      }
    }

    for (final (here, there) in exerciseConflicts) {
      conflict(ImportConflictKind.exercise, here.id, here, there);
    }

    final myWeights = {for (final w in mine.weights) w.day: w};
    final weights = <WeightEntry>[];
    for (final w in file.weights) {
      final here = myWeights[w.day];
      if (here == null) {
        weights.add(w);
      } else if ((here.kg - w.kg).abs() >= 0.05) {
        conflict(ImportConflictKind.weight, w.day, here, w);
      }
    }

    // Workouts done don't change: one already here is skipped.
    final seenIds = {for (final s in mine.sessions) s.id};
    final seen = {for (final s in mine.sessions) _sessionKey(s)};
    final sessions = <SessionLog>[];
    var skipped = 0;
    for (final s in [...file.sessions]..sort((a, b) => a.startedAt.compareTo(b.startedAt))) {
      if (!seenIds.add(s.id) || !seen.add(_sessionKey(s))) {
        skipped++;
        continue;
      }
      sessions.add(SessionLog.fromJson({
        ...s.toJson(),
        'routines': [for (final id in s.routineIds) routineIds[id] ?? id],
        'sets': [
          for (final p in s.sets) {...p.toJson(), 'exercise_id': exerciseIds[p.exerciseId] ?? p.exerciseId},
        ],
      }));
    }

    // The answers missing on the phone are filled in without asking.
    var filled = profile;
    if (profile != null && fileProfile != null) {
      filled = Profile.fromJson({
        ...fileProfile.toJson(),
        ...profile.toJson(),
        if (profile.name.isEmpty) 'name': fileProfile.name,
        'colors': profile.colors.name,
      });
      // With weigh-ins here, the weight follows them.
      final theirs = mine.weights.isEmpty ? fileProfile : fileProfile.copyWith(weightKg: filled.weightKg);
      Object prefs(StoredData d) => jsonEncode(d.workoutPrefs.copyWith(showCalories: false).toJson());
      // What only the phone knows stays even with the file's answers.
      final chosen = Profile.fromJson({
        ...filled.toJson(),
        ...theirs.toJson(),
        if (theirs.name.isEmpty) 'name': filled.name,
        'colors': theirs.colors.name,
      });
      if (chosen != filled || prefs(file) != prefs(mine)) {
        conflicts.insert(0, ImportConflict._(ImportConflictKind.profile, 0, filled, chosen, newPhone));
        fileProfile = chosen;
      }
    }

    return ImportPlan._(
      source: source,
      sessions: sessions,
      skippedWorkouts: skipped,
      routines: newRoutines,
      weekdays: weekdays,
      weights: weights,
      conflicts: conflicts,
      fileHasRoutines: fileHasRoutines,
      skippedExercises: skippedExercises,
      newPhone: newPhone,
      mine: mine,
      profile: filled,
      file: file.copyWith(weekPlan: week),
      fileProfile: fileProfile,
      ownExercises: ownExercises,
      photos: photos,
      now: now,
    );
  }

  /// Another app's data as Stillset would have saved it: its exercises are
  /// the person's own or the catalog's when they have the same name, else new
  /// ones.
  static StoredData _convert(
    ImportedData data, {
    required StoredData mine,
    required List<Exercise> catalog,
    required String Function(String prefix) newId,
  }) {
    final byKey = <String, Exercise>{};
    for (final e in mine.customExercises) {
      byKey.putIfAbsent(ExerciseMatcher.key(e.name), () => e);
    }
    final matcher = ExerciseMatcher(catalog);
    final newExercises = <Exercise>[];

    Exercise exerciseFor(String name, String? muscle, {required bool timed}) {
      final key = ExerciseMatcher.key(name);
      final found = byKey[key] ?? matcher.find(name) ?? matcher.find(commonName(name) ?? '');
      if (found != null) return found;
      final created = Exercise(
        id: newId('custom'),
        name: name.trim(),
        primaryMuscles: [?muscleFromImport(muscle)],
        category: timed ? 'stretching' : null,
        custom: true,
      );
      byKey[key] = created;
      newExercises.add(created);
      return created;
    }

    final sessions = <SessionLog>[];
    for (final w in data.workouts) {
      final timedNames = {
        for (final s in w.sets)
          if (s.reps == null) ExerciseMatcher.key(s.exercise),
      };
      final perExercise = <String, int>{};
      final sets = <PerformedSet>[];
      for (final s in w.sets) {
        final e = exerciseFor(s.exercise, s.muscle, timed: timedNames.contains(ExerciseMatcher.key(s.exercise)));
        final index = perExercise.update(e.id, (n) => n + 1, ifAbsent: () => 0);
        sets.add(PerformedSet(
          exerciseId: e.id,
          name: e.name,
          setIndex: index,
          reps: s.reps,
          duration: s.reps == null && s.seconds != null ? Duration(seconds: s.seconds!) : null,
          weightKg: s.weightKg,
          incline: e.hasIncline ? _weight(s.incline) : null,
        ));
      }
      final end = w.end != null && w.end!.isAfter(w.start) ? w.end! : w.start;
      sessions.add(SessionLog(
        id: newId('import'),
        routineIds: const [],
        title: w.title,
        startedAt: w.start,
        endedAt: end,
        activeTime: end.difference(w.start),
        sets: sets,
        plannedExercises: perExercise.length,
      ));
    }

    final routines = <Routine>[];
    final names = <String>{};
    final idMap = <String, String>{};
    for (final r in data.routines) {
      final key = r.name.trim().toLowerCase();
      if (names.contains(key)) continue;
      final exercises = <RoutineExercise>[];
      for (final x in r.exercises) {
        final timed = x.sets.isNotEmpty && x.sets.every((s) => (s.reps ?? 0) <= 0 && (s.seconds ?? 0) > 0);
        final e = exerciseFor(x.name, x.muscle, timed: timed);
        final kind = timed ? ExerciseKind.time : ExerciseKind.reps;
        final planned = [
          for (final s in x.sets)
            if (timed)
              PlannedSet.timed(
                Duration(seconds: s.seconds!),
                weightKg: _weight(s.weightKg),
                incline: e.hasIncline ? _weight(s.incline) : null,
                type: s.type,
              )
            else
              PlannedSet.reps((s.reps ?? 0) > 0 ? s.reps! : 10, weightKg: _weight(s.weightKg), type: s.type),
        ];
        exercises.add(RoutineExercise(
          exerciseId: e.id,
          name: e.name,
          kind: kind,
          sets: planned.isEmpty ? RoutineExercise.defaultSets(kind) : planned,
          restBetweenSets: x.restSeconds == null ? null : Duration(seconds: x.restSeconds!),
          linkedToNext: x.linkedToNext,
          note: x.note == null || x.note!.trim().isEmpty ? null : x.note!.trim(),
        ));
      }
      if (exercises.isEmpty) continue;
      names.add(key);
      // The other app knows only the exercises: the rest stays as it is in
      // the routine with the same name.
      final same = mine.routines.where((m) => m.name.trim().toLowerCase() == key).firstOrNull;
      final routine = same?.copyWith(exercises: exercises) ??
          Routine(id: newId('routine'), name: r.name.trim(), exercises: exercises);
      idMap[r.sourceId] = routine.id;
      routines.add(routine);
    }

    return StoredData(
      customExercises: newExercises,
      sessions: sessions,
      routines: routines,
      weekPlan: WeekPlan(weekdays: {
        for (final e in data.weekdays.entries)
          e.key: DayPlan(routineIds: [for (final id in e.value) ?idMap[id]]),
      }),
    );
  }

  static double? _weight(double? kg) => kg == null || kg <= 0 ? null : kg;

  /// The other app's muscle or category name, when Stillset has one like it.
  static Muscle? muscleFromImport(String? raw) {
    if (raw == null) return null;
    final n = raw.trim().toLowerCase().replaceAll('_', ' ');
    final direct = Muscle.fromCatalog(n);
    if (direct != null) return direct;
    return switch (n) {
      'abs' || 'core' || 'addominali' => Muscle.abdominals,
      'quads' || 'legs' || 'gambe' || 'quadricipiti' => Muscle.quadriceps,
      'back' || 'upper back' || 'schiena' || 'dorsali' => Muscle.lats,
      'lowerback' || 'lower back' => Muscle.lowerBack,
      'shoulder' || 'delts' || 'spalle' => Muscle.shoulders,
      'chest' || 'pecs' || 'petto' => Muscle.chest,
      'arms' || 'bicep' || 'braccia' => Muscle.biceps,
      'tricep' => Muscle.triceps,
      'glute' || 'glutei' => Muscle.glutes,
      'hamstring' || 'femorali' || 'bicipiti femorali' => Muscle.hamstrings,
      'calf' || 'polpacci' => Muscle.calves,
      'forearm' => Muscle.forearms,
      'trap' || 'trapezius' => Muscle.traps,
      'collo' => Muscle.neck,
      _ => null,
    };
  }
}
