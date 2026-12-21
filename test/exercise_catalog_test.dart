import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';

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

  test('every catalog exercise has its own Italian name', () {
    final names = [for (final e in catalog.all) e.nameIt];
    expect(names.every((n) => n != null && n.isNotEmpty), isTrue);
    expect(names.toSet(), hasLength(names.length));
  });

  test('search finds Italian names too, and puts them first in Italian', () {
    final hits = catalog.search('panca piana manubri', languageCode: 'it');
    expect(hits.map((e) => e.id), contains('Dumbbell_Bench_Press'));
    final panca = catalog.search('panca piana', languageCode: 'it');
    expect(panca.first.nameFor('it').toLowerCase(), startsWith('panca piana'));
    expect(catalog.search('affondi').map((e) => e.name), contains('Barbell Lunge'));
    expect(catalog.search('bench press').map((e) => e.id), contains('Dumbbell_Bench_Press'),
        reason: 'English names keep working in Italian');
  });

  test('saved catalog names follow the language; typed names stay', () {
    final state = AppState(catalog: catalog, store: LocalStore(Directory('unused')));
    expect(state.exerciseName('Dumbbell_Bench_Press', 'Dumbbell Bench Press', 'it'), 'Panca piana con manubri');
    expect(state.exerciseName('Dumbbell_Bench_Press', 'Panca piana con manubri', 'en'), 'Dumbbell Bench Press');
    expect(state.exerciseName('Dumbbell_Bench_Press', 'La mia panca', 'en'), 'La mia panca');
    expect(state.exerciseName('custom_1', 'Mio esercizio', 'it'), 'Mio esercizio');
    final added = RoutineExercise.fromExercise(state.exerciseById('Dumbbell_Bench_Press')!, languageCode: 'it');
    expect(added.name, 'Panca piana con manubri');
  });
}
