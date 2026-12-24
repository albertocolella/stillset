import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/launch_ring.dart';
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final routine = Routine(
    id: 'core',
    name: 'Core',
    exercises: [
      RoutineExercise(
        exerciseId: 'Plank',
        name: 'Plank',
        kind: ExerciseKind.time,
        sets: const [PlannedSet.timed(Duration(seconds: 40))],
      ),
    ],
  );

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  test('the lead-in takes the place of the first "Pronto" only', () {
    final two = routine.copyWith(exercises: [...routine.exercises, ...routine.exercises]);
    final plain = WorkoutEngine(routines: [two], now: DateTime(2026));
    final intro = WorkoutEngine(routines: [two], now: DateTime(2026), intro: true);
    expect(plain.steps.first.kind, StepKind.ready);
    expect(intro.steps.first.kind, StepKind.work);
    expect(intro.steps.where((s) => s.kind == StepKind.ready).length,
        plain.steps.where((s) => s.kind == StepKind.ready).length - 1);
    // A session brought back after the app was closed keeps the same steps.
    expect(WorkoutEngine.fromJson(intro.toJson(DateTime(2026))).steps.length, intro.steps.length);
  });

  testWidgets('a new workout opens dark, the blue ring fills, then the first set starts', (tester) async {
    var now = DateTime(2026, 12, 23, 18);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: PlayerScreen(
          routines: [routine],
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => now,
          intro: true,
        ),
      ),
    ));
    expect(find.byKey(const Key('player.intro')), findsOneWidget);
    // No "Pronto": the lead-in is the countdown.
    expect(find.text('PRONTO'), findsNothing);
    double opacityOf(String text) =>
        tester.widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first).opacity;
    expect(opacityOf('Plank'), 0);

    // The workout waits: time spent here does not count.
    now = now.add(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    expect(find.byKey(const Key('player.intro')), findsOneWidget);
    expect(opacityOf('Plank'), 1);
    expect(find.text('0:40'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('player.intro')), findsNothing);
    expect(find.text('LAVORO'), findsOneWidget);
    now = now.add(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('0:30'), findsOneWidget);
  });

  testWidgets('"Pronto" has the blue ring, the exercise the lime one', (tester) async {
    var now = DateTime(2026, 12, 23, 18);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: PlayerScreen(
          routines: [routine],
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => now,
        ),
      ),
    ));
    List<Color> ring() => tester.widget<ProgressRing>(find.byType(ProgressRing)).colors;
    expect(find.text('PRONTO'), findsOneWidget);
    expect(ring(), RingColors.rest);

    now = now.add(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('LAVORO'), findsOneWidget);
    expect(ring(), RingColors.work);
  });

  testWidgets('the launch ring fills, waits for the app, then goes', (tester) async {
    Widget app(bool ready) => MaterialApp(
          home: LaunchRing(ready: ready, child: const Scaffold(body: Text('App'))),
        );
    await tester.pumpWidget(app(false));
    expect(find.byKey(const Key('launch.ring')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    // Still loading: the whole icon stays.
    expect(find.byKey(const Key('launch.ring')), findsOneWidget);
    await tester.pumpWidget(app(true));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('launch.ring')), findsNothing);
    expect(find.text('App'), findsOneWidget);
  });
}
