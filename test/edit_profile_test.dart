import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  Future<Profile Function()> open(WidgetTester tester, Profile first) async {
    var profile = first;
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: ProfileScreen(
              profile: profile,
              onProfileChanged: (p) => setState(() => profile = p),
              language: AppLanguage.system,
              onLanguageChanged: (_) {},
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('profile.edit')));
    await tester.pumpAndSettle();
    return () => profile;
  }

  Finder field(String name) => find.byKey(Key('editProfile.$name'));

  testWidgets('name, gender, date of birth and height can be changed', (tester) async {
    const old = Profile(name: 'Al', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);
    final profile = await open(tester, old);
    await tester.enterText(field('name'), 'Alberto');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(tester.widget<TextField>(field('height')).focusNode!.hasFocus, isTrue);
    await tester.enterText(field('height'), '180,5');
    await tester.tap(find.text('Donna'));
    await tester.tap(field('birthDate'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('birthDate.done')));
    await tester.pumpAndSettle();
    expect(profile(), old, reason: 'nothing changes before Salva');
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(
      profile(),
      old.copyWith(name: 'Alberto', sex: Sex.female, heightCm: 180.5, birthDate: DateTime(DateTime.now().year - 30)),
    );
    expect(find.byKey(const Key('profile.addBirthDate')), findsNothing);
  });

  testWidgets('a height left alone is not rounded, and an empty one cannot be saved', (tester) async {
    const old = Profile(name: 'Al', sex: Sex.male, units: UnitSystem.imperial, heightCm: 178, weightKg: 76);
    final profile = await open(tester, old);
    await tester.enterText(field('height'), '');
    await tester.pump();
    expect(tester.widget<TextButton>(field('save')).onPressed, isNull);
    await tester.enterText(field('height'), '70.1');
    await tester.pump();
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(profile(), old);
    expect(find.byKey(const Key('profile.addBirthDate')), findsOneWidget);
  });
}
