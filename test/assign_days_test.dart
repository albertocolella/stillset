import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/assign_day_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  // Monday 28 December 2026.
  final monday = DateTime(2026, 12, 28);
  final friday = DateTime(2027, 1, 1);

  Future<AppState> open(WidgetTester tester, WeekPlan plan) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(
      catalog: ExerciseCatalog(const []),
      store: MemoryStore(),
      data: StoredData(
        routines: [Routine(id: 'full', name: 'Total body', exercises: const []), Routine(id: 'legs', name: 'Gambe', exercises: const [])],
        weekPlan: plan,
      ),
    );
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: AssignDayScreen(date: monday, units: UnitSystem.metric),
      ),
    ));
    return state;
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('one routine on every day', (tester) async {
    final state = await open(tester, WeekPlan());
    await tap(tester, 'assign.routine.full');
    await tap(tester, 'assign.allDays');
    expect(find.text('Salva su 7 giorni'), findsOneWidget);
    expect(find.byKey(const Key('assign.changed')), findsNothing);
    await tap(tester, 'assign.save');
    for (var d = 1; d <= 7; d++) {
      expect(state.weekPlan.forWeekday(d).routineIds, ['full']);
    }
  });

  testWidgets('a day that has a routine keeps it, unlit days are left alone', (tester) async {
    const legs = DayPlan(routineIds: ['legs'], reminder: 19 * 60);
    final state = await open(
      tester,
      WeekPlan(weekdays: {2: legs, 4: legs}, overrides: {friday: const DayPlan(routineIds: ['legs'])}),
    );
    await tap(tester, 'assign.routine.full');
    await tap(tester, 'assign.day.1');
    await tap(tester, 'assign.day.2');
    await tap(tester, 'assign.day.5');
    expect(find.text('Martedì: Gambe, poi Total body', findRichText: true), findsOneWidget);
    expect(find.text('Venerdì: Gambe', findRichText: true), findsOneWidget);
    await tap(tester, 'assign.reminder');
    expect(find.textContaining('Martedì resta alle 19:00'), findsOneWidget);
    await tap(tester, 'assign.save');

    final week = state.weekPlan;
    expect(week.forWeekday(1), const DayPlan(routineIds: ['full'], reminder: 18 * 60), reason: 'its day stays lit');
    expect(week.forWeekday(2), const DayPlan(routineIds: ['legs', 'full'], reminder: 19 * 60));
    expect(week.forWeekday(4), legs);
    expect(week.forWeekday(5).routineIds, ['full']);
    expect(week.forDate(friday).routineIds, ['legs'], reason: "this week's change stays");
  });

  testWidgets('rest on more days says what it takes away', (tester) async {
    final state = await open(tester, WeekPlan(weekdays: {1: const DayPlan(routineIds: ['full']), 2: const DayPlan(routineIds: ['legs'])}));
    await tap(tester, 'assign.rest');
    await tap(tester, 'assign.day.2');
    expect(find.text('Salvando togli'), findsOneWidget);
    await tap(tester, 'assign.save');
    expect(state.weekPlan.forWeekday(1).isRest && state.weekPlan.forWeekday(2).isRest, isTrue);
  });

  testWidgets('"Solo questa settimana" leaves the other days out', (tester) async {
    final state = await open(tester, WeekPlan());
    await tap(tester, 'assign.routine.full');
    await tap(tester, 'assign.allDays');
    await tester.tap(find.text('Solo questa settimana'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assign.day.1')), findsNothing);
    expect(find.text('Salva'), findsOneWidget);
    await tap(tester, 'assign.save');
    expect(state.weekPlan.forDate(monday).routineIds, ['full']);
    for (var d = 1; d <= 7; d++) {
      expect(state.weekPlan.forWeekday(d).isRest, isTrue);
    }
  });
}
