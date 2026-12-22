import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

/// A store that sells Pro at once.
class FakePro extends ChangeNotifier implements Pro {
  FakePro({this.unlocked = false, this.price = '4,99 €'});

  @override
  bool get available => true;
  @override
  bool unlocked;
  @override
  String? price;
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

Widget profileWith(Pro pro) => ProScope(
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
}
