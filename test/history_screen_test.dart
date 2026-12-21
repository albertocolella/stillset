import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'history_stats_test.dart' show session;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);
  late AppState state;

  setUp(() async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await state.saveSession(session(DateTime(2026, 12, 8, 18), squatKg: 20));
    await state.saveSession(session(DateTime(2026, 12, 15, 18), squatKg: 20));
    await state.saveSession(session(DateTime(2026, 12, 18, 18), squatKg: 22.5, id: 'b'));
  });

  Future<void> open(WidgetTester tester, DateTime now) => tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: HomeShell(
            profile: profile,
            onProfileChanged: (_) {},
            language: AppLanguage.italian,
            onLanguageChanged: (_) {},
            clock: () => now,
          ),
        ),
      ));

  testWidgets('on Monday the recap of last week opens once', (tester) async {
    await open(tester, DateTime(2026, 12, 21, 9));
    await tester.pumpAndSettle();
    expect(find.text('LUNEDÌ · RIEPILOGO'), findsOneWidget);
    expect(find.text('La tua settimana,\n14–20 dic'), findsOneWidget);
    expect(find.text('2'), findsWidgets, reason: 'two workouts, nothing planned');
    expect(find.textContaining('Squat: 22,5 kg × 10 (prima 20 kg)'), findsOneWidget);
    expect(find.text('2'), findsWidgets);

    await tester.tap(find.byKey(const Key('recap.newWeek')));
    await tester.pumpAndSettle();
    expect(find.text('Settimana'), findsWidgets);
    expect(state.lastRecapWeek, DateTime(2026, 12, 14));

    // Opening the app again the same week shows no recap.
    await tester.pumpWidget(const SizedBox());
    await open(tester, DateTime(2026, 12, 22, 9));
    await tester.pumpAndSettle();
    expect(find.text('LUNEDÌ · RIEPILOGO'), findsNothing);
  });

  testWidgets('the Storico tab lists workouts and opens one', (tester) async {
    state = state..markRecapShown(DateTime(2026, 12, 14));
    await open(tester, DateTime(2026, 12, 21, 9));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Storico').last);
    await tester.pumpAndSettle();

    expect(find.text('ULTIME 17 SETTIMANE'), findsOneWidget);
    expect(find.text('2 settimane di fila'), findsOneWidget);
    expect(find.text('SETTIMANA 14–20 DIC'), findsOneWidget);
    expect(find.text('Ven 18'), findsOneWidget);

    await tester.tap(find.text('Ven 18'));
    await tester.pumpAndSettle();
    expect(find.text('× 10 · 22,5 kg'), findsNWidgets(3));
  });

  testWidgets('a workout left running is offered on launch, and can be saved as it was', (tester) async {
    final engine = WorkoutEngine(
      routines: [
        Routine(id: 'push', name: 'Spinta', exercises: [
          RoutineExercise(
            exerciseId: 'Pushups',
            name: 'Pushups',
            kind: ExerciseKind.reps,
            sets: const [PlannedSet.reps(10), PlannedSet.reps(10)],
          ),
        ]),
      ],
      now: DateTime(2026, 12, 21, 7),
    );
    engine.tick(DateTime(2026, 12, 21, 7, 0, 5));
    engine.done(DateTime(2026, 12, 21, 7, 1));
    state.pendingWorkout = engine.toJson(DateTime(2026, 12, 21, 7, 2));
    await state.markRecapShown(DateTime(2026, 12, 14));
    final before = state.sessions.length;

    await open(tester, DateTime(2026, 12, 21, 9));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('resume.dialog')), findsOneWidget);
    expect(find.textContaining('Spinta era ancora in corso'), findsOneWidget);

    await tester.tap(find.byKey(const Key('resume.save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('resume.dialog')), findsNothing);
    expect(state.sessions, hasLength(before + 1));
    final log = state.sessions.last;
    expect(log.sets.single.reps, 10);
    expect(log.endedAt, DateTime(2026, 12, 21, 7, 2), reason: 'it ends where it stopped, not at launch');
    expect(state.pendingWorkout, isNull);
    expect((state.store as MemoryStore).activeWorkout, isNull);
  });
}
