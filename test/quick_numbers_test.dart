import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/format.dart';

void main() {
  ExerciseEdit? result;

  Future<void> open(WidgetTester tester, List<PlannedSet> sets, {ExerciseKind kind = ExerciseKind.reps}) async {
    result = null;
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: Builder(
        builder: (context) => TextButton(
          child: const Text('apri'),
          onPressed: () async => result = await Navigator.of(context).push<ExerciseEdit>(MaterialPageRoute(
            builder: (_) => ExerciseConfigScreen(
              exercise: RoutineExercise(exerciseId: 'Squat', name: 'Squat', kind: kind, sets: sets),
              units: UnitSystem.metric,
              routineRest: const Duration(seconds: 60),
            ),
          )),
        ),
      ),
    ));
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
  }

  Future<List<PlannedSet>> done(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('config.done')));
    await tester.pumpAndSettle();
    return result!.exercise!.sets;
  }

  Finder inside(String key, Finder what) => find.descendant(of: find.byKey(Key(key)), matching: what);

  Future<void> type(WidgetTester tester, String key, String shown, String typed) async {
    await tester.tap(inside(key, find.text(shown)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('number.typed')), typed);
    await tester.tap(find.byKey(const Key('number.typedOk')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('200 reps with 150 kg in three equal sets take two numbers', (tester) async {
    await open(tester, const [PlannedSet.reps(10), PlannedSet.reps(10), PlannedSet.reps(10)]);
    await type(tester, 'config.amount.0', '10', '200');
    await type(tester, 'config.weight.0', '—', '150');
    final sets = await done(tester);
    expect(sets.map((s) => s.reps), [200, 200, 200]);
    expect(sets.map((s) => s.weightKg), [150, 150, 150]);
  });

  testWidgets('only the later sets of the same type and value change', (tester) async {
    await open(tester, const [
      PlannedSet.reps(10, weightKg: 20, type: SetType.warmUp),
      PlannedSet.reps(10, weightKg: 20),
      PlannedSet.reps(10, weightKg: 20),
      PlannedSet.reps(10, weightKg: 30),
    ]);
    await type(tester, 'config.weight.1', '20 kg', '22,5');
    expect((await done(tester)).map((s) => s.weightKg), [20, 22.5, 22.5, 30]);
  });

  testWidgets('going past the value of a different set does not take it along', (tester) async {
    await open(tester, const [PlannedSet.reps(10), PlannedSet.reps(12), PlannedSet.reps(10)]);
    final plus = inside('config.amount.0', find.byTooltip('Più'));
    for (var i = 0; i < 4; i++) {
      await tester.tap(plus);
      await tester.pump();
    }
    expect((await done(tester)).map((s) => s.reps), [14, 12, 14]);
  });

  testWidgets('+ held down gets to 200 in a few seconds, and stops with the finger', (tester) async {
    await open(tester, const [PlannedSet.reps(10)]);
    int reps() => int.parse(tester.widget<Text>(inside('config.amount.0', find.byType(Text))).textSpan!.toPlainText());
    final finger = await tester.startGesture(tester.getCenter(inside('config.amount.0', find.byTooltip('Più'))));
    await tester.pump(const Duration(milliseconds: 600));
    var waited = 600;
    while (reps() < 200 && waited < 10000) {
      await tester.pump(const Duration(milliseconds: 90));
      waited += 90;
    }
    expect(reps(), 200);
    expect(waited, lessThan(5000));
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(reps(), 200);
  });

  testWidgets('− held down stops at no weight', (tester) async {
    await open(tester, const [PlannedSet.reps(10, weightKg: 7.5)]);
    final finger = await tester.startGesture(tester.getCenter(inside('config.weight.0', find.byTooltip('Meno'))));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 90));
    }
    await finger.up();
    await tester.pump();
    expect((await done(tester)).single.weightKg, isNull);
  });

  test('a weight in between goes to the nearest step, in kilos and pounds', () {
    expect(Fmt.nextWeight(151, -1, UnitSystem.metric), 150);
    expect(Fmt.nextWeight(151, 1, UnitSystem.metric), 152.5);
    expect(Fmt.nextWeight(150, 1, UnitSystem.metric, large: true), 160);
    expect(Fmt.nextWeight(2.5, -1, UnitSystem.metric), isNull);
    var kg = Units.lbToKg(5);
    for (var lb = 10; lb <= 300; lb += 5) {
      kg = Fmt.nextWeight(kg, 1, UnitSystem.imperial)!;
      expect(Units.kgToLb(kg), closeTo(lb, 1e-9));
    }
    for (var lb = 295; lb >= 5; lb -= 5) {
      kg = Fmt.nextWeight(kg, -1, UnitSystem.imperial)!;
      expect(Units.kgToLb(kg), closeTo(lb, 1e-9));
    }
  });
}
