import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  testWidgets('one switch makes a routine the warm-up that starts before every workout', (tester) async {
    const plank = Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']);
    final state = AppState(catalog: ExerciseCatalog(const [plank]), store: MemoryStore());
    final routine = Routine(id: 'w', name: 'Riscaldamento', exercises: [RoutineExercise.fromExercise(plank)]);
    await state.saveRoutine(routine);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: RoutineEditorScreen(routine: routine, units: UnitSystem.metric),
      ),
    ));
    await tester.tap(find.byKey(const Key('routine.options')));
    await tester.pumpAndSettle();
    expect(find.text('Usa questa routine come riscaldamento per tutti i giorni'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('routine.warmUp')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine.warmUp')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();
    expect(state.prependedWarmUps.map((r) => r.id), ['w']);

    // Another routine made the warm-up takes over.
    await state.saveRoutine(Routine.fromJson({...routine.toJson(), 'id': 'w2'}).copyWith(isWarmUp: true, prependToEveryWorkout: true));
    expect(state.prependedWarmUps.map((r) => r.id), ['w2']);
  });
}
