import '../models/exercise.dart';
import '../models/routine.dart';
import 'session_log.dart';

enum StepKind {
  /// The soft "Pronto" countdown before an exercise.
  ready,

  /// A set: timed sets end by themselves, rep sets end on "Fatto".
  work,

  /// Rest between two sets of the same exercise.
  restSet,

  /// Rest between two exercises.
  restExercise,
}

/// One exercise of the session, with the routine it comes from.
class SessionExercise {
  const SessionExercise({required this.routine, required this.exercise});

  final Routine routine;
  final RoutineExercise exercise;
}

/// One step of the timeline the workout walks through.
class WorkoutStep {
  const WorkoutStep({
    required this.kind,
    required this.exerciseIndex,
    this.setIndex = 0,
    this.duration,
  });

  final StepKind kind;

  /// For rests between exercises, the exercise that comes next.
  final int exerciseIndex;
  final int setIndex;

  /// Null for rep sets, which have no time limit.
  final Duration? duration;

  bool get isTimed => duration != null;
  bool get isRest => kind == StepKind.restSet || kind == StepKind.restExercise;
}

/// What starts when a timed step ends.
enum AlertKind {
  /// A set, timed or with reps.
  work,

  /// A rest between sets or between exercises.
  rest,

  /// The last step ended: the workout is over.
  finished,
}

/// A step change that will happen at [at] while nobody touches the phone.
/// Used to schedule the notifications shown while the app is in the
/// background.
class UpcomingAlert {
  const UpcomingAlert({
    required this.at,
    required this.kind,
    this.exerciseName = '',
    this.setNumber,
    this.setCount,
    this.restLength,
  });

  final DateTime at;
  final AlertKind kind;

  /// For [AlertKind.work], the exercise; for [AlertKind.rest], the exercise
  /// that comes after the rest.
  final String exerciseName;

  /// For work, the set that starts; for a rest between sets, the set after
  /// it. Counted from 1. Null after a rest between exercises.
  final int? setNumber;
  final int? setCount;

  /// For [AlertKind.rest], how long it lasts.
  final Duration? restLength;
}

/// Runs a workout session: one routine, or several linked ones.
///
/// Every method takes the current time, so the state is computed from the
/// clock rather than from ticks: after the phone sleeps, [tick] catches up on
/// every timed step that ended meanwhile.
class WorkoutEngine {
  WorkoutEngine({required List<Routine> routines, required DateTime now})
      : routines = List.unmodifiable(routines),
        startedAt = now,
        _stepStartedAt = now {
    for (final r in routines) {
      for (final e in r.exercises) {
        exercises.add(SessionExercise(routine: r, exercise: e));
      }
    }
    _actualSets = [
      for (final e in exercises) [...e.exercise.sets],
    ];
    _buildSteps();
  }

  final List<Routine> routines;
  final DateTime startedAt;
  final List<SessionExercise> exercises = [];
  final List<WorkoutStep> steps = [];

  /// The values that will be logged for each set: the plan, changed by the
  /// +/− controls during the workout.
  late final List<List<PlannedSet>> _actualSets;
  final Map<(int, int), PerformedSet> _done = {};

  int _index = 0;
  DateTime _stepStartedAt;
  DateTime? _pausedAt;
  Duration _extra = Duration.zero;
  Duration _pausedTotal = Duration.zero;
  DateTime? _endedAt;

  String get title => routines.map((r) => r.name).join(' + ');

