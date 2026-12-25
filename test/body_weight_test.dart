import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/body_weight.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/screens/body_weight_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'pro_test.dart' show FakePro;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final today = DateTime(2026, 12, 22);
  WeightEntry w(int daysAgo, double kg) => WeightEntry(day: today.subtract(Duration(days: daysAgo)), kg: kg);

  test('weigh-ins survive JSON, sorted, one per day', () async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await state.logWeight(today, 72);
    await state.logWeight(today.subtract(const Duration(days: 7)), 72.4);
    await state.logWeight(today.add(const Duration(hours: 20)), 71.8);
    expect(state.weights.map((e) => e.kg), [72.4, 71.8]);
    final back = StoredData.fromJson(state.storedData.toJson());
    expect(back.weights.map((e) => (e.day, e.kg)), state.weights.map((e) => (e.day, e.kg)));
  });

  test('the change compares with 30 days before, else with the first weigh-in', () {
    final trend = WeightTrend([w(120, 80), w(40, 73.4), w(28, 73), w(0, 72)], today);
    expect(trend.recent, hasLength(3));
    expect(trend.change, closeTo(-1.4, 1e-9));
    expect(trend.changeDays, 40);
    final short = WeightTrend([w(10, 72.4), w(0, 72)], today);
    expect(short.changeDays, 10);
    expect(WeightTrend([w(0, 72)], today).change, isNull);
    expect(WeightTrend(const [], today).latest, isNull);
  });

  testWidgets('"Registra peso" saves the weight and updates the profile', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await state.logWeight(today.subtract(const Duration(days: 7)), 72.4);
    var profile = const Profile(name: 'A', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 72.4);
    await tester.pumpWidget(ProScope(
      pro: FakePro(unlocked: true),
      child: AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => WeightCard(
                profile: profile,
                today: today,
                onProfileChanged: (p) => setState(() => profile = p),
              ),
            ),
          ),
        ),
      ),
    ));
    expect(find.text('72,4'), findsOneWidget);
    await tester.tap(find.byKey(const Key('weight.log')));
    await tester.pumpAndSettle();
    expect(find.text('Oggi, 22 dicembre'), findsOneWidget);
    expect(find.text('kg · ultima volta 72,4 il 15 dicembre'), findsOneWidget);
    expect(find.byKey(const Key('weight.day')), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('weight.minus')));
    }
    await tester.pump();
    expect(find.text('72,0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('weight.save')));
    await tester.pumpAndSettle();
    expect(state.weights.last.kg, closeTo(72.0, 1e-9));
    expect(profile.weightKg, closeTo(72.0, 1e-9));
    expect(find.byKey(const Key('weight.change')), findsOneWidget);
    expect(find.text('−0,4 kg in 7 giorni'), findsOneWidget);
  });

  testWidgets('without Pro the card updates the current weight and keeps no history', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    var profile = const Profile(name: 'A', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 72.4);
    await tester.pumpWidget(ProScope(
      pro: FakePro(),
      child: AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => WeightCard(
                profile: profile,
                today: today,
                onProfileChanged: (p) => setState(() => profile = p),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Aggiorna peso'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weight.day')), findsNothing);
    await tester.tap(find.byKey(const Key('weight.plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('weight.save')));
    await tester.pumpAndSettle();
    expect(profile.weightKg, closeTo(72.5, 1e-9));
    expect(state.weights, isEmpty);
    expect(find.text('72,5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('weight.discoverPro')));
    await tester.pumpAndSettle();
    expect(find.text('Andamento del peso'), findsOneWidget);
  });

  testWidgets('a build that cannot sell Pro only updates the current weight, and does not mention Pro', (tester) async {
    const profile = Profile(name: 'A', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 72.4);
    await tester.pumpWidget(ProScope(
      pro: NoPro(),
      child: AppScope(
        state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(body: WeightCard(profile: profile, today: today, onProfileChanged: (_) {})),
        ),
      ),
    ));
    expect(find.text('Aggiorna peso'), findsOneWidget);
    expect(find.text('Registra peso'), findsNothing);
    expect(find.byKey(const Key('weight.discoverPro')), findsNothing);
  });

  // Test APKs with and without Pro install over each other.
  testWidgets('a build without Pro keeps the weigh-ins made with Pro, and Pro finds them again', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('stillset_weights');
    addTearDown(() => dir.deleteSync(recursive: true));
    Future<AppState> open() async {
      final store = LocalStore(dir);
      return AppState(catalog: ExerciseCatalog(const []), store: store, data: await store.load());
    }

    final day = DateTime(2026, 12, 10);
    await tester.runAsync(() async => (await open()).logWeight(day, 72.4));

    final free = (await tester.runAsync(open))!;
    var profile = const Profile(name: 'A', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 72.4);
    await tester.pumpWidget(ProScope(
      pro: NoPro(),
      child: AppScope(
        state: free,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(body: WeightCard(profile: profile, today: today, onProfileChanged: (p) => profile = p)),
        ),
      ),
    ));
    await tester.tap(find.text('Aggiorna peso'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('weight.plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('weight.save')));
    await tester.pumpAndSettle();
    expect(profile.weightKg, closeTo(72.5, 1e-9));
    // Something else is saved by the free build.
    await tester.runAsync(() => free.markExported(DateTime(2026, 12, 20)));

    final again = (await tester.runAsync(open))!;
    expect(again.weights.single.day, day);
    expect(again.weights.single.kg, 72.4);
  });
}
