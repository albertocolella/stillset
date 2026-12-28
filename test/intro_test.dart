import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/launch_ring.dart';
import 'package:stillset/widgets/week_ring.dart';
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
    final intro = WorkoutEngine(routines: [two], now: DateTime(2026), firstReady: Duration.zero);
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
          startDelay: const Duration(seconds: 3),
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
    expect(opacityOf('Plank'), closeTo(1, 0.001));
    expect(find.text('0:40'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('player.intro')), findsNothing);
    expect(find.text('VAI'), findsOneWidget);
    now = now.add(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('0:30'), findsOneWidget);
  });

  testWidgets('"Pronto" has the ring of the rests, the exercise the one of work', (tester) async {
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
    expect(find.text('VAI'), findsOneWidget);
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

  testWidgets('the launch ring closes, and in the ring of Settimana only its days stay lit', (tester) async {
    /// How much of the ring is lit whatever its days.
    double whole() => tester
        .widgetList<CustomPaint>(find.descendant(of: find.byType(WeekRing), matching: find.byType(CustomPaint)))
        .map((p) => p.painter)
        .whereType<WeekLightPainter>()
        .single
        .whole;
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        // A Monday.
        home: LaunchRing(
          ready: true,
          child: Scaffold(body: SafeArea(child: WeekScreen(units: UnitSystem.metric, today: DateTime(2026, 12, 28)))),
        ),
      ),
    ));
    final ring = find.byKey(const Key('launch.ring'));
    while (tester.any(ring)) {
      expect(whole(), 1);
      await tester.pump(const Duration(milliseconds: 100));
    }
    final seen = <double>[whole()];
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      seen.add(whole());
    }
    expect(seen.first, greaterThan(.9));
    expect(seen.where((v) => v > .2 && v < .8), isNotEmpty);
    expect(seen.last, 0);
  });

  Widget player(Duration startDelay, DateTime Function() clock) => AppScope(
        state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: PlayerScreen(
            routines: [routine],
            units: UnitSystem.metric,
            alerts: const SilentRestAlerts(),
            clock: clock,
            startDelay: startDelay,
          ),
        ),
      );
  final introRing = find.byKey(const Key('player.intro'));

  testWidgets('the lead-in lasts as long as the start delay', (tester) async {
    for (final seconds in [1, 2, 10]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(player(Duration(seconds: seconds), () => DateTime(2026, 12, 24, 7)));
      await tester.pump(Duration(seconds: seconds));
      expect(introRing, findsOneWidget, reason: '$seconds s');
      await tester.pump(const Duration(milliseconds: 600));
      expect(introRing, findsNothing, reason: '$seconds s');
      expect(find.text('VAI'), findsOneWidget);
    }
  });

  testWidgets('no start delay: the first set starts at once', (tester) async {
    await tester.pumpWidget(player(Duration.zero, () => DateTime(2026, 12, 24, 7)));
    expect(introRing, findsNothing);
    expect(find.text('VAI'), findsOneWidget);
  });

  testWidgets('without animations a "Pronto" lasts the start delay', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(player(const Duration(seconds: 8), () => DateTime(2026, 12, 24, 7)));
    expect(introRing, findsNothing);
    expect(find.text('PRONTO'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('the lead-in waits while asking whether to end the workout', (tester) async {
    await tester.pumpWidget(player(const Duration(seconds: 10), () => DateTime(2026, 12, 24, 7)));
    await tester.pump(const Duration(seconds: 2));
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 20));
    expect(introRing, findsOneWidget);
    await tester.tap(find.text('Continua'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(introRing, findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(introRing, findsNothing);
    expect(find.text('VAI'), findsOneWidget);
  });

  test('a session saved before the start delay could be set comes back the same', () {
    final now = DateTime(2026);
    final json = WorkoutEngine(routines: [routine], now: now, firstReady: Duration.zero).toJson(now)
      ..remove('first_ready_ms')
      ..['intro'] = true;
    expect(WorkoutEngine.fromJson(json).steps.first.kind, StepKind.work);
  });
}
