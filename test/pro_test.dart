import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

/// A store that sells Pro at once.
class FakePro extends ChangeNotifier implements Pro {
  FakePro({this.unlocked = false, this.price = '4,99 €', this.orderId});

  @override
  bool get available => true;
  @override
  bool unlocked;
  @override
  String? price;
  @override
  String? orderId;
  @override
  bool get busy => false;
  int restores = 0;

  @override
  Future<void> buy() async {
    unlocked = true;
    notifyListeners();
  }

  @override
  Future<void> restore() async => restores++;
}

Widget profileWith(Pro pro, {String contactAddress = ''}) => ProScope(
      pro: pro,
      child: AppScope(
        state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(
            body: ProfileScreen(
              profile: const Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76),
              onProfileChanged: (_) {},
              language: AppLanguage.italian,
              onLanguageChanged: (_) {},
              contactAddress: contactAddress,
            ),
          ),
        ),
      ),
    );

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  testWidgets('a build without Pro shows no Pro card', (tester) async {
    await tester.pumpWidget(profileWith(NoPro()));
    expect(find.byKey(const Key('profile.pro')), findsNothing);
  });

  testWidgets('Profilo says Android backup leaves Stillset out, until Pro is bought', (tester) async {
    final note = find.byKey(const Key('profile.backupNote'), skipOffstage: false);
    String text() => tester.widget<Text>(note).data!;
    Future<void> show(Pro pro) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(profileWith(pro));
      await tester.scrollUntilVisible(find.byKey(const Key('profile.restore')), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
    }

    await show(NoPro());
    expect(text(), startsWith('Il backup di Android non include Stillset.'));
    expect(text(), isNot(contains('Con Pro')));
    await show(FakePro());
    expect(text(), endsWith('Con Pro le copie sono automatiche.'));
    await show(FakePro(unlocked: true));
    expect(note, findsNothing);
  });

  testWidgets('Profilo opens Pro, buying unlocks it, and check again asks the store', (tester) async {
    final pro = FakePro();
    await tester.pumpWidget(profileWith(pro));
    await tester.tap(find.byKey(const Key('profile.pro')));
    await tester.pumpAndSettle();
    expect(find.text('Sblocca Pro · 4,99 €'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pro.restore')));
    expect(pro.restores, 1);

    await tester.tap(find.byKey(const Key('pro.buy')));
    await tester.pump();
    expect(find.byKey(const Key('pro.buy')), findsNothing);
    expect(find.text('Pro attivo'), findsOneWidget);
  });

  testWidgets('the buy button waits for the store price', (tester) async {
    await tester.pumpWidget(profileWith(FakePro(price: null)));
    await tester.tap(find.byKey(const Key('profile.pro')));
    await tester.pumpAndSettle();
    expect(find.text('Sblocca Pro'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pro.buy')));
    await tester.pump();
    expect(find.text('Pro attivo'), findsNothing);
  });

  testWidgets('in test builds a long press on the version turns a pretend Pro on and off', (tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    PackageInfo.setMockInitialValues(
        appName: 'Stillset', packageName: 'app.stillset', version: '0.9.0', buildNumber: '60', buildSignature: '');
    final pro = TestUnlockPro(FakePro());
    await tester.pumpWidget(profileWith(pro));
    await tester.scrollUntilVisible(find.text('Versione 0.9.0 (60)'), 300);
    await tester.pumpAndSettle();
    await tester.longPress(find.byKey(const Key('profile.version')));
    await tester.pumpAndSettle();
    expect(pro.unlocked, isTrue);
    expect(find.text('Pro di prova attiva (solo build di test)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.longPress(find.byKey(const Key('profile.version')));
    await tester.pump();
    expect(pro.unlocked, isFalse);
  });

  testWidgets('Settimana shows the PRO badge once Pro is unlocked', (tester) async {
    final pro = FakePro();
    await tester.pumpWidget(ProScope(
      pro: pro,
      child: AppScope(
        state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(body: WeekScreen(units: UnitSystem.metric, today: DateTime(2026, 12, 21))),
        ),
      ),
    ));
    final badge = find.byKey(const Key('week.proBadge'));
    expect(badge, findsNothing);
    await pro.buy();
    await tester.pump();
    expect(badge, findsOneWidget);
  });

  testWidgets('Settimana shows the name of the person, if there is one', (tester) async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    Future<void> open(String name) async {
      state.profile = Profile(name: name, units: UnitSystem.metric);
      await tester.pumpWidget(AppScope(
        key: UniqueKey(),
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Scaffold(body: WeekScreen(units: UnitSystem.metric, today: DateTime(2026, 12, 21))),
        ),
      ));
      await tester.pumpAndSettle();
    }

    await open('Ada');
    expect(find.text('Ada'), findsOneWidget);
    await open('');
    expect(find.byKey(const Key('week.person')), findsNothing);
  });
}
