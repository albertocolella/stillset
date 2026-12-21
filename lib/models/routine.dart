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

  PlannedSet withWeight(double? kg) =>
      reps != null ? PlannedSet.reps(reps!, weightKg: kg) : PlannedSet.timed(duration!, weightKg: kg);

  Map<String, Object?> toJson() => {
        if (reps != null) 'reps': reps,
        if (duration != null) 'duration_s': duration!.inSeconds,
        if (weightKg != null) 'weight_kg': weightKg,
      };

  factory PlannedSet.fromJson(Map<String, Object?> json) => PlannedSet(
        reps: json['reps'] as int?,
        duration: json['duration_s'] == null ? null : Duration(seconds: json['duration_s'] as int),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
      );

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
    this.restBetweenSets,
    this.note,
  })  : assert(sets.isNotEmpty, 'An exercise needs at least one set'),
        assert(sets.every((s) => s.kind == kind),
            'Every set must match the exercise kind'),
        sets = List.unmodifiable(sets);

  final String exerciseId;
  final String name;
  final ExerciseKind kind;
  final List<PlannedSet> sets;

  /// This exercise's own rest between sets; null uses the routine's
  /// [Routine.restBetweenSets].
  final Duration? restBetweenSets;
  final String? note;

  /// Default sets for a newly added exercise: 3 × 10 reps or 3 × 30 s.
  static List<PlannedSet> defaultSets(ExerciseKind kind) => switch (kind) {
        ExerciseKind.reps => List.filled(3, const PlannedSet.reps(10)),
        ExerciseKind.time => List.filled(3, const PlannedSet.timed(Duration(seconds: 30))),
      };

  /// A new entry for [exercise], named in [languageCode].
  factory RoutineExercise.fromExercise(Exercise exercise, {String languageCode = 'en'}) {
    final kind = exercise.defaultKind;
    return RoutineExercise(
      exerciseId: exercise.id,
      name: exercise.nameFor(languageCode),
      kind: kind,
      sets: defaultSets(kind),
    );
  }

  RoutineExercise copyWith({
    ExerciseKind? kind,
    List<PlannedSet>? sets,
    Duration? Function()? restBetweenSets,
    String? Function()? note,
  }) =>
      RoutineExercise(
        exerciseId: exerciseId,
        name: name,
        kind: kind ?? this.kind,
        sets: sets ?? this.sets,
        restBetweenSets:
            restBetweenSets != null ? restBetweenSets() : this.restBetweenSets,
        note: note != null ? note() : this.note,
      );

  Map<String, Object?> toJson() => {
        'exercise_id': exerciseId,
        'name': name,
        'kind': kind.name,
        'sets': [for (final s in sets) s.toJson()],
        if (restBetweenSets != null)
          'rest_between_sets_s': restBetweenSets!.inSeconds,
        if (note != null) 'note': note,
      };

  factory RoutineExercise.fromJson(Map<String, Object?> json) => RoutineExercise(
        exerciseId: json['exercise_id'] as String,
        name: json['name'] as String,
        kind: ExerciseKind.values.byName(json['kind'] as String),
        sets: [
          for (final s in json['sets'] as List) PlannedSet.fromJson((s as Map).cast<String, Object?>()),
        ],
        restBetweenSets: switch (json['rest_between_sets_s']) {
          final int s => Duration(seconds: s),
          _ => null,
        },
        note: json['note'] as String?,
      );
}

class Routine {
  Routine({
    required this.id,
    required this.name,
    required List<RoutineExercise> exercises,
    this.restBetweenSets = defaultRestBetweenSets,
    this.restBetweenExercises = const Duration(minutes: 1),
    this.readyCountdown = const Duration(seconds: 5),
    this.isWarmUp = false,
    this.prependToEveryWorkout = false,
  }) : exercises = List.unmodifiable(exercises);

  final String id;
  final String name;
  final List<RoutineExercise> exercises;

  /// Rest between the sets of every exercise, unless an exercise sets its own.
  final Duration restBetweenSets;
  static const defaultRestBetweenSets = Duration(seconds: 90);

  final Duration restBetweenExercises;

  /// The rest between sets that [e] actually gets.
  Duration restFor(RoutineExercise e) => e.restBetweenSets ?? restBetweenSets;

  /// The "Pronto" countdown before each exercise; zero turns it off.
  final Duration readyCountdown;

  /// A warm-up routine; with [prependToEveryWorkout] it runs before every
  /// workout of the day.
  final bool isWarmUp;
  final bool prependToEveryWorkout;

  /// Rough length: work, rests and the ready countdowns. Rep sets count as
  /// 3 s per rep.
  Duration get estimatedDuration {
    var seconds = 0;
    for (var i = 0; i < exercises.length; i++) {
      final e = exercises[i];
      seconds += readyCountdown.inSeconds;
      for (final s in e.sets) {
        seconds += s.duration?.inSeconds ?? (s.reps ?? 0) * 3;
      }
      seconds += restFor(e).inSeconds * (e.sets.length - 1);
      if (i < exercises.length - 1) seconds += restBetweenExercises.inSeconds;
    }
    return Duration(seconds: seconds);
  }

  Routine copyWith({
    String? name,
    List<RoutineExercise>? exercises,
    Duration? restBetweenSets,
    Duration? restBetweenExercises,
    Duration? readyCountdown,
    bool? isWarmUp,
    bool? prependToEveryWorkout,
  }) =>
      Routine(
        id: id,
        name: name ?? this.name,
        exercises: exercises ?? this.exercises,
        restBetweenSets: restBetweenSets ?? this.restBetweenSets,
        restBetweenExercises: restBetweenExercises ?? this.restBetweenExercises,
        readyCountdown: readyCountdown ?? this.readyCountdown,
        isWarmUp: isWarmUp ?? this.isWarmUp,
        prependToEveryWorkout: prependToEveryWorkout ?? this.prependToEveryWorkout,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'exercises': [for (final e in exercises) e.toJson()],
        'rest_between_sets_s': restBetweenSets.inSeconds,
        'rest_between_exercises_s': restBetweenExercises.inSeconds,
        'ready_countdown_s': readyCountdown.inSeconds,
        'warm_up': isWarmUp,
        'prepend_to_every_workout': prependToEveryWorkout,
      };

  factory Routine.fromJson(Map<String, Object?> json) {
    final exercises = [
      for (final e in json['exercises'] as List)
        RoutineExercise.fromJson((e as Map).cast<String, Object?>()),
    ];
    final setRest = json['rest_between_sets_s'];
    final restBetweenSets =
        setRest is int ? Duration(seconds: setRest) : defaultRestBetweenSets;
    return Routine(
      id: json['id'] as String,
      name: json['name'] as String,
      // Files written before the routine had its own rest between sets kept
      // it on every exercise: those matching the default now follow the
      // routine, the others stay as the exercise's own.
      exercises: setRest is int
          ? exercises
          : [
              for (final e in exercises)
                e.restBetweenSets == restBetweenSets
                    ? e.copyWith(restBetweenSets: () => null)
                    : e,
            ],
      restBetweenSets: restBetweenSets,
      restBetweenExercises:
          Duration(seconds: json['rest_between_exercises_s'] as int),
      readyCountdown: Duration(seconds: json['ready_countdown_s'] as int),
      isWarmUp: json['warm_up'] as bool? ?? false,
      prependToEveryWorkout: json['prepend_to_every_workout'] as bool? ?? false,
    );
  }
}
