import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'test_locale.dart';

void main() {
  Future<Profile?> fill(WidgetTester tester, {bool imperial = false, String sex = 'Donna'}) async {
    Profile? result;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
      theme: buildStillsetTheme(),
      home: OnboardingScreen(onDone: (p) => result = p),
    ));

    await tester.tap(find.text('Inizia'));
    await tester.pump();
    expect(result, isNull, reason: 'Inizia stays disabled until every field is filled');

    // The list scrolls under the logo: bring each field into view first.
    Future<void> show(Finder f) async {
      await tester.scrollUntilVisible(f, 80, scrollable: find.byType(Scrollable).first);
      // Mid-screen, clear of the button at the bottom.
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byKey(const Key('onboarding.name')), 'Alberto');
    if (imperial) {
      await show(find.text('lb · in'));
      await tester.tap(find.text('lb · in'));
    }
    await show(find.text(sex));
    await tester.tap(find.text(sex));
    await show(find.byKey(const Key('onboarding.height')));
    await tester.enterText(find.byKey(const Key('onboarding.height')), imperial ? '70' : '178');
    await show(find.byKey(const Key('onboarding.weight')));
    await tester.enterText(find.byKey(const Key('onboarding.weight')), imperial ? '165' : '76,5');
    await tester.pump();
    await tester.tap(find.text('Inizia'));
    await tester.pump();
    return result;
  }

  testWidgets('metric answers are saved as typed', (tester) async {
    final profile = await fill(tester);
    expect(
      profile,
      const Profile(
        name: 'Alberto',
        sex: Sex.female,
        units: UnitSystem.metric,
        heightCm: 178,
        weightKg: 76.5,
      ),
    );
  });

  testWidgets('imperial answers are stored in metric', (tester) async {
    final profile = await fill(tester, imperial: true);
    expect(profile!.units, UnitSystem.imperial);
    expect(profile.heightCm, closeTo(177.8, 0.01));
    expect(profile.weightKg, closeTo(74.84, 0.01));
  });

  testWidgets('the third choice is saved too', (tester) async {
    final profile = await fill(tester, sex: 'Non binario / preferisco non dirlo');
    expect(profile!.sex, Sex.nonBinary);
    expect(Profile.fromJson(profile.toJson()).sex, Sex.nonBinary);
  });
}
