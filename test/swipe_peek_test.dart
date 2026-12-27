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
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/first_run_guide.dart';
import 'package:stillset/widgets/guide_veil.dart';
import 'package:stillset/widgets/swipe_peek.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  const squat = Exercise(id: 'Goblet_Squat', name: 'Goblet Squat', primaryMuscles: [Muscle.quadriceps]);
  final catalog = ExerciseCatalog(const [squat]);
  final threeSets = RoutineExercise.fromExercise(squat, languageCode: 'it')
      .copyWith(sets: const [PlannedSet.reps(10), PlannedSet.reps(10), PlannedSet.reps(10)]);
  final hint = lookupAppLocalizations(testLocale).swipeToDelete;

  late AppState state;
  late Widget screen;

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
    state = AppState(catalog: catalog, store: MemoryStore());
  });

  Widget config([RoutineExercise? e]) => ExerciseConfigScreen(
        exercise: e ?? threeSets,
        units: UnitSystem.metric,
        routineRest: const Duration(seconds: 60),
      );
  Widget editor() => RoutineEditorScreen(
        routine: Routine(id: 'r', name: 'Gambe', exercises: [threeSets, threeSets]),
        units: UnitSystem.metric,
      );

  Future<void> open(WidgetTester tester, {FirstRunGuide? guide, bool still = false}) => tester.pumpWidget(
        GuideScope(
          guide: guide ?? FirstRunGuide(),
          child: AppScope(
            state: state,
            child: MaterialApp(
              // A new screen each time, as when it is opened again.
              key: UniqueKey(),
              locale: testLocale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildStillsetTheme(),
              builder: (context, child) =>
                  MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: still), child: child!),
              home: screen,
            ),
          ),
        ),
      );

  /// The furthest to the left [target] goes in the next three seconds.
  Future<double> furthest(WidgetTester tester, Finder target) async {
    final start = tester.getTopLeft(target).dx;
    var most = 0.0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      final moved = start - tester.getTopLeft(target).dx;
      if (moved > most) most = moved;
    }
    expect(tester.getTopLeft(target).dx, start, reason: 'back in its place');
    return most;
  }

  final set0 = find.byKey(const Key('config.type.0'));
  final set1 = find.byKey(const Key('config.type.1'));
  final row0 = find.byKey(const Key('routine.view.0'));

  testWidgets('the first set slides once, and adding a set does not repeat it', (tester) async {
    screen = config();
    await open(tester);
    expect(await furthest(tester, set0), closeTo(SwipePeek.distance, 0.1));
    await tester.tap(find.byKey(const Key('config.addSet')));
    expect(await furthest(tester, set0), 0);
  });

  testWidgets('only the first set moves', (tester) async {
    screen = config();
    await open(tester);
    expect(await furthest(tester, set1), 0);
  });

  testWidgets('a single set stays still until there are two', (tester) async {
    screen = config(threeSets.copyWith(sets: const [PlannedSet.reps(10)]));
    await open(tester);
    expect(await furthest(tester, set0), 0);
    await tester.tap(find.byKey(const Key('config.addSet')));
    await tester.pump();
    expect(await furthest(tester, set0), closeTo(SwipePeek.distance, 0.1));
  });

  testWidgets('a finger on the row sends it back, and its buttons work', (tester) async {
    screen = config();
    await open(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.tap(find.descendant(
      of: find.byKey(const Key('config.amount.0')),
      matching: find.byIcon(Icons.add_rounded),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('11'), findsOneWidget);
    expect(tester.getTopLeft(set0).dx, tester.getTopLeft(set1).dx);
  });

  testWidgets('the first exercise slides when it comes into view, until one is swiped away', (tester) async {
    tester.view.physicalSize = const Size(1080, 1100);
    screen = editor();
    await open(tester);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ReorderableListView), const Offset(0, -500));
    await tester.pump();
    expect(await furthest(tester, row0), closeTo(SwipePeek.distance, 0.1));

    expect(state.swipeLearned(SwipeRow.exercises), isFalse);
    await tester.drag(row0, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(StoredData.fromJson(state.storedData.toJson()).swipesLearned, {SwipeRow.exercises});
    await open(tester);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ReorderableListView), const Offset(0, -500));
    await tester.pump();
    expect(await furthest(tester, row0), 0);

    // The sets still have to show it, until one of them is swiped away.
    screen = config();
    await open(tester);
    // On this short screen the sets are further down.
    await tester.drag(find.byType(ListView).first, const Offset(0, -150));
    await tester.pump();
    expect(await furthest(tester, set0), closeTo(SwipePeek.distance, 0.1));
    await tester.drag(set0, const Offset(-400, 0));
    await tester.pumpAndSettle();
    await open(tester);
    expect(await furthest(tester, set0), 0);
  });

  testWidgets('the first-run guide does not hold the sets back', (tester) async {
    for (final step in [GuideStep.setRow, GuideStep.configDone]) {
      screen = config();
      await open(tester, guide: FirstRunGuide()..resume(step));
      expect(await furthest(tester, set0), closeTo(SwipePeek.distance, 0.1));
    }
  });

  testWidgets('during the guide the first exercise slides only while it is lit', (tester) async {
    screen = editor();
    final guide = FirstRunGuide()..resume(GuideStep.addExercise);
    await open(tester, guide: guide);
    expect(await furthest(tester, row0), 0);
    guide.tap(GuideStep.pickExercises);
    await tester.pump();
    expect(guide.step, GuideStep.exerciseRow);
    expect(await furthest(tester, row0), closeTo(SwipePeek.distance, 0.1));
  });

  testWidgets('the exercises are lit and show it while "Salva" is lit too', (tester) async {
    screen = editor();
    await open(tester, guide: FirstRunGuide()..resume(GuideStep.saveRoutine));
    await tester.pump();
    final lit = tester.widgetList<GuideSpot>(
      find.ancestor(of: find.byType(SwipePeek), matching: find.byType(GuideSpot)),
    );
    expect(lit.map((s) => s.on), [true, true]);
    expect(await furthest(tester, row0), closeTo(SwipePeek.distance, 0.1));
  });

  testWidgets('a tap before it moves only puts it off', (tester) async {
    screen = editor();
    await open(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Into the exercise and back.
    await tester.tap(find.text('Goblet Squat').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('config.done')));
    await tester.pump();
    var most = 0.0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      final other = tester.getTopLeft(find.byKey(const Key('routine.view.1'))).dx;
      final moved = other - tester.getTopLeft(row0).dx;
      if (moved > most) most = moved;
    }
    expect(most, closeTo(SwipePeek.distance, 0.1));
  });

  testWidgets('without animations nothing moves and the routine says it in words', (tester) async {
    screen = editor();
    await open(tester);
    await tester.pump();
    expect(find.textContaining(hint), findsNothing);
    await tester.pumpAndSettle();
    await open(tester, still: true);
    await tester.pump();
    expect(find.textContaining(hint), findsOneWidget);
    expect(await furthest(tester, row0), 0);
  });

  test('restoring a backup keeps what was learned on this phone', () async {
    await state.markSwipeLearned(SwipeRow.sets);
    await state.restore(StoredData());
    expect(state.swipeLearned(SwipeRow.sets), isTrue);
  });
}
