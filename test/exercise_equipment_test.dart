import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/exercise_equipment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every catalog exercise says what it is done with, in words the app can translate', () async {
    final catalog = await ExerciseCatalog.load(rootBundle);
    for (final e in catalog.all) {
      expect(e.equipment, isNotEmpty, reason: e.id);
      for (final q in e.equipment) {
        expect(Equipment.fromCatalog(q) ?? RareEquipment.fromCatalog(q), isNotNull, reason: '${e.id}: $q');
      }
    }
    expect(equipmentById.keys.where((id) => catalog.byId(id) == null), isEmpty);
  });

  test('a pull-up is found under bodyweight and under the bar', () async {
    final catalog = await ExerciseCatalog.load(rootBundle);
    expect(catalog.byId('Pullups')!.equipment, ['body only', 'pull-up bar']);
    expect(catalog.byId('Kickboard_Swimming')!.equipment, ['kickboard', 'pool']);
  });
}
