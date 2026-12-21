import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/workout/workout_engine.dart';

void main() {
  final t0 = DateTime(2026, 12, 21, 18);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

  // Plank 2 × 45 s (its own 30 s rest), then squat 2 × 10 at 20 kg (the
  // routine's 90 s rest);
  // 60 s between exercises, 5 s countdown.
  final routine = Routine(
    id: 'legs',
    name: 'Gambe e core',
    exercises: [
      RoutineExercise(
        exerciseId: 'Plank',
        name: 'Plank',
        kind: ExerciseKind.time,
        restBetweenSets: const Duration(seconds: 30),
        sets: const [PlannedSet.timed(Duration(seconds: 45)), PlannedSet.timed(Duration(seconds: 45))],
      ),
      RoutineExercise(
        exerciseId: 'Squat',
        name: 'Squat',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10, weightKg: 20), PlannedSet.reps(10, weightKg: 20)],
      ),
    ],
  );

  test('the timeline has countdowns, sets and both kinds of rest', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    expect(e.steps.map((s) => s.kind), [
      StepKind.ready, StepKind.work, StepKind.restSet, StepKind.work, StepKind.restExercise,
      StepKind.ready, StepKind.work, StepKind.restSet, StepKind.work,
    ]);
  });

  test('timed sets and rests run by themselves, rep sets wait for "Fatto"', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    // 5 ready + 45 + 30 + 45 + 60 + 5 = 190 s to reach the first squat set.
    expect(e.tick(at(189)), isTrue);
    expect(e.step!.kind, StepKind.ready);
    e.tick(at(190));
    expect(e.step!.kind, StepKind.work);
    expect(e.currentExercise.exercise.name, 'Squat');

    e.tick(at(1000));
    expect(e.step!.kind, StepKind.work, reason: 'a rep set never ends by itself');
    expect(e.performedSets.map((s) => s.duration), [const Duration(seconds: 45), const Duration(seconds: 45)]);

    e.done(at(1000));
    expect(e.step!.kind, StepKind.restSet);
    expect(e.remaining(at(1030)), const Duration(seconds: 60));
  });

  test('pause stops the clock and resume continues where it was', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(20)); // 15 s into the first plank.
    e.pause(at(20));
    e.tick(at(500));
    expect(e.remaining(at(500)), const Duration(seconds: 30));
    e.resume(at(500));
    expect(e.remaining(at(510)), const Duration(seconds: 20));
    expect(e.activeTime(at(510)), const Duration(seconds: 30));
  });

  test('+15 s lengthens only the current rest', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(50)); // Rest between plank sets starts.
    e.addRest(const Duration(seconds: 15));
    e.tick(at(94));
    expect(e.step!.kind, StepKind.restSet);
    e.tick(at(95));
    expect(e.step!.kind, StepKind.work);
    expect(e.stepLength(), const Duration(seconds: 45));
  });

  test('reps and weight changes are logged; weight carries to later sets', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(190));
    e.changeReps(-2);
    e.setWeight(22.5);
    e.done(at(220));
    e.tick(at(310));
    expect(e.currentSet, const PlannedSet.reps(10, weightKg: 22.5));
    e.done(at(330));
    expect(e.isFinished, isTrue);

    final log = e.finish(at(330), id: 's1');
    final squats = log.sets.where((s) => s.exerciseId == 'Squat').toList();
    expect(squats.map((s) => s.reps), [8, 10]);
    expect(squats.map((s) => s.weightKg), [22.5, 22.5]);
    expect(log.completedExercises, 2);
  });

  test('skipping a set does not log it, going back redoes it', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(5));
    e.next(at(10));
    expect(e.step!.kind, StepKind.restSet);
    expect(e.performedSets, isEmpty);
    e.previous(at(12));
    expect(e.step!.kind, StepKind.work);
    expect(e.step!.setIndex, 0);
    expect(e.remaining(at(12)), const Duration(seconds: 45));
  });

  test('background alerts cover every step change up to the next rep set', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    final alerts = e.upcomingAlerts(at(0));
    expect(alerts.map((a) => (a.at, a.kind, a.exerciseName, a.setNumber)), [
      (at(5), AlertKind.work, 'Plank', 1),
      (at(50), AlertKind.rest, 'Plank', 2),
      (at(80), AlertKind.work, 'Plank', 2),
      (at(125), AlertKind.rest, 'Squat', null),
      (at(185), AlertKind.work, 'Squat', 1),
    ]);
    expect(alerts[1].restLength, const Duration(seconds: 30));
    expect(e.upcomingAlerts(at(0)).length, 5, reason: 'the second "Pronto" is not announced twice');
  });

  test('a session that ends on a timed set announces the end', () {
    final timedOnly = Routine(id: 't', name: 'T', exercises: [routine.exercises.first]);
    final e = WorkoutEngine(routines: [timedOnly], now: t0);
    final alerts = e.upcomingAlerts(at(0));
    expect(alerts.last.kind, AlertKind.finished);
    expect(alerts.last.at, at(125));
  });

  test('the time of a timed set can change, but never ends it at once', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(10)); // 5 s into the 45 s plank
    e.changeTime(const Duration(seconds: 15), at(10));
    expect(e.stepLength(), const Duration(seconds: 60));
    e.changeTime(const Duration(seconds: -60), at(10));
    expect(e.stepLength(), const Duration(seconds: 6), reason: '5 s done + 1 s');
    e.tick(at(40));
    expect(e.step!.kind, StepKind.restSet);
    e.changeTime(const Duration(seconds: 15), at(40));
    expect(e.stepLength(), const Duration(seconds: 30), reason: 'rests use their own +15 s');
  });

  test('nothing is announced while paused', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.pause(at(2));
    expect(e.upcomingAlerts(at(3)), isEmpty);
  });

  test('progress fills per exercise as sets are done', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(5));
    expect(e.exerciseProgress(at(27.5.round()))[0], closeTo(0.25, 0.02));
    e.tick(at(80));
    expect(e.exerciseProgress(at(80)), [0.5, 0]);
  });

  test('linked routines run as one session', () {
    final warm = Routine(id: 'warm', name: 'Mobilità', exercises: [routine.exercises.first]);
    final e = WorkoutEngine(routines: [warm, routine], now: t0);
    expect(e.title, 'Mobilità + Gambe e core');
    expect(e.exercises, hasLength(3));
  });

  test('a saved session comes back paused at the moment it was saved', () {
    final e = WorkoutEngine(routines: [routine], now: t0);
    e.tick(at(190)); // first squat set
    e.setWeight(22.5);
    e.done(at(200));
    final json = e.toJson(at(210)); // 10 s into the 90 s rest

    expect(WorkoutEngine.titleOf(json), 'Gambe e core');
    expect(WorkoutEngine.savedAt(json), at(210));

    final back = WorkoutEngine.fromJson(json);
    expect(back.isPaused, isTrue);
    expect(back.stepIndex, e.stepIndex);
    expect(back.step!.kind, StepKind.restSet);
    expect(back.performedSets.map((s) => s.duration ?? Duration(seconds: s.reps!)),
        e.performedSets.map((s) => s.duration ?? Duration(seconds: s.reps!)));
    expect(back.performedSets.last.weightKg, 22.5);
    expect(back.currentSet.weightKg, 22.5, reason: 'the changed weight carries to the next set');

    // Hours later nothing has moved; resuming carries on from 10 s in.
    final later = at(210 + 3 * 3600);
    back.tick(later);
    expect(back.remaining(later), const Duration(seconds: 80));
    expect(back.activeTime(later), e.activeTime(at(210)));
    back.resume(later);
    back.tick(later.add(const Duration(seconds: 80)));
    expect(back.step!.kind, StepKind.work);
    expect(back.currentSetIndex, 1);
  });
}
