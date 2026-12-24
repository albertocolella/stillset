import '../models/exercise.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../workout/session_log.dart';
import 'other_apps.dart';

/// What an import will add, worked out before anything is saved so the
/// person can see it first: new workouts (ones already imported are
/// skipped), exercises Stillset doesn't know yet, routines, and the
/// weekdays that are still free in the plan.
class ImportPlan {
  ImportPlan._({
    required this.source,
    required this.sessions,
    required this.skippedWorkouts,
    required this.newExercises,
    required this.routines,
    required this.weekdays,
    required this.fileHasRoutines,
  });

  final ImportSource source;

  /// New workouts, oldest first.
  final List<SessionLog> sessions;

  /// Workouts already in the history.
  final int skippedWorkouts;
  final List<Exercise> newExercises;
  final List<Routine> routines;

  /// Only weekdays that are rest days in the current plan.
  final Map<int, DayPlan> weekdays;

  /// False for exports that hold only history, like GymMane's CSV: the
  /// screen then says where routines come from.
  final bool fileHasRoutines;

  bool get isEmpty => sessions.isEmpty && routines.isEmpty && weekdays.isEmpty;

  DateTime? get firstWorkout => sessions.isEmpty ? null : sessions.first.startedAt;
  DateTime? get lastWorkout => sessions.isEmpty ? null : sessions.last.startedAt;

  static ImportPlan build(
    ImportedData data, {
    required List<Exercise> known,
    required List<SessionLog> history,
    required List<Routine> routines,
    required WeekPlan weekPlan,
    required String Function(String prefix) newId,
  }) {
    final byKey = <String, Exercise>{};
    for (final e in known) {
      byKey.putIfAbsent(exerciseKey(e.name), () => e);
    }
    for (final e in known) {
      for (final former in e.formerNames) {
        byKey.putIfAbsent(exerciseKey(former), () => e);
      }
    }
    final newExercises = <Exercise>[];

    Exercise exerciseFor(String name, String? muscle, {required bool timed}) {
      final key = exerciseKey(name);
      final found = byKey[key];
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

    // Sessions: skip any whose start (to the minute) and title are already
    // in the history, so importing the same file twice adds nothing.
    String sessionKey(DateTime start, String title) =>
        '${DateTime(start.year, start.month, start.day, start.hour, start.minute).toIso8601String()}|$title';
    final seen = {for (final s in history) sessionKey(s.startedAt, s.title)};
    final sessions = <SessionLog>[];
    var skipped = 0;
    final workouts = [...data.workouts]..sort((a, b) => a.start.compareTo(b.start));
    for (final w in workouts) {
      final key = sessionKey(w.start, w.title);
      if (!seen.add(key)) {
        skipped++;
        continue;
      }
      final timedNames = {
        for (final s in w.sets)
          if (s.reps == null) exerciseKey(s.exercise),
      };
      final perExercise = <String, int>{};
      final sets = <PerformedSet>[];
      for (final s in w.sets) {
        final e = exerciseFor(s.exercise, s.muscle, timed: timedNames.contains(exerciseKey(s.exercise)));
        final index = perExercise.update(e.id, (n) => n + 1, ifAbsent: () => 0);
        sets.add(PerformedSet(
          exerciseId: e.id,
          name: e.name,
          setIndex: index,
          reps: s.reps,
          duration: s.reps == null && s.seconds != null ? Duration(seconds: s.seconds!) : null,
          weightKg: s.weightKg,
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

    // Routines: one with the same name as an existing routine is left alone.
    final taken = {for (final r in routines) r.name.trim().toLowerCase()};
    final newRoutines = <Routine>[];
    final idMap = <String, String>{};
    for (final r in data.routines) {
      final existing = routines.where((x) => x.name.trim().toLowerCase() == r.name.trim().toLowerCase()).firstOrNull;
      if (existing != null) {
        idMap[r.sourceId] = existing.id;
        continue;
      }
      if (!taken.add(r.name.trim().toLowerCase())) continue;
      final exercises = <RoutineExercise>[];
      for (final x in r.exercises) {
        final timed = x.sets.isNotEmpty && x.sets.every((s) => (s.reps ?? 0) <= 0 && (s.seconds ?? 0) > 0);
        final e = exerciseFor(x.name, x.muscle, timed: timed);
        final kind = timed ? ExerciseKind.time : ExerciseKind.reps;
        final planned = [
          for (final s in x.sets)
            if (timed)
              PlannedSet.timed(Duration(seconds: s.seconds!), weightKg: _weight(s.weightKg))
            else
              PlannedSet.reps((s.reps ?? 0) > 0 ? s.reps! : 10, weightKg: _weight(s.weightKg)),
        ];
        exercises.add(RoutineExercise(
          exerciseId: e.id,
          name: e.name,
          kind: kind,
          sets: planned.isEmpty ? RoutineExercise.defaultSets(kind) : planned,
          restBetweenSets: x.restSeconds == null ? null : Duration(seconds: x.restSeconds!),
          note: x.note == null || x.note!.trim().isEmpty ? null : x.note!.trim(),
        ));
      }
      if (exercises.isEmpty) continue;
      final routine = Routine(id: newId('routine'), name: r.name.trim(), exercises: exercises);
      idMap[r.sourceId] = routine.id;
      newRoutines.add(routine);
    }

    final weekdays = <int, DayPlan>{};
    for (final e in data.weekdays.entries) {
      if (!weekPlan.forWeekday(e.key).isRest) continue;
      final ids = [for (final id in e.value) ?idMap[id]];
      if (ids.isNotEmpty) weekdays[e.key] = DayPlan(routineIds: ids);
    }

    return ImportPlan._(
      source: data.source,
      sessions: sessions,
      skippedWorkouts: skipped,
      newExercises: newExercises,
      routines: newRoutines,
      weekdays: weekdays,
      fileHasRoutines: data.routines.isNotEmpty,
    );
  }

  static double? _weight(double? kg) => kg == null || kg <= 0 ? null : kg;

  /// Names that differ only in case, accents, punctuation, word order or
  /// brackets are the same exercise: "Bench Press (Barbell)" matches
  /// "Barbell Bench Press".
  static String exerciseKey(String name) {
    const from = 'àáâäèéêëìíîïòóôöùúûüç';
    const to = 'aaaaeeeeiiiioooouuuuc';
    final buffer = StringBuffer();
    for (final ch in name.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      buffer.write(i >= 0 ? to[i] : (RegExp(r'[a-z0-9]').hasMatch(ch) ? ch : ' '));
    }
    final words = buffer.toString().split(' ').where((w) => w.isNotEmpty).toList()..sort();
    return words.join(' ');
  }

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
      'hamstring' || 'femorali' => Muscle.hamstrings,
      'calf' || 'polpacci' => Muscle.calves,
      'forearm' => Muscle.forearms,
      'trap' || 'trapezius' => Muscle.traps,
      'collo' => Muscle.neck,
      _ => null,
    };
  }
}
