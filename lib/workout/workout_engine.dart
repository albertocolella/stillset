import 'dart:collection';

import '../models/exercise.dart';
import '../models/routine.dart';
import '../models/sides.dart';
import 'routine_changes.dart';
import 'session_log.dart';

enum StepKind {
  /// The soft "Pronto" countdown before an exercise, or between the two
  /// sides of a timed set (see [WorkoutStep.isSideChange]).
  ready,

  /// A set: timed sets end by themselves, rep sets end on "Fatto".
  work,

  /// Rest between two sets of the same exercise.
  restSet,

  /// Rest between two exercises.
  restExercise,

  /// The warm-up is over: the session waits for the person to start the
  /// workout.
  warmUpDone,
}

/// One exercise of the session, with the routine it comes from.
class SessionExercise {
  const SessionExercise({
    required this.routine,
    required this.exercise,
    this.routineIndex = 0,
    this.number = 1,
    this.round = 0,
    this.groupStart = 0,
    this.groupEnd = 0,
  });

  final Routine routine;
  final RoutineExercise exercise;

  /// The place of [routine] in the session, from 0.
  final int routineIndex;

  /// Its place in its routine, counted from 1, the same in every round.
  final int number;

  /// How many exercises its routine has.
  int get count => routine.exercises.length;

  /// The sets the routine has for it; [exercise] can have more, added during
  /// the workout.
  List<PlannedSet> get plannedSets => planned.sets;

  /// What the routine has here.
  RoutineExercise get planned => routine.exercises[number - 1];

  /// Whether another exercise is done in the place of the routine's.
  bool get isSwapped => exercise.exerciseId != planned.exerciseId;

  SessionExercise copyWith({Routine? routine, RoutineExercise? exercise}) => SessionExercise(
        routine: routine ?? this.routine,
        exercise: exercise ?? this.exercise,
        routineIndex: routineIndex,
        number: number,
        round: round,
        groupStart: groupStart,
        groupEnd: groupEnd,
      );

  /// Which round of its routine, from 0.
  final int round;

  /// The first and last session index of its superset; equal for an
  /// exercise on its own.
  final int groupStart;
  final int groupEnd;

  bool get inSuperset => groupEnd > groupStart;
}

/// One step of the timeline the workout walks through.
class WorkoutStep {
  const WorkoutStep({
    required this.kind,
    required this.exerciseIndex,
    this.setIndex = 0,
    this.duration,
    this.side,
    this.part = 0,
  });

  final StepKind kind;

  /// For rests between exercises and the end of the warm-up, the exercise
  /// that comes next.
  final int exerciseIndex;
  final int setIndex;

  /// Null for rep sets and the end of the warm-up, which have no time limit.
  final Duration? duration;

  /// The side of the set that is being done, or comes next; null when the
  /// exercise does not split its sets.
  final BodySide? side;

  /// 1 for the second side of a set.
  final int part;

  bool get isSideChange => kind == StepKind.ready && part > 0;
  bool get isTimed => duration != null;
  bool get isRest => kind == StepKind.restSet || kind == StepKind.restExercise;
}

/// What starts when a timed step ends.
enum AlertKind {
  /// A set, timed or with reps.
  work,

  /// A rest between sets or between exercises.
  rest,

  /// The warm-up ended; the workout waits to be started.
  warmUpDone,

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
    this.stepKey,
    this.lasts,
    this.exercise,
    this.side,
  });

  final DateTime at;
  final AlertKind kind;

  /// The step that starts (see [WorkoutEngine.stepKey]), and how long until
  /// it ends by itself: null for a set with reps, the end of the warm-up and
  /// the end of the workout.
  final String? stepKey;
  final Duration? lasts;

  /// For [AlertKind.work], the exercise; for [AlertKind.rest], the exercise
  /// that comes after the rest.
  final String exerciseName;

  /// For work, the set that starts; for a rest between sets, the set after
  /// it. Counted from 1. Null after a rest between exercises.
  final int? setNumber;
  final int? setCount;

  /// For [AlertKind.rest], how long it lasts.
  final Duration? restLength;

  /// The side of the set that starts, or comes after the rest, and the
  /// exercise it is about.
  final RoutineExercise? exercise;
  final BodySide? side;
}

/// Runs a workout session: one routine, or several linked ones.
///
/// Every method takes the current time, so the state is computed from the
/// clock rather than from ticks: after the phone sleeps, [tick] catches up on
/// every timed step that ended meanwhile.
class WorkoutEngine {
  WorkoutEngine({
    required List<Routine> routines,
    required DateTime now,
    this.earlier,
    this.earlierChanges = const [],
    this.earlierSwaps = const [],
    this.roundOffset = 0,
    this.firstReady,
    this.sidePrefs = const SidePrefs(),
  })
      : _routines = [...routines],
        startedAt = earlier?.startedAt ?? now,
        _resumedAt = now,
        _stepStartedAt = now {
    for (final (n, r) in routines.indexed) {
      final groups = r.groups;
      for (var round = 0; round < r.rounds; round++) {
        final base = exercises.length;
        for (final (i, e) in r.exercises.indexed) {
          exercises.add(SessionExercise(
            routine: r,
            exercise: e,
            routineIndex: n,
            number: i + 1,
            round: round,
            groupStart: base + groups[i].$1,
            groupEnd: base + groups[i].$2,
          ));
        }
      }
    }
    _actualSets = [
      for (final e in exercises) _toDo(e.exercise),
    ];
    // An extra round goes on with the weights of the ones before.
    for (final c in earlierChanges) {
      for (final (k, se) in exercises.indexed) {
        final sets = _actualSets[k];
        if (_isExercise(se, c) && c.setIndex < sets.length) {
          sets[c.setIndex] = sets[c.setIndex].withLoadOf(c.value);
        }
      }
    }
    // Nor does it go back to the exercises that were swapped.
    for (final s in earlierSwaps) {
      for (final (k, se) in exercises.indexed) {
        if (se.routine.id != s.routineId || se.number - 1 != s.index || se.planned.exerciseId != s.exerciseId) continue;
        final e = s.exercise;
        _setExercise(k, e.copyWith(sets: [
          for (final (j, p) in se.plannedSets.indexed)
            p.withKind(e.kind).withLoadOf(e.sets.elementAtOrNull(j)),
        ]));
      }
    }
    _buildSteps();
  }

