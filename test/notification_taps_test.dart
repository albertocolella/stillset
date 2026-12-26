import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/l10n/app_localizations_it.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/notification_taps.dart';
import 'package:stillset/workout/reminders.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';
import 'package:stillset/workout/workout_taps.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

/// Remembers what the phone would show.
class RecordingAlerts extends SilentRestAlerts {
  List<UpcomingAlert> scheduled = const [];
  OngoingWorkout? ongoing;
  bool finished = false;
  void Function(WorkoutTap tap)? onTap;

  @override
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n) async => scheduled = alerts;
  @override
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n) async => ongoing = workout;
  @override
  Future<void> cancelOngoing() async => ongoing = null;
  @override
  Future<void> cancelAll() async {
    scheduled = const [];
    ongoing = null;
    finished = false;
  }

  @override
  Future<void> showFinished(AppLocalizations l10n) async {
    await cancelAll();
    finished = true;
  }

  @override
  void listen(void Function(WorkoutTap tap) onTap) => this.onTap = onTap;
  @override
  void stopListening(void Function(WorkoutTap tap) onTap) {
    if (this.onTap == onTap) this.onTap = null;
  }

  /// The tap on [action] of the notification on screen.
  WorkoutTap tap(WorkoutAction action) {
    expect(ongoing!.actions, contains(action));
    return WorkoutTap(action, ongoing!.stepKey);
  }
}

class StartingReminders extends NoReminders {
  StartingReminders(this.day);
  DateTime? day;
  @override
  Future<DateTime?> takeStart() async => day;
}