  void _buildSteps() {
    for (var k = 0; k < exercises.length; k++) {
      final routine = exercises[k].routine;
      final e = exercises[k].exercise;
      if (routine.readyCountdown > Duration.zero) {
        steps.add(WorkoutStep(kind: StepKind.ready, exerciseIndex: k, duration: routine.readyCountdown));
      }
      for (var j = 0; j < e.sets.length; j++) {
        steps.add(WorkoutStep(kind: StepKind.work, exerciseIndex: k, setIndex: j, duration: e.sets[j].duration));
        final rest = routine.restFor(e);
        if (j < e.sets.length - 1 && rest > Duration.zero) {
          steps.add(WorkoutStep(
            kind: StepKind.restSet,
            exerciseIndex: k,
            setIndex: j + 1,
            duration: rest,
          ));
        }
      }
      if (k < exercises.length - 1 && routine.restBetweenExercises > Duration.zero) {
        steps.add(WorkoutStep(
          kind: StepKind.restExercise,
          exerciseIndex: k + 1,
          duration: routine.restBetweenExercises,
        ));
      }
    }
  }

  // ---- State ----

  bool get isFinished => _index >= steps.length;
  bool get isPaused => _pausedAt != null;
  int get stepIndex => _index;
  WorkoutStep? get step => isFinished ? null : steps[_index];

  SessionExercise get currentExercise =>
      exercises[(step?.exerciseIndex ?? exercises.length - 1).clamp(0, exercises.length - 1)];

  /// The set being done, or about to be done after a rest or the countdown.
  int get currentSetIndex => step?.setIndex ?? 0;

  PlannedSet get currentSet => _actualSets[step?.exerciseIndex ?? 0][currentSetIndex];

  /// Time spent in the current step, pauses excluded.
  Duration elapsedInStep(DateTime now) => (_pausedAt ?? now).difference(_stepStartedAt);

  /// Full length of the current timed step, including added rest.
  Duration? stepLength() => step?.duration == null ? null : step!.duration! + _extra;

