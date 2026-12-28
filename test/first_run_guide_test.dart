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
import 'package:stillset/screens/exercise_detail_screen.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/common.dart';
import 'package:stillset/widgets/first_run_guide.dart';
import 'package:stillset/widgets/guide_veil.dart';
import 'package:stillset/widgets/home_tabs.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';
import 'week_helpers.dart';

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

  test('taps move the guide forward, skip ahead, and back only where asked', () {
    final saved = <GuideStep?>[];
    final guide = FirstRunGuide(onChanged: saved.add)..begin();
    expect(guide.step, GuideStep.newRoutine);
    guide.tap(GuideStep.newRoutine);
    guide.tap(GuideStep.routineName);
    expect(guide.step, GuideStep.addExercise);
    guide.tap(GuideStep.routineName);
    expect(guide.step, GuideStep.addExercise, reason: 'an earlier target changes nothing');
    guide.tap(GuideStep.newRoutine, through: GuideStep.saveRoutine);
    expect(guide.step, GuideStep.routineName, reason: 'the way back in for someone who left');
    guide.tap(GuideStep.saveRoutine);
    expect(guide.step, GuideStep.start);
    guide.tap(GuideStep.start);
    expect(guide.step, isNull);
    expect(saved, [
      GuideStep.newRoutine, GuideStep.routineName, GuideStep.addExercise, //
      GuideStep.routineName, GuideStep.start, null,
    ]);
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

  final newRoutine = find.byKey(const Key('week.newRoutine'));
  final start = find.byKey(const Key('week.start'));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> fillAndSaveRoutine(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe');
    await tester.pump();
    await tap(tester, find.byKey(const Key('routine.addExercise')));
    await tap(tester, find.text('Goblet Squat'));
    await tap(tester, find.text('Aggiungi 1 esercizio'));
    await tap(tester, find.byKey(const Key('routine.save')));
  }

  testWidgets('one halo at a time, from "Nuova routine" to Inizia', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();

    Future<void> step(GuideStep lit, Finder target) async {
      expect(halo(lit), findsOneWidget, reason: '${lit.name} is lit');
      expect(halos(), 1, reason: 'one halo at a time');
      await tap(tester, target);
    }

    // Opens on Settimana.
    await step(GuideStep.newRoutine, newRoutine);
    await step(GuideStep.routineName, find.byKey(const Key('routine.name')));
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    await step(GuideStep.addExercise, find.byKey(const Key('routine.addExercise')));
    expect(halo(GuideStep.pickExercises), findsNothing, reason: 'no button until something is picked');
    await tap(tester, find.text('Goblet Squat'));
    await step(GuideStep.pickExercises, find.text('Aggiungi 1 esercizio'));
    await step(GuideStep.exerciseRow, find.text('Goblet Squat'));
    await step(GuideStep.setRow, find.descendant(of: find.byKey(const Key('config.amount.0')), matching: find.byIcon(Icons.add_rounded)));
    await step(GuideStep.configDone, find.byKey(const Key('config.done')));
    await step(GuideStep.saveRoutine, find.byKey(const Key('routine.save')));

    // Back in Settimana, with the new routine already on today.
    expect(state.routines, hasLength(1));
    expect(state.weekPlan.forDate(DateTime.now()).routineIds, [state.routines.single.id]);
    expect(halo(GuideStep.start), findsOneWidget);
    guide.tap(GuideStep.start);
    await tester.pump();
    expect(guide.step, isNull);
    expect(halos(), 0);
  });

  testWidgets('the pictures open the exercise and the guide waits', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();
    await tap(tester, newRoutine);
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('routine.addExercise')));

    // Looked at and left: nothing picked, nothing lit, as before.
    final picture = find.byKey(const Key('picker.view.Goblet_Squat'));
    await tap(tester, picture);
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await tap(tester, find.byIcon(Icons.close_rounded));
    expect(guide.step, GuideStep.pickExercises);
    expect(halos(), 0);

    // Added from there: on to the button at the bottom.
    await tap(tester, picture);
    await tap(tester, find.byKey(const Key('detail.toggle')));
    expect(halo(GuideStep.pickExercises), findsOneWidget);
    expect(halos(), 1);
    await tap(tester, find.text('Aggiungi 1 esercizio'));

    // In the routine the picture is part of the lit row, but not its tap.
    expect(halo(GuideStep.exerciseRow), findsOneWidget);
    await tap(tester, find.byKey(const Key('routine.view.0')));
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await tap(tester, find.byIcon(Icons.close_rounded));
    expect(halo(GuideStep.exerciseRow), findsOneWidget);
    expect(halos(), 1);
    await tap(tester, find.text('Goblet Squat'));
    expect(halo(GuideStep.setRow), findsOneWidget);
  });

  testWidgets('a routine for another day ends the guide there', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();
    final other = DateTime.now().weekday == 1 ? 2 : 1;
    await pickDay(tester, other);
    expect(halo(GuideStep.newRoutine), findsOneWidget);
    await tap(tester, newRoutine);
    await fillAndSaveRoutine(tester);
    expect(state.weekPlan.forWeekday(other).isRest, isFalse);
    expect(guide.step, isNull);
    expect(halos(), 0);
  });

  testWidgets('leaving halfway leads back in from "Nuova routine"', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();

    // Out of an empty routine.
    await tap(tester, newRoutine);
    expect(halo(GuideStep.routineName), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(halo(GuideStep.newRoutine), findsOneWidget);
    expect(halos(), 1);

    // The same after the app is opened again, and through to the end.
    await tester.pumpWidget(const SizedBox());
    final reopened = FirstRunGuide()..resume(guide.step!);
    await tester.pumpWidget(app(state, reopened));
    await tester.pumpAndSettle();
    expect(halo(GuideStep.newRoutine), findsOneWidget);
    await tap(tester, newRoutine);
    expect(halo(GuideStep.routineName), findsOneWidget);
    await fillAndSaveRoutine(tester);
    expect(halo(GuideStep.start), findsOneWidget);
    expect(halos(), 1);
  });

  testWidgets('the days of the first routine can be more than today', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    await tap(tester, newRoutine);
    await tap(tester, find.byKey(const Key('routine.allDays')));
    await fillAndSaveRoutine(tester);
    for (var d = 1; d <= 7; d++) {
      expect(state.weekPlan.forWeekday(d).routineIds, [state.routines.single.id]);
    }
    expect(halo(GuideStep.start), findsOneWidget);
  });

  testWidgets('on a short screen "Nuova routine" and Inizia scroll into view', (tester) async {
    tester.view.physicalSize = const Size(1080, 1500);
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    expect(tester.getRect(newRoutine).bottom, lessThan(500));
    await tap(tester, newRoutine);
    // Room for the routine, then short again.
    tester.view.physicalSize = const Size(1080, 2400);
    await tester.pumpAndSettle();
    await fillAndSaveRoutine(tester);
    tester.view.physicalSize = const Size(1080, 1500);
    await tester.pumpAndSettle();
    expect(tester.getRect(start).top, greaterThan(HomeTabs.top + HomeTabs.height));
  });

  testWidgets('a tap on the lit name field opens the keyboard at once', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    await tap(tester, newRoutine);
    await tester.tap(find.byKey(const Key('routine.name')));
    await tester.pumpAndSettle();
    expect(halos(), 0, reason: 'only the outline of the field being typed in');
    expect(tester.testTextInput.isVisible, isTrue, reason: 'the field keeps the focus while its halo goes');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(halo(GuideStep.routineName), findsOneWidget, reason: 'still without a name');
    expect(halos(), 1);
    await tester.enterText(find.byKey(const Key('routine.name')), 'Gambe');
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();
    expect(halos(), 0);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(halo(GuideStep.addExercise), findsOneWidget, reason: 'closing the keyboard ends the typing');
    expect(halos(), 1);
  });

  group('the shade', () {
    final veil = find.byKey(const Key('guide.veil'));

    /// The shade is over the screen, open around [spots] and nowhere else.
    void expectLit(WidgetTester tester, List<Finder> spots) {
      final holes = <Rect>[];
      expect(
        veil,
        paints
          ..everything((method, args) {
            if (method == #drawRRect) holes.add((args.first as RRect).outerRect);
            return true;
          }),
      );
      expect(holes, hasLength(spots.length));
      for (final s in spots) {
        final spot = tester.getRect(s).inflate(9);
        expect(
          holes.any((h) => (h.topLeft - spot.topLeft).distance < 1 && (h.bottomRight - spot.bottomRight).distance < 1),
          isTrue,
          reason: '$s at $spot is in the light, not $holes',
        );
      }
    }

    testWidgets('leaves only the lit target in the light, and follows it', (tester) async {
      final guide = FirstRunGuide()..begin();
      await tester.pumpWidget(app(AppState(catalog: catalog, store: MemoryStore()), guide));
      await tester.pumpAndSettle();
      expectLit(tester, [newRoutine]);

      tester.view.physicalSize = const Size(1080, 1500);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('week.newRoutine'), skipOffstage: false));
      await tester.pumpAndSettle();
      expectLit(tester, [newRoutine]);
      final before = tester.getRect(newRoutine);
      // Little, so that its light stays whole on the screen.
      final page = Scrollable.of(tester.element(newRoutine)).position;
      page.jumpTo(page.pixels - 5);
      await tester.pump();
      expect(tester.getRect(newRoutine), isNot(before));
      expectLit(tester, [newRoutine]);

      guide.finish();
      await tester.pumpAndSettle();
      expect(veil, paintsNothing);
    });

    testWidgets('is not there on a tab with nothing to tap', (tester) async {
      await tester.pumpWidget(app(AppState(catalog: catalog, store: MemoryStore()), FirstRunGuide()..begin()));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Storico'));
      expect(veil, paintsNothing);
      await tap(tester, find.text('Settimana'));
      expectLit(tester, [newRoutine]);
    });

    testWidgets('leaves in the light what there is to fill in or choose from', (tester) async {
      await tester.pumpWidget(app(AppState(catalog: catalog, store: MemoryStore()), FirstRunGuide()..begin()));
      await tester.pumpAndSettle();
      expectLit(tester, [newRoutine]);
      await tap(tester, newRoutine);

      // The name with its label, also while it is typed without a halo.
      Finder spotOf(Finder inside) => find.ancestor(of: inside, matching: find.byType(GuideSpot)).last;
      final name = find.byKey(const Key('routine.name'));
      expect(tester.getRect(spotOf(name)).top, lessThan(tester.getRect(name).top - 10));
      expectLit(tester, [spotOf(name)]);
      await tester.enterText(name, 'Gambe');
      await tester.pumpAndSettle();
      expect(halos(), 0);
      expectLit(tester, [spotOf(name)]);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      // The search and the list, then the button too.
      final addExercise = find.byKey(const Key('routine.addExercise'));
      if (addExercise.evaluate().isNotEmpty) await tap(tester, addExercise);
      final search = find.byKey(const Key('picker.search'));
      final list = find.byType(ListView);
      expectLit(tester, [search, list]);
      await tap(tester, find.text('Goblet Squat'));
      expectLit(tester, [search, list, find.widgetWithText(GradientButton, 'Aggiungi 1 esercizio')]);
      await tap(tester, find.text('Aggiungi 1 esercizio'));

      // The sets, also once "Fatto" is lit; a note while it is typed.
      await tap(tester, find.text('Goblet Squat'));
      final sets = spotOf(find.byKey(const Key('config.amount.0')));
      expectLit(tester, [sets]);
      await tap(tester, find.descendant(of: find.byKey(const Key('config.amount.0')), matching: find.byIcon(Icons.add_rounded)));
      final done = find.byKey(const Key('config.done'));
      expectLit(tester, [done, sets]);
      await tap(tester, find.byType(TextField));
      expectLit(tester, [done, sets, find.byType(TextField)]);
    });
  });

  testWidgets('someone who already has routines gets no guide', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await state.saveRoutine(Routine(id: 'r', name: 'Importata', exercises: const []));
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();
    expect(guide.step, isNull);
    expect(halos(), 0);
  });
}
