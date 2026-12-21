import 'exercise.dart';

/// One planned set: a number of reps or a duration, with an optional weight.
class PlannedSet {
  const PlannedSet({this.reps, this.duration, this.weightKg})
      : assert((reps == null) != (duration == null),
            'A set has either reps or a duration');

  const PlannedSet.reps(int this.reps, {this.weightKg}) : duration = null;
  const PlannedSet.timed(Duration this.duration, {this.weightKg}) : reps = null;

  final int? reps;
  final Duration? duration;
  final double? weightKg;

  ExerciseKind get kind => reps != null ? ExerciseKind.reps : ExerciseKind.time;

  @override
  bool operator ==(Object other) =>
      other is PlannedSet &&
      other.reps == reps &&
      other.duration == duration &&
      other.weightKg == weightKg;

  @override
  int get hashCode => Object.hash(reps, duration, weightKg);
}

/// An exercise as configured inside a routine.
class RoutineExercise {
  RoutineExercise({
    required this.exerciseId,
    required this.name,
    required this.kind,
    required List<PlannedSet> sets,
    Duration? restBetweenSets,
    this.note,
  })  : assert(sets.isNotEmpty, 'An exercise needs at least one set'),
        assert(sets.every((s) => s.kind == kind),
            'Every set must match the exercise kind'),
        sets = List.unmodifiable(sets),
        restBetweenSets = restBetweenSets ?? defaultRestBetweenSets(kind);

  /// Default rest between sets: 30 s for timed exercises (agreed in the spec),
  /// 90 s for rep exercises.
  static Duration defaultRestBetweenSets(ExerciseKind kind) => switch (kind) {
        ExerciseKind.time => const Duration(seconds: 30),
        ExerciseKind.reps => const Duration(seconds: 90),
      };

  final String exerciseId;
  final String name;
  final ExerciseKind kind;
  final List<PlannedSet> sets;
  final Duration restBetweenSets;
  final String? note;
}

class Routine {
  Routine({
    required this.id,
    required this.name,
    required List<RoutineExercise> exercises,
    this.restBetweenExercises = const Duration(minutes: 1),
    this.readyCountdown = const Duration(seconds: 5),
    this.isWarmUp = false,
    this.prependToEveryWorkout = false,
  }) : exercises = List.unmodifiable(exercises);

  final String id;
  final String name;
  final List<RoutineExercise> exercises;
  final Duration restBetweenExercises;

  /// The "Pronto" countdown before each exercise; zero turns it off.
  final Duration readyCountdown;

  /// A warm-up routine; with [prependToEveryWorkout] it runs before every
  /// workout of the day.
  final bool isWarmUp;
  final bool prependToEveryWorkout;
}