  final List<Routine> _routines;

  /// What Profilo says of the two sides, as it was when the workout began.
  final SidePrefs sidePrefs;
  late final List<Routine> routines = UnmodifiableListView(_routines);
  final DateTime startedAt;

  /// When this engine began: later than [startedAt] for an extra round.
  final DateTime _resumedAt;

  /// The part of the workout already saved, when this engine runs an extra
  /// round asked for at the end. [finish] merges the two.
  final SessionLog? earlier;

  /// What was changed in the part of the workout already saved.
  final List<ChangedSet> earlierChanges;

  /// The exercises swapped in the part of the workout already saved.
  final List<SwappedExercise> earlierSwaps;

  static bool _isExercise(SessionExercise se, ChangedSet c) =>
      se.routine.id == c.routineId && se.number - 1 == c.index && se.exercise.exerciseId == c.exerciseId;

  /// Rounds done before this engine started (for an extra round).
  final int roundOffset;

  /// Length of the first "Pronto", in place of the routine's; zero leaves it
  /// out, as when the workout screen opens with its own lead-in.
  final Duration? firstReady;

  /// How many different exercises the session has, rounds not counted. Of a
  /// routine skipped on purpose only the ones done count, so nothing is
  /// missing from the workout.
  int get exerciseCount => _countOf(routines);

  int _countOf(List<Routine> among) {
    var count = 0;
    for (final (n, r) in among.indexed) {
      count += _leftAt.containsKey(n) ? _doneOf(n) : r.exercises.length;
    }
    return count;
  }

  /// How many exercises of the routine at [n] were done, also in part.
  int _doneOf(int n) => {
        for (final (k, _, _) in _done.keys)
          if (exercises[k].routineIndex == n) exercises[k].number,
      }.length;

  /// The round [k] belongs to, counted from 1 across extra rounds, and how
  /// many rounds are planned (null for an extra round).
  (int, int?) roundOf(int k) {
    final se = exercises[k];
    return (roundOffset + se.round + 1, roundOffset > 0 ? null : se.routine.rounds);
  }

  /// Whether the routine of exercise [k] runs more than once.
  bool hasRounds(int k) => roundOffset > 0 || exercises[k].routine.rounds > 1;
  final List<SessionExercise> exercises = [];
  final List<WorkoutStep> steps = [];

  /// The values that will be logged for each set: the plan, changed by the
  /// +/− controls during the workout.
  late final List<List<PlannedSet>> _actualSets;

  /// The same for the second side of a set, where it was changed by hand;
  /// otherwise it is the plan, with the weight of the first side.
  final Map<(int, int), PlannedSet> _otherSide = {};
  final Map<(int, int, BodySide?), PerformedSet> _done = {};

  List<PlannedSet> _toDo(RoutineExercise e) => [for (final s in e.sets) e.setToDo(s, sidePrefs)];

  /// The set to do for the exercise at [k], for one side.
  PlannedSet targetOf(int k, int j) {
    final e = exercises[k].exercise;
    return e.setToDo(e.sets[j], sidePrefs);
  }

  PlannedSet _valueOf(int k, int j, int part) => part == 0
      ? _actualSets[k][j]
      : _otherSide[(k, j)] ?? targetOf(k, j).withLoadOf(_actualSets[k][j]);

  void _setValue(int k, int j, int part, PlannedSet value) =>
      part == 0 ? _actualSets[k][j] = value : _otherSide[(k, j)] = value;

  /// The side a set of the exercise at [k] starts from, null when it isn't
  /// split.
  BodySide? startSideOf(int k) => exercises[k].exercise.startSide(sidePrefs);

  int _index = 0;
  DateTime _stepStartedAt;
  DateTime? _pausedAt;
  Duration _extra = Duration.zero;
  Duration _pausedTotal = Duration.zero;
  DateTime? _endedAt;

  /// For each routine left with [skipRoutine], by its place, the step it was
  /// left at, until it is taken up again.
  final Map<int, int> _leftAt = {};

  String get title => routines.map((r) => r.name).join(' + ');

