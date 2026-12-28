import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/sides.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  RoutineExercise exercise(String id, {String? note}) => RoutineExercise(
        exerciseId: id,
        name: id,
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(5)],
        note: note,
      );
  final routine = Routine(
    id: 'r',
    name: 'Legs',
    readyCountdown: Duration.zero,
    rounds: 2,
    exercises: [exercise('Squat'), exercise('Lunge', note: 'Slow')],
  );

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2700);
    view.devicePixelRatio = 3;
  });

  Widget app(AppState state, Widget home) => AppScope(
        state: state,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: home,
        ),
      );

  Future<void> write(WidgetTester tester, String key, String text) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('note.text')), text);
    await tester.tap(find.byKey(const Key('note.save')));
    await tester.pumpAndSettle();
  }

  testWidgets('beside the drawing there is what the set asks for', (tester) async {
    RoutineExercise done(String id, PlannedSet set, {SideMode? sides}) =>
        RoutineExercise(exerciseId: id, name: id, kind: set.kind, sets: [set, set], sideMode: sides);
    Future<void> opens(RoutineExercise e, String goal, String set, {bool oneMore = false}) async {
      await tester.pumpWidget(app(
        AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        PlayerScreen(
          key: UniqueKey(),
          routines: [Routine(id: 'r', name: 'Legs', readyCountdown: Duration.zero, exercises: [e])],
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => DateTime(2026, 12, 26, 9),
        ),
      ));
      await tester.pump();
      if (oneMore) {
        await tester.tap(find.byTooltip('More reps'));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('player.detail')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('detail.goal'))).data, goal);
      expect(find.text(set), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    }

    await opens(done('Squat', const PlannedSet.reps(10, weightKg: 50)), '10 reps · 50 kg', 'SET 1 OF 2 · PAUSED');
    // As changed during the set.
    await opens(done('Squat', const PlannedSet.reps(10)), '11 reps', 'SET 1 OF 2 · PAUSED', oneMore: true);
    await opens(done('Plank', const PlannedSet.timed(Duration(seconds: 45))), '45 s', 'SET 1 OF 2 · PAUSED');
    await opens(done('Lunge', const PlannedSet.reps(10), sides: SideMode.oneAtATime), '10 reps', 'SET 1 OF 2 · RIGHT · PAUSED');
    await opens(done('Lunge', const PlannedSet.reps(10), sides: SideMode.alternating), '5 per side', 'SET 1 OF 2 · PAUSED');
  });

  testWidgets('a note written during the workout stays in it and in the routine', (tester) async {
    final store = MemoryStore();
    final state = AppState(catalog: ExerciseCatalog(const []), store: store, data: StoredData(routines: [routine]));
    final now = DateTime(2026, 12, 26, 9);
    await tester.pumpWidget(app(
      state,
      PlayerScreen(
        routines: [routine],
        units: UnitSystem.metric,
        alerts: const SilentRestAlerts(),
        clock: () => now,
      ),
    ));
    await tester.pump();
    await tester.tap(find.byKey(const Key('player.detail')));
    await tester.pumpAndSettle();

    await write(tester, 'detail.addNote', '  Heels down ');
    expect(find.text('Heels down'), findsOneWidget);
    expect(state.routineById('r')!.exercises.map((e) => e.note), ['Heels down', 'Slow']);
    final saved = WorkoutEngine.fromJson(store.activeWorkout!);
    expect([for (final e in saved.exercises) e.exercise.note], ['Heels down', 'Slow', 'Heels down', 'Slow']);

    // Closed without saving, nothing changes; emptied, the note goes away.
    await tester.tap(find.byKey(const Key('detail.note')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('note.text')), 'Other');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Heels down'), findsOneWidget);
    await write(tester, 'detail.note', '');
    expect(find.byKey(const Key('detail.addNote')), findsOneWidget);
    expect(state.routineById('r')!.exercises.first.note, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('while editing a routine the note is saved with it', (tester) async {
    final state =
        AppState(catalog: ExerciseCatalog(const []), store: MemoryStore(), data: StoredData(routines: [routine]));
    await tester.pumpWidget(app(state, RoutineEditorScreen(routine: routine, units: UnitSystem.metric)));
    await tester.pumpAndSettle();
    final picture = find.byKey(const Key('routine.view.1'));
    await tester.ensureVisible(picture);
    await tester.tap(picture);
    await tester.pumpAndSettle();
    await write(tester, 'detail.note', 'Slower');
    expect(state.routineById('r')!.exercises.last.note, 'Slow');
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(state.routineById('r')!.exercises.last.note, 'Slower');
  });

  test('a note follows its exercise if the routine changed meanwhile', () async {
    final state =
        AppState(catalog: ExerciseCatalog(const []), store: MemoryStore(), data: StoredData(routines: [routine]));
    await state.saveRoutine(routine.copyWith(exercises: routine.exercises.reversed.toList()));
    await state.saveNote('r', 0, 'Squat', 'Deep');
    expect([for (final e in state.routineById('r')!.exercises) e.note], ['Slow', 'Deep']);
    await state.saveNote('gone', 0, 'Squat', 'Deep');
    await state.saveNote('r', 0, 'Bench', 'Deep');
    expect([for (final e in state.routineById('r')!.exercises) e.note], ['Slow', 'Deep']);
  });
}
