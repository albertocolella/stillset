import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/screens/info_screens.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'pro_test.dart' show FakePro;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  test('the public privacy pages say what the app says', () {
    for (final (arb, doc) in [
      ('app_en.arb', 'privacy.md'),
      for (final code in ['it', 'es', 'pt', 'de', 'fr']) ('app_$code.arb', 'privacy-$code.md'),
    ]) {
      final texts = (jsonDecode(File('lib/l10n/$arb').readAsStringSync()) as Map).cast<String, Object?>();
      final page = File('docs/$doc').readAsStringSync();
      for (final e in texts.entries) {
        if (e.key.startsWith('privacy') && e.key != 'privacyTileHint' && e.value is String) {
          expect(page, contains(e.value as String), reason: '${e.key} differs in docs/$doc');
        }
      }
    }
  });

  test('the public safety notices say what the app says', () {
    for (final code in ['en', 'it', 'es', 'pt', 'de', 'fr']) {
      final texts = (jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map).cast<String, Object?>();
      final page = File('docs/notices${code == 'en' ? '' : '-$code'}.md').readAsStringSync();
      for (final key in ['Title', 'TrainTitle', 'TrainBody', 'LiabilityTitle', 'LiabilityBody']) {
        expect(page, contains(texts['notices$key']! as String), reason: 'notices$key differs in $code');
      }
    }
  });

  test('only the texts of Pro, hidden in a build without it, mention Pro or its backup', () {
    final allowed = RegExp(r'^(pro[A-Z]|testPro|contactPro|backupReminderPro$|weightWithPro$)');
    for (final code in ['en', 'it', 'es', 'pt', 'de', 'fr']) {
      final texts = (jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map).cast<String, Object?>();
      for (final e in texts.entries) {
        if (e.key.startsWith('@') || allowed.hasMatch(e.key)) continue;
        expect(e.value, isNot(matches(RegExp(r'\bPro\b|PRO\b|Google Drive'))), reason: '${e.key} in $code');
      }
    }
  });

  testWidgets('the policy talks about the store and Drive only in a build with Pro', (tester) async {
    Future<void> show(Pro pro) => tester.pumpWidget(ProScope(
          pro: pro,
          child: MaterialApp(
            key: UniqueKey(),
            locale: testLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildStillsetTheme(),
            home: const PrivacyScreen(),
          ),
        ));
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 12000);
    view.devicePixelRatio = 3;
    await show(NoPro());
    expect(find.textContaining(RegExp(r'\bPro\b|Drive')), findsNothing);
    expect(find.text('Copie che esporti'), findsOneWidget);
    await show(FakePro());
    expect(find.textContaining('Google Drive'), findsWidgets);
    expect(find.text('Copie che esporti'), findsNothing);
  });

  testWidgets('Profilo opens the privacy policy and the credits', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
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
    ));
    await tester.scrollUntilVisible(find.byKey(const Key('profile.credits')), 200);
    await tester.tap(find.byKey(const Key('profile.privacy')));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyScreen), findsOneWidget);
    expect(find.text('In breve'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile.notices')));
    await tester.pumpAndSettle();
    expect(find.byType(NoticesScreen), findsOneWidget);
    expect(find.text('Responsabilità'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile.credits')));
    await tester.pumpAndSettle();
    expect(find.textContaining('free-exercise-db'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('credits.licenses')), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byKey(const Key('credits.licenses')));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