  void _buildSteps() {
    steps.clear();
    var k = 0;
    while (k < exercises.length) {
      final first = k;
      final last = exercises[k].groupEnd;
      final routine = exercises[first].routine;
      final ready = first == 0 ? firstReady ?? routine.readyCountdown : routine.readyCountdown;
      if (ready > Duration.zero) {
        steps.add(WorkoutStep(kind: StepKind.ready, exerciseIndex: first, duration: ready, side: _firstPart(first)));
      }
      var rounds = 0;
      for (var i = first; i <= last; i++) {
        final n = exercises[i].exercise.sets.length;
        if (n > rounds) rounds = n;
      }
      // A superset alternates its exercises set by set, with the rest only
      // after the last one; an exercise on its own is a superset of one.
      final rest = routine.restFor(exercises[first].exercise);
      for (var j = 0; j < rounds; j++) {
        for (var i = first; i <= last; i++) {
          final e = exercises[i].exercise;
          if (j < e.sets.length) {
            final duration = targetOf(i, j).duration;
            for (final (part, side) in e.partsOfSet(sidePrefs).indexed) {
              // With reps the person changes side at their own pace.
              if (part > 0 && duration != null && routine.readyCountdown > Duration.zero) {
                steps.add(WorkoutStep(
                  kind: StepKind.ready,
                  exerciseIndex: i,
                  setIndex: j,
                  duration: routine.readyCountdown,
                  side: side,
                  part: part,
                ));
              }
              steps.add(WorkoutStep(
                kind: StepKind.work,
                exerciseIndex: i,
                setIndex: j,
                duration: duration,
                side: side,
                part: part,
              ));
            }
          }
        }
        // A drop set follows the set before it with no rest.
        final upcoming = [for (var i = first; i <= last; i++) if (exercises[i].exercise.sets.length > j + 1) i];
        final drop = upcoming.isNotEmpty &&
            upcoming.every((i) => exercises[i].exercise.sets[j + 1].type == SetType.drop);
        if (j < rounds - 1 && rest > Duration.zero && !drop) {
          final next = upcoming.first;
          steps.add(WorkoutStep(
            kind: StepKind.restSet,
            exerciseIndex: next,
            setIndex: j + 1,
            duration: rest,
            side: _firstPart(next),
          ));
        }
      }
      if (last < exercises.length - 1 &&
          exercises[last + 1].routineIndex != exercises[last].routineIndex &&
          routine.asksBeforeNext) {
        steps.add(WorkoutStep(kind: StepKind.warmUpDone, exerciseIndex: last + 1));
      } else if (last < exercises.length - 1 && routine.restBetweenExercises > Duration.zero) {
        steps.add(WorkoutStep(
          kind: StepKind.restExercise,
          exerciseIndex: last + 1,
          duration: routine.restBetweenExercises,
          side: _firstPart(last + 1),
        ));
      }
      k = last + 1;
    }
  }

  BodySide? _firstPart(int k) => exercises[k].exercise.partsOfSet(sidePrefs).first;

  /// Builds the steps again after an exercise changed how it is done, and
  /// stays on the same one, found by what it is: the steps before it may be
  /// more or fewer now.
  void _rebuildAround() {
    final old = step!;
    _buildSteps();
    int find(StepKind kind, int part) => steps.indexWhere(
        (s) => s.kind == kind && s.exerciseIndex == old.exerciseIndex && s.setIndex == old.setIndex && s.part == part);
    // The countdown to the other side, or that side itself, may be gone.
    _index = [find(old.kind, old.part), find(StepKind.work, old.part), find(StepKind.work, 0)].firstWhere((i) => i >= 0);
  }

  // ---- State ----

  bool get isFinished => _index >= steps.length;

  /// Names one step of this very workout, so a button on an old notification
  /// can't act on another step.
  String stepKey(int index) => '${_resumedAt.millisecondsSinceEpoch}/$index';

  /// When the last step ended, also if nobody was looking.
  DateTime? get finishedAt => isFinished ? _stepStartedAt : null;

  /// When the current step started, moved ahead by the pauses.
  DateTime get stepStartedAt => _stepStartedAt;
  bool get isPaused => _pausedAt != null;
  int get stepIndex => _index;
  WorkoutStep? get step => isFinished ? null : steps[_index];

  SessionExercise get currentExercise =>
      exercises[(step?.exerciseIndex ?? exercises.length - 1).clamp(0, exercises.length - 1)];

  /// The set being done, or about to be done after a rest or the countdown.
  int get currentSetIndex => step?.setIndex ?? 0;

  PlannedSet get currentSet => _valueOf(step?.exerciseIndex ?? 0, currentSetIndex, step?.part ?? 0);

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

  /// Workout time so far. Pauses and the wait after the warm-up don't count.
  Duration activeTime(DateTime now) {
    final at = _endedAt ?? _pausedAt ?? now;
    final waiting = isWarmUpDone ? at.difference(_stepStartedAt) : Duration.zero;
    return at.difference(_resumedAt) - _pausedTotal - waiting;
  }

  /// Stopped at the end of the warm-up, until [startAfterWarmUp].
  bool get isWarmUpDone => step?.kind == StepKind.warmUpDone;

  /// The routine on screen: the one being done, the next one during the rest
  /// that leads to it, the warm-up until the workout is started.
  int get currentRoutineIndex {
    final k = step?.exerciseIndex ?? exercises.length - 1;
    return exercises[isWarmUpDone ? k - 1 : k].routineIndex;
  }

  Routine get currentRoutine => routines[currentRoutineIndex];

  /// The routines after the current one.
  List<Routine> get routinesLeft => routines.sublist(currentRoutineIndex + 1);

  /// The bars at the top: only the exercises of the current routine.
  List<double> routineProgress(DateTime now) {
    final all = exerciseProgress(now);
    final n = currentRoutineIndex;
    return [
      for (var k = 0; k < all.length; k++)
        if (exercises[k].routineIndex == n) all[k],
    ];
  }

  /// How far each exercise is, from 0 to 1.
  List<double> exerciseProgress(DateTime now) {
    final result = <double>[];
    for (var k = 0; k < exercises.length; k++) {
      final total = exercises[k].exercise.sets.length;
      var done = 0.0;
      final parts = exercises[k].exercise.partsOfSet(sidePrefs);
      for (var j = 0; j < total; j++) {
        final sides = _done.keys.where((d) => d.$1 == k && d.$2 == j).length;
        done += (sides / parts.length).clamp(0.0, 1.0);
      }
      final s = step;
      if (s != null && s.kind == StepKind.work && s.exerciseIndex == k && s.isTimed) {
        done += (elapsedInStep(now).inMilliseconds / s.duration!.inMilliseconds).clamp(0.0, 1.0) / parts.length;
      }
      result.add(total == 0 ? 0 : (done / total).clamp(0.0, 1.0));
    }
    return result;
  }

