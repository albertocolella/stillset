import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/alternatives.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/movements.dart';
import 'package:stillset/models/routine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExerciseCatalog catalog;
  setUpAll(() async => catalog = await ExerciseCatalog.load(rootBundle));

  test('every exercise that is not stretching nor cardio has one movement', () {
    final listed = [for (final m in movements.values) ...m.common.followedBy(m.others)];
    expect(listed.toSet().length, listed.length, reason: 'one is listed twice');
    expect([for (final id in listed) if (catalog.byId(id) == null) id], isEmpty);
    expect(
      [for (final e in catalog.all) if (movementOf(e) == null) e.id],
      unorderedEquals(['Balance_Board', 'Hip_Flexion_with_Band', 'Battling_Ropes', 'Kettlebell_Pirate_Ships']),
    );
  });

  test('the alternatives are never the exercise itself, nor repeated', () {
    for (final e in catalog.all) {
      final found = alternativesTo(e, catalog.all);
      expect(found, isNot(contains(e)));
      expect(found.toSet().length, found.length);
      expect(found.length, lessThanOrEqualTo(6));
      if (!e.types.contains(ExerciseType.withPartner)) {
        expect(found.where((o) => o.types.contains(ExerciseType.withPartner)), isEmpty);
      }
    }
  });

  test('a bench press becomes another press, first with other equipment', () {
    final found = alternativesTo(catalog.byId('Barbell_Bench_Press_-_Medium_Grip')!, catalog.all);
    expect(found.map(movementOf), everyElement(Movement.chestPress));
    expect(found.first.id, 'Dumbbell_Bench_Press');
    expect(found.take(4).map((e) => e.equipment.first), isNot(contains('barbell')));
  });

  test('a push-up for the triceps becomes another press for the triceps', () {
    for (final id in ['Push-Ups_-_Close_Triceps_Position', 'Reverse_Triceps_Bench_Press', 'Close-Grip_Push-Up_off_of_a_Dumbbell']) {
      final found = alternativesTo(catalog.byId(id)!, catalog.all);
      expect(found.map((e) => e.primaryMuscles.first), everyElement(Muscle.triceps));
      expect(movementOf(found.first), Movement.tricepsPress);
    }
  });

  test('the equipment chosen is the only one shown', () {
    final bench = catalog.byId('Barbell_Bench_Press_-_Medium_Grip')!;
    expect(alternativeEquipment(bench, catalog.all), containsAll(['dumbbell', 'cable', 'machine', 'body only']));
    for (final e in alternativesTo(bench, catalog.all, equipment: 'dumbbell')) {
      expect(e.equipment, contains('dumbbell'));
    }
  });

  test('jumps and olympic lifts do not take the place of a machine', () {
    for (final id in ['Leg_Extensions', 'Leg_Press']) {
      final found = alternativesTo(catalog.byId(id)!, catalog.all);
      expect(found, isNotEmpty);
      expect(found.map(movementOf), isNot(contains(anyOf(Movement.jump, Movement.olympic, Movement.throws))));
    }
  });

  test('an exercise of one\'s own finds others for its muscle, one without a muscle none', () {
    const own = Exercise(id: 'custom_1', name: 'Mia', custom: true, primaryMuscles: [Muscle.biceps]);
    final found = alternativesTo(own, catalog.all);
    expect(found, isNotEmpty);
    expect(found.map((e) => e.primaryMuscles.first), everyElement(Muscle.biceps));
    expect(alternativesTo(const Exercise(id: 'custom_2', name: 'Mia', custom: true, primaryMuscles: []), catalog.all), isEmpty);
  });

  test('sets and rest stay, weight and note go; reps become time only if needed', () {
    final e = RoutineExercise(
      exerciseId: 'Barbell_Bench_Press_-_Medium_Grip',
      name: 'Bench',
      kind: ExerciseKind.reps,
      sets: const [PlannedSet.reps(12, weightKg: 20, type: SetType.warmUp), PlannedSet.reps(8, weightKg: 60)],
      restBetweenSets: const Duration(seconds: 90),
      note: 'Sedile 4',
      linkedToNext: true,
    );
    final entry = catalog.byId(e.exerciseId);
    final other = e.swappedFor(catalog.byId('Dumbbell_Bench_Press')!, entry: entry);
    expect(other.sets, const [PlannedSet.reps(12, type: SetType.warmUp), PlannedSet.reps(8)]);
    expect((other.restBetweenSets, other.linkedToNext, other.note), (const Duration(seconds: 90), true, null));
    final plank = e.swappedFor(catalog.byId('Plank')!, entry: entry);
    expect(plank.kind, ExerciseKind.time);
    expect(plank.sets.last, const PlannedSet.timed(Duration(seconds: 30)));
  });
}
