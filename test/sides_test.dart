import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/l10n/app_localizations_en.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/exercise_sides.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/sides.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/openset/openset_codec.dart';
import 'package:stillset/widgets/format.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/session_log.dart';
import 'package:stillset/workout/workout_engine.dart';

RoutineExercise exercise(
  String id, {
  SideMode? mode = SideMode.oneAtATime,
  List<PlannedSet>? sets,
  SideChoice? sides,
  BodySide? first,
  bool linked = false,
}) {
  final list = sets ?? const [PlannedSet.reps(10, weightKg: 20), PlannedSet.reps(10, weightKg: 20)];
  return RoutineExercise(
    exerciseId: id,
    name: id,
    kind: list.first.kind,
    sets: list,
    sideMode: mode,
    sides: sides,
    firstSide: first,
    linkedToNext: linked,
  );
}

Routine routine(List<RoutineExercise> exercises, {int ready = 0, int rounds = 1}) => Routine(
      id: 'r',
      name: 'R',
      exercises: exercises,
      readyCountdown: Duration(seconds: ready),
      restBetweenSets: const Duration(seconds: 60),
      restBetweenExercises: Duration.zero,
      rounds: rounds,
    );

const squat = 'Bodyweight_Split_Squat';
const lunge = 'Dumbbell_Lunges';
final t0 = DateTime(2026, 12, 27, 9);

/// "work0R", "restSet1R": every step, with its set and side.
List<String> steps(WorkoutEngine e) => [
      for (final s in e.steps)
        '${s.kind.name}${s.setIndex}${switch (s.side) { BodySide.left => 'L', BodySide.right => 'R', null => '' }}',
    ];

WorkoutEngine engine(Routine r, {SidePrefs prefs = const SidePrefs()}) =>
    WorkoutEngine(routines: [r], now: t0, sidePrefs: prefs);