  List<PerformedSet> get performedSets {
    // The two sides of a set stay in the order they were done.
    final order = {for (final (i, k) in _done.keys.indexed) k: i};
    final keys = _done.keys.toList()
      ..sort((a, b) => a.$1 != b.$1
          ? a.$1.compareTo(b.$1)
          : a.$2 != b.$2
          ? a.$2.compareTo(b.$2)
          : order[a]!.compareTo(order[b]!));
    return [for (final k in keys) _done[k]!];
  }

  /// The sets added and done, and those done with other values than planned
  /// because of the − and + controls, to offer them to the routine. With more rounds the last one
  /// counts. A timed set ended early keeps its planned time.
  List<ChangedSet> get changedSets {
    final result = {
      for (final c in earlierChanges) (c.routineId, c.index, c.setIndex): c,
    };
    for (final (k, se) in exercises.indexed) {
      if (se.isSwapped) continue;
      PlannedSet? lastDone;
      for (final (j, plan) in se.exercise.sets.indexed) {
        final added = j >= se.plannedSets.length;
        final performed = _doneWith(se.exercise, k, j);
        if (added && performed.isEmpty) continue;
        var value = _valueForPlan(k, j, plan, performed);
        if (performed.isNotEmpty) {
          lastDone = value;
        } else if (lastDone != null && value.hasLoadOf(lastDone)) {
          // Not done, but the weight chosen before it was for this set too.
          value = plan.withLoadOf(value);
        } else {
          continue;
        }
        final key = (se.routine.id, se.number - 1, j);
        if (added || value != plan) {
          result[key] = ChangedSet(
            routineId: se.routine.id,
            index: se.number - 1,
            exerciseId: se.exercise.exerciseId,
            setIndex: j,
            value: value,
            added: added,
          );
        } else if (performed.isNotEmpty) {
          result.remove(key);
        }
      }
    }
    // The place is another exercise's now.
    for (final s in swaps) {
      result.removeWhere((key, _) => key.$1 == s.routineId && key.$2 == s.index);
    }
    return [...result.values];
  }

  /// The set [j] of the exercise at [k], one for each side done, if it was
  /// done with [e] and not with what was there before a swap.
  List<PerformedSet> _doneWith(RoutineExercise e, int k, int j) => [
        for (final MapEntry(key: (exercise, set, _), value: done) in _done.entries)
          if (exercise == k && set == j && done.exerciseId == e.exerciseId) done,
      ];

  /// What the set [j] says about its [plan]. Done one side at a time, a value
  /// counts as changed only if both sides changed it the same way: a weaker
  /// side is not a new plan. Half a set of an exercise that alternates counts
  /// for the whole.
  PlannedSet _valueForPlan(int k, int j, PlannedSet plan, List<PerformedSet> performed) {
    final e = exercises[k].exercise;
    PlannedSet read(PlannedSet value, PerformedSet? done) {
      // A timed set ended early keeps its planned time.
      if (value.duration case final wanted? when done != null && done.duration! < wanted) {
        return plan.withLoadOf(value);
      }
      if (!e.isAlternating || (done == null ? !e.halvesSets(sidePrefs) : done.side == null)) return value;
      final same = value.reps == plan.half.reps && value.duration == plan.half.duration;
      return same ? plan.withLoadOf(value) : value.twice;
    }

    final first = read(_valueOf(k, j, 0), performed.firstOrNull);
    if (performed.length < 2) {
      final onlySecond = performed.firstOrNull?.side;
      final parts = e.partsOfSet(sidePrefs);
      return onlySecond != null && parts.length > 1 && onlySecond == parts[1]
          ? read(_valueOf(k, j, 1), performed.first)
          : first;
    }
    final second = read(_valueOf(k, j, 1), performed.last);
    num middle(num a, num b, num c) => ([a, b, c]..sort())[1];
    final weight = middle(plan.weightKg ?? 0, first.weightKg ?? 0, second.weightKg ?? 0).toDouble();
    final incline = middle(plan.incline ?? 0, first.incline ?? 0, second.incline ?? 0).toDouble();
    return PlannedSet(
      reps: plan.reps == null ? null : middle(plan.reps!, first.reps!, second.reps!).toInt(),
      duration: plan.duration == null
          ? null
          : Duration(
              seconds:
                  middle(plan.duration!.inSeconds, first.duration!.inSeconds, second.duration!.inSeconds).toInt()),
      weightKg: weight == 0 ? null : weight,
      incline: incline == 0 ? null : incline,
      type: plan.type,
    );
  }

