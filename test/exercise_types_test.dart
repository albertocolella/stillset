import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/exercise_types.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the types name exercises of the catalog', () async {
    final catalog = await ExerciseCatalog.load(rootBundle);
    for (final MapEntry(:key, :value) in extraTypes.entries) {
      expect([for (final id in value) if (catalog.byId(id) == null) id], isEmpty, reason: key.name);
    }
    for (final type in ExerciseType.values) {
      expect(catalog.all.where((e) => e.types.contains(type)).length, greaterThan(10), reason: type.name);
    }
    Set<ExerciseType> types(String id) => catalog.byId(id)!.types;
    expect(types('Downward_Dog'), {ExerciseType.stretching, ExerciseType.yoga});
    expect(types('Burpees'), containsAll([ExerciseType.functional, ExerciseType.calisthenics]));
    expect(types('Barbell_Deadlift'), {ExerciseType.strength, ExerciseType.powerlifting, ExerciseType.functional});
    // The foam roller is no stretch.
    expect(types('Car_Deadlift'), {ExerciseType.strength, ExerciseType.strongman});
    expect(types('Calves-SMR'), {ExerciseType.selfMassage});
    expect(types('Adductor'), {ExerciseType.selfMassage});
    expect(types('Lying_Hamstring'), {ExerciseType.stretching, ExerciseType.withPartner});
    // A wall will do.
    expect(types('Medicine_Ball_Chest_Pass'), isNot(contains(ExerciseType.withPartner)));
  });

  test('own exercises go by the types chosen, or by the category', () {
    Exercise own(Map<String, Object?> json) =>
        Exercise.fromJson({'id': 'custom_1', 'name': 'Mine', 'custom': true, 'primary': ['chest'], ...json});
    expect(own({}).types, {ExerciseType.strength});
    expect(own({'category': 'cardio'}).types, {ExerciseType.cardio});
    // From a newer version.
    expect(own({'types': ['yoga', 'juggling']}).types, {ExerciseType.yoga});
    expect(own({'types': ['yoga']}).withPhoto('a.jpg').types, {ExerciseType.yoga});

    expect(Exercise.categoryFor([]), null);
    expect(Exercise.categoryFor([ExerciseType.functional, ExerciseType.cardio]), 'cardio');
    expect(Exercise.categoryFor([ExerciseType.yoga]), 'stretching');
    expect(Exercise.categoryFor([ExerciseType.yoga, ExerciseType.pilates]), null);
    // A partner says nothing about the effort.
    expect(Exercise.categoryFor([ExerciseType.stretching, ExerciseType.withPartner]), 'stretching');
    expect(Exercise.categoryFor([ExerciseType.withPartner]), null);
    expect(Exercise.categoryFor([ExerciseType.strength, ExerciseType.cardio]), null);
  });
}
