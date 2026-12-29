import '../models/exercise.dart';
import '../models/routine.dart';
import '../models/sides.dart';

/// One set as it was actually done.
class PerformedSet {
  const PerformedSet({
    required this.exerciseId,
    required this.name,
    required this.setIndex,
    this.reps,
    this.duration,
    this.weightKg,
    this.incline,
    this.type = SetType.normal,
    this.insteadOf,
    this.side,
  });

  final String exerciseId;
  final String name;
  final int setIndex;
  final int? reps;
  final Duration? duration;
  final double? weightKg;

  /// How steep the treadmill was, in percent.
  final double? incline;
  final SetType type;

  /// The id of the exercise of the routine this one took the place of, for
  /// that day.
  final String? insteadOf;

  /// The side it was done with, when the app told one from the other. A set
  /// done one side at a time is saved as one for each side, with the same
  /// [setIndex].
  final BodySide? side;

  /// Warm-up sets count neither in records nor in the sets done.
  bool get isWarmUp => type == SetType.warmUp;

  /// Whether this set is a better one than [other]: longer when timed,
  /// otherwise heavier, then with more reps.
  bool beats(PerformedSet other) {
    if (duration != null || other.duration != null) {
      return (duration ?? Duration.zero) > (other.duration ?? Duration.zero);
    }
    final w = weightKg ?? 0, wOther = other.weightKg ?? 0;
    if (w != wOther) return w > wOther;
    return (reps ?? 0) > (other.reps ?? 0);
  }

  ExerciseKind get kind => reps != null ? ExerciseKind.reps : ExerciseKind.time;

  Map<String, Object?> toJson() => {
        'exercise_id': exerciseId,
        'name': name,
        'set': setIndex,
        if (reps != null) 'reps': reps,
        if (duration != null) 'duration_s': duration!.inSeconds,
        if (weightKg != null) 'weight_kg': weightKg,
        'incline': ?incline,
        'type': ?type.code,
        'instead_of': ?insteadOf,
        'side': ?side?.name,
      };

  factory PerformedSet.fromJson(Map<String, Object?> json) => PerformedSet(
        exerciseId: json['exercise_id'] as String,
        name: json['name'] as String,
        setIndex: json['set'] as int,
        reps: json['reps'] as int?,
        duration: json['duration_s'] == null ? null : Duration(seconds: json['duration_s'] as int),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        incline: (json['incline'] as num?)?.toDouble(),
        type: SetType.fromCode(json['type']),
        insteadOf: json['instead_of'] as String?,
        side: BodySide.fromName(json['side']),
      );

  PerformedSet withIndex(int index) => PerformedSet.fromJson({...toJson(), 'set': index});
}

/// [sets] with the two sides of the same set together.
List<List<PerformedSet>> wholeSets(Iterable<PerformedSet> sets) {
  final result = <List<PerformedSet>>[];
  for (final s in sets) {
    final last = result.lastOrNull;
    if (last != null &&
        last.length == 1 &&
        s.side != null &&
        last.single.side == s.side!.other &&
        last.single.exerciseId == s.exerciseId &&
        last.single.setIndex == s.setIndex) {
      last.add(s);
    } else {
      result.add([s]);
    }
  }
  return result;
}

/// How many exercises of the plan [sets] belong to.
int countExercises(Iterable<PerformedSet> sets) => {for (final s in sets) s.insteadOf ?? s.exerciseId}.length;

/// A finished workout, kept for the history and for "Ultima volta".
class SessionLog {
  const SessionLog({
    required this.id,
    required this.routineIds,
    required this.title,
    required this.startedAt,
    required this.endedAt,
    required this.activeTime,
    required this.sets,
    required this.plannedExercises,
  });

  final String id;
  final List<String> routineIds;

  /// The routine names as shown during the workout ("Gambe e core + Mobilità").
  final String title;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Time from start to end without pauses.
  final Duration activeTime;
  final List<PerformedSet> sets;

  /// How many exercises the session had, done or not.
  final int plannedExercises;

  /// The sets done, warm-ups left out; the two sides of one count once.
  int get workSetCount => wholeSets(sets.where((s) => !s.isWarmUp)).length;

  /// Exercises with at least one set done; one swapped with another halfway
  /// is still one.
  int get completedExercises => countExercises(sets);

  Map<String, Object?> toJson() => {
        'id': id,
        'routines': routineIds,
        'title': title,
        'started_at': startedAt.toUtc().toIso8601String(),
        'ended_at': endedAt.toUtc().toIso8601String(),
        'active_s': activeTime.inSeconds,
        'planned_exercises': plannedExercises,
        'sets': [for (final s in sets) s.toJson()],
      };

  factory SessionLog.fromJson(Map<String, Object?> json) => SessionLog(
        id: json['id'] as String,
        routineIds: [for (final r in json['routines'] as List) r as String],
        title: json['title'] as String,
        startedAt: DateTime.parse(json['started_at'] as String).toLocal(),
        endedAt: DateTime.parse(json['ended_at'] as String).toLocal(),
        activeTime: Duration(seconds: json['active_s'] as int),
        plannedExercises: json['planned_exercises'] as int,
        sets: [
          for (final s in json['sets'] as List) PerformedSet.fromJson((s as Map).cast<String, Object?>()),
        ],
      );
}