  /// The exercises done in the place of the routine's, to offer them to it,
  /// with the weights used. With more rounds the last one counts.
  List<SwappedExercise> get swaps {
    final result = {for (final s in earlierSwaps) (s.routineId, s.index): s};
    for (final (k, se) in exercises.indexed) {
      final e = se.exercise;
      final done = [
        for (var j = 0; j < e.sets.length; j++)
          if (_doneWith(e, k, j).isNotEmpty) j,
      ];
      if (done.isEmpty) continue;
      final key = (se.routine.id, se.number - 1);
      if (!se.isSwapped) {
        result.remove(key);
        continue;
      }
      final first = _actualSets[k][done.first];
      result[key] = SwappedExercise(
        routineId: se.routine.id,
        index: se.number - 1,
        exerciseId: se.planned.exerciseId,
        exercise: e.copyWith(sets: [
          for (final (j, plan) in e.sets.indexed)
            if (done.contains(j))
              mergeSet(plan, _valueForPlan(k, j, plan, _doneWith(e, k, j)))
            else if (j < se.plannedSets.length)
              plan.withLoadOf(switch (_actualSets[k][j]) {
                PlannedSet(weightKg: null, incline: null) => first,
                final own => own,
              }),
        ]),
      );
    }
    return [...result.values];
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

  /// Starts the workout after the warm-up.
  void startAfterWarmUp(DateTime now) {
    if (!isWarmUpDone) return;
    resume(now);
    _advance(now);
  }

  /// Whether there is another routine to go to, leaving this one.
  bool get canSkipRoutine => !isFinished && !isWarmUpDone && routinesLeft.isNotEmpty;

  /// The same, in the warm-up that opens the workout.
  bool get canSkipWarmUp => canSkipRoutine && currentRoutine.isWarmUp && currentRoutine.prependToEveryWorkout;

  /// Leaves the rest of the current routine and goes to the next one. What was
  /// done of it stays, and [previous] from the first set goes back to where it
  /// was.
  void skipRoutine(DateTime now) {
    if (!canSkipRoutine) return;
    final from = _index;
    final n = currentRoutineIndex;
    final paused = isPaused;
    resume(now);
    _jump(steps.indexWhere((s) => s.kind != StepKind.warmUpDone && !s.isRest && exercises[s.exerciseIndex].routineIndex > n), now);
    _leftAt[n] = from;
    if (paused) pause(now);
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
      target = _leftAt.remove(exercises[steps[target].exerciseIndex].routineIndex) ?? target;
    }
    final t = steps[target];
    if (t.kind == StepKind.work) _done.remove((t.exerciseIndex, t.setIndex, t.side));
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

  /// Makes the running rest longer, or shorter.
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
    final set = currentSet;
    _setValue(s.exerciseIndex, s.setIndex, s.part, set.withDuration(next));
  }

  /// Makes [left] the time to go in the running set (see [changeTime]) or
  /// rest.
  void setRemaining(Duration left, DateTime now) {
    final s = step;
    final before = remaining(now);
    if (s == null || before == null) return;
    if (s.isRest) {
      addRest(left - before);
    } else {
      changeTime(left - before, now);
    }
  }

  static const minTimed = Duration(seconds: 5);

  /// +/− on the reps of the current set.
  void changeReps(int delta) => setReps((currentSet.reps ?? 0) + delta);

  void setReps(int reps) {
    final s = step;
    if (s == null) return;
    final k = s.exerciseIndex;
    final j = currentSetIndex;
    final set = currentSet;
    if (set.reps == null) return;
    _setValue(k, j, s.part, set.withReps(reps.clamp(1, 999)));
  }

  /// +/− on the weight: changes this set and the remaining sets of the same
  /// exercise that had the same weight planned, also in the next rounds. On
  /// the second side it changes that side only: one can be weaker.
  void setWeight(double? kg) => _setLoad(const PlannedSet.reps(1).withWeight(kg));

  /// +/− on the incline of the treadmill, with the same rules.
  void setIncline(double? percent) => _setLoad(const PlannedSet.reps(1).withIncline(percent));

  void _setLoad(PlannedSet load) {
    final s = step;
    if (s == null) return;
    final k = s.exerciseIndex;
    final from = currentSetIndex;
    if (s.part > 0) {
      final old = currentSet;
      for (var i = k; i < exercises.length; i++) {
        if (!_sameExercise(i, k)) continue;
        for (var j = i == k ? from : 0; j < _actualSets[i].length; j++) {
          final value = _valueOf(i, j, 1);
          if (i == k && j == from || value.hasLoadOf(old)) _otherSide[(i, j)] = value.withLoadOf(load);
        }
      }
      return;
    }
    final old = _actualSets[k][from];
    for (var j = from; j < _actualSets[k].length; j++) {
      if (j == from || _actualSets[k][j].hasLoadOf(old)) {
        _actualSets[k][j] = _actualSets[k][j].withLoadOf(load);
        for (var later = k + 1; later < exercises.length; later++) {
          if (_sameExercise(later, k) &&
              j < _actualSets[later].length &&
              _actualSets[later][j].hasLoadOf(old)) {
            _actualSets[later][j] = _actualSets[later][j].withLoadOf(load);
          }
        }
      }
    }
  }

  /// Whether the exercises at [a] and [b] are the same place of the same
  /// routine, in two rounds.
  bool _sameExercise(int a, int b) =>
      exercises[a].routineIndex == exercises[b].routineIndex && exercises[a].number == exercises[b].number;

  /// Whether the exercise on screen can be done with one side only, or back
  /// with both.
  bool get canChooseSide =>
      canAddSet && (currentExercise.exercise.isOneAtATime || currentExercise.exercise.isAlternating);

  /// The side trained by the exercise on screen, null for both.
  BodySide? get onlySide => currentExercise.exercise.onlySide(sidePrefs);

