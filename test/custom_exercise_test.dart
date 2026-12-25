import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_picker_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final catalog = ExerciseCatalog(const [
    Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']),
  ]);
  final photo = Uint8List.fromList([1, 2, 3]);

  group('on disk', () {
    late Directory dir;
    late AppState state;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('stillset');
      state = AppState(catalog: catalog, store: LocalStore(dir));
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<Exercise> add() => state.addCustomExercise(
          name: 'Sacco',
          muscle: Muscle.quadriceps,
          equipment: ['kettlebells', 'Sandbag'],
          photo: photo,
        );

    test('photo and tags survive a restart', () async {
      final e = await add();
      final again = await AppState.load(catalog: catalog, store: LocalStore(dir));
      final loaded = again.exerciseById(e.id)!;
      expect(loaded.equipment, ['kettlebells', 'Sandbag']);
      expect(again.store.readPhoto(loaded.photo!), photo);
      expect(again.ownEquipment, ['Sandbag']);
    });

    test('a changed photo replaces the file, a removed one deletes it', () async {
      final e = await add();
      final changed = await state.updateCustomExercise(e, newPhoto: Uint8List.fromList([9]));
      expect(changed.photo, isNot(e.photo));
      expect(state.store.readPhoto(e.photo!), isNull);
      expect(state.store.readPhoto(changed.photo!), [9]);
      await state.updateCustomExercise(changed.withPhoto(null));
      expect(state.store.readPhoto(changed.photo!), isNull);
    });

    test('deleting keeps the routine, with the latest name', () async {
      final e = await add();
      await state.saveRoutine(Routine(id: 'r', name: 'Gambe', exercises: [
        RoutineExercise.fromExercise(e, languageCode: 'it'),
      ]));
      final renamed = await state.updateCustomExercise(Exercise(
        id: e.id, name: 'Sacco bulgaro', primaryMuscles: e.primaryMuscles, custom: true, photo: e.photo));
      expect(state.exerciseName(e.id, 'Sacco', 'it'), 'Sacco bulgaro');
      expect(state.routinesWith(e.id).single.name, 'Gambe');
      await state.deleteCustomExercise(renamed);
      expect(state.customExercises, isEmpty);
      expect(state.routines.single.exercises.single.name, 'Sacco bulgaro');
      expect(state.store.readPhoto(e.photo!), isNull);
    });

    test('photos travel in the backup file', () async {
      final e = await add();
      final bytes = BackupFile.encode(state.storedData, photos: state.readPhotos(), now: DateTime(2026));
      await state.deleteCustomExercise(e);
      final contents = BackupFile.decode(bytes);
      await state.restore(contents.data, photos: contents.photos);
      expect(state.store.readPhoto(state.customExercises.single.photo!), photo);
    });

    test('a photo name that leaves the folder is refused', () {
      expect(state.store.photoFile('../stillset.jpg'), isNull);
      expect(state.store.photoFile('a/b.jpg'), isNull);
    });
  });

  test('older files with free text become tags', () {
    final e = Exercise.fromJson({
      'id': 'custom_1', 'name': 'X', 'equipment': 'manubri, elastico', 'primary': ['chest'], 'custom': true,
    });
    expect(e.equipment, ['manubri', 'elastico']);
  });

  testWidgets('create with tags, edit, delete', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: const ExercisePickerScreen(),
      ),
    ));
    await tester.enterText(find.byKey(const Key('picker.search')), 'Sacco');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('picker.create')));
    await tester.pumpAndSettle();
    final text = find.byKey(const Key('equipment.text'));
    await tester.ensureVisible(text);
    // A known name typed by hand becomes the known tag; the rest stays free,
    // and what is left in the box is saved too.
    await tester.enterText(text, 'manubri, Sandbag');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('equipment.tag.dumbbell')), findsOneWidget);
    for (final type in ['yoga', 'cardio', 'stretching', 'cardio']) {
      final chip = find.byKey(Key('create.type.$type'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Crea esercizio'));
    await tester.pumpAndSettle();
    final e = state.customExercises.single;
    expect(e.equipment, ['dumbbell', 'Sandbag']);
    expect(e.types, {ExerciseType.stretching, ExerciseType.yoga});
    expect(e.defaultKind, ExerciseKind.time);
    expect(Exercise.fromJson(e.toJson()).types, e.types);
    expect(find.text('Aggiungi 1 esercizio'), findsOneWidget);

    final row = find.byKey(Key('picker.row.${e.id}'));
    await tester.drag(row, const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('create.name')), 'Sacco bulgaro');
    await tester.pump();
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(state.customExercises.single.name, 'Sacco bulgaro');
    expect(state.customExercises.single.types, e.types);

    await tester.drag(row, const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
    await tester.drag(row, const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise.delete.confirm')));
    await tester.pumpAndSettle();
    expect(state.customExercises, isEmpty);
    expect(find.text('Aggiungi 1 esercizio'), findsNothing);
  });
}
