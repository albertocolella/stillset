import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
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

  test('the best set: heaviest, then most reps; longest for timed; most reps without weight', () async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await state.saveSession(log('a', const [
      PerformedSet(exerciseId: 'bench', name: 'Bench', setIndex: 0, reps: 10, weightKg: 60),
      PerformedSet(exerciseId: 'bench', name: 'Bench', setIndex: 1, reps: 6, weightKg: 70),
      PerformedSet(exerciseId: 'plank', name: 'Plank', setIndex: 0, duration: Duration(seconds: 45)),
      PerformedSet(exerciseId: 'pushup', name: 'Push-up', setIndex: 0, reps: 15),
    ]));
    await state.saveSession(log('b', const [
      PerformedSet(exerciseId: 'bench', name: 'Bench', setIndex: 0, reps: 8, weightKg: 70),
      PerformedSet(exerciseId: 'plank', name: 'Plank', setIndex: 0, duration: Duration(seconds: 30)),
      PerformedSet(exerciseId: 'pushup', name: 'Push-up', setIndex: 0, reps: 12),
    ]));
    final bench = state.personalBest('bench')!;
    expect((bench.weightKg, bench.reps), (70, 8));
    expect(state.personalBest('plank')!.duration, const Duration(seconds: 45));
    expect(state.personalBest('pushup')!.reps, 15);
    expect(state.personalBest('squat'), isNull);
  });
}