  /// Trains only one side, or both, from the set on screen on and in the next
  /// rounds; the sets already done stay. The routine does not change. A set
  /// that was running starts over.
  void chooseSides(SideChoice choice, DateTime now) {
    if (!canChooseSide) return;
    final at = step!.exerciseIndex;
    final from = currentSetIndex;
    // What the second side was going to do, if it stays alone.
    final others = {
      for (var k = at; k < exercises.length; k++)
        if (_sameExercise(k, at) && exercises[k].exercise.partsOfSet(sidePrefs).elementAtOrNull(1) == choice.only)
          for (var j = k == at ? from : 0; j < _actualSets[k].length; j++) (k, j): _valueOf(k, j, 1),
    };
    for (var k = at; k < exercises.length; k++) {
      if (!_sameExercise(k, at)) continue;
      exercises[k] = exercises[k].copyWith(exercise: exercises[k].exercise.copyWith(sides: () => choice));
      for (var j = k == at ? from : 0; j < _actualSets[k].length; j++) {
        _actualSets[k][j] = others[(k, j)] ?? targetOf(k, j).withLoadOf(_actualSets[k][j]);
        _otherSide.remove((k, j));
      }
    }
    _rebuildAround();
    final s = step!;
    if (s.kind != StepKind.work) return;
    // The only side to do was done before the other one began.
    final done = _done[(s.exerciseIndex, s.setIndex, s.side)]?.exerciseId == currentExercise.exercise.exerciseId;
    final paused = isPaused;
    resume(now);
    _jump(done ? _index + 1 : _index, now);
    if (paused && !isFinished) pause(now);
  }

  /// Whether the exercise on screen can have one more set: while it is being
  /// done or about to start, not in a rest.
  bool get canAddSet => step?.kind == StepKind.work || step?.kind == StepKind.ready;

  /// One more set of the current exercise after the others, like the last of
  /// them, in this round only.
  void addSet() {
    if (!canAddSet) return;
    final k = step!.exerciseIndex;
    final e = exercises[k].exercise;
    final last = e.halvesSets(sidePrefs) ? _actualSets[k].last.twice : _actualSets[k].last;
    _addSets(k, [last.type == SetType.warmUp ? last : last.withType(SetType.normal)]);
  }

  /// The steps up to the current one stay the same: the added sets come later.
  void _addSets(int k, List<PlannedSet> sets) {
    final e = exercises[k].exercise;
    exercises[k] = exercises[k].copyWith(exercise: e.copyWith(sets: [...e.sets, ...sets]));
    _actualSets[k].addAll([for (final s in sets) e.setToDo(s, sidePrefs)]);
    _buildSteps();
  }

  /// Whether the exercise on screen can be swapped with another: not once the
  /// workout waits for its start, when the one on screen is of the warm-up.
  bool get canSwap => !isFinished && !isWarmUpDone;

  /// Does [other] in the place of the exercise on screen, for the sets left
  /// and in the next rounds; the ones already done stay as they were. The
  /// routine does not change. [other] is the routine's exercise swapped for
  /// another, or itself to go back to it. A set that was running starts over.
  void swapExercise(RoutineExercise other, DateTime now) {
    if (!canSwap) return;
    final at = step!.exerciseIndex;
    final here = exercises[at];
    for (var k = at; k < exercises.length; k++) {
      final se = exercises[k];
      if (se.routineIndex != here.routineIndex || se.number != here.number) continue;
      _setExercise(k, other.copyWith(sets: [
        ...other.sets,
        for (final added in se.exercise.sets.skip(se.plannedSets.length))
          added.withKind(other.kind).withLoadOf(other.sets.last),
      ]));
    }
    _rebuildAround();
    if (step!.kind != StepKind.work) return;
    final paused = isPaused;
    resume(now);
    _jump(_index, now);
    if (paused) pause(now);
  }

  void _setExercise(int k, RoutineExercise e) {
    exercises[k] = exercises[k].copyWith(exercise: e);
    _actualSets[k] = _toDo(e);
    _otherSide.removeWhere((key, _) => key.$1 == k);
  }

  /// Ends the workout and returns what was done.
  SessionLog finish(DateTime now, {required String id}) {
    if (isPaused) resume(now);
    _endedAt = now;
    final before = earlier;
    if (before == null) {
      // Stopped after the warm-up: the workout has not begun, so it stays to
      // do today.
      final reached = isWarmUpDone ? routines.sublist(0, currentRoutineIndex + 1) : routines;
      // Skipped from the start, a routine is not part of the workout.
      final part = [
        for (final (n, r) in reached.indexed)
          if (!_leftAt.containsKey(n) || _doneOf(n) > 0) r,
      ];
      // The title names only what was done, also when a routine was skipped
      // one set at a time. Its id stays, or the day would ask for it again.
      final named = [
        for (final (n, r) in reached.indexed)
          if (_doneOf(n) > 0) r,
      ];
      return SessionLog(
        id: id,
        routineIds: [for (final r in part) r.id],
        title: (named.isEmpty ? part : named).map((r) => r.name).join(' + '),
        startedAt: startedAt,
        endedAt: now,
        activeTime: activeTime(now),
        sets: performedSets,
        plannedExercises: _countOf(reached),
      );
    }
    // An extra round: its sets follow the ones already saved.
    final counts = <String, int>{};
    for (final sides in wholeSets(before.sets)) {
      counts.update(sides.first.exerciseId, (n) => n + 1, ifAbsent: () => 1);
    }
    final added = [
      for (final s in performedSets)
        s.withIndex(s.setIndex + (counts[s.exerciseId] ?? 0)),
    ];
    return SessionLog(
      id: id,
      routineIds: before.routineIds,
      title: before.title,
      startedAt: before.startedAt,
      endedAt: now,
      activeTime: before.activeTime + activeTime(now),
      sets: [...before.sets, ...added],
      plannedExercises: before.plannedExercises,
    );
  }

