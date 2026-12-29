import 'exercise.dart';
import 'exercise_sides.dart';
import 'sides.dart';

/// What a set is for. Warm-up sets count neither in records nor in the
/// number of sets done; a drop set follows the one before with no rest.
enum SetType {
  normal,
  warmUp,
  failure,
  drop;

  /// The value saved in JSON; null for a normal set, which saves nothing.
  String? get code => switch (this) {
        normal => null,
        warmUp => 'warmup',
        failure => 'failure',
        drop => 'drop',
      };

  static SetType fromCode(Object? code) =>
      SetType.values.firstWhere((t) => t.code == code, orElse: () => SetType.normal);
}

/// One planned set: a number of reps or a duration, with an optional weight
/// or, on a treadmill, its incline.
class PlannedSet {
  const PlannedSet({this.reps, this.duration, this.weightKg, this.incline, this.type = SetType.normal})
      : assert((reps == null) != (duration == null),
            'A set has either reps or a duration');

  const PlannedSet.reps(int this.reps, {this.weightKg, this.incline, this.type = SetType.normal}) : duration = null;
  const PlannedSet.timed(Duration this.duration, {this.weightKg, this.incline, this.type = SetType.normal}) : reps = null;

  final int? reps;
  final Duration? duration;
  final double? weightKg;

  /// How steep the treadmill is, in percent.
  final double? incline;
  final SetType type;

  ExerciseKind get kind => reps != null ? ExerciseKind.reps : ExerciseKind.time;

  PlannedSet withWeight(double? kg) => PlannedSet(reps: reps, duration: duration, weightKg: kg, type: type);

  PlannedSet withIncline(double? percent) =>
      PlannedSet(reps: reps, duration: duration, incline: percent, type: type);

  /// The same reps or time with the weight and the incline of [other].
  PlannedSet withLoadOf(PlannedSet? other) =>
      PlannedSet(reps: reps, duration: duration, weightKg: other?.weightKg, incline: other?.incline, type: type);

  bool hasLoadOf(PlannedSet other) => other.weightKg == weightKg && other.incline == incline;

  PlannedSet withReps(int n) => PlannedSet.reps(n, weightKg: weightKg, incline: incline, type: type);

  PlannedSet withDuration(Duration d) => PlannedSet.timed(d, weightKg: weightKg, incline: incline, type: type);

  /// The same set counted in repetitions or in time: 10 repetitions or 30
  /// seconds when it changes, since one does not say the other.
  PlannedSet withKind(ExerciseKind k) => k == kind
      ? this
      : k == ExerciseKind.reps
          ? withReps(10)
          : withDuration(const Duration(seconds: 30));

  /// Half of it, rounded up.
  PlannedSet get half => PlannedSet(
        reps: reps == null ? null : (reps! + 1) ~/ 2,
        duration: duration == null ? null : Duration(seconds: (duration!.inSeconds + 1) ~/ 2),
        weightKg: weightKg,
        incline: incline,
        type: type,
      );

  /// Twice as much.
  PlannedSet get twice => PlannedSet(
        reps: reps == null ? null : reps! * 2,
        duration: duration == null ? null : duration! * 2,
        weightKg: weightKg,
        incline: incline,
        type: type,
      );

  PlannedSet withType(SetType t) => PlannedSet(reps: reps, duration: duration, weightKg: weightKg, incline: incline, type: t);

  Map<String, Object?> toJson() => {
        if (reps != null) 'reps': reps,
        if (duration != null) 'duration_s': duration!.inSeconds,
        if (weightKg != null) 'weight_kg': weightKg,
        'incline': ?incline,
        'type': ?type.code,
      };

  factory PlannedSet.fromJson(Map<String, Object?> json) => PlannedSet(
        reps: json['reps'] as int?,
        duration: json['duration_s'] == null ? null : Duration(seconds: json['duration_s'] as int),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        incline: (json['incline'] as num?)?.toDouble(),
        type: SetType.fromCode(json['type']),
      );

  @override
  bool operator ==(Object other) =>
      other is PlannedSet &&
      other.reps == reps &&
      other.duration == duration &&
      hasLoadOf(other) &&
      other.type == type;

  @override
  int get hashCode => Object.hash(reps, duration, weightKg, incline, type);
}

