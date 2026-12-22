import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/session_log.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final bench = RoutineExercise(
    exerciseId: 'bench',
    name: 'Panca piana',
    kind: ExerciseKind.reps,
    sets: const [
      PlannedSet.reps(12, weightKg: 30, type: SetType.warmUp),
      PlannedSet.reps(8, weightKg: 60),
      PlannedSet.reps(8, weightKg: 60, type: SetType.failure),
      PlannedSet.reps(10, weightKg: 45, type: SetType.drop),
    ],
  );

  test('a set type survives JSON; a normal set saves no type', () {
    for (final s in bench.sets) {
      expect(PlannedSet.fromJson(s.toJson()), s);
    }
    expect(bench.sets[1].toJson().containsKey('type'), isFalse);
    const done = PerformedSet(exerciseId: 'b', name: 'B', setIndex: 0, reps: 8, type: SetType.warmUp);
    expect(PerformedSet.fromJson(done.toJson()).type, SetType.warmUp);
  });

  test('no rest before a drop set; performed sets keep their type', () {
    final t0 = DateTime(2026, 12, 22, 18);
    final e = WorkoutEngine(
      routines: [Routine(id: 'r', name: 'R', exercises: [bench], readyCountdown: Duration.zero)],
      now: t0,
    );
    expect(e.steps.map((s) => s.kind), [
      StepKind.work, StepKind.restSet, StepKind.work, StepKind.restSet, StepKind.work, StepKind.work,
    ]);
    var t = t0;
    while (!e.isFinished) {
      t = t.add(const Duration(minutes: 5));
      e.tick(t);
      if (!e.isFinished && !e.step!.isRest) e.done(t);
    }
    expect(e.performedSets.map((s) => s.type), [SetType.warmUp, SetType.normal, SetType.failure, SetType.drop]);
  });

  test('warm-up sets count neither in records nor in the sets done', () async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    SessionLog log(String id, List<PerformedSet> sets) => SessionLog(
          id: id,
          routineIds: const ['r'],
          title: 'R',
          startedAt: DateTime(2026, 12, 1),
          endedAt: DateTime(2026, 12, 1, 1),
          activeTime: const Duration(hours: 1),
          sets: sets,
          plannedExercises: 1,
        );
    const warm = PerformedSet(exerciseId: 'b', name: 'B', setIndex: 0, reps: 12, weightKg: 100, type: SetType.warmUp);
    const work = PerformedSet(exerciseId: 'b', name: 'B', setIndex: 1, reps: 8, weightKg: 60);
    await state.saveSession(log('a', const [warm, work]));
    expect(state.personalBest('b')!.weightKg, 60);
    expect(state.lastPerformance('b')!.single.weightKg, 60);
    expect(log('x', const [warm, work]).workSetCount, 1);
    expect(state.newRecords(log('c', const [warm, PerformedSet(exerciseId: 'b', name: 'B', setIndex: 1, reps: 9, weightKg: 60)])),
        hasLength(1));
  });

  testWidgets('tapping the set number picks the type; normal sets are numbered among themselves', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    RoutineExercise? result;
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            final edit = await Navigator.of(context).push<ExerciseEdit>(MaterialPageRoute(
              builder: (_) => ExerciseConfigScreen(
                exercise: bench,
                units: UnitSystem.metric,
                routineRest: const Duration(seconds: 90),
              ),
            ));
            result = edit?.exercise;
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    String badge(int i) => tester
        .widget<Text>(find.descendant(of: find.byKey(Key('config.type.$i')), matching: find.byType(Text)))
        .data!;
    expect([for (var i = 0; i < 4; i++) badge(i)], ['R', '1', 'C', 'D']);

    await tester.tap(find.byKey(const Key('config.type.2')));
    await tester.pumpAndSettle();
    expect(find.text('SERIE 3'), findsOneWidget);
    expect(find.text('Fino a non riuscire più a chiudere una ripetizione'), findsOneWidget);
    await tester.tap(find.byKey(const Key('setType.normal')));
    await tester.pumpAndSettle();
    expect(badge(2), '2');

    await tester.tap(find.byKey(const Key('config.done')));
    await tester.pumpAndSettle();
    expect(result!.sets.map((s) => s.type), [SetType.warmUp, SetType.normal, SetType.normal, SetType.drop]);
  });
}
