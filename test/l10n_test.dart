import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/format.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  test('Italian and English have the same texts', () {
    Set<String> keys(String f) => (jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map)
        .keys
        .cast<String>()
        .where((k) => !k.startsWith('@'))
        .toSet();
    expect(keys('app_en.arb'), keys('app_it.arb'));
  });

  Future<Fmt> fmtFor(WidgetTester tester, Locale locale, Widget Function(Fmt) child) async {
    late Fmt fmt;
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: locale,
        theme: buildStillsetTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          fmt = Fmt.of(context);
          return Scaffold(body: child(fmt));
        }),
      ),
    ));
    return fmt;
  }

  testWidgets('the week screen speaks English', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    final fmt = await fmtFor(
      tester,
      const Locale('en'),
      (_) => WeekScreen(units: UnitSystem.metric, today: DateTime(2026, 12, 21)),
    );
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('MONDAY, DECEMBER 21'), findsOneWidget);
    expect(find.text('MON'), findsOneWidget);
    expect(find.text('Rest'), findsWidgets);
    expect(fmt.number(22.5), '22.5');
    expect(fmt.everyWeekday(DateTime.friday), 'Every Friday');
    expect(fmt.exercises(1), '1 exercise');
  });

  testWidgets('the language switch in Profile changes the app at once', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    await tester.pumpWidget(const _Host());
    expect(find.text('Profilo e impostazioni'), findsOneWidget);
    expect(find.textContaining('76,5 kg'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('profile.language')), 200);
    await tester.ensureVisible(find.byKey(const Key('profile.language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile.language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language.english')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Profile and settings'), findsOneWidget);
    expect(find.textContaining('76.5 kg'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('profile.units')), 200);
    await tester.ensureVisible(find.byKey(const Key('profile.units')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile.units')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('units.imperial')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.textContaining('168.7 lb'), findsOneWidget);
  });

  test('following the phone: Italian on Italian phones, English elsewhere', () {
    expect(AppLanguage.resolve(const Locale('it', 'IT')), const Locale('it'));
    expect(AppLanguage.resolve(const Locale('de')), const Locale('en'));
    expect(AppLanguage.resolve(null), const Locale('en'));
  });

  testWidgets('Italian formats', (tester) async {
    final fmt = await fmtFor(tester, const Locale('it'), (_) => const SizedBox());
    expect(fmt.number(22.5), '22,5');
    expect(fmt.date(DateTime(2026, 12, 21)), 'lunedì 21 dicembre');
    expect(fmt.weekdayShort(DateTime(2026, 12, 21)), 'LUN');
    expect(fmt.everyWeekday(DateTime.sunday), 'Tutte le domeniche');
    expect(fmt.exercises(6), '6 esercizi');
  });
}

/// Hosts the profile screen the way the app does, so a language change
/// rebuilds everything with the new locale.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  AppLanguage _language = AppLanguage.italian;
  Profile _profile = const Profile(
    name: 'Alberto',
    sex: Sex.male,
    units: UnitSystem.metric,
    heightCm: 178,
    weightKg: 76.5,
  );

  final _state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());

  @override
  Widget build(BuildContext context) => AppScope(
        state: _state,
        child: MaterialApp(
        locale: _language.locale,
        theme: buildStillsetTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: (locale, _) => AppLanguage.resolve(locale),
        home: Scaffold(
          body: ProfileScreen(
            profile: _profile,
            onProfileChanged: (p) => setState(() => _profile = p),
            language: _language,
            onLanguageChanged: (l) => setState(() => _language = l),
          ),
        ),
      ),
      );
}
