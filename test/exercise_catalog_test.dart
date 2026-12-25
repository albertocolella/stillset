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

  test('neck exercises have a group of their own, not the shoulders', () {
    final neck = catalog.search('', group: MuscleGroup.neck).map((e) => e.id);
    expect(neck, containsAll(['Side_Neck_Stretch', 'Isometric_Neck_Exercise_-_Sides']));
    final shoulders = catalog.search('', group: MuscleGroup.shoulders).map((e) => e.id);
    expect(shoulders, isNot(contains('Side_Neck_Stretch')));
  });

  test('every catalog exercise has its own name in every language', () {
    for (final code in ['it', 'es', 'pt', 'de', 'fr']) {
      final names = [for (final e in catalog.all) e.translatedNames[code]];
      expect(names.every((n) => n != null && n.trim().isNotEmpty), isTrue, reason: code);
      expect({for (final n in names) n!.toLowerCase()}, hasLength(names.length), reason: code);
    }
  });

  test('holds start timed, movements start with reps', () {
    ExerciseKind kind(String id) => catalog.byId(id)!.defaultKind;
    for (final id in [
      'Plank', 'Side_Bridge', 'Plank_Shoulder_Tap', 'Childs_Pose', 'One_Handed_Hang', //
      'Handstand', 'L-Sit', 'V-Sit', 'Front_Lever', 'Full_Planche', 'Human_Flag',
    ]) {
      expect(kind(id), ExerciseKind.time, reason: id);
    }
    for (final id in [
      'Push_Up_to_Side_Plank', 'Hang_Clean', 'Hanging_Leg_Raise', 'Pushups', //
      'Handstand_Push-Ups', 'Skin_the_Cat', 'Leverage_Shrug',
    ]) {
      expect(kind(id), ExerciseKind.reps, reason: id);
    }
    const own = Exercise(id: 'custom_1', name: 'Dead hang', primaryMuscles: [Muscle.forearms], custom: true);
    expect(own.defaultKind, ExerciseKind.time);
  });

  test('a run starts with one long set, sprints with short ones', () {
    List<PlannedSet> sets(String id) => RoutineExercise.fromExercise(catalog.byId(id)!).sets;
    expect(sets('Running_Outdoor'), [const PlannedSet.timed(Duration(minutes: 10))]);
    expect(sets('Bicycling_Stationary'), hasLength(1));
    expect(sets('Ski_Ergometer'), hasLength(1));
    expect(sets('Burpees'), List.filled(3, const PlannedSet.timed(Duration(seconds: 30))));
    // The bursts are named by id.
    expect(catalog.all.where((e) => e.category == 'cardio' && !e.isEndurance), hasLength(11));
  });

  test('a renamed exercise shows its new name where the old one was saved', () {
    final state = AppState(catalog: catalog, store: LocalStore(Directory.systemTemp));
    expect(state.exerciseName('Thigh_Abductor', 'Abduttori alla macchina', 'it'), 'Abduttori (apertura)');
    expect(state.exerciseName('Thigh_Abductor', 'Thigh Abductor', 'it'), 'Abduttori (apertura)');
    expect(state.exerciseName('Thigh_Abductor', 'Hip machine', 'it'), 'Hip machine');
    expect(
      state.exerciseName('Wide_Stance_Stiff_Legs', 'Stretching a gambe larghe e tese', 'it'),
      'Stacco a gambe tese e larghe con bilanciere',
    );
  });

  test('search works in the new languages, with or without accents', () {
    final bench = catalog.byId('Dumbbell_Bench_Press')!;
    for (final code in ['es', 'pt', 'de', 'fr']) {
      final name = bench.nameFor(code);
      expect(name, isNot(bench.name));
      expect(catalog.search(name, languageCode: code).first.id, bench.id, reason: name);
      expect(catalog.search(name).map((e) => e.id), contains(bench.id), reason: 'also with the app in English');
    }
    expect(catalog.search('elevacion', languageCode: 'es').map((e) => e.nameFor('es')), contains(contains('levación')));
    expect(catalog.search('uberzuge', languageCode: 'de'), isNotEmpty);
    expect(catalog.search('ubung', languageCode: 'de').length, catalog.search('übung', languageCode: 'de').length);
  });

  test('names in the shown language or in English come before the other languages', () {
    final hits = catalog.search('remo', languageCode: 'es');
    final names = [for (final e in hits) '${e.nameFor('es')} ${e.name}'.toLowerCase().contains('remo')];
    expect(names.first, isTrue);
    expect(names.skipWhile((own) => own), everyElement(isFalse));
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
    final german = catalog.byId('Dumbbell_Bench_Press')!.nameFor('de');
    expect(state.exerciseName('Dumbbell_Bench_Press', german, 'it'), 'Panca piana con manubri');
    expect(state.exerciseName('Dumbbell_Bench_Press', 'La mia panca', 'en'), 'La mia panca');
    expect(state.exerciseName('custom_1', 'Mio esercizio', 'it'), 'Mio esercizio');
    final added = RoutineExercise.fromExercise(state.exerciseById('Dumbbell_Bench_Press')!, languageCode: 'it');
    expect(added.name, 'Panca piana con manubri');
  });
}
