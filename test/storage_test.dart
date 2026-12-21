import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';

Routine legs({String id = 'legs'}) => Routine(
      id: id,
      name: 'Gambe e core',
      restBetweenExercises: const Duration(seconds: 75),
      readyCountdown: const Duration(seconds: 3),
      exercises: [
        RoutineExercise(
          exerciseId: 'Goblet_Squat',
          name: 'Goblet Squat',
          kind: ExerciseKind.reps,
          sets: const [PlannedSet.reps(10, weightKg: 20), PlannedSet.reps(8, weightKg: 22.5)],
          note: 'Talloni giù',
        ),
        RoutineExercise(
          exerciseId: 'Plank',
          name: 'Plank',
          kind: ExerciseKind.time,
          sets: const [PlannedSet.timed(Duration(seconds: 45))],
        ),
      ],
    );

void main() {
  // Monday 21 December 2026.
  final monday = DateTime(2026, 12, 21);
  final friday = DateTime(2026, 12, 25);
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('stillset_test'));
  tearDown(() => dir.delete(recursive: true));

  test('a routine survives a JSON round trip', () {
    final back = Routine.fromJson(legs().toJson());
    expect(back.toJson(), legs().toJson());
    expect(back.exercises.first.sets.last, const PlannedSet.reps(8, weightKg: 22.5));
    expect(back.exercises.last.restBetweenSets, isNull);
    expect(back.restFor(back.exercises.last), Routine.defaultRestBetweenSets);
  });

  test('older files move the default rest between sets up to the routine', () {
    final json = legs().toJson()..remove('rest_between_sets_s');
    final exercises = (json['exercises'] as List).cast<Map<String, Object?>>();
    exercises.first['rest_between_sets_s'] = 90;
    exercises.last['rest_between_sets_s'] = 30;
    final back = Routine.fromJson(json);
    expect(back.restBetweenSets, const Duration(seconds: 90));
    expect(back.exercises.first.restBetweenSets, isNull);
    expect(back.exercises.last.restBetweenSets, const Duration(seconds: 30));
  });

  test('the store saves and loads routines, plan and custom exercises', () async {
    final store = LocalStore(dir);
    expect((await store.load()).routines, isEmpty, reason: 'no file yet means no data');

    final plan = WeekPlan()
        .setWeekday(DateTime.monday, const DayPlan(routineIds: ['warm', 'legs'], linkedToNext: {0}))
        .setDate(friday, const DayPlan(routineIds: ['legs']));
    await store.save(StoredData(
      routines: [legs()],
      weekPlan: plan,
      customExercises: const [
        Exercise(id: 'custom_1', name: 'Mio esercizio', primaryMuscles: [Muscle.glutes], custom: true),
      ],
    ));

    final loaded = await LocalStore(dir).load();
    expect(loaded.routines.single.toJson(), legs().toJson());
    expect(loaded.weekPlan.forDate(monday), const DayPlan(routineIds: ['warm', 'legs'], linkedToNext: {0}));
    expect(loaded.weekPlan.hasOverride(friday), isTrue);
    expect(loaded.customExercises.single.custom, isTrue);
    expect(loaded.customExercises.single.primaryMuscles, [Muscle.glutes]);
  });

  test('deleting a routine takes it out of every day and keeps other links', () async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: LocalStore(dir));
    await state.saveRoutine(legs(id: 'a'));
    await state.saveRoutine(legs(id: 'b'));
    await state.saveRoutine(legs(id: 'c'));
    await state.assignDay(
      monday,
      const DayPlan(routineIds: ['a', 'b', 'c'], linkedToNext: {1}),
      everyWeek: true,
    );

    await state.deleteRoutine('a');

    expect(state.routines.map((r) => r.id), ['b', 'c']);
    expect(state.weekPlan.forDate(monday), const DayPlan(routineIds: ['b', 'c'], linkedToNext: {0}));
    final reloaded = await LocalStore(dir).load();
    expect(reloaded.weekPlan.forDate(monday).routineIds, ['b', 'c']);
  });

  test('"tutti i giorni" replaces a one-off change for that date', () async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: LocalStore(dir));
    await state.assignDay(friday, const DayPlan(routineIds: ['x']), everyWeek: false);
    expect(state.weekPlan.hasOverride(friday), isTrue);

    await state.assignDay(friday, const DayPlan(routineIds: ['y']), everyWeek: true);
    expect(state.weekPlan.hasOverride(friday), isFalse);
    expect(state.weekPlan.forDate(friday.add(const Duration(days: 7))).routineIds, ['y']);
  });

  test('estimated length counts work, rests and countdowns', () {
    // Countdowns 2 × 3 s; squat 18 reps × 3 s + 90 s rest; plank 45 s; 75 s between.
    expect(legs().estimatedDuration, const Duration(seconds: 6 + 54 + 90 + 45 + 75));
  });
}
