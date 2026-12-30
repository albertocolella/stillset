import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/common_exercises.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/screens/exercise_detail_screen.dart';
import 'package:stillset/screens/exercise_picker_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  testWidgets('the picture opens the exercise, which can be added or taken away', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    const own = Exercise(
      id: 'custom_1',
      name: 'Sandbag squat',
      primaryMuscles: [Muscle.quadriceps],
      equipment: ['dumbbell', 'Sandbag'],
      ownTypes: [ExerciseType.functional, ExerciseType.strength],
      custom: true,
    );
    final state = AppState(
      catalog: ExerciseCatalog(const []),
      store: MemoryStore(),
      data: StoredData(customExercises: [
        own
      ], routines: [
        Routine(id: 'r', name: 'Legs', exercises: [
          RoutineExercise(
            exerciseId: 'custom_1',
            name: own.name,
            kind: ExerciseKind.reps,
            sets: const [PlannedSet.reps(5)],
            note: 'Heels down',
          ),
        ]),
      ]),
    );
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: const ExercisePickerScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    Future<void> open() async {
      await tester.tap(find.byKey(const Key('picker.view.custom_1')));
      await tester.pumpAndSettle();
      expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    }

    // Looking alone picks nothing.
    await open();
    expect(find.text('Quads\u00a0· strength, functional\u00a0· dumbbells, Sandbag'), findsOneWidget);
    expect(find.text('Heels down'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Add 1 exercise'), findsNothing);

    await open();
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    expect(find.text('Add 1 exercise'), findsOneWidget);

    await open();
    await tester.tap(find.text('Remove exercise'));
    await tester.pumpAndSettle();
    expect(find.text('Add 1 exercise'), findsNothing);

    // The rest of the row still picks at once.
    await tester.tap(find.text('Sandbag squat'));
    await tester.pumpAndSettle();
    expect(find.text('Add 1 exercise'), findsOneWidget);
  });

  testWidgets('the list can be filtered by one or more pieces of equipment, with the muscle', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1000);
    addTearDown(tester.view.reset);
    Exercise exercise(String name, Muscle muscle, String equipment, {bool custom = false}) =>
        Exercise(id: name, name: name, primaryMuscles: [muscle], equipment: [equipment], custom: custom);
    await tester.pumpWidget(AppScope(
      state: AppState(
        catalog: ExerciseCatalog([
          exercise('Goblet squat', Muscle.quadriceps, 'dumbbell'),
          exercise('Band row', Muscle.middleBack, 'bands'),
          exercise('Leg press', Muscle.quadriceps, 'machine'),
        ]),
        store: MemoryStore(),
        data: StoredData(customExercises: [exercise('Bag carry', Muscle.quadriceps, 'Sandbag', custom: true)]),
      ),
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: const ExercisePickerScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    Future<void> choose(String filter, List<String> tiles) async {
      await tester.tap(find.byKey(Key('picker.$filter')));
      await tester.pumpAndSettle();
      for (final tile in tiles) {
        await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(tile)));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('filter.show')));
      await tester.pumpAndSettle();
    }

    void shows(Set<String> names) => expect({
          for (final name in ['Goblet squat', 'Band row', 'Leg press', 'Bag carry'])
            if (find.text(name).evaluate().isNotEmpty) name,
        }, names);

    String? count() => tester.widgetList<Text>(find.byKey(const Key('picker.count'))).firstOrNull?.data;
    expect(count(), '4 exercises');
    await choose('equipment', ['Dumbbells']);
    shows({'Goblet squat'});
    expect(count(), '1 of 4 exercises');
    await choose('equipment', ['Bands']);
    shows({'Goblet squat', 'Band row'});
    expect(find.descendant(of: find.byKey(const Key('picker.equipment')), matching: find.text('Equipment  2')), findsOneWidget);
    await choose('muscle', ['Legs']);
    shows({'Goblet squat'});
    await choose('equipment', ['Dumbbells']);
    shows({});
    expect(find.text('No exercises match these filters.'), findsOneWidget);
    expect(count(), isNull);
    // Cleared, everything for the legs is back; typed equipment is there too.
    await choose('equipment', ['Clear']);
    shows({'Goblet squat', 'Leg press', 'Bag carry'});
    await choose('equipment', ['Sandbag']);
    shows({'Bag carry'});
    await choose('equipment', ['Clear']);
    await choose('type', ['Yours']);
    shows({'Bag carry'});
    await choose('type', ['Clear']);
    await choose('muscle', ['Clear']);
    expect(count(), '4 exercises');
    await tester.enterText(find.byKey(const Key('picker.search')), 'leg');
    await tester.pump();
    expect(count(), '1 of 4 exercises');
  });

  testWidgets('the list starts with the common exercises, or goes by name, as last chosen', (tester) async {
    Exercise exercise(String id, String name) => Exercise(id: id, name: name, primaryMuscles: const [Muscle.chest]);
    final state = AppState(
      catalog: ExerciseCatalog([exercise('a', 'Arm swing'), exercise('Pushups', 'Push-ups'), exercise('z', 'Zigzag')]),
      store: MemoryStore(),
      data: StoredData(routines: [
        Routine(id: 'r', name: 'Mine', exercises: [
          RoutineExercise(exerciseId: 'z', name: 'Zigzag', kind: ExerciseKind.reps, sets: const [PlannedSet.reps(5)]),
        ]),
      ]),
    );
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: const ExercisePickerScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    List<String> shown() => ['Arm swing', 'Push-ups', 'Zigzag']
      ..sort((a, b) => tester.getTopLeft(find.text(a)).dy.compareTo(tester.getTopLeft(find.text(b)).dy));

    expect(shown(), ['Zigzag', 'Push-ups', 'Arm swing']);
    await tester.tap(find.text('Most common'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A-Z'));
    await tester.pumpAndSettle();
    expect(shown(), ['Arm swing', 'Push-ups', 'Zigzag']);
    expect(find.text('Most common'), findsNothing);
    expect(StoredData.fromJson(state.storedData.toJson()).exerciseOrder, ExerciseOrder.name);

    await tester.tap(find.text('A-Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Z-A'));
    await tester.pumpAndSettle();
    expect(shown(), ['Zigzag', 'Push-ups', 'Arm swing']);
    expect(StoredData.fromJson(state.storedData.toJson()).exerciseOrder, ExerciseOrder.nameReversed);
  });

  testWidgets('the list can be filtered by type, with the own exercises beside', (tester) async {
    Exercise exercise(String name, String? category, {bool custom = false}) =>
        Exercise(id: name, name: name, primaryMuscles: const [Muscle.hamstrings], category: category, custom: custom);
    Future<void> open({required bool own}) async {
      await tester.pumpWidget(AppScope(
        key: UniqueKey(),
        state: AppState(
          catalog: ExerciseCatalog([
            exercise('Clean', 'olympic weightlifting'),
            exercise('Toe touch', 'stretching'),
            exercise('Bike', 'cardio'),
          ]),
          store: MemoryStore(),
          data: StoredData(customExercises: [if (own) exercise('Bag carry', null, custom: true)]),
        ),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: const ExercisePickerScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('picker.type')));
      await tester.pumpAndSettle();
    }

    Future<void> choose(String tile) async {
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(tile)));
      await tester.pumpAndSettle();
    }

    void shows(Set<String> names) => expect({
          for (final name in ['Clean', 'Toe touch', 'Bike', 'Bag carry'])
            if (find.text(name).evaluate().isNotEmpty) name,
        }, names);

    await open(own: true);
    await choose('Stretching');
    shows({'Toe touch'});
    await choose('Yours');
    shows({'Toe touch', 'Bag carry'});
    await choose('Clear');
    // Weightlifting is strength, and so is an exercise without a type.
    await choose('Strength');
    shows({'Clean', 'Bag carry'});

    await open(own: false);
    expect(find.text('Yours'), findsNothing);
  });

  testWidgets('while editing a routine the picture opens the exercise, the row its sets', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1200);
    addTearDown(tester.view.reset);
    RoutineExercise exercise(String name, {bool linked = false}) => RoutineExercise(
          exerciseId: name,
          name: name,
          kind: ExerciseKind.reps,
          sets: const [PlannedSet.reps(5)],
          note: 'Note of $name',
          linkedToNext: linked,
        );
    // A superset, and exercises that are no longer in the list.
    final routine = Routine(id: 'r', name: 'Legs', exercises: [exercise('Squat', linked: true), exercise('Lunge')]);
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: RoutineEditorScreen(routine: routine, units: UnitSystem.metric),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine.view.1')));
    await tester.pumpAndSettle();
    expect(find.text('Note of Lunge'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lunge'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseConfigScreen), findsOneWidget);
  });

  testWidgets('the Esercizi tab only looks: a tap opens the exercise, with nothing to add', (tester) async {
    final state = AppState(
      catalog: ExerciseCatalog(const []),
      store: MemoryStore(),
      data: StoredData(customExercises: const [
        Exercise(id: 'custom_1', name: 'Sandbag squat', primaryMuscles: [Muscle.quadriceps], custom: true),
      ]),
    );
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: const Scaffold(body: ExercisePickerScreen.browsing()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.add_rounded), findsNothing);

    await tester.tap(find.text('Sandbag squat'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    expect(find.text('Add exercise'), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sandbag squat'), findsOneWidget);
    expect(find.textContaining('Add 1'), findsNothing);
  });
}