  /// Every step change that will happen from [now] if the phone is left
  /// alone: the timeline runs by itself until the next rep set, which waits
  /// for "Fatto", or the end of the warm-up. [name] is what to call an
  /// exercise in the app's language.
  List<UpcomingAlert> upcomingAlerts(DateTime now, {String Function(RoutineExercise e)? name}) {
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
      if (next.kind == StepKind.warmUpDone) {
        alerts.add(UpcomingAlert(at: at, kind: AlertKind.warmUpDone, stepKey: stepKey(i + 1)));
      } else if (next.isRest) {
        alerts.add(UpcomingAlert(
          at: at,
          kind: AlertKind.rest,
          exerciseName: name?.call(e) ?? e.name,
          setNumber: next.kind == StepKind.restSet ? next.setIndex + 1 : null,
          setCount: e.sets.length,
          restLength: next.duration,
          exercise: e,
          side: next.side,
          stepKey: stepKey(i + 1),
          lasts: next.duration,
        ));
      } else {
        // A "Pronto" and the set after it share this alert.
        final set = next.kind == StepKind.ready ? steps[i + 2] : next;
        alerts.add(UpcomingAlert(
          at: at,
          kind: AlertKind.work,
          exerciseName: name?.call(e) ?? e.name,
          setNumber: next.setIndex + 1,
          setCount: e.sets.length,
          exercise: e,
          side: next.side,
          stepKey: stepKey(identical(set, next) ? i + 1 : i + 2),
          lasts: set.isTimed && next.kind == StepKind.ready ? next.duration! + set.duration! : set.duration,
        ));
      }
    }
    return alerts;
  }

  /// Changes the note of the exercise at [index] of the routine [routineId],
  /// in every round. Nothing else of the session moves.
  void setNote(String routineId, int index, String? note) {
    for (final (n, r) in _routines.indexed) {
      if (r.id == routineId) _routines[n] = r.withNote(index, note);
    }
    for (final (k, se) in exercises.indexed) {
      final routine = _routines[se.routineIndex];
      if (routine.id != routineId) continue;
      // The sets stay: some may have been added. So does another exercise in
      // its place.
      exercises[k] = se.copyWith(
        routine: routine,
        exercise: se.isSwapped
            ? null
            : routine.exercises[se.number - 1].copyWith(sets: se.exercise.sets, sides: () => se.exercise.sides),
      );
    }
  }

  // ---- Saving and restoring ----

  /// Everything needed to rebuild this session after the app is closed.
  Map<String, Object?> toJson(DateTime now) => {
        'version': 1,
        'saved_at': now.toUtc().toIso8601String(),
        'routines': [for (final r in routines) r.toJson()],
        'started_at': _resumedAt.toUtc().toIso8601String(),
        if (earlier != null) 'earlier': earlier!.toJson(),
        if (earlierChanges.isNotEmpty) 'earlier_changes': [for (final c in earlierChanges) c.toJson()],
        if (earlierSwaps.isNotEmpty) 'earlier_swaps': [for (final s in earlierSwaps) s.toJson()],
        // Also the ones swapped back, if the earlier part had them swapped.
        if (exercises.any((se) => se.isSwapped || se.exercise.sides != se.planned.sides) || earlierSwaps.isNotEmpty)
          'exercises': [
            for (final se in exercises)
              se.exercise.copyWith(sets: se.exercise.sets.sublist(0, se.plannedSets.length)).toJson(),
          ],
        if (roundOffset > 0) 'round_offset': roundOffset,
        if (sidePrefs != const SidePrefs()) 'sides': sidePrefs.toJson(),
        if (firstReady != null) 'first_ready_ms': firstReady!.inMilliseconds,
        'index': _index,
        if (_leftAt.isNotEmpty) 'left_at': [..._leftAt.values],
        'step_started_at': _stepStartedAt.toUtc().toIso8601String(),
        if (_pausedAt != null) 'paused_at': _pausedAt!.toUtc().toIso8601String(),
        'extra_ms': _extra.inMilliseconds,
        'paused_total_ms': _pausedTotal.inMilliseconds,
        'actual_sets': [
          for (final sets in _actualSets) [for (final s in sets) s.toJson()],
        ],
        if (_otherSide.isNotEmpty)
          'other_side': [
            for (final MapEntry(key: (k, j), :value) in _otherSide.entries)
              {'exercise': k, 'set': j, 'value': value.toJson()},
          ],
        'done': [
          for (final e in _done.entries)
            {'exercise': e.key.$1, 'set': e.key.$2, ...e.value.toJson(), 'place': e.key.$2},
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
  /// With [running] it goes on instead, as if the app had always been there.
  factory WorkoutEngine.fromJson(Map<String, Object?> json, {bool running = false}) {
    DateTime time(String key) => DateTime.parse(json[key] as String).toLocal();
    final engine = WorkoutEngine(
      routines: [
        for (final r in json['routines'] as List) Routine.fromJson((r as Map).cast<String, Object?>()),
      ],
      now: time('started_at'),
      earlier: switch (json['earlier']) {
        final Map<Object?, Object?> m => SessionLog.fromJson(m.cast<String, Object?>()),
        _ => null,
      },
      earlierChanges: [
        for (final c in json['earlier_changes'] as List? ?? const [])
          ChangedSet.fromJson((c as Map).cast<String, Object?>()),
      ],
      earlierSwaps: [
        for (final s in json['earlier_swaps'] as List? ?? const [])
          SwappedExercise.fromJson((s as Map).cast<String, Object?>()),
      ],
      roundOffset: json['round_offset'] as int? ?? 0,
      sidePrefs: SidePrefs.fromJson(json['sides']),
      firstReady: switch (json['first_ready_ms']) {
        final int ms => Duration(milliseconds: ms),
        // Sessions saved by versions before the start delay could be set.
        _ => json['intro'] == true ? Duration.zero : null,
      },
    );
    // Only if some were swapped, or done with one side only.
    if (json['exercises'] case final List<Object?> list) {
      for (final (k, e) in list.indexed) {
        engine._setExercise(k, RoutineExercise.fromJson((e as Map).cast<String, Object?>()));
      }
      engine._buildSteps();
    }
    final actual = json['actual_sets'] as List;
    for (var k = 0; k < engine._actualSets.length && k < actual.length; k++) {
      final sets = actual[k] as List;
      // More sets than the routine has: they were added during the workout.
      final planned = engine._actualSets[k].length;
      if (sets.length > planned) {
        engine._addSets(k, [
          for (final s in sets.skip(planned))
            switch (PlannedSet.fromJson((s as Map).cast<String, Object?>())) {
              final half when engine.exercises[k].exercise.halvesSets(engine.sidePrefs) => half.twice,
              final set => set,
            },
        ]);
      }
      for (var j = 0; j < engine._actualSets[k].length && j < sets.length; j++) {
        engine._actualSets[k][j] = PlannedSet.fromJson((sets[j] as Map).cast<String, Object?>());
      }
    }
    for (final o in json['other_side'] as List? ?? const []) {
      final m = (o as Map).cast<String, Object?>();
      engine._otherSide[(m['exercise'] as int, m['set'] as int)] =
          PlannedSet.fromJson((m['value'] as Map).cast<String, Object?>());
    }
    for (final d in json['done'] as List) {
      final m = (d as Map).cast<String, Object?>();
      final done = PerformedSet.fromJson(m);
      engine._done[(m['exercise'] as int, m['place'] as int? ?? done.setIndex, done.side)] = done;
    }
    engine._index = (json['index'] as int).clamp(0, engine.steps.length);
    for (final at in (json['left_at'] as List? ?? const []).cast<int>()) {
      engine._leftAt[engine.exercises[engine.steps[at].exerciseIndex].routineIndex] = at;
    }
    engine._stepStartedAt = time('step_started_at');
    engine._extra = Duration(milliseconds: json['extra_ms'] as int? ?? 0);
    engine._pausedTotal = Duration(milliseconds: json['paused_total_ms'] as int? ?? 0);
    engine._pausedAt = json['paused_at'] != null
        ? time('paused_at')
        : running
        ? null
        : time('saved_at');
    return engine;
  }

  // ---- Internals ----

  void _record(WorkoutStep s, Duration? timed) {
    final se = exercises[s.exerciseIndex];
    final e = se.exercise;
    final set = _valueOf(s.exerciseIndex, s.setIndex, s.part);
    _done[(s.exerciseIndex, s.setIndex, s.side)] = PerformedSet(
      exerciseId: e.exerciseId,
      name: e.name,
      // Later rounds go on counting: sets 4-6 in the second of three rounds.
      setIndex: s.setIndex + _setsBefore(s.exerciseIndex) - _doneByOthers(s),
      reps: e.kind == ExerciseKind.reps ? set.reps : null,
      duration: e.kind == ExerciseKind.time ? timed : null,
      weightKg: set.weightKg,
      incline: set.incline,
      type: set.type,
      insteadOf: se.isSwapped ? se.planned.exerciseId : null,
      side: s.side,
    );
  }

  /// How many sets before [s] were done with what was there before a swap:
  /// each exercise counts its own from the first.
  int _doneByOthers(WorkoutStep s) {
    final se = exercises[s.exerciseIndex];
    return {
      for (final MapEntry(key: (k, j, _), value: done) in _done.entries)
        if ((k < s.exerciseIndex || k == s.exerciseIndex && j < s.setIndex) &&
            _sameExercise(k, s.exerciseIndex) &&
            done.exerciseId != se.exercise.exerciseId)
          (k, j),
    }.length;
  }

  /// How many sets the exercise at [k] has in the rounds before its own.
  int _setsBefore(int k) {
    final se = exercises[k];
    return exercises
        .take(k)
        .where((e) => e.routineIndex == se.routineIndex && e.number == se.number)
        .fold(0, (n, e) => n + e.exercise.sets.length);
  }

  void _advance(DateTime at) => _jump(_index + 1, at);

  void _jump(int index, DateTime at) {
    if (isWarmUpDone) _pausedTotal += elapsedInStep(at);
    _index = index;
    // A timed set done again starts from its planned time.
    if (step case WorkoutStep(kind: StepKind.work, :final duration?, exerciseIndex: final k, setIndex: final j, :final part)) {
      final set = _valueOf(k, j, part);
      if (part == 0 || _otherSide.containsKey((k, j))) {
        _setValue(k, j, part, set.withDuration(duration));
      }
    }
    _extra = Duration.zero;
    _stepStartedAt = at;
    if (_pausedAt != null) _pausedAt = at;
  }
}

/// How much one tap adds to or takes from a set or a rest that lasts [time].
/// The bigger the time, the bigger the step, and a step never jumps over the
/// next smaller one: 30, 25, 20, 15, 10, 9 ... 4, 3, 2:30, 2:00 ...
Duration timeStepFor(Duration time) => switch (time.inSeconds) {
      < 60 => const Duration(seconds: 15),
      < 4 * 60 => const Duration(seconds: 30),
      < 15 * 60 => const Duration(minutes: 1),
      _ => const Duration(minutes: 5),
    };

/// [time] one step longer or shorter ([direction] 1 or -1), where it is
/// chosen: the same steps, always landing on a round time. Under a minute it
/// changes by [small].
Duration nextTimeSetting(Duration time, int direction, {required Duration small}) {
  final now = time.inSeconds;
  final step = now < 60 || (now == 60 && direction < 0) ? small.inSeconds : timeStepFor(time).inSeconds;
  return Duration(seconds: direction > 0 ? (now ~/ step + 1) * step : ((now - 1) ~/ step) * step);
}
