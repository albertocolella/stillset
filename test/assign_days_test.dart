import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/widgets/week_ring.dart';
import 'package:stillset/workout/session_log.dart';
import 'package:stillset/workout/rest_alerts.dart';

import 'history_stats_test.dart' show session;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';
import 'week_helpers.dart';

/// The routines of each day: changed in Settimana, under the ring, or on the
/// routine's own page.
void main() {
  // Monday 28 December 2026.
  final monday = DateTime(2026, 12, 28);
  final friday = DateTime(2027, 1, 1);
  const plank = Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']);
  Routine routine(String id, String name) => Routine(
        id: id,
        name: name,
        exercises: [RoutineExercise.fromExercise(plank)],
      );
  final full = routine('full', 'Total body');
  final legs = routine('legs', 'Gambe');

  late AppState state;

  Future<void> show(WidgetTester tester, Widget screen, {bool still = true}) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: screen,
      ),
    ));
    await (still ? tester.pumpAndSettle() : tester.pump(const Duration(seconds: 1)));
  }

  Future<void> open(WidgetTester tester, WeekPlan plan, {DateTime? today}) {
    state = AppState(
      catalog: ExerciseCatalog(const [plank]),
      store: MemoryStore(),
      data: StoredData(routines: [full, legs], weekPlan: plan),
    );
    return show(tester, Scaffold(body: WeekScreen(units: UnitSystem.metric, today: today ?? monday)));
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  group('in Settimana', () {
    testWidgets('every Monday, in one workout or two', (tester) async {
      await open(tester, WeekPlan());
      expect(find.byTooltip('Aggiungi una routine a lunedì'), findsOneWidget);
      await tap(tester, 'week.edit');
      expect(find.text('Cosa fai di lunedì?'), findsOneWidget);
      await tap(tester, 'week.toggle.legs');
      await tap(tester, 'week.toggle.full');
      expect(find.text('Allenamenti separati'), findsOneWidget);
      await tap(tester, 'week.link.0');
      expect(find.text('Un solo allenamento'), findsOneWidget);
      expect(state.weekPlan.forDate(monday).isRest, isTrue, reason: 'nothing before "Fine"');
      await tap(tester, 'week.done');
      expect(state.weekPlan.forWeekday(1), const DayPlan(routineIds: ['legs', 'full'], linkedToNext: {0}));
      expect(find.text('Gambe + Total body'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is Semantics && w.properties.hintOverrides?.onTapHint == 'Inizia, Modifica'),
        findsOneWidget,
      );
    });

    testWidgets('a tap outside cancels the changes, and so does back', (tester) async {
      await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs'])}));
      for (final close in [() => tester.tapAt(const Offset(180, 20)), tester.binding.handlePopRoute]) {
        await tap(tester, 'week.edit');
        await tap(tester, 'dayMenu.edit');
        await tap(tester, 'week.toggle.legs');
        await close();
        await tester.pumpAndSettle();
        expect(find.text('Modifiche annullate'), findsOneWidget);
        expect(find.byKey(const Key('week.done')), findsNothing);
        expect(find.text('Lunedì 28'), findsOneWidget);
        expect(state.weekPlan.forWeekday(1).routineIds, ['legs']);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a day gone by changes from the next week', (tester) async {
      await open(tester, WeekPlan(), today: friday);
      await pickDay(tester, 2);
      await tap(tester, 'week.edit');
      expect(find.text('Vale dalla prossima settimana.'), findsOneWidget);
      expect(find.text('Solo questa settimana'), findsNothing);
      await tap(tester, 'week.toggle.full');
      await tap(tester, 'week.done');
      expect(state.weekPlan.forWeekday(2).routineIds, ['full']);
    });

    testWidgets('a routine that was not planned makes the day done, and changes no plan', (tester) async {
      await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs'])}));
      expect(find.byKey(const Key('week.start')), findsOneWidget);
      await state.saveSession(session(DateTime(2026, 12, 28, 9)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('week.start')), findsNothing);
      expect(find.textContaining('Fatto'), findsOneWidget);
      expect(state.weekPlan.forDate(monday).routineIds, ['legs']);
    });
  });

  group('the ring', () {
    testWidgets('its dot pulses until it is touched, once and for all', (tester) async {
      await open(tester, WeekPlan(weekdays: {4: const DayPlan(routineIds: ['legs'])}));
      WeekRing ring() => tester.widget(find.byType(WeekRing));
      expect(ring().invite, isTrue);
      await tester.tapAt(dayOnRing(tester, 1));
      await tester.pumpAndSettle();
      expect(ring().invite, isFalse);
      expect(state.ringTurned, isTrue);
      expect(StoredData.fromJson(state.storedData.toJson()).ringTurned, isTrue);
    });

    testWidgets('a finger goes through the days, and the page stays still', (tester) async {
      await open(tester, WeekPlan(weekdays: {4: const DayPlan(routineIds: ['legs'])}));
      final before = tester.getRect(find.byType(WeekRing));
      final finger = await tester.startGesture(dayOnRing(tester, 1));
      for (final d in [1.6, 2.4, 3.2, 4]) {
        await finger.moveTo(dayOnRing(tester, d));
        await tester.pump();
      }
      expect(tester.getRect(find.byType(WeekRing)), before);
      expect(find.text('Giovedì 31'), findsOneWidget);
      await finger.up();
      await tester.pumpAndSettle();
      await tap(tester, 'week.today');
      expect(find.text('Oggi'), findsOneWidget);
      expect(find.text('Lunedì 28'), findsOneWidget);
    });

    testWidgets('is a slider for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, WeekPlan());
      final ring = find.semantics.byValue('lunedì, Oggi');
      expect(ring, findsOne);
      tester.semantics.performAction(ring, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(find.text('Martedì 29'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('shows the letter of the day chosen, and all of them for a while after a tap in the middle', (tester) async {
      await open(tester, WeekPlan(weekdays: {4: const DayPlan(routineIds: ['legs'])}));
      final ring = find.byType(WeekRing);
      double all() => tester
          .widgetList<CustomPaint>(find.descendant(of: ring, matching: find.byType(CustomPaint)))
          .map((p) => p.painter)
          .whereType<DaysPainter>()
          .single
          .all;
      expect(all(), 0);
      await tester.tapAt(tester.getCenter(ring));
      await tester.pumpAndSettle();
      expect(all(), 1);
      expect(find.text('Oggi'), findsOneWidget);
      expect(find.text('Lunedì 28'), findsOneWidget);
      // By themselves.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(all(), 0);
      // With another tap.
      for (final v in [1, 0]) {
        await tester.tapAt(tester.getCenter(ring));
        await tester.pumpAndSettle();
        expect(all(), v);
      }
      // Once a day is chosen.
      await tester.tapAt(tester.getCenter(ring));
      await tester.pumpAndSettle();
      await tester.tapAt(dayOnRing(tester, 4));
      await tester.pumpAndSettle();
      expect(all(), 0);
      expect(find.text('Giovedì 31'), findsOneWidget);
    });

    testWidgets('lights the days with something to do, and a little the one chosen', (tester) async {
      await open(tester, WeekPlan(weekdays: {2: const DayPlan(routineIds: ['legs']), 4: const DayPlan(routineIds: ['legs'])}));
      List<double> lit() {
        final lights = tester
            .widgetList<CustomPaint>(find.descendant(of: find.byType(WeekRing), matching: find.byType(CustomPaint)))
            .map((p) => p.painter)
            .whereType<WeekLightPainter>()
            .single
            .lights;
        return [for (var i = 0; i < 7; i++) lights[i]];
      }

      expect(lit(), [.5, 1, 0, 1, 0, 0, 0]);
      await tester.tapAt(dayOnRing(tester, 6));
      await tester.pumpAndSettle();
      expect(lit(), [0, 1, 0, 1, 0, .5, 0]);
      await tester.tapAt(dayOnRing(tester, 4));
      await tester.pumpAndSettle();
      expect(lit(), [0, 1, 0, 1, 0, 0, 0]);
    });

    testWidgets('has the day over it and what there is to do under it', (tester) async {
      await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs'])}));
      final ring = tester.getRect(find.byType(WeekRing));
      const hint = 'Trascina il punto per vedere gli altri giorni';
      expect(tester.getRect(find.text('Lunedì 28')).bottom, lessThan(ring.top));
      expect(tester.getRect(find.text(hint)).bottom, lessThan(ring.top));
      expect(tester.getRect(find.byKey(const Key('week.start'))).top, greaterThan(ring.bottom));
      await tester.tapAt(dayOnRing(tester, 4));
      await tester.pumpAndSettle();
      // The line stays, and the way back is over the day.
      expect(tester.getRect(find.text(hint)).bottom, lessThan(ring.top));
      expect(tester.getRect(find.byKey(const Key('week.today'))).bottom, lessThanOrEqualTo(tester.getRect(find.text('Giovedì 31')).top));
      expect(tester.getRect(find.byType(WeekRing)), ring);
    });

    testWidgets('leaves what there is to do at the bottom of a tall phone', (tester) async {
      await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs'])}));
      final page = tester.getRect(find.byType(WeekScreen));
      for (final key in ['week.edit', 'week.start']) {
        expect(tester.getRect(find.byKey(Key(key))).bottom, inInclusiveRange(page.bottom - 40, page.bottom));
      }
    });

    testWidgets('has the names beside the sign to start, whole also when they are long, and a tap on them opens the menu', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs', 'full'], linkedToNext: {0})}));
      final names = tester.getRect(find.text('Gambe + Total body'));
      expect(tester.getRect(find.byTooltip('Inizia')).left, greaterThanOrEqualTo(names.right));
      expect(tester.renderObject<RenderParagraph>(find.text('Gambe + Total body')).didExceedMaxLines, isFalse);
      await tester.tap(find.text('Gambe + Total body'));
      await tester.pumpAndSettle();
      expect(find.text('Inizia'), findsOneWidget);
      expect(find.text('Cambia le routine di lunedì'), findsOneWidget);
      await tap(tester, 'dayMenu.edit');
      expect(find.text('Cosa fai di lunedì?'), findsOneWidget);
    });

    testWidgets('starts the workout from the menu of the card too', (tester) async {
      await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs'])}));
      await tap(tester, 'week.edit');
      await tester.tap(find.byKey(const Key('dayMenu.start')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PlayerScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('goes up on a short phone, so that the button to start is in sight', (tester) async {
      state = AppState(
        catalog: ExerciseCatalog(const [plank]),
        store: MemoryStore(),
        data: StoredData(routines: [legs], weekPlan: WeekPlan(weekdays: {1: const DayPlan(routineIds: ['legs'])})),
      );
      // As high as the tabs are.
      const tabs = SizedBox(height: 61);
      await show(
        tester,
        Scaffold(
          body: WeekScreen(units: UnitSystem.metric, today: monday),
          bottomNavigationBar: tabs,
        ),
      );
      final before = tester.getRect(find.byType(WeekRing));
      tester.view.physicalSize = const Size(1080, 1776);
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byType(WeekRing));
      expect(after.size, before.size);
      expect(after.top, lessThan(before.top));
      expect(tester.getRect(find.byKey(const Key('week.start'))).bottom, lessThan(592 - 61));
      // No room for the day in large.
      expect(find.text('Oggi, lunedì 28'), findsOneWidget);
    });

    testWidgets('is as large and in the same place as in the workout', (tester) async {
      state = AppState(catalog: ExerciseCatalog(const [plank]), store: MemoryStore(), data: StoredData(routines: [full]));
      await show(
        tester,
        HomeShell(
          profile: const Profile(units: UnitSystem.metric),
          onProfileChanged: (_) {},
          language: AppLanguage.italian,
          onLanguageChanged: (_) {},
          clock: () => monday,
        ),
      );
      final week = tester.getRect(find.byType(WeekRing));
      await show(
        tester,
        PlayerScreen(routines: [full], units: UnitSystem.metric, alerts: const SilentRestAlerts(), clock: () => monday),
        still: false,
      );
      expect(tester.getRect(find.byType(ProgressRing)), week);
      final log = SessionLog(
        id: 'x',
        routineIds: const ['r'],
        title: 'Gambe',
        startedAt: monday,
        endedAt: monday,
        activeTime: const Duration(minutes: 20),
        plannedExercises: 1,
        sets: const [PerformedSet(exerciseId: 'x', name: 'x', setIndex: 0, reps: 10)],
      );
      await show(tester, WorkoutSummaryScreen(log: log));
      expect(tester.getRect(find.byType(ProgressRing)), week, reason: 'and at the end of it');
    });
  });

  group('on the page of the routine', () {
    Future<void> openRoutine(WidgetTester tester, WeekPlan plan) async {
      state = AppState(
        catalog: ExerciseCatalog(const [plank]),
        store: MemoryStore(),
        data: StoredData(routines: [full, legs], weekPlan: plan),
      );
      await show(tester, RoutineEditorScreen(routine: full, units: UnitSystem.metric));
    }

    testWidgets('one routine on every day', (tester) async {
      await openRoutine(tester, WeekPlan());
      await tap(tester, 'routine.allDays');
      await tap(tester, 'routine.save');
      for (var d = 1; d <= 7; d++) {
        expect(state.weekPlan.forWeekday(d).routineIds, ['full']);
      }
    });

    testWidgets('a day that has a routine keeps it, the others are left alone', (tester) async {
      const plan = DayPlan(routineIds: ['legs'], reminder: 19 * 60);
      final thisFriday = DateUtils.addDaysToDate(DateTime.now(), 5 - DateTime.now().weekday);
      await openRoutine(
        tester,
        WeekPlan(
          weekdays: {1: const DayPlan(routineIds: ['full']), 2: plan, 4: plan},
          overrides: {thisFriday: const DayPlan(routineIds: ['legs'])},
        ),
      );
      await tap(tester, 'routine.day.1');
      await tap(tester, 'routine.day.2');
      await tap(tester, 'routine.day.5');
      expect(find.text('Questa settimana non cambia: venerdì'), findsOneWidget);
      await tap(tester, 'routine.save');

      final week = state.weekPlan;
      expect(week.forWeekday(1).isRest, isTrue);
      expect(week.forWeekday(2), const DayPlan(routineIds: ['legs', 'full'], reminder: 19 * 60));
      expect(week.forWeekday(4), plan);
      expect(week.forWeekday(5).routineIds, ['full']);
      expect(week.forDate(thisFriday).routineIds, ['legs'], reason: "this week's change stays");
    });
  });
}
