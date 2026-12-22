import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  SessionLog log(String id, List<PerformedSet> sets, {int planned = 1}) => SessionLog(
        id: id,
        routineIds: const ['r'],
        title: 'R',
        startedAt: DateTime(2026, 12, 1),
        endedAt: DateTime(2026, 12, 1, 1),
        activeTime: const Duration(minutes: 40),
        sets: sets,
        plannedExercises: planned,
      );

  const bench60 = PerformedSet(exerciseId: 'bench', name: 'Panca piana', setIndex: 0, reps: 8, weightKg: 60);
  const bench62 = PerformedSet(exerciseId: 'bench', name: 'Panca piana', setIndex: 0, reps: 8, weightKg: 62.5);
  const plank = PerformedSet(exerciseId: 'plank', name: 'Plank', setIndex: 0, duration: Duration(seconds: 60));

  test('a record beats an earlier best; a first time or a tie is no record', () async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await state.saveSession(log('a', const [bench60]));
    expect(state.newRecords(log('b', const [bench60, plank], planned: 2)), isEmpty);
    expect(state.newRecords(log('b', const [bench60, bench62, plank], planned: 2)).single.weightKg, 62.5);
    // An extra round replaces the earlier save: its sets don't count as before.
    await state.saveSession(log('c', const [bench62]));
    expect(state.newRecords(log('d', const [bench62]), excluding: 'c').single.weightKg, 62.5);
  });

  Future<void> show(WidgetTester tester, SessionLog log, {List<PerformedSet> records = const [], bool noAnimations = false}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: noAnimations),
        child: WorkoutSummaryScreen(log: log, records: records),
      ),
    ));
    await tester.pump();
  }

  final confetti = find.byKey(const Key('summary.confetti'));

  testWidgets('confetti for a workout done to the end, then gone', (tester) async {
    await show(tester, log('a', const [bench60]));
    expect(confetti, findsOneWidget);
    expect(find.byKey(const Key('summary.records')), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('a new record shows its card', (tester) async {
    await show(tester, log('a', const [bench62]), records: const [bench62]);
    expect(confetti, findsOneWidget);
    expect(find.text('Nuovo record'), findsOneWidget);
    expect(find.text('Panca piana · 62,5 kg × 8'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('no confetti for a workout stopped early or with animations off', (tester) async {
    await show(tester, log('a', const [bench60], planned: 3));
    expect(confetti, findsNothing);
    await show(tester, log('b', const [bench60]), noAnimations: true);
    expect(confetti, findsNothing);
  });
}
