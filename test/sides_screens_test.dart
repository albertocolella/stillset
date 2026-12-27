import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/sides.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/screens/session_detail_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/sides.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;

const _squat = Exercise(id: 'Bodyweight_Split_Squat', name: 'Split squat', primaryMuscles: [Muscle.quadriceps]);
const _lunge = Exercise(id: 'Dumbbell_Lunges', name: 'Lunges', primaryMuscles: [Muscle.quadriceps]);

void main() {
  late AppState state;
  var now = DateTime(2026, 12, 27, 9);

  Future<void> show(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: home,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
  }

  setUp(() => state = AppState(catalog: ExerciseCatalog(const [_squat, _lunge]), store: MemoryStore()));

  RoutineExercise old() => RoutineExercise(
        exerciseId: _squat.id,
        name: _squat.name,
        kind: ExerciseKind.reps,
        sets: RoutineExercise.defaultSets(ExerciseKind.reps),
      );

  /// Waits for the tick, taps it and lets the ring fill.
  Future<void> done(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      now = now.add(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.tap(find.byKey(const Key('player.done')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  }

  PlayerScreen player(Exercise e) => PlayerScreen(
        routines: [
          Routine(
            id: 'r',
            name: 'R',
            exercises: [RoutineExercise.fromExercise(e)],
            readyCountdown: Duration.zero,
          ),
        ],
        units: UnitSystem.metric,
        alerts: const SilentRestAlerts(),
        clock: () => now,
      );

  testWidgets('the ring says the leg, and the tick goes to the other one', (tester) async {
    // The first workout says something else under the ring.
    await state.saveSession(SessionLog(
      id: 'a',
      routineIds: const [],
      title: 'A',
      startedAt: DateTime(2026, 12, 20),
      endedAt: DateTime(2026, 12, 20, 1),
      activeTime: const Duration(minutes: 30),
      plannedExercises: 1,
      sets: [
        for (var i = 0; i < 3; i++)
          for (final side in BodySide.values)
            PerformedSet(exerciseId: _squat.id, name: _squat.name, setIndex: i, reps: 10, side: side),
      ],
    ));
    await show(tester, player(_squat));
    expect(find.text('GAMBA DESTRA'), findsOneWidget);
    expect(find.text('Poi: gamba sinistra'), findsOneWidget);
    // Three sets last time, not six.
    expect(find.textContaining('3 × 10'), findsOneWidget);
    await done(tester);
    expect(find.text('GAMBA SINISTRA'), findsOneWidget);
    await done(tester);
    expect(find.text('Serie 2 di 3 · Gamba destra'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('one leg only, just for today', (tester) async {
    await show(tester, player(_squat));
    await tester.tap(find.byKey(const Key('player.menu')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('exerciseMenu.sides')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('side.left')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('GAMBA SINISTRA'), findsOneWidget);
    await done(tester);
    expect(find.text('Serie 2 di 3 · Gamba sinistra'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an alternating exercise says how many for each side', (tester) async {
    await show(tester, player(_lunge));
    expect(find.byKey(const Key('player.ringLabel')), findsOneWidget);
    expect(find.text('SPINGI'), findsOneWidget);
    expect(find.text('5 per lato'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a routine saved before asks once, and does what is answered', (tester) async {
    for (final (answer, text) in [('yes', '3 × 10 per lato'), ('no', '3 × 10 · rip.')]) {
      await show(
        tester,
        RoutineEditorScreen(
          key: UniqueKey(),
          routine: Routine(id: 'r', name: 'Gambe', exercises: [old()]),
          units: UnitSystem.metric,
        ),
      );
      expect(find.text('Split squat si fa un lato alla volta'), findsOneWidget);
      await tester.tap(find.byKey(Key('askSides.$answer')));
      await tester.pumpAndSettle();
      expect(find.byType(AskSidesCard), findsNothing);
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('the exercise can choose its own sides, or go back to Profilo', (tester) async {
    await show(
      tester,
      ExerciseConfigScreen(
        exercise: RoutineExercise.fromExercise(_squat),
        units: UnitSystem.metric,
        routineRest: const Duration(seconds: 90),
      ),
    );
    expect(find.text('RIP. PER LATO'), findsOneWidget);
    await tester.tap(find.byKey(const Key('config.sides')));
    await tester.pumpAndSettle();
    expect(find.text('Come nel Profilo'), findsNWidgets(2));
    Finder choice(String key, String text) => find.descendant(of: find.byKey(Key(key)), matching: find.text(text));
    await tester.tap(choice('sides.toDo', 'Sinistra'));
    await tester.pumpAndSettle();
    expect(find.text('solo sinistra'), findsOneWidget);
    expect(find.byKey(const Key('sides.first')), findsNothing);
    await tester.tap(choice('sides.toDo', 'Entrambi'));
    await tester.pumpAndSettle();
    expect(find.text('Come nel Profilo'), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('sides.mode.together')));
    await tester.pumpAndSettle();
    expect(find.text('RIPETIZIONI'), findsOneWidget);
  });

  testWidgets('the history shows the two sides of a set together', (tester) async {
    PerformedSet set(int i, BodySide side, int reps, double kg) =>
        PerformedSet(exerciseId: _squat.id, name: _squat.name, setIndex: i, reps: reps, weightKg: kg, side: side);
    await show(
      tester,
      SessionDetailScreen(
        units: UnitSystem.metric,
        session: SessionLog(
          id: 'a',
          routineIds: const [],
          title: 'A',
          startedAt: now,
          endedAt: now,
          activeTime: Duration.zero,
          plannedExercises: 1,
          sets: [
            set(0, BodySide.right, 10, 20),
            set(0, BodySide.left, 8, 20),
            set(1, BodySide.right, 10, 20),
            set(1, BodySide.left, 10, 16),
          ],
        ),
      ),
    );
    expect(find.text('Destra 10 · Sinistra 8 · 20 kg'), findsOneWidget);
    expect(find.text('Destra 10 × 20 kg · Sinistra 10 × 16 kg'), findsOneWidget);
  });
}
