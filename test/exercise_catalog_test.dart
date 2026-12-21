import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/models/exercise.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExerciseCatalog catalog;

  setUpAll(() async {
    catalog = await ExerciseCatalog.load(rootBundle);
  });

  test('the bundled catalog loads with muscles mapped', () {
    expect(catalog.all.length, greaterThan(800));
    expect(catalog.all.every((e) => e.primaryMuscles.isNotEmpty), isTrue);
  });

  test('search matches every word, ignoring case and order', () {
    final hits = catalog.search('SQUAT dumbbell');
    expect(hits, isNotEmpty);
    for (final e in hits) {
      expect(e.name.toLowerCase(), allOf(contains('squat'), contains('dumbbell')));
    }
  });

  test('names that start with the query come first', () {
    final hits = catalog.search('squat');
    expect(hits.first.name.toLowerCase().startsWith('squat'), isTrue);
  });

  test('the muscle filter keeps only that group', () {
    final hits = catalog.search('', group: MuscleGroup.chest);
    expect(hits, isNotEmpty);
    expect(hits.every((e) => e.primaryMuscles.any((m) => m.group == MuscleGroup.chest)), isTrue);
  });
}
