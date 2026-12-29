import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_picker_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/screens/routines_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'test_locale.dart';
import 'week_helpers.dart';

/// Keeps data in memory so widget tests need no files.
class MemoryStore extends LocalStore {
  MemoryStore() : super(Directory('unused'));

  StoredData? saved;

  @override
  Future<StoredData> load() async => saved ?? StoredData();

  @override
  Future<void> save(StoredData data) async => saved = data;

  Map<String, Object?>? activeWorkout;

  @override
  Future<Map<String, Object?>?> loadActiveWorkout() async => activeWorkout;

  @override
  Future<void> saveActiveWorkout(Map<String, Object?>? json) async => activeWorkout = json;
}

void main() {
  final catalog = ExerciseCatalog(const [
    Exercise(id: 'Goblet_Squat', name: 'Goblet Squat', primaryMuscles: [Muscle.quadriceps], equipment: ['kettlebells']),
    Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']),
    Exercise(id: 'Pushups', name: 'Pushups', primaryMuscles: [Muscle.chest], equipment: ['body only']),
  ]);

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
  });

  Widget app(AppState state, Widget child) => AppScope(
        state: state,
        child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(), home: Scaffold(body: child)),
      );

  testWidgets('the X clears the search and nothing else', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, const ExercisePickerScreen()));
    final search = find.byKey(const Key('picker.search'));
    final clear = find.byKey(const Key('picker.clearSearch'));
    // A filter on the abdominals leaves only the plank.
    await tester.tap(find.byKey(const Key('picker.muscle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Core').last);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(search)).pop();
    await tester.pumpAndSettle();
    expect(clear, findsNothing);

    await tester.enterText(search, 'squat');
    await tester.pump();
    expect(find.text('Plank'), findsNothing);
    await tester.tap(clear);
    await tester.pump();
    expect(tester.widget<TextField>(search).controller!.text, isEmpty);
    expect(tester.testTextInput.isVisible, isTrue, reason: 'ready to type again');
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Pushups'), findsNothing, reason: 'the filter stays');
    expect(clear, findsNothing);
  });

  testWidgets('from the name, "next" leads to the button to add an exercise', (tester) async {
    final add = find.byKey(const Key('routine.addExercise'));
    tester.view.physicalSize = const Size(1080, 1300);
    addTearDown(() => tester.view.viewInsets = FakeViewPadding.zero);
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, const RoutineEditorScreen(units: UnitSystem.metric)));
    await tester.showKeyboard(find.byKey(const Key('routine.name')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 500);
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe');
    await tester.pumpAndSettle();
    expect(add.hitTestable(), findsNothing);
    expect(tester.testTextInput.setClientArgs!['inputAction'], 'TextInputAction.next');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(add.hitTestable(), findsOneWidget);
  });

  testWidgets('create a routine with two exercises and change one', (tester) async {
    final store = MemoryStore();
    final state = AppState(catalog: catalog, store: store);
    await tester.pumpWidget(app(state, const WeekScreen(units: UnitSystem.metric)));

    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuova routine'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe e core');

    await tester.tap(find.byKey(const Key('routine.addExercise')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('picker.search')), 'squat');
    expect(tester.testTextInput.setClientArgs!['inputAction'], 'TextInputAction.search');
    await tester.pump();
    expect(find.text('Pushups'), findsNothing);
    await tester.tap(find.text('Goblet Squat'));
    await tester.enterText(find.byKey(const Key('picker.search')), '');
    await tester.pump();
    await tester.tap(find.text('Plank'));
    await tester.pump();
    await tester.tap(find.text('Aggiungi 2 esercizi'));
    await tester.pumpAndSettle();

    // Squat starts as 3 × 10 reps, plank as 3 × 30 s.
    expect(find.text('3 × 10 · rip.'), findsOneWidget);
    expect(find.text('3 × 30 s · tempo'), findsOneWidget);

    // Add a fourth squat set and a weight on the first one.
    await tester.tap(find.text('Goblet Squat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('config.addSet')));
    await tester.pump();
    await tester.tap(find.descendant(
      of: find.byKey(const Key('config.weight.0')),
      matching: find.byTooltip('Più'),
    ));
    await tester.pump();
    // Its own rest between sets: 30 s more than the routine's 1:30.
    expect(find.text('Come la routine'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('config.rest')));
    await tester.pump();
    await tester.tap(find.descendant(of: find.byKey(const Key('config.rest')), matching: find.byTooltip('Più')));
    await tester.pump();
    expect(find.text('Usa quello della routine (1:30)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('config.done')));
    await tester.pumpAndSettle();
    expect(find.text('4 × 10 · 2,5 kg · rip. · recupero 2:00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();

    final saved = store.saved!.routines.single;
    expect(saved.name, 'Gambe e core');
    expect(saved.exercises.map((e) => e.exerciseId), ['Goblet_Squat', 'Plank']);
    expect(saved.exercises.first.sets, hasLength(4));
    expect(saved.exercises.first.sets.map((s) => s.weightKg), [2.5, 2.5, 2.5, 2.5], reason: 'equal sets change together');
    expect(saved.exercises.last.kind, ExerciseKind.time);
    expect(find.text('Gambe e core'), findsOneWidget, reason: 'for today, in the card');
    expect(state.weekPlan.forWeekday(DateTime.now().weekday).routineIds, [saved.id], reason: 'the first one is for today');
  });

  testWidgets('swipe right duplicates a routine, swipe left deletes it after asking', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await state.saveRoutine(Routine(
      id: 'full',
      name: 'Full body',
      exercises: [RoutineExercise.fromExercise(catalog.all.first)],
    ));
    await tester.pumpWidget(app(state, RoutinesScreen(units: UnitSystem.metric, today: DateTime(2026, 12, 21))));

    await tester.pumpAndSettle();
    await tester.drag(find.text('Full body'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(state.routines.map((r) => r.name), ['Full body', 'Full body (copia)']);
    expect(find.text('Full body'), findsOneWidget, reason: 'the original snaps back');

    await tester.drag(find.text('Full body (copia)'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routines.confirmDelete')));
    await tester.pumpAndSettle();
    expect(state.routines.map((r) => r.name), ['Full body']);
  });

  testWidgets('in the editor, swipe right duplicates an exercise and swipe left removes it with undo', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final routine = Routine(
      id: 'r',
      name: 'Core',
      exercises: [RoutineExercise.fromExercise(catalog.all[1]), RoutineExercise.fromExercise(catalog.all[2])],
    );
    await state.saveRoutine(routine);
    await tester.pumpWidget(app(state, RoutineEditorScreen(routine: routine, units: UnitSystem.metric)));

    await tester.drag(find.text('Plank'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Plank'), findsNWidgets(2));

    // Remove the first of the two Planks, then undo.
    await tester.drag(find.text('Plank').first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Esercizio tolto'), findsOneWidget);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(find.text('Plank'), findsNWidgets(2));

    // The warm-up switch pushes the last exercise below the screen.
    await tester.scrollUntilVisible(find.text('Pushups'), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Pushups'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();
    expect(state.routines.single.exercises.map((e) => e.exerciseId), ['Plank', 'Plank']);
  });

  testWidgets('"Esercizio tolto" goes away by itself, and with the editor', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final routine = Routine(
      id: 'r',
      name: 'Core',
      exercises: [for (final e in catalog.all) RoutineExercise.fromExercise(e)],
    );
    await state.saveRoutine(routine);
    await tester.pumpWidget(app(
      state,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => RoutineEditorScreen(routine: routine, units: UnitSystem.metric),
          )),
          child: const Text('Apri'),
        ),
      ),
    ));
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Goblet Squat'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Esercizio tolto'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Esercizio tolto'), findsNothing, reason: 'it times out like any message');

    await tester.drag(find.text('Plank'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Esercizio tolto'), findsOneWidget);
    // Leave without saving: the message goes too.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esci').last);
    await tester.pumpAndSettle();
    expect(find.text('Apri'), findsOneWidget);
    expect(find.text('Esercizio tolto'), findsNothing);
  });

  testWidgets('assign a routine to this Friday only', (tester) async {
    final store = MemoryStore();
    final state = AppState(catalog: catalog, store: store);
    await state.saveRoutine(Routine(
      id: 'full',
      name: 'Full body',
      exercises: [RoutineExercise.fromExercise(catalog.all.first)],
    ));
    // Monday 21 December 2026.
    await tester.pumpWidget(app(state, WeekScreen(units: UnitSystem.metric, today: DateTime(2026, 12, 21))));
    expect(find.text('Riposo'), findsWidgets);

    await tester.pumpAndSettle();
    await pickDay(tester, 5);
    expect(find.text('Venerdì 25'), findsOneWidget);
    await tester.tap(find.byKey(const Key('week.edit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full body'));
    await tester.pump();
    await tester.tap(find.text('Solo questa settimana'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('week.done')));
    await tester.pumpAndSettle();

    expect(find.text('Full body'), findsOneWidget);
    expect(find.text('solo questa settimana'), findsOneWidget);
    expect(state.weekPlan.forDate(DateTime(2026, 12, 25)).routineIds, hasLength(1));
    expect(state.weekPlan.forDate(DateTime(2027, 1, 1)).isRest, isTrue);
  });
}