void main() {
  group('catalog', () {
    test('every id with sides is in the catalog', () {
      final list = jsonDecode(File('assets/data/exercises.json').readAsStringSync()) as List;
      final ids = {for (final e in list) (e as Map)['id']};
      expect(sidesById.keys.where((id) => !ids.contains(id)), isEmpty);
    });

    test('the drawn side is known only for exercises done one side at a time', () {
      expect(drawnSide(squat), BodySide.right);
      expect(drawnSide('One-Arm_Dumbbell_Row'), BodySide.left);
      expect(drawnSide(lunge), isNull);
      expect(drawnSide('Pallof_Press'), isNull);
      expect(drawnSide('Barbell_Squat'), isNull);
    });

    test('a new entry is split as the catalog says; an old one asks first', () {
      const split = Exercise(id: squat, name: 'Split squat', primaryMuscles: []);
      expect(RoutineExercise.fromExercise(split).sideMode, SideMode.oneAtATime);
      expect(RoutineExercise.fromExercise(const Exercise(id: lunge, name: 'x', primaryMuscles: [])).sideMode, SideMode.alternating);
      expect(RoutineExercise.fromExercise(const Exercise(id: 'Barbell_Squat', name: 'x', primaryMuscles: [])).sideMode, isNull);
      final old = RoutineExercise.fromJson({
        'exercise_id': squat,
        'name': 'x',
        'kind': 'reps',
        'sets': [
          {'reps': 10},
        ],
      });
      expect(old.asksForSides, isTrue);
      expect(steps(engine(routine([old]))), ['work0']);
    });
  });

  group('steps', () {
    test('one side, then the other, with the rest only after both', () {
      expect(steps(engine(routine([exercise(squat)]))), ['work0R', 'work0L', 'restSet1R', 'work1R', 'work1L']);
    });

    test('starts from the side chosen in Profilo, or for the exercise', () {
      const left = SidePrefs(first: BodySide.left);
      expect(steps(engine(routine([exercise(squat)]), prefs: left)).first, 'work0L');
      expect(steps(engine(routine([exercise(squat, first: BodySide.right)]), prefs: left)).first, 'work0R');
    });

    test('a timed set counts down before the other side', () {
      const plank = [PlannedSet.timed(Duration(seconds: 30))];
      final e = engine(routine([exercise('Side_Bridge', sets: plank)], ready: 3));
      expect(steps(e), ['ready0R', 'work0R', 'ready0L', 'work0L']);
      expect(e.steps[2].isSideChange, isTrue);
      e.tick(t0.add(const Duration(seconds: 3 + 30 + 1)));
      expect(e.step!.isSideChange, isTrue);
      e.tick(t0.add(const Duration(seconds: 3 + 30 + 3 + 30)));
      expect(e.isFinished, isTrue);
      expect([for (final s in e.performedSets) s.side], [BodySide.right, BodySide.left]);
      final none = engine(routine([exercise('Side_Bridge', sets: plank)]));
      expect(steps(none), ['work0R', 'work0L']);
    });

    test('in a superset both sides of one come before the next', () {
      final e = engine(routine([
        exercise(squat, linked: true, sets: const [PlannedSet.reps(8)]),
        exercise('Barbell_Squat', mode: null, sets: const [PlannedSet.reps(8)]),
      ]));
      expect(steps(e), ['work0R', 'work0L', 'work0']);
    });

    test('one side only does no switching', () {
      const prefs = SidePrefs(legs: SideChoice.left);
      expect(steps(engine(routine([exercise(squat)]), prefs: prefs)), ['work0L', 'restSet1L', 'work1L']);
      // Arms are another choice, and so is the exercise's own.
      expect(steps(engine(routine([exercise('One-Arm_Dumbbell_Row')]), prefs: prefs)).length, 5);
      expect(steps(engine(routine([exercise(squat, sides: SideChoice.both)]), prefs: prefs)).length, 5);
    });

    test('alternating stays one set, half of it for one side only', () {
      final r = routine([
        exercise(lunge, mode: SideMode.alternating, sets: const [PlannedSet.reps(13)]),
      ]);
      expect(steps(engine(r)), ['work0']);
      final half = engine(r, prefs: const SidePrefs(legs: SideChoice.left));
      expect(steps(half), ['work0L']);
      expect(half.currentSet.reps, 7);
      half.done(t0);
      expect(half.changedSets, isEmpty);
    });
  });

  group('values', () {
    test('each side is saved with its own, and counts one set', () {
      final e = engine(routine([exercise(squat)]));
      e.done(t0);
      e.changeReps(-2);
      expect(e.currentSet.reps, 8);
      e.done(t0);
      e.next(t0);
      expect(e.currentSet.reps, 10);
      final log = e.finish(t0, id: 'x');
      expect([for (final s in log.sets) (s.side, s.reps, s.setIndex)], [
        (BodySide.right, 10, 0),
        (BodySide.left, 8, 0),
      ]);
      expect(log.workSetCount, 1);
      expect(SessionLog.fromJson(jsonDecode(jsonEncode(log.toJson())) as Map<String, Object?>).sets.last.side,
          BodySide.left);
      // A weaker side is not a new plan.
      expect(e.changedSets, isEmpty);
    });

    test('the other side takes the weight of the first, and can keep its own', () {
      final e = engine(routine([exercise(squat)]));
      e.setWeight(24);
      e.done(t0);
      expect(e.currentSet.weightKg, 24);
      e.setWeight(18);
      e.done(t0);
      e.next(t0);
      expect((e.step!.side, e.currentSet.weightKg), (BodySide.right, 24));
      e.done(t0);
      expect((e.step!.side, e.currentSet.weightKg), (BodySide.left, 18));
    });

    test('a change both sides made is offered to the routine', () {
      final e = engine(routine([exercise(squat)]));
      e.setWeight(24);
      e.changeReps(2);
      e.done(t0);
      e.changeReps(1);
      e.done(t0);
      final set = e.changedSets.first;
      expect((set.value.reps, set.value.weightKg), (11, 24));
    });

    test('half a set changed counts twice for the plan', () {
      final e = engine(
        routine([
          exercise(lunge, mode: SideMode.alternating, sets: const [PlannedSet.reps(12)]),
        ]),
        prefs: const SidePrefs(legs: SideChoice.right),
      );
      e.changeReps(1);
      e.done(t0);
      expect(e.changedSets.single.value.reps, 14);
    });

    test('back goes to the other side, and that one is done again', () {
      final e = engine(routine([exercise(squat)]))..done(t0);
      e.previous(t0);
      expect(e.step!.side, BodySide.right);
      expect(e.performedSets, isEmpty);
    });

    test('the progress counts each side', () {
      final e = engine(routine([exercise(squat)]))..done(t0);
      expect(e.exerciseProgress(t0), [0.25]);
    });

    test('rounds and extra rounds keep the sides together', () {
      final r = routine([
        exercise(squat, sets: const [PlannedSet.reps(8)]),
      ], rounds: 2);
      final e = engine(r);
      while (!e.isFinished) {
        e.done(t0);
        if (e.step?.kind != StepKind.work) e.next(t0);
      }
      final log = e.finish(t0, id: 'x');
      expect([for (final s in log.sets) s.setIndex], [0, 0, 1, 1]);
      final more = WorkoutEngine(routines: [r.copyWith(rounds: 1)], now: t0, earlier: log, roundOffset: 2)
        ..done(t0)
        ..done(t0);
      final all = more.finish(t0, id: 'x');
      expect([for (final s in all.sets) s.setIndex], [0, 0, 1, 1, 2, 2]);
      expect(all.workSetCount, 3);
    });
  });

  group('one side only, for today', () {
    test('from the first side', () {
      final e = engine(routine([exercise(squat)]));
      e.chooseSides(SideChoice.left, t0);
      expect(steps(e), ['work0L', 'restSet1L', 'work1L']);
      expect(e.step!.side, BodySide.left);
      e.chooseSides(SideChoice.both, t0);
      expect(steps(e).length, 5);
    });

    test('the one already done moves on, and stays saved', () {
      final e = engine(routine([exercise(squat)]))..done(t0);
      e.chooseSides(SideChoice.right, t0);
      expect((e.step!.kind, e.step!.setIndex), (StepKind.restSet, 1));
      expect(e.performedSets.single.side, BodySide.right);
    });

    test('the second one goes on where it was', () {
      final e = engine(routine([exercise(squat)]))
        ..next(t0)
        ..setWeight(12);
      e.chooseSides(SideChoice.left, t0);
      expect((e.step!.side, e.step!.setIndex, e.currentSet.weightKg), (BodySide.left, 0, 12));
    });

    test('an alternating exercise halves', () {
      final e = engine(routine([
        exercise(lunge, mode: SideMode.alternating, sets: const [PlannedSet.reps(12), PlannedSet.reps(12)]),
      ]));
      e.done(t0);
      e.next(t0);
      e.chooseSides(SideChoice.right, t0);
      expect((e.currentSet.reps, e.step!.side), (6, BodySide.right));
      e.done(t0);
      expect(e.changedSets, isEmpty);
    });
  });

  test('swapping keeps the place when the steps change', () {
    final e = engine(routine([exercise(squat)]))
      ..done(t0)
      ..done(t0)
      ..next(t0);
    e.swapExercise(exercise('Barbell_Squat', mode: null), t0);
    expect((e.step!.kind, e.step!.setIndex, e.step!.side), (StepKind.work, 1, null));
    e.done(t0);
    expect(e.isFinished, isTrue);
    expect([for (final s in e.performedSets) (s.exerciseId, s.setIndex)], [
      (squat, 0),
      (squat, 0),
      ('Barbell_Squat', 0),
    ]);
  });

  test('a workout saved halfway comes back on the same side', () {
    final e = engine(routine([exercise(squat)], rounds: 2), prefs: const SidePrefs(first: BodySide.left));
    e.done(t0);
    e.changeReps(-3);
    WorkoutEngine back(WorkoutEngine e) =>
        WorkoutEngine.fromJson(jsonDecode(jsonEncode(e.toJson(t0))) as Map<String, Object?>, running: true);
    final b = back(e);
    expect(steps(b), steps(e));
    expect((b.step!.side, b.currentSet.reps), (BodySide.right, 7));
    b.chooseSides(SideChoice.right, t0);
    b.done(t0);
    final c = back(b);
    expect(steps(c), steps(b));
    expect(c.performedSets.length, 2);
    expect(c.exerciseProgress(t0), b.exerciseProgress(t0));
    // In the second round the sets go on counting, and are found again.
    c.next(t0);
    c.done(t0);
    c.done(t0);
    expect(back(c).exerciseProgress(t0), c.exerciseProgress(t0));
  });

  test('the length counts both sides', () {
    final r = routine([exercise(squat)]);
    expect(r.estimatedDuration(), const Duration(seconds: 4 * 30 + 60));
    expect(r.estimatedDuration(const SidePrefs(legs: SideChoice.left)), const Duration(seconds: 2 * 30 + 60));
  });

  test('an exported routine keeps the sides', () {
    final r = routine([
      exercise('Barbell_Squat', mode: null),
      exercise(squat, sides: SideChoice.left, first: BodySide.left, linked: true),
      exercise(lunge, mode: SideMode.alternating),
    ]);
    final back = OpenSetCodec.decodeRoutine(
        jsonDecode(jsonEncode(OpenSetCodec.encodeRoutine(r))) as Map<String, Object?>);
    expect([for (final e in back.exercises) (e.sideMode, e.sides, e.firstSide)], [
      (null, null, null),
      (SideMode.oneAtATime, SideChoice.left, BodySide.left),
      (SideMode.alternating, null, null),
    ]);
    expect(back.exercises[1].linkedToNext, isTrue);
  });

  test('the texts say which side', () {
    final l = AppLocalizationsEn();
    const m = UnitSystem.metric;
    expect(Fmt(l, 'en').sets(exercise(squat), m), '2 × 10 per side · 20 kg');
    expect(Fmt(l, 'en').sets(exercise(lunge, mode: SideMode.alternating), m), '2 × 10 in total · 20 kg');
    final left = Fmt(l, 'en', sides: const SidePrefs(legs: SideChoice.left));
    expect(left.sets(exercise(lunge, mode: SideMode.alternating), m), '2 × 5 · left only · 20 kg');
    expect(Fmt(l, 'en').eachSide(13), '6-7 per side');

    final e = engine(routine([exercise(squat)]));
    expect(ongoingWorkout(e, t0, l, (e) => e.name).body, contains('Right leg'));
    final timed = engine(routine([
      exercise('Side_Bridge', sets: const [PlannedSet.timed(Duration(seconds: 30))]),
    ], ready: 3));
    final alerts = timed.upcomingAlerts(t0);
    expect(alertTexts(alerts[1], l).$2, contains('Left side'));
  });
}
