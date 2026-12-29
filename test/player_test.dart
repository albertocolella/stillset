import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'test_locale.dart';
import 'turn_ring_test.dart' show turnRing;
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/session_log.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  late DateTime now;
  late AppState state;

  final routine = Routine(
    id: 'legs',
    name: 'Gambe e core',
    readyCountdown: const Duration(seconds: 5),
    exercises: [
      RoutineExercise(
        exerciseId: 'Squat',
        name: 'Squat',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10, weightKg: 20), PlannedSet.reps(10, weightKg: 20)],
        restBetweenSets: const Duration(seconds: 60),
      ),
      RoutineExercise(
        exerciseId: 'Plank',
        name: 'Plank',
        kind: ExerciseKind.time,
        sets: const [PlannedSet.timed(Duration(seconds: 45))],
      ),
    ],
  );

  setUp(() {
    now = DateTime(2026, 12, 21, 18);
    state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  Future<void> open(WidgetTester tester) async {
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
  }

  testWidgets('without a weight the calories ask for it, and pause meanwhile', (tester) async {
    state.profile = const Profile(units: UnitSystem.metric);
    Profile? saved;
    state.onProfileChanged = (p) async => saved = p;
    await open(tester);
    now = now.add(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 250));
    Future<void> settle() => tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byKey(const Key('player.stats')));
    await tester.pump();
    expect(find.text('Aggiungi il peso per stimare le calorie.'), findsOneWidget);
    await tester.tap(find.text('Non ora'));
    await tester.pump();
    await settle();
    expect(find.byKey(const Key('player.kcal')), findsNothing);

    await tester.tap(find.byKey(const Key('player.stats')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('player.addWeight')));
    await tester.pump();
    await settle();
    final weight = find.byKey(const Key('editProfile.weight'));
    expect(tester.widget<TextField>(weight).focusNode!.hasFocus, isTrue);
    await tester.enterText(weight, '80');
    await tester.pump();
    // Ten minutes on the form are not workout time.
    now = now.add(const Duration(minutes: 10));
    await tester.tap(find.byKey(const Key('editProfile.save')));
    await tester.pump();
    await settle();
    expect(saved, const Profile(units: UnitSystem.metric, weightKg: 80));
    expect(find.descendant(of: find.byKey(const Key('player.kcal')), matching: find.text('0')), findsOneWidget);
    expect(find.text('PAUSA'), findsNothing);
  });

  testWidgets('the calories stay as they were left, after closing the app too', (tester) async {
    const profile = Profile(units: UnitSystem.metric, weightKg: 76);
    final kcal = find.byKey(const Key('player.kcal'));
    Future<void> restart() async {
      await tester.pumpWidget(const SizedBox());
      state = await AppState.load(catalog: state.catalog, store: state.store);
      state.profile = profile;
      await open(tester);
    }

    state.profile = profile;
    await open(tester);
    expect(kcal, findsNothing);
    await tester.tap(find.byKey(const Key('player.stats')));
    await tester.pump();
    expect(kcal, findsOneWidget);

    await restart();
    expect(kcal, findsOneWidget);
    await tester.tap(find.byKey(const Key('player.stats')));
    await tester.pump();
    expect(kcal, findsNothing);

    await restart();
    expect(kcal, findsNothing);
  });

  Future<void> wait(WidgetTester tester, int seconds) async {
    now = now.add(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('countdown, rep set with Fatto, rest, then a timed set that ends by itself', (tester) async {
    state.profile = const Profile(units: UnitSystem.metric, weightKg: 76);
    await open(tester);
    expect(find.text('PRONTO'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.byKey(const Key('player.kcal')), findsNothing, reason: 'the side panel starts closed');
    await tester.tap(find.byKey(const Key('player.stats')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.descendant(of: find.byKey(const Key('player.kcal')), matching: find.text('0')), findsOneWidget);

    await wait(tester, 5);
    expect(find.text('VAI'), findsOneWidget);
    expect(find.byKey(const Key('player.done')), findsNothing, reason: 'the tick arrives late');

    // One rep fewer and 2.5 kg more, then Fatto.
    await tester.tap(find.byTooltip('Meno ripetizioni'));
    await tester.tap(find.byTooltip('Più peso'));
    await tester.pump();
    expect(find.text('9'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6)); // the tick arrives late
    await tester.tap(find.byKey(const Key('player.done')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.text('RECUPERO'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget);

    // The rest's ring pulled back by six notches: 30 s more.
    await turnRing(tester, -6);
    await wait(tester, 85);
    expect(find.text('0:05'), findsOneWidget, reason: '+30 s made the rest 1:30');
    await wait(tester, 5);
    expect(find.text('obiettivo 10'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6)); // the tick arrives late
    await tester.tap(find.byKey(const Key('player.done')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));

    // Rest between exercises (1:00), countdown (5 s), plank 45 s.
    await wait(tester, 65);
    expect(find.text('VAI'), findsOneWidget);
    expect(find.text('0:45'), findsWidgets);
    await turnRing(tester, -3);
    expect(find.text('1:00'), findsOneWidget);
    await turnRing(tester, 6);
    expect(find.byKey(const Key('player.time')), findsOneWidget);
    expect(find.text('0:30'), findsWidgets);
    await wait(tester, 30);
    await tester.pumpAndSettle();

    expect(find.text('Fatto!'), findsOneWidget);
    final log = state.sessions.single;
    expect(log.sets.map((s) => s.reps), [9, 10, null]);
    expect(log.sets.first.weightKg, 22.5);
    expect(log.sets[1].weightKg, 22.5, reason: 'the new weight carries to the next set');
    expect(log.sets.last.duration, const Duration(seconds: 30));
    expect(state.lastPerformance('Squat'), hasLength(2));
  });

  group('the ring after Fatto', () {
    final done = find.byKey(const Key('player.done'));
    double ring(WidgetTester tester) => tester.widget<ProgressRing>(find.byType(ProgressRing)).progress;

    testWidgets('fills quickly, then the workout moves on; a double tap counts one set', (tester) async {
      await open(tester);
      await wait(tester, 5);
      expect(ring(tester), 0);
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      expect(find.byTooltip('Fatto'), findsOneWidget);
      expect(find.text('Fatto'), findsNothing);
      await tester.tap(done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(ring(tester), inExclusiveRange(0, 1));
      await tester.tap(done, warnIfMissed: false);
      await tester.tap(find.byKey(const Key('player.next')), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(ring(tester), 1);
      expect(find.text('VAI'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('RECUPERO'), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      // The second set starts from an empty ring.
      await wait(tester, 60);
      expect(find.text('SERIE 2 / 2'), findsOneWidget);
      expect(ring(tester), 0);
    });

    testWidgets('leaving the app while it fills keeps the set', (tester) async {
      await open(tester);
      await wait(tester, 5);
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(done);
      await tester.pump(const Duration(milliseconds: 100));
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.idle();
      final saved = WorkoutEngine.fromJson((state.store as MemoryStore).activeWorkout!);
      expect(saved.performedSets, hasLength(1));
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('RECUPERO'), findsOneWidget);
    });

    testWidgets('with animations off the workout moves on at once', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await open(tester);
      await wait(tester, 5);
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(done);
      await tester.pump();
      expect(find.text('RECUPERO'), findsOneWidget);
    });
  });

  testWidgets('only the first workout says what to do in a set with reps', (tester) async {
    await open(tester);
    await wait(tester, 5);
    expect(find.text('Fai 10 ripetizioni, poi tocca la spunta'), findsOneWidget);
    await tester.tap(find.byTooltip('Meno ripetizioni'));
    await tester.pump();
    expect(find.text('Fai 9 ripetizioni, poi tocca la spunta'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await state.saveSession(SessionLog(
      id: 's', routineIds: const ['r'], title: 'r', startedAt: now, endedAt: now,
      activeTime: const Duration(minutes: 1), plannedExercises: 1, sets: const [],
    ));
    await open(tester);
    await wait(tester, 5);
    expect(find.text('VAI'), findsOneWidget);
    expect(find.textContaining('tocca la spunta'), findsNothing);
  });

  group('the tick arrives late', () {
    final done = find.byKey(const Key('player.done'));
    final next = find.byKey(const Key('player.next'));
    Future<void> later(WidgetTester tester, int ms) async {
      await tester.pump(Duration(milliseconds: ms));
      await tester.pump();
    }

    testWidgets('five seconds after the other buttons, at every set, and nothing moves', (tester) async {
      await open(tester);
      await wait(tester, 5);
      final place = tester.getRect(next);
      await later(tester, 2900);
      expect(done, findsNothing);
      // Fading in, it takes no touches yet.
      await later(tester, 1500);
      expect(done, findsOneWidget);
      await tester.tap(done, warnIfMissed: false);
      await later(tester, 100);
      expect(tester.widget<ProgressRing>(find.byType(ProgressRing)).progress, 0);
      await later(tester, 1000);
      expect(done.hitTestable(), findsOneWidget);
      expect(tester.getRect(next), place);
      // The second set, after a skipped rest, waits again.
      await tester.tap(next);
      await tester.pump();
      await tester.tap(next);
      await tester.pump();
      expect(find.text('SERIE 2 / 2'), findsOneWidget);
      expect(done, findsNothing);
      // Going back to a set doesn't.
      await tester.tap(find.byKey(const Key('player.previous')));
      await tester.pump();
      expect(find.text('SERIE 1 / 2'), findsOneWidget);
      expect(done, findsOneWidget);
    });

    testWidgets('locking the screen does not start the wait again', (tester) async {
      await open(tester);
      await wait(tester, 5);
      await later(tester, 2500);
      await tester.tap(find.byKey(const Key('player.lock')));
      await tester.pump();
      expect(done, findsNothing);
      await later(tester, 3000);
      expect(done.hitTestable(), findsOneWidget);
    });

    testWidgets('not after leaving the app', (tester) async {
      await open(tester);
      await wait(tester, 5);
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump();
      expect(done, findsOneWidget);
    });

    testWidgets('the same wait with animations off, none with a screen reader', (tester) async {
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await open(tester);
      await wait(tester, 5);
      await later(tester, 2900);
      expect(done, findsNothing);
      await later(tester, 2500);
      expect(done.hitTestable(), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      await open(tester);
      await wait(tester, 5);
      await tester.pump();
      expect(done, findsOneWidget);
    });
  });

  testWidgets('three-digit reps stay on one line and the buttons do not move', (tester) async {
    await open(tester);
    await wait(tester, 5);
    final number = find.byKey(const Key('player.reps'));
    final plus = find.byTooltip('Più ripetizioni');
    final minus = find.byTooltip('Meno ripetizioni');
    final lineHeight = tester.getSize(number).height;
    final buttons = (tester.getRect(minus), tester.getRect(plus));

    for (var i = 10; i < 104; i++) {
      await tester.tap(plus);
    }
    await tester.pump();
    expect(tester.widget<Text>(number).data, '104');
    expect(tester.getSize(number).height, lineHeight);
    expect(tester.getRect(number).width, lessThanOrEqualTo(110));
    expect((tester.getRect(minus), tester.getRect(plus)), buttons);
  });

  testWidgets('reps and weight are typed with a tap on the number, or run with + held down', (tester) async {
    await open(tester);
    await wait(tester, 5);
    Future<void> type(String key, String typed) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(find.byKey(const Key('number.typed')), typed);
      await tester.tap(find.byKey(const Key('number.typedOk')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 1));
    }

    String weight() => tester.widget<Text>(find.byKey(const Key('player.weight'))).textSpan!.toPlainText();
    await type('player.reps', '200');
    await type('player.weight', '150');
    expect(tester.widget<Text>(find.byKey(const Key('player.reps'))).data, '200');
    expect(weight(), '150 kg');

    final finger = await tester.startGesture(tester.getCenter(find.byTooltip('Più peso')));
    await tester.pump(const Duration(milliseconds: 510));
    await tester.pump(const Duration(milliseconds: 90));
    await finger.up();
    await tester.pump();
    expect(weight(), '155 kg');
    final saved = (state.store as MemoryStore).activeWorkout!;
    expect('$saved', contains('155'), reason: 'saved when the finger is up');
  });

  testWidgets('pause holds the timer; stop can discard the session', (tester) async {
    await open(tester);
    final store = state.store as MemoryStore;
    expect(store.activeWorkout, isNotNull, reason: 'the session is saved as soon as it starts');
    await tester.tap(find.byKey(const Key('player.main')));
    await tester.pump();
    expect(find.text('IN PAUSA'), findsOneWidget);
    expect(store.activeWorkout!['paused_at'], isNotNull);
    await wait(tester, 30);
    expect(find.text('5'), findsOneWidget);

    await tester.tap(find.byKey(const Key('player.stop')));
    // The paused ring never stops breathing, so no pumpAndSettle here.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Terminare l\'allenamento?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.discard')));
    await tester.pumpAndSettle();
    expect(state.sessions, isEmpty);
    expect(find.byType(PlayerScreen), findsNothing);
    expect(store.activeWorkout, isNull, reason: 'a discarded session is not offered again');
  });

  testWidgets('a session saved when the app closed opens paused where it was', (tester) async {
    final saved = WorkoutEngine(routines: [routine], now: now);
    saved.tick(now.add(const Duration(seconds: 5)));
    saved.done(now.add(const Duration(seconds: 30)));
    final json = saved.toJson(now.add(const Duration(seconds: 40)));
    now = now.add(const Duration(hours: 2));

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: PlayerScreen(
          routines: const [],
          restored: WorkoutEngine.fromJson(json),
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => now,
        ),
      ),
    ));
    expect(find.text('IN PAUSA'), findsOneWidget);
    expect(find.text('0:50'), findsOneWidget, reason: '10 s of the 60 s rest had passed');
    await tester.tap(find.byKey(const Key('player.main')));
    await wait(tester, 50);
    expect(find.text('obiettivo 10'), findsOneWidget);
  });

  testWidgets('the lock blocks touches except the main button, and a long hold unlocks', (tester) async {
    await open(tester);
    await wait(tester, 5);
    await tester.tap(find.byKey(const Key('player.lock')));
    await tester.pump();
    expect(find.text('Tieni premuto per sbloccare'), findsOneWidget);

    // The +/- buttons are ignored while locked.
    await tester.tap(find.byTooltip('Meno ripetizioni').first, warnIfMissed: false);
    await tester.pump();
    expect(find.text('9'), findsNothing);

    // A short touch does not unlock.
    await tester.tap(find.byKey(const Key('player.unlock')));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('player.unlock')), findsOneWidget);

    // The main button still works.
    await tester.pump(const Duration(seconds: 6)); // the tick arrives late
    await tester.tap(find.byKey(const Key('player.done')).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.text('RECUPERO'), findsOneWidget);

    // Holding for 0.7 s unlocks.
    final hold = await tester.startGesture(tester.getCenter(find.byKey(const Key('player.unlock'))));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await hold.up();
    await tester.pump();
    expect(find.byKey(const Key('player.unlock')), findsNothing);
  });
}
