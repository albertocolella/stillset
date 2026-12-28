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

  test('taps move the guide forward, skip ahead, and back only where asked', () {
    final saved = <GuideStep?>[];
    final guide = FirstRunGuide(onChanged: saved.add)..begin();
    expect(guide.step, GuideStep.today);
    guide.tap(GuideStep.today);
    guide.tap(GuideStep.newRoutine);
    expect(guide.step, GuideStep.routineName);
    guide.tap(GuideStep.newRoutine);
    expect(guide.step, GuideStep.routineName, reason: 'an earlier target changes nothing');
    guide.tap(GuideStep.today, through: GuideStep.assignSave);
    expect(guide.step, GuideStep.newRoutine, reason: 'the way back in for someone who left');
    guide.tap(GuideStep.saveRoutine);
    expect(guide.step, GuideStep.assignSave);
    guide.tap(GuideStep.start);
    expect(guide.step, isNull);
    expect(saved, [
      GuideStep.today, GuideStep.newRoutine, GuideStep.routineName, //
      GuideStep.newRoutine, GuideStep.assignSave, null,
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

  final today = find.byKey(Key('week.day.${DateTime.now().weekday}'));
  final newRoutine = find.byKey(const Key('assign.newRoutine'));
  final assignSave = find.byKey(const Key('assign.save'));

  /// Whether a row of the day screen has the outline of a chosen one and the tick.
  bool marked(String key) {
    final card = find.descendant(of: find.byKey(Key(key)), matching: find.byType(SurfaceCard));
    final tick = find.descendant(of: card, matching: find.byIcon(Icons.check_rounded));
    final outlined = (card.evaluate().single.widget as SurfaceCard).borderColor != null;
    expect(tick.evaluate().isNotEmpty, outlined);
    return outlined;
  }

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

  testWidgets('one halo at a time, from today to Inizia', (tester) async {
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
    await step(GuideStep.today, today);
    expect(tester.widget<GradientButton>(assignSave).onPressed, isNull, reason: 'waits for a routine');
    expect(marked('assign.rest'), isFalse, reason: 'only "Nuova routine" stands out');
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

    // Back in the day, with the new routine already chosen.
    expect(state.routines, hasLength(1));
    await step(GuideStep.assignSave, assignSave);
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
    await tap(tester, today);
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
    await tap(tester, find.byKey(Key('week.day.$other')));
    expect(halo(GuideStep.newRoutine), findsOneWidget);
    await tap(tester, newRoutine);
    await fillAndSaveRoutine(tester);
    await tap(tester, assignSave);
    expect(state.weekPlan.forWeekday(other).isRest, isFalse);
    expect(guide.step, isNull);
    expect(halos(), 0);
  });

  testWidgets('leaving halfway leads back in from today', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    final guide = FirstRunGuide()..begin();
    await tester.pumpWidget(app(state, guide));
    await tester.pumpAndSettle();

    // Out of an empty routine: "Nuova routine" is lit again, then today.
    await tap(tester, today);
    await tap(tester, newRoutine);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(halo(GuideStep.newRoutine), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(halo(GuideStep.today), findsOneWidget);
    await tap(tester, today);
    await tap(tester, newRoutine);
    expect(halo(GuideStep.routineName), findsOneWidget);

    // Out of the day after saving the routine, and the app reopened.
    await fillAndSaveRoutine(tester);
    expect(halo(GuideStep.assignSave), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    final reopened = FirstRunGuide()..resume(guide.step!);
    await tester.pumpWidget(app(state, reopened));
    await tester.pumpAndSettle();
    expect(halo(GuideStep.today), findsOneWidget);
    await tap(tester, today);
    expect(halos(), 1);
    expect(find.descendant(of: find.byType(GuideHalo), matching: find.text('Gambe')), findsOneWidget);
    await tap(tester, find.text('Gambe'));
    expect(halo(GuideStep.assignSave), findsOneWidget);
    expect(halos(), 1);
    await tap(tester, assignSave);
    expect(halo(GuideStep.start), findsOneWidget);
    expect(halos(), 1);
  });

  testWidgets('made from the Routine tab, the first routine leads to today', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Routine').last);
    await tap(tester, find.text('Nuova routine'));
    await fillAndSaveRoutine(tester);
    expect(halo(GuideStep.today), findsOneWidget);
  });

  testWidgets('on a short screen today and Inizia scroll into view', (tester) async {
    tester.view.physicalSize = const Size(1080, 1500);
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(NavigationBar)).top;
    expect(tester.getRect(today).bottom, lessThan(bar));
    await tap(tester, today);
    await tap(tester, newRoutine);
    // Room for the routine, then short again.
    tester.view.physicalSize = const Size(1080, 2400);
    await tester.pumpAndSettle();
    await fillAndSaveRoutine(tester);
    tester.view.physicalSize = const Size(1080, 1500);
    await tester.pumpAndSettle();
    await tap(tester, assignSave);
    expect(tester.getRect(find.byKey(const Key('week.start'))).top, greaterThan(0));
  });

  testWidgets('a tap on the lit name field opens the keyboard at once', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()..begin()));
    await tester.pumpAndSettle();
    await tap(tester, today);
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
      expectLit(tester, [today]);

      tester.view.physicalSize = const Size(1080, 1500);
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(today, find.byType(ListView), const Offset(0, -60));
      await tester.pumpAndSettle();
      final before = tester.getRect(today);
      // On a Monday the row is the first one: further up it would go under the edge.
      await tester.drag(find.byType(ListView), Offset(0, DateTime.now().weekday == DateTime.monday ? 40 : -40));
      await tester.pump();
      expect(tester.getRect(today), isNot(before));
      expectLit(tester, [today]);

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
      expectLit(tester, [today]);
    });

    testWidgets('leaves in the light what there is to fill in or choose from', (tester) async {
      await tester.pumpWidget(app(AppState(catalog: catalog, store: MemoryStore()), FirstRunGuide()..begin()));
      await tester.pumpAndSettle();
      await tap(tester, today);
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

  testWidgets('without the guide a day of rest is marked in colour', (tester) async {
    final state = AppState(catalog: catalog, store: MemoryStore());
    await tester.pumpWidget(app(state, FirstRunGuide()));
    await tester.pumpAndSettle();
    // Without the guide nothing scrolls to today, below the fold at the weekend.
    await tester.ensureVisible(find.byKey(Key('week.day.${DateTime.now().weekday}'), skipOffstage: false));
    await tester.pumpAndSettle();
    await tap(tester, today);
    expect(marked('assign.rest'), isTrue);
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