  Duration? remaining(DateTime now) {
    final length = stepLength();
    if (length == null) return null;
    final left = length - elapsedInStep(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Workout time so far, pauses excluded.
  Duration activeTime(DateTime now) =>
      (_endedAt ?? _pausedAt ?? now).difference(startedAt) - _pausedTotal;

  /// How far each exercise is, from 0 to 1, for the bars at the top.
  List<double> exerciseProgress(DateTime now) {
    final result = <double>[];
    for (var k = 0; k < exercises.length; k++) {
      final total = exercises[k].exercise.sets.length;
      var done = 0.0;
      for (var j = 0; j < total; j++) {
        if (_done.containsKey((k, j))) done += 1;
      }
      final s = step;
      if (s != null && s.kind == StepKind.work && s.exerciseIndex == k && s.isTimed) {
        done += (elapsedInStep(now).inMilliseconds / s.duration!.inMilliseconds).clamp(0.0, 1.0);
      }
      result.add(total == 0 ? 0 : (done / total).clamp(0.0, 1.0));
    }
    return result;
  }

  List<PerformedSet> get performedSets {
    final keys = _done.keys.toList()
      ..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    return [for (final k in keys) _done[k]!];
  }

  // ---- Actions ----

  /// Moves past every timed step that has run out. Returns whether the step
  /// changed, so the screen can give a soft signal.
  bool tick(DateTime now) {
    var changed = false;
    while (!isFinished && !isPaused) {
      final length = stepLength();
      if (length == null) break;
      final endsAt = _stepStartedAt.add(length);
      if (now.isBefore(endsAt)) break;
      if (step!.kind == StepKind.work) _record(step!, length);
      _advance(endsAt);
      changed = true;
    }
    return changed;
  }

  /// "Fatto" on a rep set, or skip the rest of a timed set counting what was
  /// done so far.
  void done(DateTime now) {
    final s = step;
    if (s == null || s.kind != StepKind.work) return;
    _record(s, s.isTimed ? elapsedInStep(now) : null);
    _advance(now);
  }

  /// Skip to the next step. A skipped set is not logged.
  void next(DateTime now) {
    if (!isFinished) _advance(now);
  }

  /// Back to the start of the current set, or to the previous set if this one
  /// has just begun.
  void previous(DateTime now) {
    if (isFinished) return;
    var target = _index;
    final s = step!;
    final atStart = elapsedInStep(now) < const Duration(seconds: 3);
    if (s.kind != StepKind.work || atStart) {
      target = _index - 1;
      while (target > 0 && steps[target].kind != StepKind.work) {
        target--;
      }
      if (target < 0) target = 0;
    }
    final t = steps[target];
    if (t.kind == StepKind.work) _done.remove((t.exerciseIndex, t.setIndex));
    _jump(target, now);
  }

  void pause(DateTime now) => _pausedAt ??= now;

  void resume(DateTime now) {
    final p = _pausedAt;
    if (p == null) return;
    final paused = now.difference(p);
    _stepStartedAt = _stepStartedAt.add(paused);
    _pausedTotal += paused;
    _pausedAt = null;
  }

  /// "+15 s" on a rest.
  void addRest(Duration extra) {
    if (step?.isRest ?? false) _extra += extra;
  }

  /// Makes the current timed set longer or shorter. It never goes under
  /// [minTimed], nor under the time already done, so a step never ends
  /// because of a tap.
  void changeTime(Duration delta, DateTime now) {
    final s = step;
    if (s == null || s.kind != StepKind.work || !s.isTimed) return;
    final length = stepLength()!;
    final done = length - remaining(now)!;
    var next = length + delta;
    final floor = done + const Duration(seconds: 1);
    if (next < minTimed) next = minTimed;
    if (next < floor) next = floor;
    _extra += next - length;
  }

  static const minTimed = Duration(seconds: 5);

  /// +/− on the reps of the current set.
  void changeReps(int delta) {
    final s = step;
    if (s == null) return;
    final k = s.exerciseIndex;
    final j = currentSetIndex;
    final set = _actualSets[k][j];
    if (set.reps == null) return;
    _actualSets[k][j] = PlannedSet.reps((set.reps! + delta).clamp(1, 999), weightKg: set.weightKg);
  }

  /// +/− on the weight: changes this set and the remaining sets of the same
  /// exercise that had the same weight planned.
  void setWeight(double? kg) {
    final s = step;
    if (s == null) return;
    final k = s.exerciseIndex;
    final from = currentSetIndex;
    final old = _actualSets[k][from].weightKg;
    for (var j = from; j < _actualSets[k].length; j++) {
      if (j == from || _actualSets[k][j].weightKg == old) {
        _actualSets[k][j] = _actualSets[k][j].withWeight(kg);
      }
    }
  }

  /// Ends the workout and returns what was done.
  SessionLog finish(DateTime now, {required String id}) {
    if (isPaused) resume(now);
    _endedAt = now;
    return SessionLog(
      id: id,
      routineIds: [for (final r in routines) r.id],
      title: title,
      startedAt: startedAt,
      endedAt: now,
      activeTime: activeTime(now),
      sets: performedSets,
      plannedExercises: exercises.length,
    );
  }

  /// Every step change that will happen from [now] if the phone is left
  /// alone: the timeline runs by itself until the next rep set, which waits
  /// for "Fatto".
  List<UpcomingAlert> upcomingAlerts(DateTime now) {
    if (isFinished || isPaused) return const [];
    final alerts = <UpcomingAlert>[];
    var at = now.add(remaining(now) ?? Duration.zero);
    for (var i = _index; i < steps.length; i++) {
      final s = steps[i];
      if (!s.isTimed) break;
      if (i > _index) at = at.add(s.duration!);
      if (i + 1 >= steps.length) {
        alerts.add(UpcomingAlert(at: at, kind: AlertKind.finished));
        break;
      }
      final next = steps[i + 1];
      // A "Pronto" countdown is announced when it starts; its end, a few
      // seconds later, would only repeat it.
      if (s.kind == StepKind.ready && i > _index) continue;
      final e = exercises[next.exerciseIndex].exercise;
      if (next.isRest) {
        alerts.add(UpcomingAlert(
          at: at,
          kind: AlertKind.rest,
          exerciseName: e.name,
          setNumber: next.kind == StepKind.restSet ? next.setIndex + 1 : null,
          setCount: e.sets.length,
          restLength: next.duration,
        ));
      } else {
        alerts.add(UpcomingAlert(
          at: at,
          kind: AlertKind.work,
          exerciseName: e.name,
          setNumber: next.setIndex + 1,
          setCount: e.sets.length,
        ));
      }
    }
    return alerts;
  }

  // ---- Saving and restoring ----

  /// Everything needed to rebuild this session after the app is closed.
  Map<String, Object?> toJson(DateTime now) => {
        'version': 1,
        'saved_at': now.toUtc().toIso8601String(),
        'routines': [for (final r in routines) r.toJson()],
        'started_at': startedAt.toUtc().toIso8601String(),
        'index': _index,
        'step_started_at': _stepStartedAt.toUtc().toIso8601String(),
        if (_pausedAt != null) 'paused_at': _pausedAt!.toUtc().toIso8601String(),
        'extra_ms': _extra.inMilliseconds,
        'paused_total_ms': _pausedTotal.inMilliseconds,
        'actual_sets': [
          for (final sets in _actualSets) [for (final s in sets) s.toJson()],
        ],
        'done': [
          for (final e in _done.entries) {'exercise': e.key.$1, 'set': e.key.$2, ...e.value.toJson()},
        ],
      };

  /// When [toJson] was written: the moment the session stopped if the app was
  /// closed by the system.
  static DateTime savedAt(Map<String, Object?> json) => DateTime.parse(json['saved_at'] as String).toLocal();

  static String titleOf(Map<String, Object?> json) => [
        for (final r in json['routines'] as List) (r as Map)['name'] as String,
      ].join(' + ');

  /// Rebuilds a session saved with [toJson]. One that was running is paused
  /// at the moment it was saved, so nothing moves on while the app was gone.
  factory WorkoutEngine.fromJson(Map<String, Object?> json) {
    DateTime time(String key) => DateTime.parse(json[key] as String).toLocal();
    final engine = WorkoutEngine(
      routines: [
        for (final r in json['routines'] as List) Routine.fromJson((r as Map).cast<String, Object?>()),
      ],
      now: time('started_at'),
    );
    final actual = json['actual_sets'] as List;
    for (var k = 0; k < engine._actualSets.length && k < actual.length; k++) {
      final sets = actual[k] as List;
      for (var j = 0; j < engine._actualSets[k].length && j < sets.length; j++) {
        engine._actualSets[k][j] = PlannedSet.fromJson((sets[j] as Map).cast<String, Object?>());
      }
    }
    for (final d in json['done'] as List) {
      final m = (d as Map).cast<String, Object?>();
      engine._done[(m['exercise'] as int, m['set'] as int)] = PerformedSet.fromJson(m);
    }
    engine._index = (json['index'] as int).clamp(0, engine.steps.length);
    engine._stepStartedAt = time('step_started_at');
    engine._extra = Duration(milliseconds: json['extra_ms'] as int? ?? 0);
    engine._pausedTotal = Duration(milliseconds: json['paused_total_ms'] as int? ?? 0);
    engine._pausedAt = json['paused_at'] == null ? time('saved_at') : time('paused_at');
    return engine;
  }

  // ---- Internals ----

  void _record(WorkoutStep s, Duration? timed) {
    final e = exercises[s.exerciseIndex].exercise;
    final set = _actualSets[s.exerciseIndex][s.setIndex];
    _done[(s.exerciseIndex, s.setIndex)] = PerformedSet(
      exerciseId: e.exerciseId,
      name: e.name,
      setIndex: s.setIndex,
      reps: e.kind == ExerciseKind.reps ? set.reps : null,
      duration: e.kind == ExerciseKind.time ? timed : null,
      weightKg: set.weightKg,
    );
  }

  void _advance(DateTime at) => _jump(_index + 1, at);

  void _jump(int index, DateTime at) {
    _index = index;
    _extra = Duration.zero;
    _stepStartedAt = at;
    if (_pausedAt != null) _pausedAt = at;
  }
}
