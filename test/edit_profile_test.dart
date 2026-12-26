import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPicker;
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

  testWidgets('name, gender, year of birth and height can be changed', (tester) async {
    const old = Profile(name: 'Al', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);
    final profile = await open(tester, old);
    await tester.enterText(field('name'), 'Alberto');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(tester.widget<TextField>(field('height')).focusNode!.hasFocus, isTrue);
    await tester.enterText(field('height'), '180,5');
    await tester.tap(find.text('Donna'));
    expect(find.text('Facoltativi'), findsOneWidget);
    await tester.tap(field('birthDay'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('birth.done')), findsNothing, reason: 'the day waits for the year');
    await tester.tap(field('birthYear'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('birth.done')));
    await tester.pumpAndSettle();
    expect(profile(), old, reason: 'nothing changes before Salva');
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(
      profile(),
      old.copyWith(name: 'Alberto', sex: Sex.female, heightCm: 180.5, birthDate: BirthDate(DateTime.now().year - 30)),
    );
    expect(find.byKey(const Key('profile.addBirthYear')), findsNothing);
  });

  testWidgets('day and month can be added to the year, and stay when it changes', (tester) async {
    const old = Profile(units: UnitSystem.metric, birthDate: BirthDate(1991));
    final profile = await open(tester, old);
    Future<void> turn(String wheel, int items) async {
      final picker = find.descendant(of: find.byKey(Key(wheel)), matching: find.byType(CupertinoPicker));
      (tester.widget<CupertinoPicker>(picker).scrollController!).jumpToItem(items);
      await tester.pumpAndSettle();
    }

    Future<void> done(String button) async {
      await tester.tap(find.byKey(Key(button)));
      await tester.pumpAndSettle();
    }

    await done('editProfile.birthDay');
    expect(tester.getCenter(find.byKey(const Key('birthDay.day'))).dx,
        lessThan(tester.getCenter(find.byKey(const Key('birthDay.month'))).dx));
    await turn('birthDay.day', 30);
    await turn('birthDay.month', 1);
    await done('birth.done');
    expect(find.text('28 febbraio'), findsOneWidget, reason: 'there is no 31 February');
    await done('editProfile.birthYear');
    await turn('birthYear.wheel', 0);
    await done('birth.done');
    await done('editProfile.save');
    expect(profile().birthDate, BirthDate.full(DateTime.now().year - 110, 2, 28));
  });

  testWidgets('a height left alone is not rounded, and an empty one is unknown', (tester) async {
    const old = Profile(name: 'Al', sex: Sex.male, units: UnitSystem.imperial, heightCm: 178, weightKg: 76);
    final profile = await open(tester, old);
    await tester.enterText(field('height'), '0');
    await tester.pump();
    expect(tester.widget<TextButton>(field('save')).onPressed, isNull);
    expect(field('weight'), findsNothing, reason: 'it has its own card');
    await tester.enterText(field('height'), '70.1');
    await tester.pump();
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(profile(), old);
    expect(find.byKey(const Key('profile.addBirthYear')), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile.edit')));
    await tester.pumpAndSettle();
    await tester.enterText(field('height'), '');
    await tester.pump();
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(profile(), const Profile(name: 'Al', sex: Sex.male, units: UnitSystem.imperial, weightKg: 76));
  });

  testWidgets('after skipping, Profilo invites to add what is missing', (tester) async {
    final profile = await open(tester, const Profile(units: UnitSystem.imperial));
    await tester.enterText(field('weight'), '165');
    await tester.pump();
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(profile().weightKg, closeTo(74.84, 0.01));
    expect(profile().heightCm, isNull);
    expect(profile().sex, isNull);
    expect(find.text('Aggiungi il tuo nome'), findsOneWidget);
    expect(find.byKey(const Key('profile.complete')), findsOneWidget);
    expect(find.byKey(const Key('weight.latest')), findsOneWidget);
  });

  testWidgets('the weight card opens the weight field while there is none', (tester) async {
    final profile = await open(tester, const Profile(units: UnitSystem.metric));
    Navigator.of(tester.element(field('name'))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weight.latest')), findsNothing);
    expect(find.text('Aggiungi il peso per stimare le calorie.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('weight.log')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field('weight')).focusNode!.hasFocus, isTrue);
    await tester.enterText(field('weight'), '76,5');
    await tester.pump();
    await tester.tap(field('save'));
    await tester.pumpAndSettle();
    expect(profile().weightKg, 76.5);
    expect(find.text('Aggiorna peso'), findsOneWidget);
  });
}