/// The next incline with − or +, by 1%; null for none.
double? nextIncline(double? percent, int direction) {
  final next = ((percent ?? 0).round() + direction).clamp(0, 40).toDouble();
  return next == 0 ? null : next;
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
    this.linkedToNext = false,
    this.sideMode,
    this.sides,
    this.firstSide,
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

  /// In a superset with the exercise that follows it in the routine: their
  /// sets alternate with no rest in between.
  final bool linkedToNext;

  /// How it uses the two sides; null when nobody was asked, as in the
  /// routines saved before the app could split a set: it is not split then.
  final SideMode? sideMode;

  /// The sides to train and the one to start from, for this exercise only;
  /// null follows Profilo.
  final SideChoice? sides;
  final BodySide? firstSide;

  bool get isOneAtATime => sideMode == SideMode.oneAtATime;
  bool get isAlternating => sideMode == SideMode.alternating;

  Limb get limb => sidesById[exerciseId]?.limb ?? Limb.trunk;

  /// Whether it could be split, but the person was never asked.
  bool get asksForSides => sideMode == null && sidesById[exerciseId]?.mode == SideMode.oneAtATime;

  /// The only side to train, null for both or when it isn't split.
  BodySide? onlySide(SidePrefs prefs) =>
      isOneAtATime || isAlternating ? (sides ?? prefs.forLimb(limb)).only : null;

  /// The side to start from; null when it isn't split.
  BodySide? startSide(SidePrefs prefs) =>
      isOneAtATime || isAlternating ? onlySide(prefs) ?? firstSide ?? prefs.first : null;

  /// The parts of each set, in order: one per side, or a single null one when
  /// the set isn't split.
  List<BodySide?> partsOfSet(SidePrefs prefs) {
    final only = onlySide(prefs);
    if (only != null) return [only];
    final start = startSide(prefs);
    return isOneAtATime ? [start, start!.other] : const [null];
  }

  /// Whether a set done today is half of the planned one: an exercise that
  /// alternates the sides, done with one only.
  bool halvesSets(SidePrefs prefs) => isAlternating && onlySide(prefs) != null;

  /// [set] as it is to be done with [prefs].
  PlannedSet setToDo(PlannedSet set, SidePrefs prefs) => halvesSets(prefs) ? set.half : set;

  /// Default sets for a newly added exercise: 3 × 10 reps or 3 × 30 s.
  static List<PlannedSet> defaultSets(ExerciseKind kind) => switch (kind) {
        ExerciseKind.reps => List.filled(3, const PlannedSet.reps(10)),
        ExerciseKind.time => List.filled(3, const PlannedSet.timed(Duration(seconds: 30))),
      };

  /// A new entry for [exercise], named in [languageCode]: with the default
  /// sets, or one of 10 minutes for a run and the like.
  factory RoutineExercise.fromExercise(Exercise exercise, {String languageCode = 'en'}) {
    final kind = exercise.defaultKind;
    return RoutineExercise(
      exerciseId: exercise.id,
      name: exercise.nameFor(languageCode),
      kind: kind,
      sets: exercise.isEndurance ? const [PlannedSet.timed(Duration(minutes: 10))] : defaultSets(kind),
      sideMode: sidesById[exercise.id]?.mode,
    );
  }

  /// [other] in the place of this one: the same sets and rest, without the
  /// weight, the incline and the note, which belong to the exercise. The sets change
  /// between reps and time only when the two exercises differ in that;
  /// [entry] is this one in the catalog.
  RoutineExercise swappedFor(Exercise other, {Exercise? entry, String languageCode = 'en'}) {
    final to = other.defaultKind == (entry?.defaultKind ?? kind) ? kind : other.defaultKind;
    return RoutineExercise(
      exerciseId: other.id,
      name: other.nameFor(languageCode),
      kind: to,
      sets: [for (final s in sets) s.withKind(to).withLoadOf(null)],
      restBetweenSets: restBetweenSets,
      linkedToNext: linkedToNext,
      sideMode: sidesById[other.id]?.mode,
    );
  }

  RoutineExercise copyWith({
    String? name,
    ExerciseKind? kind,
    List<PlannedSet>? sets,
    Duration? Function()? restBetweenSets,
    String? Function()? note,
    bool? linkedToNext,
    SideMode? sideMode,
    SideChoice? Function()? sides,
    BodySide? Function()? firstSide,
  }) =>
      RoutineExercise(
        exerciseId: exerciseId,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        sets: sets ?? this.sets,
        restBetweenSets:
            restBetweenSets != null ? restBetweenSets() : this.restBetweenSets,
        note: note != null ? note() : this.note,
        linkedToNext: linkedToNext ?? this.linkedToNext,
        sideMode: sideMode ?? this.sideMode,
        sides: sides != null ? sides() : this.sides,
        firstSide: firstSide != null ? firstSide() : this.firstSide,
      );

  Map<String, Object?> toJson() => {
        'exercise_id': exerciseId,
        'name': name,
        'kind': kind.name,
        'sets': [for (final s in sets) s.toJson()],
        if (restBetweenSets != null)
          'rest_between_sets_s': restBetweenSets!.inSeconds,
        if (note != null) 'note': note,
        if (linkedToNext) 'superset_with_next': true,
        'side_mode': ?sideMode?.code,
        'sides': ?sides?.name,
        'first_side': ?firstSide?.name,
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
        linkedToNext: json['superset_with_next'] as bool? ?? false,
        sideMode: SideMode.fromCode(json['side_mode']),
        sides: SideChoice.fromName(json['sides']),
        firstSide: BodySide.fromName(json['first_side']),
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
    this.continueAfterWarmUp = false,
    this.rounds = 1,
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

  /// For a warm-up that opens the workout: go straight on to the workout at
  /// its end, instead of stopping to ask.
  final bool continueAfterWarmUp;

  /// Whether the session stops at the end of this routine and asks before
  /// starting the next one.
  bool get asksBeforeNext => isWarmUp && prependToEveryWorkout && !continueAfterWarmUp;

  /// How many times the whole routine runs in a row.
  final int rounds;
  static const maxRounds = 10;

  /// The supersets: for each exercise, the first and last index of its group.
  /// An exercise on its own is a group of one.
  List<(int, int)> get groups {
    final result = <(int, int)>[];
    var start = 0;
    for (var i = 0; i < exercises.length; i++) {
      final last = i == exercises.length - 1 || !exercises[i].linkedToNext;
      if (last) {
        for (var k = start; k <= i; k++) {
          result.add((start, i));
        }
        start = i + 1;
      }
    }
    return result;
  }

  /// Rough length: work, rests and the ready countdowns. Rep sets count as
  /// 3 s per rep, and a set done one side at a time counts for each side
  /// trained with [sides].
  Duration estimatedDuration([SidePrefs sides = const SidePrefs()]) {
    final one = _oneRound(sides);
    return one * rounds + restBetweenExercises * (rounds - 1);
  }

  Duration _oneRound(SidePrefs sides) {
    var seconds = 0;
    final starts = groups.map((g) => g.$1).toSet().toList();
    for (final (n, first) in starts.indexed) {
      final last = groups[first].$2;
      final members = exercises.sublist(first, last + 1);
      seconds += readyCountdown.inSeconds;
      var rounds = 0;
      for (final e in members) {
        final parts = e.partsOfSet(sides).length;
        for (final planned in e.sets) {
          final s = e.setToDo(planned, sides);
          seconds += (s.duration?.inSeconds ?? (s.reps ?? 0) * 3) * parts;
          // A timed set leaves a moment to change side.
          if (s.duration != null) seconds += readyCountdown.inSeconds * (parts - 1);
        }
        if (e.sets.length > rounds) rounds = e.sets.length;
      }
      seconds += restFor(members.first).inSeconds * (rounds - 1);
      if (n < starts.length - 1) seconds += restBetweenExercises.inSeconds;
    }
    return Duration(seconds: seconds);
  }

  /// The rest a superset (or a single exercise) starting at [first] takes
  /// between its rounds of sets.
  Duration groupRest(int first) => restFor(exercises[first]);

  Routine copyWith({
    String? name,
    List<RoutineExercise>? exercises,
    Duration? restBetweenSets,
    Duration? restBetweenExercises,
    Duration? readyCountdown,
    bool? isWarmUp,
    bool? prependToEveryWorkout,
    bool? continueAfterWarmUp,
    int? rounds,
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
        continueAfterWarmUp: continueAfterWarmUp ?? this.continueAfterWarmUp,
        rounds: rounds ?? this.rounds,
      );

  /// The same routine with [note] on the exercise at [index]; null takes the
  /// note away.
  Routine withNote(int index, String? note) => copyWith(exercises: [
        for (final (i, e) in exercises.indexed) i == index ? e.copyWith(note: () => note) : e,
      ]);

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'exercises': [for (final e in exercises) e.toJson()],
        'rest_between_sets_s': restBetweenSets.inSeconds,
        'rest_between_exercises_s': restBetweenExercises.inSeconds,
        'ready_countdown_s': readyCountdown.inSeconds,
        'warm_up': isWarmUp,
        'prepend_to_every_workout': prependToEveryWorkout,
        if (continueAfterWarmUp) 'continue_after_warm_up': true,
        if (rounds != 1) 'rounds': rounds,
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
      continueAfterWarmUp: json['continue_after_warm_up'] as bool? ?? false,
      rounds: (json['rounds'] as int? ?? 1).clamp(1, maxRounds),
    );
  }
}
