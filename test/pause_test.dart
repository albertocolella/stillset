import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/history/history_stats.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/reminders.dart';
import 'package:stillset/workout/resume.dart';

import 'history_stats_test.dart' show session;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  // January 2027: Monday the 11th to Friday the 15th, one routine a day.
  DateTime jan(int day, [int hour = 0]) => DateTime(2027, 1, day, hour);
  const names = ['Petto', 'Schiena', 'Gambe', 'Spalle', 'Braccia'];
  final plan = WeekPlan(weekdays: {
    for (final (i, n) in names.indexed) i + 1: DayPlan(routineIds: [n], reminder: 18 * 60),
  });
  List<(String, int)> missed(Resume? r) => [for (final m in r!.missed) (m.plan.routineIds.single, m.date.day)];

  group('the plan', () {
    test('a pause starts tomorrow, lasts a week at most and leaves the plan alone', () {
      final paused = plan.pauseUntil(jan(18), now: jan(12, 20));
      expect(paused.dueOn(jan(12)).routineIds, ['Schiena'], reason: 'tonight stays');
      expect(paused.dueOn(jan(13)).isRest, isTrue);
      expect(paused.forDate(jan(13)).routineIds, ['Gambe']);
      expect(paused.dueOn(jan(18)).routineIds, ['Petto']);
      expect(() => plan.pauseUntil(jan(13), now: jan(12)), throwsRangeError);
      expect(plan.pauseUntil(jan(20), now: jan(12)).pauseOn(jan(19)), isNotNull);
      expect(() => plan.pauseUntil(jan(21), now: jan(12)), throwsRangeError);
    });

    test('it can be ended early, or called off before it starts', () {
      final paused = plan.pauseUntil(jan(18), now: jan(12));
      expect(paused.endPause(jan(12)).pauses, isEmpty);
      expect(paused.endPause(jan(13)).pauses, isEmpty);
      expect(paused.endPause(jan(15)).pauses, [Pause(from: jan(13), back: jan(15))]);
      expect(paused.endPause(jan(20)).pauses, paused.pauses, reason: 'already over');
    });

    test('it is saved, and survives the other changes to the plan', () {
      final paused = plan
          .pauseUntil(jan(18), now: jan(12))
          .resumed(jan(11, 9))
          .setDate(jan(19), DayPlan.rest)
          .clearDate(jan(19))
          .setWeekday(6, const DayPlan(routineIds: ['x']))
          .without('x');
      final read = WeekPlan.fromJson(paused.toJson());
      expect(read.pauses, [Pause(from: jan(13), back: jan(18))]);
      expect(read.resumedOn, jan(11));
      expect(WeekPlan.fromJson(plan.toJson()).pauses, isEmpty);
    });

    test('paused workouts are not counted as planned', () {
      final stats = HistoryStats([session(jan(12, 18))], plan: plan.pauseUntil(jan(18), now: jan(12)));
      expect(stats.week(jan(12)).planned, 2);
    });

    test('a pause suspends the weeks in a row, without adding any', () {
      // Trained in the weeks of the 4th and the 11th; the 18th and the 25th
      // are paused, one pause after the other.
      final sessions = [session(jan(5, 18)), session(jan(12, 18))];
      final once = plan.pauseUntil(jan(25), now: jan(17));
      final twice = once.pauseUntil(DateTime(2027, 2, 2), now: jan(25));
      int streak(WeekPlan plan, DateTime now, [List<DateTime> more = const []]) =>
          HistoryStats([...sessions, for (final d in more) session(d)], plan: plan).currentStreak(now);

      expect(streak(once, jan(20)), 2, reason: 'during the pause');
      expect(streak(once, jan(26)), 2, reason: 'just back');
      expect(streak(once, jan(26), [jan(26, 8)]), 3);
      expect(streak(once, jan(26), [jan(19, 8), jan(26, 8)]), 4, reason: 'a workout during the pause counts');
      expect(streak(twice, DateTime(2027, 2, 3), [DateTime(2027, 2, 3, 8)]), 3);
      expect(streak(plan, jan(26)), 0, reason: 'without a pause nothing changes');
      expect(streak(once, DateTime(2027, 2, 9)), 0, reason: 'nor in the weeks after it');
    });
  });

  group('where to start again', () {
    test('after a pause it asks, with what was missed', () {
      final sessions = [session(jan(12, 18))];
      final paused = plan.pauseUntil(jan(18), now: jan(12));
      expect(resumeOn(jan(14), plan: paused, sessions: sessions), isNull, reason: 'still paused');
      final back = resumeOn(jan(18, 9), plan: paused, sessions: sessions);
      expect(back!.asks, isTrue);
      expect(missed(back), [('Gambe', 13), ('Spalle', 14), ('Braccia', 15)]);
    });

    test('a pause of one workout asks too, also for someone who never trained', () {
      final paused = plan.pauseUntil(jan(14), now: jan(12));
      expect(resumeOn(jan(14), plan: paused, sessions: [session(jan(12, 18))])!.asks, isTrue);
      expect(missed(resumeOn(jan(14), plan: paused, sessions: const [])), [('Gambe', 13)]);
    });

    test('one missed day is only offered, two are asked about', () {
      final one = resumeOn(jan(13), plan: plan, sessions: [session(jan(11, 18))]);
      expect(one!.asks, isFalse);
      expect(missed(one), [('Schiena', 12)]);
      expect(resumeOn(jan(14), plan: plan, sessions: [session(jan(11, 18))])!.asks, isTrue);
    });

    test('after weeks away each routine is there once, on its last day', () {
      final r = resumeOn(jan(28), plan: plan, sessions: [session(jan(12, 18))]);
      expect(missed(r), [('Braccia', 22), ('Petto', 25), ('Schiena', 26), ('Gambe', 27)]);
    });

    test('nothing to offer: never trained, trained today, answered, up to date, same routine', () {
      expect(resumeOn(jan(14), plan: plan, sessions: const []), isNull);
      expect(resumeOn(jan(14), plan: plan, sessions: [session(jan(11, 18)), session(jan(14, 8))]), isNull);
      expect(resumeOn(jan(14), plan: plan.resumed(jan(14)), sessions: [session(jan(11, 18))]), isNull);
      expect(resumeOn(jan(14), plan: plan, sessions: [session(jan(13, 18))]), isNull);
      final same = WeekPlan(weekdays: {for (var d = 1; d <= 7; d++) d: const DayPlan(routineIds: ['a'])});
      expect(resumeOn(jan(14), plan: same, sessions: [session(jan(11, 18))]), isNull);
    });
  });

  test('no reminders during a pause, and the day training starts again has its own', () {
    final reminders = upcomingReminders(
      plan: plan.pauseUntil(jan(20), now: jan(12)),
      sessions: [session(jan(12, 9))],
      routineName: (id) => id,
      now: jan(12, 10),
    );
    expect(reminders.first.at, jan(20, 18));
    expect(reminders.first.asks, isTrue);
    expect(reminders.length, lessThanOrEqualTo(7));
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

    Future<void> open(WidgetTester tester, DateTime now) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(body: WeekScreen(units: UnitSystem.metric, today: now)),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    testWidgets('a pause takes a day and three seconds, and comes back with a question', (tester) async {
      await state.saveSession(session(jan(11, 18)));
      await open(tester, jan(12, 18));
      await tap(tester, 'week.pause');
      expect(find.text('La pausa parte da domani. Oggi resta Schiena.'), findsOneWidget);

      // Without a day the button does nothing.
      final hold = tester.getCenter(find.byKey(const Key('pause.hold')));
      final early = await tester.startGesture(hold);
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await early.up();
      expect(state.weekPlan.pauses, isEmpty);

      await tap(tester, 'pause.day.18');
      expect(find.text('INTANTO SI FERMANO'), findsOneWidget);
      expect(find.textContaining('Braccia', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('pause.otherWay')), findsNothing);

      // Let go too early: nothing, but there is another way.
      final short = await tester.startGesture(hold);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await short.up();
      await tester.pumpAndSettle();
      expect(state.weekPlan.pauses, isEmpty);
      expect(find.byKey(const Key('pause.otherWay')), findsOneWidget);

      // A finger that moves a little does not lose the press.
      final long = await tester.startGesture(tester.getCenter(find.byKey(const Key('pause.hold'))));
      await tester.pump();
      await long.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pumpAndSettle();
      await long.up();
      expect(state.weekPlan.pauses, [Pause(from: jan(13), back: jan(18))]);
      expect(find.byKey(const Key('week.start')), findsOneWidget, reason: 'today is still on');
      expect(find.text('in pausa'), findsNWidgets(3));
      expect(find.byKey(const Key('week.callOffPause')), findsOneWidget);

      await open(tester, jan(14, 18));
      expect(find.text('Si riparte lunedì 18 gennaio.'), findsOneWidget);
      expect(find.byKey(const Key('week.start')), findsNothing);
      expect(find.byKey(const Key('week.pause')), findsNothing);

      await open(tester, jan(18, 18));
      expect(find.text('Da dove riprendi?'), findsOneWidget);
      expect(find.byKey(const Key('week.pause')), findsOneWidget, reason: 'one more pause goes the same way');
      await tap(tester, 'week.resume.13');
      expect(find.byKey(const Key('week.start')), findsOneWidget);
      expect(find.text('solo questa settimana'), findsOneWidget);
      expect(state.weekPlan.forDate(jan(18)).routineIds, ['Gambe']);
      expect(state.weekPlan.forDate(jan(19)).routineIds, ['Schiena'], reason: 'the rest does not move');
      expect(state.weekPlan.forDate(jan(25)).routineIds, ['Petto']);
    });

    testWidgets("today's own workout can be the answer", (tester) async {
      await state.saveSession(session(jan(11, 18)));
      await open(tester, jan(14, 18));
      await tap(tester, 'week.resume.today');
      expect(find.text('Da dove riprendi?'), findsNothing);
      expect(find.byKey(const Key('week.start')), findsOneWidget);
      expect(state.weekPlan.hasOverride(jan(14)), isFalse);
    });

    testWidgets('one day missed is a line, on a rest day too', (tester) async {
      await state.saveSession(session(jan(14, 18)));
      await open(tester, jan(16, 9));
      expect(find.text('Oppure riprendi da Braccia'), findsOneWidget);
      await tap(tester, 'week.resumeOther');
      expect(find.byKey(const Key('week.start')), findsOneWidget);
      expect(state.weekPlan.forDate(jan(16)).routineIds, ['Braccia']);
    });

    testWidgets('a pause ends early with a tap', (tester) async {
      await state.saveSession(session(jan(12, 18)));
      await state.pauseUntil(jan(18), now: jan(12));
      await open(tester, jan(14, 18));
      await tap(tester, 'week.endPause');
      expect(find.text('Da dove riprendi?'), findsOneWidget);
    });

    testWidgets('a screen reader confirms instead of holding', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, jan(12, 18));
      await tap(tester, 'week.pause');
      await tap(tester, 'pause.day.14');
      final node = tester.getSemantics(find.byKey(const Key('pause.hold')));
      expect(node.label, 'Metti in pausa');
      tester.semantics.performAction(find.semantics.byLabel('Metti in pausa'), SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(state.weekPlan.pauses, isEmpty);
      await tap(tester, 'pause.confirm');
      expect(state.weekPlan.pauses, [Pause(from: jan(13), back: jan(14))]);
      semantics.dispose();
    });
  });
}
