import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/days_ring.dart';
import 'package:stillset/widgets/number_ring.dart';
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/widgets/ring_glow.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

/// A finger on the ring at [turn], from 0 at the top to 1 all the way round.
Offset onRing(WidgetTester tester, Finder ring, double turn, {double at = 1}) {
  final r = tester.getRect(ring);
  return r.center + Offset.fromDirection((turn - .25) * 6.283185307, ProgressRing.radius(r.size) * at);
}

void main() {
  late ExerciseCatalog catalog;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    catalog = await ExerciseCatalog.load(rootBundle);
  });

  final next = find.byKey(const Key('onboarding.next'));
  final ring = find.byKey(const Key('ring.number'));

  Future<List<FirstAnswers>> open(WidgetTester tester, {bool withRoutine = true}) async {
    final results = <FirstAnswers>[];
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: catalog, store: MemoryStore()),
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: OnboardingScreen(withRoutine: withRoutine, onDone: results.add),
      ),
    ));
    await tester.pumpAndSettle();
    return results;
  }

  /// Turns the ring to an answer: [turn] is the middle of its share.
  Future<void> choose(WidgetTester tester, double turn) async {
    await tester.tapAt(onRing(tester, find.byKey(const Key('ring.choice')), turn));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String value) async {
    if (find.byKey(const Key('ring.value')).evaluate().isEmpty) {
      await tester.tapAt(onRing(tester, ring, .5));
      await tester.pumpAndSettle();
    }
    await tap(tester, find.byKey(const Key('ring.value')));
    await tester.enterText(find.byKey(const Key('number.typed')), value);
    await tap(tester, find.byKey(const Key('number.typedOk')));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> aboutMe(WidgetTester tester, {double sex = 0, bool imperial = false}) async {
    expect(next, findsNothing);
    await choose(tester, sex);
    await tap(tester, next);
    expect(next, findsNothing, reason: 'nothing chosen yet');
    await choose(tester, imperial ? .5 : 0);
    await tap(tester, next);
    expect(next, findsNothing, reason: 'nothing to go on with yet');
    await type(tester, imperial ? '70' : '178');
    await tap(tester, next);
    await type(tester, imperial ? '165' : '76,5');
    await tap(tester, next);
    await type(tester, '1990');
    await tap(tester, next);
  }

  for (final (size, keyboard) in [(const Size(360, 800), 307.0), (const Size(320, 568), 253.0)]) {
    testWidgets('the name of the routine stays large over the keyboard, $size', (tester) async {
      await open(tester);
      tester.view.physicalSize = size * 3;
      await tester.pumpAndSettle();
      await aboutMe(tester);
      final ring = find.byType(ProgressRing);
      final name = find.byKey(const Key('onboarding.name'));
      final before = (tester.getSize(ring), tester.getSize(name));

      // The keyboard is open at once, and what is written takes the place of
      // the name given by the app.
      expect(tester.testTextInput.isVisible, isTrue);
      expect(tester.widget<TextField>(name).controller!.selection, const TextSelection(baseOffset: 0, extentOffset: 14));

      tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
      await tester.pumpAndSettle();
      expect((tester.getSize(ring), tester.getSize(name)), before);
      expect(tester.getRect(name).bottom, lessThan(size.height - keyboard));
      expect(tester.getRect(name).top, greaterThan(24));

      // The button is behind the keyboard: there is one in the ring, if it is
      // large enough, and the keyboard's own key goes on.
      final inRing = find.byKey(const Key('onboarding.nextInRing'));
      expect(inRing, size.width > 320 ? findsOneWidget : findsNothing);
      if (size.width > 320) {
        final button = tester.getRect(inRing);
        expect(button.top, greaterThan(tester.getRect(name).bottom));
        expect(button.bottom, lessThan(size.height - keyboard));
        await tester.tap(inRing);
        await tester.pumpAndSettle();
        expect(find.text('Scegli il primo giorno di allenamento'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        // Not again on the way back.
        expect(tester.testTextInput.isVisible, isFalse);
        await tester.showKeyboard(name);
      }
      await tester.enterText(name, ' ');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(name, findsOneWidget, reason: 'a routine needs a name');
      await tester.enterText(name, 'Gambe');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(find.text('Scegli il primo giorno di allenamento'), findsOneWidget);
    });
  }

  testWidgets('the answers and the first routine, on the days chosen', (tester) async {
    final results = await open(tester);
    await aboutMe(tester);
    // First what a routine is and its name, then what goes in it: otherwise the
    // list of exercises comes out of nowhere.
    expect(find.text('Crea la tua prima routine'), findsOneWidget);
    expect(find.textContaining('Una routine raccoglie gli esercizi di un allenamento.'), findsOneWidget);
    final name = find.byKey(const Key('onboarding.name'));
    expect(tester.widget<TextField>(name).controller!.text, 'La mia routine');
    await tester.enterText(name, ' ');
    await tester.pumpAndSettle();
    expect(next, findsNothing, reason: 'a routine needs a name');
    await tester.enterText(name, 'Gambe');
    await tester.pumpAndSettle();
    await tap(tester, next);

    // The days are asked once there is a routine: before it, they looked like
    // all the days one trains on, with the same exercises.
    expect(find.text('Scegli il primo giorno di allenamento'), findsOneWidget);
    expect(find.text('Per gli altri giorni potrai creare altre routine nella schermata Settimana.'), findsOneWidget);
    expect(next, findsNothing);
    final days = find.byType(DaysRing);
    expect(find.descendant(of: days, matching: find.byType(RingStart)), findsOneWidget);
    // Monday, Wednesday, Friday; then Wednesday off again.
    for (final d in [0, 2, 4, 2]) {
      await tester.tapAt(onRing(tester, days, (d + .5) / 7, at: .75));
      await tester.pumpAndSettle();
    }
    expect(find.text('2'), findsOneWidget);
    expect(find.text('giorni'), findsOneWidget);

    // The arrow goes back, and what was chosen is still there.
    await tap(tester, find.byKey(const Key('onboarding.back')));
    expect(find.text('Gambe'), findsOneWidget);
    await tap(tester, next);
    expect(find.text('2'), findsOneWidget);
    await tap(tester, next);

    expect(find.text('Tocca quelli da mettere in “Gambe”.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('picker.search')), 'goblet squat');
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('picker.row.Goblet_Squat')));
    expect(results, isEmpty);
    await tap(tester, find.text('Aggiungi 1 esercizio'));

    final (:profile, :routine, days: on) = results.single;
    expect(
      profile,
      Profile(name: '', sex: Sex.female, birthDate: BirthDate(1990), units: UnitSystem.metric, heightCm: 178, weightKg: 76.5),
    );
    expect(routine!.name, 'Gambe');
    expect(routine.exercises.single.exerciseId, 'Goblet_Squat');
    expect(on, {1, 5});
  });

  testWidgets('imperial answers are stored in metric, and there may be no routine', (tester) async {
    final results = await open(tester, withRoutine: false);
    await aboutMe(tester, sex: 2 / 3, imperial: true);
    final (:profile, :routine, :days) = results.single;
    expect(profile.sex, Sex.nonBinary);
    expect(profile.units, UnitSystem.imperial);
    expect(profile.heightCm, closeTo(177.8, 0.01));
    expect(profile.weightKg, closeTo(74.84, 0.01));
    expect(routine, isNull);
    expect(days, isEmpty);
  });

  testWidgets('other units ask for the height and the weight again', (tester) async {
    await open(tester);
    await choose(tester, 1 / 3);
    await tap(tester, next);
    await choose(tester, 0);
    await tap(tester, next);
    await type(tester, '178');
    expect(next, findsOneWidget);
    await tap(tester, find.byKey(const Key('onboarding.back')));
    await choose(tester, .5);
    await tap(tester, next);
    expect(next, findsNothing);
    expect(find.byKey(const Key('ring.value')), findsNothing);
  });

  testWidgets('gender and units are chosen by turning the ring', (tester) async {
    await open(tester);
    final choice = find.byKey(const Key('ring.choice'));
    const nonBinary = 'Non binario /\npreferisco non dirlo';
    const what = 'Trascina il punto lungo il cerchio. Quando vedi la tua scelta, premi Avanti.';
    void shows(String? text) {
      for (final t in ['Donna', 'Uomo', nonBinary, 'kg · cm', 'lb · in']) {
        expect(find.text(t), t == text ? findsOneWidget : findsNothing, reason: '$text: $t');
      }
    }

    shows(null);
    // What to do is over the ring, what is good to know under it.
    final around = tester.getRect(choice);
    expect(tester.getRect(find.text(what)).bottom, lessThan(around.top));
    expect(tester.getRect(find.textContaining('restano sul tuo telefono')).top, greaterThan(around.bottom));

    // Inside it nothing happens.
    await tester.tapAt(tester.getCenter(choice));
    await tester.pumpAndSettle();
    expect(next, findsNothing);
    // A white dot at the top says where to begin, until the ring is touched.
    expect(find.byType(RingStart), findsOneWidget);
    expect(tester.getRect(find.byType(RingStart)), around);

    final finger = await tester.startGesture(onRing(tester, choice, .02));
    await tester.pumpAndSettle();
    shows('Donna');
    expect(find.byType(RingStart), findsNothing);
    for (final (turn, chosen) in [(.2, 'Uomo'), (.45, 'Uomo'), (.55, nonBinary), (.8, nonBinary), (.9, 'Donna')]) {
      await finger.moveTo(onRing(tester, choice, turn));
      await tester.pumpAndSettle();
      shows(chosen);
    }
    // It waits: the finger can still change its mind.
    await finger.up();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Il tuo genere'), findsOneWidget);
    await tap(tester, next);

    shows(null);
    await choose(tester, .6);
    shows('lb · in');
    // The numbers have it too.
    await tap(tester, next);
    expect(find.byType(RingStart), findsOneWidget);
    await tester.tapAt(onRing(tester, find.byKey(const Key('ring.number')), .3));
    await tester.pumpAndSettle();
    expect(find.byType(RingStart), findsNothing);
  });

  testWidgets('a screen reader goes through the answers', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    final node = tester.getSemantics(find.bySemanticsLabel('Il tuo genere').last);
    for (final (action, value) in [
      (SemanticsAction.increase, 'Donna'),
      (SemanticsAction.increase, 'Uomo'),
      (SemanticsAction.decrease, 'Donna'),
      (SemanticsAction.decrease, 'Non binario / preferisco non dirlo'),
    ]) {
      node.owner!.performAction(node.id, action);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(find.bySemanticsLabel('Il tuo genere').last).value, value);
    }
    handle.dispose();
  });

  group('the ring of a number', () {
    double? value;
    Future<void> show(WidgetTester tester, RingScale scale, {double? from}) async {
      value = from;
      await tester.pumpWidget(MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: StatefulBuilder(
                builder: (context, setState) => NumberRing(
                  label: 'Il tuo peso',
                  scale: scale,
                  value: value,
                  onChanged: (v) => setState(() => value = v),
                ),
              ),
            ),
          ),
        ),
      ));
    }

    const kilos = RingScale(start: 30, turn: 150, end: 300, mark: 30, unit: 'kg', tenths: true);

    testWidgets('a first touch chooses, a later one only takes hold', (tester) async {
      await show(tester, kilos);
      await tester.tapAt(onRing(tester, ring, .25));
      await tester.pump();
      expect(value, closeTo(68, 1));
      final chosen = value;
      await tester.tapAt(onRing(tester, ring, .7));
      await tester.pump();
      expect(value, chosen);
    });

    testWidgets('a first touch just before the top is the start', (tester) async {
      await show(tester, kilos);
      await tester.tapAt(onRing(tester, ring, .95));
      expect(value, 30);
    });

    testWidgets('it turns past the top into the second turn, and stops at its ends', (tester) async {
      await show(tester, kilos, from: 165);
      final finger = await tester.startGesture(onRing(tester, ring, .9));
      for (var t = .9; t < 1.3; t += .02) {
        await finger.moveTo(onRing(tester, ring, t));
      }
      await tester.pump();
      expect(value, closeTo(225, 5));
      for (var t = 1.3; t < 4; t += .02) {
        await finger.moveTo(onRing(tester, ring, t));
      }
      expect(value, 300);
      await finger.up();
      final back = await tester.startGesture(onRing(tester, ring, .5));
      for (var t = .5; t > -4; t -= .02) {
        await back.moveTo(onRing(tester, ring, t));
      }
      expect(value, 30);
      await back.up();
    });

    testWidgets('− and + go by a tenth, and run while held', (tester) async {
      await show(tester, kilos, from: 76.5);
      await tester.tap(find.byKey(const Key('ring.more')));
      await tester.pump();
      expect(value, 76.6);
      await tester.tap(find.byKey(const Key('ring.less')));
      await tester.pump();
      expect(value, 76.5);
      final finger = await tester.startGesture(tester.getCenter(find.byKey(const Key('ring.more'))));
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 70));
      }
      await finger.up();
      await tester.pump();
      final held = value;
      expect(held, greaterThan(77));
      await tester.pump(const Duration(seconds: 1));
      expect(value, held);
    });

    testWidgets('the years go back in time, and + is still the next year', (tester) async {
      await show(tester, const RingScale(start: 2020, turn: 100, end: 1921, mark: 20));
      await tester.tapAt(onRing(tester, ring, .3));
      await tester.pump();
      expect(value, closeTo(1990, 1));
      final chosen = value!;
      await tester.tap(find.byKey(const Key('ring.more')));
      expect(value, chosen + 1);
    });

    testWidgets('a screen reader moves it, also before a first touch', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, kilos);
      final node = find.semantics.byLabel('Il tuo peso');
      tester.semantics.increase(node);
      await tester.pump();
      expect(value, 105);
      tester.semantics.increase(node);
      await tester.pump();
      expect(value, 105.1);
      expect(node.evaluate().single.value, '105,1 kg');
      semantics.dispose();
    });
  });

  testWidgets('the day under the finger says its name, and is chosen when the finger lifts', (tester) async {
    var chosen = <int>{};
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox.square(
          dimension: 300,
          child: StatefulBuilder(
            builder: (context, setState) => DaysRing(
              letters: const ['L', 'M', 'M', 'G', 'V', 'S', 'D'],
              names: const ['lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'],
              chosen: chosen,
              onChanged: (d) => setState(() => chosen = d),
              child: const Text('quanti'),
            ),
          ),
        ),
      ),
    ));
    final days = find.byType(DaysRing);
    final finger = await tester.startGesture(onRing(tester, days, .5 / 7));
    await tester.pumpAndSettle();
    expect(find.text('lunedì'), findsOneWidget);
    expect(find.text('quanti'), findsNothing);
    await finger.moveTo(onRing(tester, days, 2.5 / 7));
    await tester.pumpAndSettle();
    expect(find.text('mercoledì'), findsOneWidget);
    expect(chosen, isEmpty, reason: 'only passed over');
    await finger.up();
    await tester.pumpAndSettle();
    expect(chosen, {2});
    expect(find.text('quanti'), findsOneWidget);

    // The same day again takes it off; the middle chooses nothing.
    await tester.tapAt(onRing(tester, days, 2.5 / 7));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    await tester.tapAt(tester.getCenter(days));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
  });

  testWidgets('the dot stays where a day was chosen, to be dragged again', (tester) async {
    Future<void> show(Set<int> chosen) => tester.pumpWidget(MaterialApp(
          home: Center(
            child: SizedBox.square(
              dimension: 300,
              child: DaysRing(
                key: UniqueKey(),
                letters: const ['L', 'M', 'M', 'G', 'V', 'S', 'D'],
                names: const ['lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'],
                chosen: chosen,
                onChanged: (_) {},
                child: const Text('0'),
              ),
            ),
          ),
        ));
    final ring = find.descendant(of: find.byType(DaysRing), matching: find.byType(CustomPaint)).first;
    final dot = paints..something((method, args) => method == #drawCircle && (args[2] as Paint).color == Colors.white);
    // With nothing chosen there is the pulsing one.
    await show({});
    expect(find.byType(RingStart), findsOneWidget);
    await show({3});
    expect(find.byType(RingStart), findsNothing);
    expect(ring, dot);
  });

  testWidgets('a screen reader ticks the days', (tester) async {
    final semantics = tester.ensureSemantics();
    var chosen = <int>{};
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox.square(
          dimension: 300,
          child: StatefulBuilder(
            builder: (context, setState) => DaysRing(
              letters: const ['L', 'M', 'M', 'G', 'V', 'S', 'D'],
              names: const ['lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'],
              chosen: chosen,
              onChanged: (d) => setState(() => chosen = d),
              child: const Text('0'),
            ),
          ),
        ),
      ),
    ));
    tester.semantics.tap(find.semantics.byLabel('giovedì'));
    await tester.pump();
    expect(chosen, {3});
    semantics.dispose();
  });
}
