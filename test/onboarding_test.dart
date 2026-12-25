import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/common.dart';
import 'package:stillset/widgets/guide_veil.dart';

import 'test_locale.dart';

/// Opens the wheels and takes the day they start from, 1 January 30 years ago.
Future<void> pickBirthDate(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('onboarding.birthDate')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.tap(find.byKey(const Key('birthDate.done')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

final birthDate = DateTime(DateTime.now().year - 30);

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
    await tester.enterText(find.byKey(const Key('onboarding.name')), 'Alberto');
    await show(find.text(imperial ? 'lb · in' : 'kg · cm'));
    await tester.tap(find.text(imperial ? 'lb · in' : 'kg · cm'));
    await show(find.text(sex));
    await tester.tap(find.text(sex));
    await show(find.byKey(const Key('onboarding.birthDate')));
    await pickBirthDate(tester);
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
        name: 'Alberto',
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

  testWidgets('one halo at a time leads from the name to Inizia', (tester) async {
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
    await lit('name');
    await tester.tap(field('name'));
    await lit('name');
    await tester.enterText(field('name'), 'Alberto');
    await lit(null); // Still typing: only the field's own outline is lime.
    expect(tester.testTextInput.isVisible, isTrue);
    expect(tester.testTextInput.setClientArgs!['inputAction'], 'TextInputAction.next');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await lit('gender');
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(find.text('Uomo'));
    await lit('birthDate');
    await pickBirthDate(tester);
    await lit('units');
    await tester.tap(find.text('kg · cm'));
    await lit('height');
    await tester.enterText(field('height'), '178');
    await lit(null);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await lit('weight');
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.enterText(field('weight'), '76');
    await lit(null);
    // Android's back button hides the keyboard: that also ends the typing.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    await lit('start');
    await tester.enterText(field('name'), '');
    await lit('name');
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
    await tester.enterText(field('name'), 'Alberto');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('Non binario / preferisco non dirlo').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Uomo').hitTestable());
    await tester.pumpAndSettle();
    expect(field('birthDate').hitTestable(), findsOneWidget);
    await pickBirthDate(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('kg · cm').hitTestable());
    await tester.pumpAndSettle();
    expect(field('height').hitTestable(), findsOneWidget);
  });

  testWidgets('the greeting takes the name, and a long one never moves the form', (tester) async {
    tester.view.physicalSize = const Size(640, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: OnboardingScreen(onDone: (_) {}),
      ));
      final greeting = find.byKey(const Key('onboarding.greeting'));
      final field = find.byKey(const Key('onboarding.name'), skipOffstage: false);
      String shown() => tester.widget<Text>(greeting).data!;
      expect(shown(), 'Ciao!');
      Future<double> fieldAfter(String name) async {
        tester.widget<TextField>(field).controller!.text = name;
        await tester.pump();
        expect(tester.getRect(greeting).right, lessThanOrEqualTo(300.01), reason: '$name at $scale');
        return tester.getTopLeft(field).dy;
      }

      final top = await fieldAfter('');
      expect(await fieldAfter('Alberto '), top);
      expect(shown(), 'Ciao, Alberto!');
      expect(await fieldAfter('Massimiliano'), top);
      expect(shown(), 'Ciao, Massimiliano!');
      expect(await fieldAfter('Maria Francesca Alessandra ' * 4), top);
      expect(shown(), endsWith('…!'));
      expect(await fieldAfter('👩‍👩‍👧' * 60), top);
      await fieldAfter('');
      expect(shown(), 'Ciao!');
    }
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
    final name = find.byKey(const Key('onboarding.name'));
    final height = find.byKey(const Key('onboarding.height'));
    expect(answered(find.byKey(const Key('onboarding.greeting'))), isTrue);
    expect(answered(find.text('Salta')), isTrue);
    for (final f in [name, find.text('Donna'), height]) {
      expect(answered(f), isFalse);
    }
    await tester.enterText(name, 'Alberto');
    await tester.tap(find.text('Donna'));
    await tester.pump();
    expect(answered(name), isTrue);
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

    await tester.enterText(find.byKey(const Key('onboarding.name')), 'Alberto');
    await tester.enterText(find.byKey(const Key('onboarding.height')), '70');
    await tester.enterText(find.byKey(const Key('onboarding.weight')), '165');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.byKey(const Key('onboarding.halo.gender')), findsOneWidget, reason: 'still open');
    await tester.tap(find.text('Inizia'));
    expect(result, isNull);
    await tester.tap(find.text('Donna'));
    await tester.pump();
    expect(find.byKey(const Key('onboarding.halo.birthDate')), findsOneWidget);
    await tester.tap(find.text('Inizia'));
    expect(result, isNull, reason: 'the date of birth is needed too');
    await pickBirthDate(tester);
    await tester.tap(find.text('Inizia'));
    expect(result!.birthDate, birthDate);
    expect(result!.sex, Sex.female);
    expect(result!.units, UnitSystem.imperial);
  });

  for (final (country, units) in [('IT', UnitSystem.metric), ('US', UnitSystem.imperial)]) {
    testWidgets('Salta in $country: nothing is made up, answers given are kept', (tester) async {
      tester.view.physicalSize = const Size(1080, 3600);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localeTestValue = Locale('en', country);
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      Profile? result;
      await tester.pumpWidget(MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: OnboardingScreen(onDone: (p) => result = p),
      ));
      await tester.tap(find.text('Salta'));
      expect(result, Profile(units: units));
      expect(result!.drawings, Sex.male);
      expect(Profile.fromJson(result!.toJson()), result);

      await tester.enterText(find.byKey(const Key('onboarding.name')), 'Alberto');
      await tester.tap(find.text('Donna'));
      await tester.pump();
      await tester.tap(find.text('Salta'));
      expect(result, Profile(name: 'Alberto', sex: Sex.female, units: units));
    });
  }
}