void main() {
  final t0 = DateTime(2026, 12, 23, 18);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));
  final it = AppLocalizationsIt();

  /// Two sets of push-ups with 60 s of rest, then a 40 s plank.
  final routine = Routine(
    id: 'core',
    name: 'Core',
    readyCountdown: Duration.zero,
    restBetweenExercises: const Duration(seconds: 90),
    exercises: [
      RoutineExercise(
        exerciseId: 'Pushups',
        name: 'Pushups',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10), PlannedSet.reps(10)],
        restBetweenSets: const Duration(seconds: 60),
      ),
      RoutineExercise(
        exerciseId: 'Plank',
        name: 'Plank',
        kind: ExerciseKind.time,
        sets: const [PlannedSet.timed(Duration(seconds: 40))],
      ),
    ],
  );
  WorkoutEngine engine() => WorkoutEngine(routines: [routine], now: t0);

  group('buttons', () {
    test('each moment has its own', () {
      List<WorkoutAction> buttons(WorkoutEngine e, DateTime now) => ongoingWorkout(e, now, it, (e) => e.name).actions;
      final e = engine();
      expect(buttons(e, t0), [WorkoutAction.done]);
      e.done(at(20));
      expect(buttons(e, at(20)), [WorkoutAction.pause, WorkoutAction.skip]);
      e.pause(at(30));
      expect(buttons(e, at(30)), [WorkoutAction.resume]);
      e
        ..resume(at(30))
        ..next(at(30))
        ..done(at(40))
        ..next(at(41));
      expect(buttons(e, at(41)), [WorkoutAction.pause], reason: 'a timed set');
      expect(actionLabel(WorkoutAction.done, it), 'Fatto');
    });

    test('a scheduled alert carries those of the step it announces', () {
      final e = engine()..done(at(20));
      final set2 = e.upcomingAlerts(at(20)).single;
      expect(alertActions(set2), [WorkoutAction.done]);
      WorkoutTap(alertActions(set2).single, set2.stepKey!).apply(e, at(100));
      expect(e.performedSets, hasLength(2));
    });

    test('the alert of a "Pronto" is about the set after it', () {
      final e = WorkoutEngine(
        routines: [routine.copyWith(readyCountdown: const Duration(seconds: 5))],
        now: t0,
        firstReady: Duration.zero,
      )
        ..done(at(10))
        ..next(at(10))
        ..done(at(20));
      final plank = e.upcomingAlerts(at(20)).first;
      expect((plank.at, plank.lasts), (at(110), const Duration(seconds: 45)));
      expect(plank.stepKey, e.stepKey(e.stepIndex + 2));
    });

    test('a second tap on "Fatto" or a late "Salta" does not skip the next set', () {
      final e = engine();
      final done = WorkoutTap(WorkoutAction.done, e.stepKey(0));
      done.apply(e, at(20));
      done.apply(e, at(21));
      expect(e.stepIndex, 1);
      final skip = WorkoutTap(WorkoutAction.skip, e.stepKey(1));
      skip.apply(e, at(81));
      expect((e.stepIndex, e.performedSets.length), (2, 1), reason: 'the rest had just ended');
    });

    test('one of an earlier workout does nothing', () {
      final old = WorkoutEngine(routines: [routine], now: at(-3600));
      final e = engine();
      WorkoutTap(WorkoutAction.done, old.stepKey(0)).apply(e, at(5));
      expect(e.stepIndex, 0);
    });
  });

  group('with the app closed', () {
    late MemoryStore store;
    late RecordingAlerts alerts;
    setUp(() {
      store = MemoryStore();
      alerts = RecordingAlerts();
    });
    void close(WorkoutEngine e, DateTime now) => store.activeWorkout = {
          ...e.toJson(now),
          ...notificationWords(it, {'Pushups': 'Piegamenti'}),
        };
    Future<void> tap(WorkoutTap tap, DateTime now) => tapWithoutApp(tap, store: store, alerts: alerts, now: now);

    test('a pause stops timer and alerts, "Riprendi" goes on from there', () async {
      final e = engine()..done(at(20));
      close(e, at(20));
      await tap(WorkoutTap(WorkoutAction.pause, e.stepKey(1)), at(35));
      expect(alerts.scheduled, isEmpty);
      expect(alerts.ongoing!.body, 'In pausa · Poi: Piegamenti · serie 2');
      expect(alerts.ongoing!.countdownTo, isNull);

      await tap(alerts.tap(WorkoutAction.resume), at(135));
      expect(alerts.ongoing!.countdownTo, at(180), reason: '45 s were left');
      expect(alerts.scheduled.single.at, at(180));
      expect(alerts.scheduled.single.exerciseName, 'Piegamenti');
    });

    test('"Salta" and "Fatto" move on and are saved', () async {
      final e = engine()..done(at(20));
      close(e, at(20));
      await tap(WorkoutTap(WorkoutAction.skip, e.stepKey(1)), at(30));
      expect(alerts.scheduled, isEmpty, reason: 'a set with reps waits');
      await tap(alerts.tap(WorkoutAction.done), at(50));
      expect(alerts.ongoing!.title, 'Recupero');
      // The plank starts after 90 s, and its end ends the workout.
      expect([for (final a in alerts.scheduled) a.at], [at(140), at(180)]);
      expect(WorkoutEngine.fromJson(store.activeWorkout!).performedSets, hasLength(2));
    });

    test('a button on a notification left behind only brings it up to date', () async {
      final e = engine()..done(at(20));
      close(e, at(20));
      await tap(WorkoutTap(WorkoutAction.skip, e.stepKey(1)), at(200));
      expect(alerts.ongoing!.title, 'Piegamenti');
      expect(alerts.ongoing!.actions, [WorkoutAction.done]);
    });

    test('the last "Fatto" says it is over and keeps the workout', () async {
      final e = WorkoutEngine(routines: [routine.copyWith(exercises: [routine.exercises.first])], now: t0)
        ..done(at(20))
        ..next(at(30));
      close(e, at(30));
      await tap(WorkoutTap(WorkoutAction.done, e.stepKey(2)), at(50));
      expect(alerts.finished, isTrue);
      expect(alerts.ongoing, isNull);
      expect(WorkoutEngine.fromJson(store.activeWorkout!, running: true).finishedAt, at(50));
    });

    test('with no workout left the notifications go away', () async {
      alerts.ongoing = ongoingWorkout(engine(), t0, it, (e) => e.name);
      await tap(alerts.tap(WorkoutAction.done), at(5));
      expect(alerts.ongoing, isNull);
    });
  });

  group('screens', () {
    late DateTime now;
    late MemoryStore store;
    late AppState state;
    late RecordingAlerts alerts;
    setUp(() {
      now = t0;
      store = MemoryStore();
      state = AppState(catalog: ExerciseCatalog(const []), store: store);
      alerts = RecordingAlerts();
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(1080, 2340);
      view.devicePixelRatio = 3;
    });

    Widget app(Widget home) => AppScope(
          state: state,
          child: MaterialApp(
            locale: testLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildStillsetTheme(),
            home: home,
          ),
        );

    Future<void> open(WidgetTester tester, {WorkoutReminders reminders = const NoReminders()}) async {
      await tester.pumpWidget(app(HomeShell(
        profile: const Profile(name: 'Ada', sex: Sex.female, units: UnitSystem.metric, heightCm: 168, weightKg: 60),
        onProfileChanged: (_) {},
        language: AppLanguage.italian,
        onLanguageChanged: (_) {},
        clock: () => now,
        reminders: reminders,
        alerts: alerts,
      )));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    void sendTo(WidgetTester tester, List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);

    testWidgets('the workout screen obeys the buttons while in the background', (tester) async {
      await tester.pumpWidget(app(PlayerScreen(
        routines: [routine],
        units: UnitSystem.metric,
        alerts: alerts,
        clock: () => now,
      )));
      await tester.pump(const Duration(milliseconds: 250));
      sendTo(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
      expect(alerts.ongoing!.actions, [WorkoutAction.done]);

      now = at(20);
      alerts.onTap!(alerts.tap(WorkoutAction.done));
      expect(alerts.ongoing!.countdownTo, at(80));
      expect(alerts.scheduled.single.at, at(80));

      now = at(30);
      alerts.onTap!(alerts.tap(WorkoutAction.pause));
      expect(alerts.scheduled, isEmpty);
      now = at(100);
      alerts.onTap!(alerts.tap(WorkoutAction.resume));
      expect(alerts.scheduled.single.at, at(150));

      sendTo(tester, [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
      await tester.pump(const Duration(milliseconds: 250));
      expect(alerts.ongoing, isNull);
      expect(find.text('0:50'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(alerts.onTap, isNull);
    });

    group('with "I tuoi dati" open from the workout', () {
      const hide = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
      const show = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];
      final form = find.byKey(const Key('editProfile.weight'));

      Future<void> settle(WidgetTester tester) async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      /// In the rest after the first set, with 50 s left, then the app hidden.
      Future<void> openForm(WidgetTester tester) async {
        state.profile = const Profile(units: UnitSystem.metric);
        await tester.pumpWidget(app(const Scaffold()));
        tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute<void>(
          builder: (_) => PlayerScreen(routines: [routine], units: UnitSystem.metric, alerts: alerts, clock: () => now),
        ));
        await settle(tester);
        now = at(20);
        await tester.pump(const Duration(seconds: 6)); // the tick arrives late
        await tester.tap(find.byKey(const Key('player.done')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 650));
        now = at(30);
        await tester.tap(find.byKey(const Key('player.stats')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('player.addWeight')));
        await settle(tester);
        await tester.enterText(form, '80');
        now = at(100);
        sendTo(tester, hide);
        expect(alerts.scheduled, isEmpty, reason: 'paused by the question');
        expect(alerts.ongoing!.actions, [WorkoutAction.resume]);
      }

      Future<void> save(WidgetTester tester) async {
        await tester.pump();
        await tester.tap(find.byKey(const Key('editProfile.save')));
        await settle(tester);
        expect(state.profile!.weightKg, 80);
        expect(find.byKey(const Key('player.kcal')), findsOneWidget);
        await tester.tap(find.byKey(const Key('player.stats')));
        await tester.pump();
      }

      testWidgets('"Riprendi" goes on, and saving changes nothing', (tester) async {
        await openForm(tester);
        alerts.onTap!(alerts.tap(WorkoutAction.resume));
        expect(alerts.scheduled.single.at, at(150));
        now = at(115);
        sendTo(tester, show);
        await tester.pump();
        expect(form, findsOneWidget);
        await save(tester);
        expect(find.text('0:35'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('a pause from the notification outlives the form', (tester) async {
        await openForm(tester);
        alerts.onTap!(alerts.tap(WorkoutAction.resume));
        now = at(115);
        alerts.onTap!(alerts.tap(WorkoutAction.pause));
        now = at(200);
        sendTo(tester, show);
        await save(tester);
        now = at(300);
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('0:35'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('without taps, saving goes on from where it was', (tester) async {
        await openForm(tester);
        sendTo(tester, show);
        await save(tester);
        expect(find.text('0:50'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('the workout can end meanwhile, and shows its summary', (tester) async {
        await openForm(tester);
        alerts.onTap!(alerts.tap(WorkoutAction.resume));
        alerts.onTap!(alerts.tap(WorkoutAction.skip));
        now = at(120);
        alerts.onTap!(alerts.tap(WorkoutAction.done));
        alerts.onTap!(alerts.tap(WorkoutAction.skip));
        now = at(170);
        sendTo(tester, show);
        await settle(tester);
        await settle(tester);
        expect(form, findsNothing);
        expect(find.byType(WorkoutSummaryScreen), findsOneWidget);
        expect(find.byType(PlayerScreen, skipOffstage: false), findsNothing);
        expect(state.sessions.single.sets, hasLength(3));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    });

    testWidgets('opened again, the app joins a workout driven from its notification', (tester) async {
      final e = engine()..done(at(20));
      store.activeWorkout = e.toJson(at(20));
      await tapWithoutApp(WorkoutTap(WorkoutAction.pause, e.stepKey(1)), store: store, alerts: alerts, now: at(30));
      await tapWithoutApp(alerts.tap(WorkoutAction.resume), store: store, alerts: alerts, now: at(40));
      state.pendingWorkout = store.activeWorkout;
      now = at(60);
      await open(tester);
      expect(find.byKey(const Key('resume.dialog')), findsNothing);
      expect(find.text('0:30'), findsOneWidget);
      expect(alerts.ongoing, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a set left waiting for long is asked about', (tester) async {
      final e = engine()..done(at(20));
      store.activeWorkout = e.toJson(at(20));
      await tapWithoutApp(WorkoutTap(WorkoutAction.skip, e.stepKey(1)), store: store, alerts: alerts, now: at(30));
      state.pendingWorkout = store.activeWorkout;
      now = at(3600);
      await open(tester);
      expect(find.byKey(const Key('resume.dialog')), findsOneWidget);
    });

    testWidgets('one ended from its notification is saved when it ended', (tester) async {
      final e = engine()
        ..done(at(20))
        ..next(at(30))
        ..done(at(50));
      store.activeWorkout = e.toJson(at(50));
      await tapWithoutApp(WorkoutTap(WorkoutAction.skip, e.stepKey(3)), store: store, alerts: alerts, now: at(60));
      state.pendingWorkout = store.activeWorkout;
      now = at(3600);
      await open(tester);
      expect(find.byKey(const Key('resume.dialog')), findsNothing);
      expect(state.sessions.single.endedAt, at(100));
      expect(state.sessions.single.sets, hasLength(3));
      expect(find.byType(WorkoutSummaryScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('"Inizia" on the reminder starts the workout of the day', (tester) async {
      await state.saveRoutine(routine);
      await state.assignDay(t0, const DayPlan(routineIds: ['core']), everyWeek: true);
      await open(tester, reminders: StartingReminders(DateTime(2026, 12, 23)));
      expect(find.byType(PlayerScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Inizia" on a reminder of yesterday only opens the app', (tester) async {
      await state.saveRoutine(routine);
      await state.assignDay(t0, const DayPlan(routineIds: ['core']), everyWeek: true);
      await open(tester, reminders: StartingReminders(DateTime(2026, 12, 22)));
      expect(find.byType(PlayerScreen), findsNothing);
      expect(find.byType(HomeShell), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('a tap reaches the workout screen, or tells there is none', (tester) async {
    await tester.runAsync(() async {
      const tap = WorkoutTap(WorkoutAction.pause, '1/2');
      expect(await sendToWorkoutScreen(tap), isFalse);
      final heard = <WorkoutTap>[];
      final listener = WorkoutTapListener(heard.add);
      expect(await sendToWorkoutScreen(tap), isTrue);
      expect((heard.single.action, heard.single.stepKey), (WorkoutAction.pause, '1/2'));
      listener.close();
      expect(await sendToWorkoutScreen(tap), isFalse);
    });
  });
}
