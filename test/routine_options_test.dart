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
  const plank = Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']);
  final options = find.byKey(const Key('routine.options'));
  final warmUp = find.byKey(const Key('routine.warmUp'));
  final rounds = find.byKey(const Key('routine.rounds'));

  Future<void> pump(WidgetTester tester) async {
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
  }

  testWidgets('the options are folded at first, and say what they are set to', (tester) async {
    await pump(tester);
    expect(warmUp, findsNothing);
    expect(find.text('Recupero 1:30 tra le serie, 1:00 tra gli esercizi · Preparazione 5 s · 1 giro'), findsOneWidget);
    expect(find.textContaining('Riscaldamento di tutti i giorni'), findsNothing);

    await tester.tap(options);
    await tester.pumpAndSettle();
    expect(find.textContaining('Preparazione 5 s'), findsNothing);
    await tester.tap(find.descendant(of: rounds, matching: find.byIcon(Icons.add_rounded)));
    await tester.ensureVisible(warmUp);
    await tester.pumpAndSettle();
    await tester.tap(warmUp);
    await tester.pumpAndSettle();

    await tester.ensureVisible(options);
    await tester.pumpAndSettle();
    await tester.tap(options);
    await tester.pumpAndSettle();
    expect(warmUp, findsNothing);
    expect(find.textContaining('2 giri'), findsOneWidget);
    expect(find.text('Riscaldamento di tutti i giorni'), findsOneWidget);
  });

  testWidgets('the "i" of each box explains it', (tester) async {
    await pump(tester);
    await tester.tap(options);
    await tester.pumpAndSettle();
    final icons = find.byIcon(Icons.info_outline_rounded);
    expect(icons, findsNWidgets(4));
    for (final (i, text) in ['dopo ogni serie', 'finisci un esercizio', 'conto alla rovescia', 'tutta la routine'].indexed) {
      await tester.tap(icons.at(i));
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    }
  });
}
