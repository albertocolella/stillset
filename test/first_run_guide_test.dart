import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/first_run_guide.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final catalog = ExerciseCatalog(const [
    Exercise(id: 'Goblet_Squat', name: 'Goblet Squat', primaryMuscles: [Muscle.quadriceps], equipment: ['kettlebells']),
  ]);
  const profile = Profile(name: 'A', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
  });

  // Animations off, so the halo holds still and pumpAndSettle can settle.
  Widget app(AppState state, FirstRunGuide guide) => GuideScope(
        guide: guide,
        child: AppScope(
          state: state,
          child: MaterialApp(
            locale: testLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildStillsetTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: HomeShell(
              profile: profile,
              onProfileChanged: (_) {},
              language: AppLanguage.italian,
              onLanguageChanged: (_) {},
            ),
          ),
        ),
      );

  Finder halo(GuideStep step) => find.byKey(Key('guide.halo.${step.name}'));
  int halos() => find.byType(CustomPaint).evaluate().where((e) => '${e.widget.key}'.contains('guide.halo')).length;

  test('taps move the guide forward, skip ahead, never back', () {
    final saved = <GuideStep?>[];
    final guide = FirstRunGuide(onChanged: saved.add)..begin();
    expect(guide.step, GuideStep.newRoutine);
    guide.tap(GuideStep.newRoutine);
    expect(guide.step, GuideStep.routineName);
    guide.tap(GuideStep.newRoutine);
    expect(guide.step, GuideStep.routineName, reason: 'an earlier target changes nothing');
    guide.tap(GuideStep.saveRoutine);
    expect(guide.step, GuideStep.today);
    guide.tap(GuideStep.start);
    expect(guide.step, isNull);
    expect(saved, [GuideStep.newRoutine, GuideStep.routineName, GuideStep.today, null]);
  });

  test('the step is kept between launches', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final store = ProfileStore(SharedPreferencesAsync());
    expect(await store.loadGuideStep(), isNull);
    await store.saveGuideStep(GuideStep.addExercise);
    expect(await store.loadGuideStep(), GuideStep.addExercise);
    await store.saveGuideStep(null);
    expect(await store.loadGuideStep(), isNull);
  });

  testWidgets('one halo at a time, from the first routine to Inizia', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();

    Future<void> step(GuideStep lit, Finder target) async {
      expect(halo(lit), findsOneWidget, reason: '${lit.name} is lit');
      expect(halos(), 1, reason: 'one halo at a time');
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    // Starts on the Routine tab.
    await step(GuideStep.newRoutine, find.text('Nuova routine'));
    await step(GuideStep.routineName, find.byKey(const Key('routine.name')));
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe');
    await tester.pump();
    await step(GuideStep.addExercise, find.byKey(const Key('routine.addExercise')));
    expect(halo(GuideStep.pickExercises), findsNothing, reason: 'no button until something is picked');
    await tester.tap(find.text('Goblet Squat'));
    await tester.pumpAndSettle();
    await step(GuideStep.pickExercises, find.text('Aggiungi 1 esercizio'));
    await step(GuideStep.exerciseRow, find.text('Goblet Squat'));
    await step(GuideStep.setRow, find.descendant(of: find.byKey(const Key('config.amount.0')), matching: find.byIcon(Icons.add_rounded)));
    await step(GuideStep.configDone, find.byKey(const Key('config.done')));
    await step(GuideStep.saveRoutine, find.byKey(const Key('routine.save')));

    // Saved: on to Settimana, where today is lit.
    expect(state.routines, hasLength(1));
    await step(GuideStep.today, find.byKey(Key('week.day.${DateTime.now().weekday}')));
    await step(GuideStep.assignRoutine, find.text('Gambe'));
    await step(GuideStep.assignSave, find.byKey(const Key('assign.save')));
    expect(halo(GuideStep.start), findsOneWidget);
    guide.tap(GuideStep.start);
    await tester.pump();
    expect(guide.step, isNull);
    expect(halos(), 0);
  });

  testWidgets('a tap on the lit name field opens the keyboard at once', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuova routine'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine.name')));
    await tester.pumpAndSettle();
    expect(halo(GuideStep.addExercise), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue, reason: 'the field keeps the focus while its halo goes');
  });

  testWidgets('someone who already has routines gets no guide', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await state.saveRoutine(Routine(id: 'r', name: 'Importata', exercises: const []));
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();
    expect(guide.step, isNull);
    expect(halo(GuideStep.newRoutine), findsNothing);
  });
}
