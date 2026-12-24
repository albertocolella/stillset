import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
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
      equipment: ['Sandbag'],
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
    expect(find.text('Sandbag'), findsOneWidget);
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
    tester.view.physicalSize = const Size(2400, 780);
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

    Future<void> tap(String chip) async {
      await tester.tap(find.widgetWithText(ChoiceChip, chip));
      await tester.pumpAndSettle();
    }

    void shows(Set<String> names) => expect({
          for (final name in ['Goblet squat', 'Band row', 'Leg press', 'Bag carry'])
            if (find.text(name).evaluate().isNotEmpty) name,
        }, names);

    await tap('Dumbbells');
    shows({'Goblet squat'});
    await tap('Bands');
    shows({'Goblet squat', 'Band row'});
    await tap('Legs');
    shows({'Goblet squat'});
    await tap('Dumbbells');
    shows({});
    expect(find.text('No exercises match these filters.'), findsOneWidget);
    // Tapped again they go away; typed equipment is there too.
    await tap('Bands');
    shows({'Goblet squat', 'Leg press', 'Bag carry'});
    await tap('Sandbag');
    shows({'Bag carry'});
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
}
