import '../models/routine.dart';

/// A set added during the workout, or whose reps, time, weight or incline were changed
/// with − and +, and that was then done that way.
class ChangedSet {
  const ChangedSet({
    required this.routineId,
    required this.index,
    required this.exerciseId,
    required this.setIndex,
    required this.value,
    this.added = false,
  });

  final String routineId;

  /// The place of the exercise in its routine, from 0.
  final int index;
  final String exerciseId;
  final int setIndex;
  final PlannedSet value;

  /// One more than the routine had.
  final bool added;

  Map<String, Object?> toJson() => {
        'routine': routineId,
        'index': index,
        'exercise_id': exerciseId,
        'set': setIndex,
        'value': value.toJson(),
        if (added) 'added': true,
      };

  factory ChangedSet.fromJson(Map<String, Object?> json) => ChangedSet(
        routineId: json['routine'] as String,
        index: json['index'] as int,
        exerciseId: json['exercise_id'] as String,
        setIndex: json['set'] as int,
        value: PlannedSet.fromJson((json['value'] as Map).cast<String, Object?>()),
        added: json['added'] as bool? ?? false,
      );
}

/// Another exercise done in the place of one of a routine.
class SwappedExercise {
  const SwappedExercise({
    required this.routineId,
    required this.index,
    required this.exerciseId,
    required this.exercise,
  });

  final String routineId;

  /// The place in its routine, from 0, of the exercise with [exerciseId].
  final int index;
  final String exerciseId;

  /// What was done in its place, with the sets to do the next time.
  final RoutineExercise exercise;

  Map<String, Object?> toJson() => {
        'routine': routineId,
        'index': index,
        'exercise_id': exerciseId,
        'exercise': exercise.toJson(),
      };

  factory SwappedExercise.fromJson(Map<String, Object?> json) => SwappedExercise(
        routineId: json['routine'] as String,
        index: json['index'] as int,
        exerciseId: json['exercise_id'] as String,
        exercise: RoutineExercise.fromJson((json['exercise'] as Map).cast<String, Object?>()),
      );
}

/// What a workout can change in one exercise of a saved routine.
class RoutineChange {
  const RoutineChange({
    required this.routineId,
    required this.routineName,
    required this.index,
    required this.exerciseId,
    required this.name,
    required this.from,
    required this.to,
    this.swap,
  });

  final String routineId;
  final String routineName;
  final int index;
  final String exerciseId;
  final String name;

  /// Every set of the exercise, as saved and as it would become: [to] can
  /// have more at the end.
  final List<PlannedSet> from;
  final List<PlannedSet> to;

  /// When another exercise takes its place: the one in the routine and the
  /// new one, which has [to] as its sets.
  final (RoutineExercise from, RoutineExercise to)? swap;

  bool get addsSets => to.length > from.length;

  /// The sets that change, the ones that change the same way together, with
  /// their numbers from 1.
  List<(PlannedSet from, PlannedSet to, List<int> numbers)> get lines {
    final result = <(PlannedSet, PlannedSet, List<int>)>[];
    for (final (j, saved) in from.indexed) {
      if (saved == to[j]) continue;
      final a = saved.withType(SetType.normal), b = to[j].withType(SetType.normal);
      final same = result.where((l) => l.$1 == a && l.$2 == b).firstOrNull;
      same == null ? result.add((a, b, [j + 1])) : same.$3.add(j + 1);
    }
    return result;
  }
}

/// Where the exercise at [index] of a routine is now, if the routine was
/// changed meanwhile; -1 when it is gone.
int findExercise(Routine routine, int index, String exerciseId) {
  final list = routine.exercises;
  return index < list.length && list[index].exerciseId == exerciseId
      ? index
      : list.indexWhere((e) => e.exerciseId == exerciseId);
}

/// What to offer to save into the [routines] after a workout with these
/// [changed] sets and [swaps]; empty when there is nothing to ask.
List<RoutineChange> routineChanges(
  List<ChangedSet> changed,
  List<Routine> routines, {
  List<SwappedExercise> swaps = const [],
}) {
  final result = <RoutineChange>[];
  for (final routine in routines) {
    final others = <int, RoutineExercise>{};
    for (final s in swaps) {
      if (s.routineId != routine.id) continue;
      final i = findExercise(routine, s.index, s.exerciseId);
      if (i >= 0) others[i] = s.exercise;
    }
    final sets = <int, List<PlannedSet>>{};
    for (final c in [...changed]..sort((a, b) => a.setIndex.compareTo(b.setIndex))) {
      if (c.routineId != routine.id) continue;
      final i = findExercise(routine, c.index, c.exerciseId);
      if (i < 0) continue;
      final saved = routine.exercises[i].sets;
      final to = sets[i] ??= [...saved];
      if (c.added) {
        if (c.setIndex >= saved.length && c.value.kind == saved.first.kind) to.add(c.value);
      } else if (c.setIndex < saved.length) {
        to[c.setIndex] = mergeSet(saved[c.setIndex], c.value);
      }
    }
    for (final i in {...sets.keys, ...others.keys}.toList()..sort()) {
      final e = routine.exercises[i];
      if (others[i] case final other?) {
        result.add(RoutineChange(
          routineId: routine.id,
          routineName: routine.name,
          index: i,
          exerciseId: e.exerciseId,
          name: e.name,
          from: e.sets,
          to: other.sets,
          swap: (
            e,
            RoutineExercise(
              exerciseId: other.exerciseId,
              name: other.name,
              kind: other.kind,
              sets: other.sets,
              restBetweenSets: e.restBetweenSets,
              linkedToNext: e.linkedToNext,
            ),
          ),
        ));
        continue;
      }
      final change = RoutineChange(
        routineId: routine.id,
        routineName: routine.name,
        index: i,
        exerciseId: e.exerciseId,
        name: e.name,
        from: e.sets,
        to: sets[i]!,
      );
      if (change.lines.isNotEmpty || change.addsSets) result.add(change);
    }
  }
  return result;
}

/// Fewer reps or less time are a tired day, not a new plan, unless the weight
/// or the incline went up: then they belong together.
PlannedSet mergeSet(PlannedSet saved, PlannedSet done) {
  if (saved.kind != done.kind) return saved;
  final weight = _compareWeight(done.weightKg, saved.weightKg);
  final incline = _compareWeight(done.incline, saved.incline);
  final more = saved.reps != null ? done.reps! > saved.reps! : done.duration! > saved.duration!;
  final amount = more || weight > 0 || incline > 0 ? done : saved;
  return PlannedSet(
    reps: amount.reps,
    duration: amount.duration,
    weightKg: weight == 0 ? saved.weightKg : done.weightKg,
    incline: incline == 0 ? saved.incline : done.incline,
    type: saved.type,
  );
}

/// Pounds become kilos and back, so nearly equal weights are the same one.
int _compareWeight(double? a, double? b) {
  final difference = (a ?? 0) - (b ?? 0);
  return difference.abs() < 0.01 ? 0 : difference.sign.toInt();
}
