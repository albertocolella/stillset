import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/history/history_stats.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/hold_button.dart';
import 'package:stillset/workout/reminders.dart';
import 'package:stillset/workout/resume.dart';

import 'history_stats_test.dart' show session;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';
import 'week_helpers.dart';

void main() {
  // January 2027: Monday the 11th to Friday the 15th, one routine a day.
  DateTime jan(int day, [int hour = 0]) => DateTime(2027, 1, day, hour);
  const names = ['Petto', 'Schiena', 'Gambe', 'Spalle', 'Braccia'];
  final plan = WeekPlan(weekdays: {
    for (final (i, n) in names.indexed) i + 1: DayPlan(routineIds: [n], reminder: 18 * 60),
  });
  (String, int)? left(DateTime day, WeekPlan plan, List<DateTime> trained) =>
      switch (leftBehind(day, plan: plan, sessions: [for (final d in trained) session(d)])) {
        final m? => (m.plan.routineIds.single, m.date.day),
        null => null,
      };

  group('the plan', () {
    test('a pause starts today, lasts until it is taken away and leaves the plan alone', () {
      final paused = plan.pause(jan(12, 20));
      expect(paused.dueOn(jan(11)).routineIds, ['Petto']);
      expect(paused.dueOn(jan(12)).isRest, isTrue);
      expect(paused.dueOn(DateTime(2027, 6, 1)).isRest, isTrue);
      expect(paused.forDate(jan(13)).routineIds, ['Gambe']);

      final back = paused.endPause(jan(20, 9));
      expect(back.pauses, [Pause(from: jan(12), back: jan(20))]);
      expect(back.dueOn(jan(19)).isRest, isTrue);
      expect(back.dueOn(jan(20)).routineIds, ['Gambe']);
      expect(back.endPause(jan(25)).pauses, back.pauses, reason: 'already over');
      expect(paused.endPause(jan(12, 21)).pauses, isEmpty, reason: 'changed their mind');
    });

    test('it is saved, and survives the other changes to the plan', () {
      final paused = plan
          .pause(jan(5))
          .endPause(jan(8))
          .pause(jan(12))
          .setDate(jan(19), DayPlan.rest)
          .clearDate(jan(19))
          .setWeekday(6, const DayPlan(routineIds: ['x']))
          .without('x');
      expect(WeekPlan.fromJson(paused.toJson()).pauses, [
        Pause(from: jan(5), back: jan(8)),
        Pause(from: jan(12)),
      ]);
      expect(WeekPlan.fromJson(plan.toJson()).pauses, isEmpty);
    });

    test('paused workouts are not counted as planned, those done all the same are', () {
      final paused = plan.pause(jan(12));
      expect(HistoryStats([session(jan(11, 18))], plan: paused).week(jan(12)).planned, 1);
      expect(HistoryStats([session(jan(11, 18)), session(jan(12, 8))], plan: paused).week(jan(12)).planned, 2);
    });

    test('a pause suspends the weeks in a row, without adding any', () {
      int streak(WeekPlan plan, DateTime now, [List<DateTime> more = const []]) =>
          HistoryStats([for (final d in [jan(5, 18), jan(12, 18), ...more]) session(d)], plan: plan).currentStreak(now);
      final paused = plan.pause(jan(17));
      final back = paused.endPause(DateTime(2027, 2, 2));

      expect(streak(paused, jan(20)), 2, reason: 'during the pause');
      expect(streak(paused, DateTime(2027, 4, 20)), 2, reason: 'however long');
      expect(streak(paused, jan(26), [jan(19, 8)]), 3, reason: 'a workout during the pause counts');
      expect(streak(back, DateTime(2027, 2, 3)), 2, reason: 'just back');
      expect(streak(back, DateTime(2027, 2, 3), [DateTime(2027, 2, 3, 8)]), 3);
      expect(streak(back, DateTime(2027, 2, 16)), 0, reason: 'the weeks after it count as always');
      expect(streak(plan, jan(26)), 0, reason: 'without a pause nothing changes');
    });

    test('no reminders during a pause', () {
      List<PlannedReminder> next(WeekPlan plan) =>
          upcomingReminders(plan: plan, sessions: const [], routineName: (id) => id, now: jan(12, 10));
      expect(next(plan), isNotEmpty);
      expect(next(plan.pause(jan(12))), isEmpty);
    });
  });

  group('the workout left behind', () {
    test('is the first one due after the last one done, however long ago', () {
      expect(left(jan(13), plan, [jan(11, 18)]), ('Schiena', 12));
      expect(left(jan(28), plan, [jan(12, 18)]), ('Gambe', 13));
      expect(left(jan(18), plan, [jan(15, 18)]), isNull, reason: 'only a weekend in between');
    });

    test('comes back after a pause, also for someone who never trained', () {
      final paused = plan.pause(jan(12));
      expect(left(jan(14), paused, [jan(11, 18)]), isNull, reason: 'still paused');
      final back = paused.endPause(jan(18));
      expect(left(jan(18), back, [jan(11, 18)]), ('Schiena', 12));
      expect(left(jan(18), back, const []), ('Schiena', 12));
    });

    test('nothing: never trained, trained today, up to date, the same as today', () {
      expect(left(jan(14), plan, const []), isNull);
      expect(left(jan(14), plan, [jan(11, 18), jan(14, 8)]), isNull);
      expect(left(jan(14), plan, [jan(13, 18)]), isNull);
      expect(left(jan(19), plan, [jan(11, 18)]), isNull, reason: 'Schiena was left behind and is due today');
    });
  });

  group('the Settimana tab', () {
    late AppState state;

    setUp(() async {
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(1080, 3400);
      view.devicePixelRatio = 3;
      const plank = Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']);
      state = AppState(catalog: ExerciseCatalog(const [plank]), store: MemoryStore());
      for (final (i, n) in names.indexed) {
        await state.saveRoutine(Routine(id: n, name: n, exercises: [RoutineExercise.fromExercise(plank)]));
        await state.assignDay(jan(11 + i), DayPlan(routineIds: [n]), everyWeek: true);
      }
    });

    var paused = 0;

    Future<void> open(WidgetTester tester, DateTime now, {bool profile = false}) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(
            body: profile
                ? ProfileScreen(
                    profile: const Profile(units: UnitSystem.metric),
                    onProfileChanged: (_) {},
                    language: AppLanguage.italian,
                    onLanguageChanged: (_) {},
                    clock: () => now,
                    onPaused: () => paused++,
                  )
                : WeekScreen(units: UnitSystem.metric, today: now),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      if (!profile) return;
      final button = find.byKey(const Key('profile.pause'), skipOffstage: false);
      if (button.evaluate().isEmpty) return;
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    Future<TestGesture> press(WidgetTester tester, String key) async {
      final button = find.descendant(of: find.byKey(Key(key)), matching: find.byType(HoldButton));
      final finger = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      return finger;
    }

    testWidgets('a pause is held to start and held to end', (tester) async {
      await state.saveSession(session(jan(11, 18)));
      await open(tester, jan(12, 18), profile: true);

      // Let go too early: nothing, but there is another way.
      final short = await press(tester, 'profile.pause');
      await tester.pump(const Duration(seconds: 2));
      await short.up();
      await tester.pumpAndSettle();
      expect(state.weekPlan.pauses, isEmpty);
      expect(find.byKey(const Key('hold.otherWay')), findsOneWidget);

      // A finger that moves a little does not lose the press.
      final long = await press(tester, 'profile.pause');
      await long.moveBy(const Offset(30, 5));
      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pumpAndSettle();
      await long.up();
      expect(state.weekPlan.pauses, [Pause(from: jan(12))]);
      expect(paused, 1, reason: 'to Settimana, that says it');
      expect(find.byKey(const Key('profile.pause')), findsNothing);
      await open(tester, jan(12, 18));
      expect(find.text('In pausa'), findsNWidgets(2), reason: 'in the card and in the ring');
      expect(find.byKey(const Key('week.start')), findsNothing);
      await pickDay(tester, 4);
      expect(find.text('in pausa'), findsOneWidget);

      await open(tester, jan(20, 18));
      final end = await press(tester, 'week.endPause');
      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pumpAndSettle();
      await end.up();
      expect(state.weekPlan.pauses, [Pause(from: jan(12), back: jan(20))]);
      expect(find.byKey(const Key('week.start')), findsOneWidget);

      expect(find.text('Oggi, al posto di Gambe'), findsOneWidget);
      await tap(tester, 'week.resumeOther');
      expect(find.text('Oggi fai Schiena di martedì'), findsOneWidget);
      expect(find.text('Oggi, al posto di Gambe'), findsOneWidget);
      await tap(tester, 'week.resumeOther');
      expect(state.weekPlan.forDate(jan(20)).routineIds, ['Gambe'], reason: 'today has its own back');
      expect(find.text('Riprendi Schiena di martedì?'), findsOneWidget);
      await tap(tester, 'week.resumeOther');
      expect(find.text('Oggi fai Schiena di martedì'), findsOneWidget);
      expect(find.text('solo questa settimana'), findsNothing, reason: 'the card already says it');
      expect(state.weekPlan.forDate(jan(20)).routineIds, ['Schiena']);
      expect(state.weekPlan.forDate(jan(21)).routineIds, ['Spalle'], reason: 'the rest does not move');
      expect(state.weekPlan.forDate(jan(27)).routineIds, ['Gambe']);
    });

    testWidgets('scrolling the page from the button does not count as holding it', (tester) async {
      await open(tester, jan(12, 18), profile: true);
      final finger = await press(tester, 'profile.pause');
      await finger.moveBy(const Offset(0, -40));
      await tester.pump(const Duration(seconds: 4));
      await finger.up();
      await tester.pumpAndSettle();
      expect(state.weekPlan.pauses, isEmpty);
      expect(find.byKey(const Key('hold.otherWay')), findsNothing);
    });

    testWidgets('on a rest day too the workout left behind is offered', (tester) async {
      await state.saveSession(session(jan(14, 18)));
      await open(tester, jan(16, 9));
      expect(find.text('Riprendi Braccia di venerdì?'), findsOneWidget);
      await tap(tester, 'week.resumeOther');
      expect(find.byKey(const Key('week.start')), findsOneWidget);
      await tap(tester, 'week.resumeOther');
      expect(find.byKey(const Key('week.start')), findsNothing);
      expect(find.text('Riprendi Braccia di venerdì?'), findsOneWidget);
    });

    testWidgets('a screen reader confirms instead of holding', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, jan(12, 18), profile: true);
      tester.semantics.performAction(find.semantics.byLabel('Metti in pausa gli allenamenti'), SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(state.weekPlan.pauses, isEmpty);
      await tap(tester, 'hold.confirm');
      expect(state.weekPlan.pauses, [Pause(from: jan(12))]);
      semantics.dispose();
    });

    testWidgets('without a weekly plan there is nothing to pause', (tester) async {
      for (final n in names) {
        await state.deleteRoutine(n);
      }
      await open(tester, jan(12, 18), profile: true);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byKey(const Key('profile.pause')), findsNothing);
    });
  });
}
