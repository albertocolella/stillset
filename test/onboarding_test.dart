import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/common.dart';
import 'package:stillset/widgets/first_run_guide.dart';
import 'package:stillset/widgets/guide_veil.dart';

import 'test_locale.dart';

/// Opens the wheel and takes the year it starts from, 30 years ago.
Future<void> pickBirthYear(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('onboarding.birthYear')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.tap(find.byKey(const Key('birth.done')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

final birthDate = BirthDate(DateTime.now().year - 30);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The app's own fonts: the test font is far wider.
    for (final (family, file) in [('Inter', 'Inter'), ('SpaceGrotesk', 'SpaceGrotesk')]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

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
      // Animations off, so the halo holds still and pumpAndSettle can settle.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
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
    await show(find.text(imperial ? 'lb · in' : 'kg · cm'));
    await tester.tap(find.text(imperial ? 'lb · in' : 'kg · cm'));
    await show(find.text(sex));
    await tester.tap(find.text(sex));
    await show(find.byKey(const Key('onboarding.birthYear')));
    await pickBirthYear(tester);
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
      Profile(
        name: '',
        sex: Sex.female,
        birthDate: birthDate,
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

  testWidgets('one halo at a time leads from the gender to Inizia', (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: OnboardingScreen(onDone: (_) {}),
    ));

    // The animation never ends: pump() and not pumpAndSettle().
    Future<void> lit(String? step) async {
      await tester.pump();
      final halos = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('onboarding.halo.'));
      expect(tester.widgetList(halos).map((w) => (w.key! as ValueKey<String>).value), [if (step != null) 'onboarding.halo.$step']);
    }

    Finder field(String name) => find.byKey(Key('onboarding.$name'));
    await lit('gender');
    await tester.tap(find.text('Uomo'));
    await lit('units');
    await tester.tap(find.text('kg · cm'));
    await lit('height');
    await tester.tap(field('height'));
    await lit('height');
    await tester.enterText(field('height'), '178');
    await lit(null); // Still typing: only the field's own outline is lime.
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await lit('weight');
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.enterText(field('weight'), '76');
    await lit(null);
    // Android's back button hides the keyboard: that also ends the typing.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    await lit('birthYear');
    await pickBirthYear(tester);
    await lit('start');
    await tester.enterText(field('weight'), '');
    await lit('weight');
  });

  testWidgets('on a short phone each question scrolls into view when it lights up', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: OnboardingScreen(onDone: (_) {}),
    ));
    Finder field(String name) => find.byKey(Key('onboarding.$name'));
    await tester.pumpAndSettle();
    expect(find.text('Non binario / preferisco non dirlo').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Uomo').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('kg · cm').hitTestable());
    await tester.pumpAndSettle();
    expect(field('height').hitTestable(), findsOneWidget);
    await tester.enterText(field('height'), '178');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.enterText(field('weight'), '76');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(field('birthYear').hitTestable(), findsOneWidget);
  });

  testWidgets('answers given stay in the light, questions to come do not', (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: OnboardingScreen(onDone: (_) {}),
    ));
    bool answered(Finder f) =>
        tester.widget<GuideSpot>(find.ancestor(of: f, matching: find.byType(GuideSpot)).last).on;
    final height = find.byKey(const Key('onboarding.height'));
    expect(answered(find.text('Ciao!')), isTrue);
    for (final f in [find.text('Donna'), height]) {
      expect(answered(f), isFalse);
    }
    await tester.tap(find.text('Donna'));
    await tester.pump();
    expect(answered(find.text('Donna')), isTrue);
    expect(answered(height), isFalse);
    // The height waits for the units.
    await tester.tap(find.text('kg · cm'));
    await tester.pump();
    await tester.enterText(height, '178');
    await tester.pump();
    expect(answered(height), isTrue);
  });

  testWidgets('nothing is chosen in advance, and gender and units are needed', (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    Profile? result;
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: OnboardingScreen(onDone: (p) => result = p),
    ));
    for (final c in tester.widgetList<SegmentedChoice<Sex>>(find.byType(SegmentedChoice<Sex>))) {
      expect(c.selected, isNull);
    }
    expect(tester.widget<SegmentedChoice<UnitSystem>>(find.byType(SegmentedChoice<UnitSystem>)).selected, isNull);

    TextField field(String name) => tester.widget(find.byKey(Key('onboarding.$name')));
    expect(field('height').enabled, isFalse, reason: 'a number means nothing before its unit');
    expect(field('weight').enabled, isFalse);
    await tester.tap(find.text('lb · in'));
    await tester.pump();
    expect(field('height').enabled, isTrue);
    expect(field('weight').enabled, isTrue);

    await tester.enterText(find.byKey(const Key('onboarding.height')), '70');
    await tester.enterText(find.byKey(const Key('onboarding.weight')), '165');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.byKey(const Key('onboarding.halo.gender')), findsOneWidget, reason: 'still open');
    await tester.tap(find.text('Inizia'));
    expect(result, isNull);
    await tester.tap(find.text('Donna'));
    await tester.pump();
    expect(find.byKey(const Key('onboarding.halo.birthYear')), findsOneWidget);
    await tester.tap(find.text('Inizia'));
    expect(result, isNull, reason: 'the year of birth is needed too');
    await pickBirthYear(tester);
    await tester.tap(find.text('Inizia'));
    expect(result!.birthDate, birthDate);
    expect(result!.sex, Sex.female);
    expect(result!.units, UnitSystem.imperial);
  });

  testWidgets('without the tutorial there is no halo and no shade, and all is needed as well', (tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    Profile? result;
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildStillsetTheme(),
      home: OnboardingScreen(guided: false, onDone: (p) => result = p),
    ));
    await tester.pumpAndSettle();
    expect(tester.widgetList<PulsingHalo>(find.byType(PulsingHalo)).any((h) => h.lit), isFalse);
    expect(find.byKey(const Key('guide.veil')), paintsNothing);
    expect(find.text('Salta'), findsNothing);
    await tester.tap(find.text('Inizia'));
    expect(result, isNull);
  });
}
