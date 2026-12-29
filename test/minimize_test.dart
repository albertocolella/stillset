import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/home_tabs.dart';
import 'package:stillset/workout/rest_alerts.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  late DateTime now;
  final routine = Routine(
    id: 'core',
    name: 'Core',
    readyCountdown: Duration.zero,
    exercises: [
      RoutineExercise(
        exerciseId: 'Plank',
        name: 'Plank',
        kind: ExerciseKind.time,
        sets: const [PlannedSet.timed(Duration(seconds: 40)), PlannedSet.timed(Duration(seconds: 40))],
        restBetweenSets: const Duration(seconds: 30),
      ),
      RoutineExercise(
        exerciseId: 'Pushups',
        name: 'Pushups',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10)],
      ),
    ],
  );

  setUp(() {
    now = DateTime(2026, 12, 23, 18);
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  Future<void> wait(WidgetTester tester, int seconds) async {
    now = now.add(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 250));
  }

  /// Opens the workout and shrinks it to its bar, ten seconds in.
  Future<AppState> minimized(WidgetTester tester, {VoidCallback? onUnder}) async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(child: TextButton(onPressed: onUnder ?? () {}, child: const Text('Sotto'))),
            floatingActionButton: FloatingActionButton(
              onPressed: () => Navigator.of(context).push(playerRoute((_) => PlayerScreen(
                    routines: [routine],
                    units: UnitSystem.metric,
                    alerts: const SilentRestAlerts(),
                    clock: () => now,
                  ))),
              child: const Icon(Icons.play_arrow),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await wait(tester, 10);
    expect(find.text('VAI'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.minimize')));
    await wait(tester, 0);
    return state;
  }

  testWidgets('minimized, the workout is a bar and the screen under it works', (tester) async {
    var taps = 0;
    await minimized(tester, onUnder: () => taps++);
    expect(find.byKey(const Key('player.mini')), findsOneWidget);
    expect(find.text('LAVORO'), findsOneWidget, reason: 'the bar says what is going on');
    expect(find.text('0:30'), findsOneWidget);

    // The screen underneath takes taps.
    await tester.tap(find.text('Sotto'));
    expect(taps, 1);

    // The time keeps going, and the button pauses.
    await wait(tester, 5);
    expect(find.text('0:25'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 5);
    expect(find.text('IN PAUSA'), findsOneWidget);
    expect(find.text('0:25'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 25);

    // Rest: the button skips it.
    expect(find.text('RECUPERO'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 0);
    expect(find.text('LAVORO'), findsOneWidget);

    // A tap on the bar opens the workout again.
    await tester.tap(find.byKey(const Key('player.miniValue')));
    await wait(tester, 0);
    expect(find.byKey(const Key('player.mini')), findsNothing);
    expect(find.byKey(const Key('player.minimize')), findsOneWidget);
  });

  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.drag(find.byKey(const Key('player.mini')), Offset(dx, 0));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }

  testWidgets('a swipe on the bar asks, and the workout can go on', (tester) async {
    await minimized(tester);

    await swipe(tester, -300);
    expect(find.text("Terminare l'allenamento?"), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('player.mini'))).right, lessThanOrEqualTo(0), reason: 'all out of view');
    // It stands still during the question.
    await wait(tester, 10);
    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text("Terminare l'allenamento?"), findsNothing);
    expect(find.text('LAVORO'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);

    // The bar is back in its place, still minimized.
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 0);
    expect(find.text('IN PAUSA'), findsOneWidget);
  });

  testWidgets('swiped away and discarded, the workout is gone', (tester) async {
    final state = await minimized(tester);
    await swipe(tester, 300);
    await tester.tap(find.byKey(const Key('player.discard')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('player.mini')), findsNothing);
    expect(find.text('Sotto'), findsOneWidget);
    expect(state.sessions, isEmpty);
  });

  testWidgets('swiped away and saved, the workout is in the history', (tester) async {
    final state = await minimized(tester);
    await wait(tester, 30);
    await swipe(tester, -300);
    await tester.tap(find.byKey(const Key('player.saveAndEnd')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('player.mini')), findsNothing);
    expect(state.sessions, hasLength(1));
  });

  for (final textScale in [1.0, 2.0]) {
    testWidgets('minimized, the bar is over the tabs and covers nothing, text at $textScale', (tester) async {
      tester.view.padding = const FakeViewPadding(top: 90, bottom: 72);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
      await state.saveRoutine(routine);
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: HomeShell(
            profile: const Profile(units: UnitSystem.metric),
            onProfileChanged: (_) {},
            language: AppLanguage.italian,
            onLanguageChanged: (_) {},
            clock: () => now,
            alerts: const SilentRestAlerts(),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Routine'));
      await tester.pumpAndSettle();
      final button = find.byKey(const Key('routines.new'));
      final before = tester.getRect(button);

      Navigator.of(tester.element(button)).push(playerRoute((_) => PlayerScreen(
            routines: [routine],
            units: UnitSystem.metric,
            alerts: const SilentRestAlerts(),
            clock: () => now,
          )));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('player.minimize')));
      await wait(tester, 1);

      final bar = tester.getRect(find.byKey(const Key('player.mini')));
      expect(bar.bottom, lessThanOrEqualTo(tester.getRect(find.byType(HomeTabs)).top));
      expect(tester.getRect(button).bottom, lessThanOrEqualTo(bar.top));

      // The tabs take taps.
      await tester.tap(find.text('Storico'));
      await wait(tester, 0);
      expect(find.byKey(const Key('routines.new')), findsNothing);
      await tester.tap(find.text('Routine'));
      await wait(tester, 0);

      // Once the workout is over, the page has its room back.
      await swipe(tester, 300);
      await tester.tap(find.byKey(const Key('player.discard')));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('player.mini')), findsNothing);
      expect(tester.getRect(button), before);
    });
  }
}
