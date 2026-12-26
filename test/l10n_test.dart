import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/format.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  test('every language has the same texts, with the same values in them', () {
    Set<String> keys(String f) => (jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map)
        .keys
        .cast<String>()
        .where((k) => !k.startsWith('@'))
        .toSet();
    final placeholder = RegExp(r'\{(\w+)(?=[,}])');
    // The words of a plural are in braces too: they are not values.
    Set<String> values(String text) =>
        {for (final m in placeholder.allMatches(text.replaceAll(RegExp(r'(=\d+|other|\d)\{[^{}]*\}'), ''))) m[1]!};
    Map<String, Object?> texts(String f) =>
        (jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map).cast<String, Object?>();
    final italian = texts('app_it.arb');
    for (final locale in AppLocalizations.supportedLocales) {
      final file = 'app_${locale.languageCode}.arb';
      expect(keys(file), keys('app_it.arb'), reason: file);
      for (final MapEntry(:key, :value) in texts(file).entries) {
        if (key.startsWith('@')) continue;
        expect(values(value! as String), values(italian[key]! as String), reason: '$key in $file');
      }
    }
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
    expect(fmt.weekday(DateTime.friday), 'Friday');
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

  testWidgets('the body of the drawings starts from the gender and can be changed apart from it', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    await tester.pumpWidget(const _Host());
    final row = find.byKey(const Key('profile.drawings'));
    await tester.scrollUntilVisible(row, 200);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(find.descendant(of: row, matching: find.text('Uomo')), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawings.female')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: row, matching: find.text('Donna')), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    // The gender above stays.
    expect(find.textContaining('Uomo · '), findsOneWidget);
  });

  test('following the phone: its language if the app has it, or English', () {
    expect(AppLanguage.resolve(const Locale('it', 'IT')), const Locale('it'));
    expect(AppLanguage.resolve(const Locale('pt', 'PT')), const Locale('pt'));
    expect(AppLanguage.resolve(const Locale('es', 'MX')), const Locale('es'));
    expect(AppLanguage.resolve(const Locale('de', 'AT')), const Locale('de'));
    expect(AppLanguage.resolve(const Locale('fr', 'CA')), const Locale('fr'));
    expect(AppLanguage.resolve(const Locale('nl')), const Locale('en'));
    expect({for (final l in AppLanguage.values) ?l.locale}, AppLocalizations.supportedLocales.toSet());
    expect(AppLanguage.resolve(null), const Locale('en'));
  });

  testWidgets('Italian formats', (tester) async {
    final fmt = await fmtFor(tester, const Locale('it'), (_) => const SizedBox());
    expect(fmt.number(22.5), '22,5');
    expect(fmt.date(DateTime(2026, 12, 21)), 'lunedì 21 dicembre');
    expect(fmt.weekdayShort(DateTime(2026, 12, 21)), 'LUN');
    expect(fmt.weekday(DateTime.sunday), 'domenica');
    expect([for (var d = 1; d <= 7; d++) fmt.weekdayLetter(d)].join(), 'LMMGVSD');
    expect(fmt.exercises(6), '6 esercizi');
    expect(fmt.dayMonth(DateTime(2026, 12, 1)), '1 dicembre');
    expect(fmt.weekRange(DateTime(2026, 12, 28)), '28 dic–3 gen');
  });

  for (final (code, date, day, week, weeks, number) in [
    ('es', 'lunes, 21 de diciembre', '21 de diciembre', '21–27 dic', '28 dic–3 ene', '22,5'),
    ('pt', 'segunda-feira, 21 de dezembro', '21 de dezembro', '21–27 dez.', '28 dez.–3 jan.', '22,5'),
    ('de', 'Montag, 21. Dezember', '21. Dezember', '21.–27. Dez', '28. Dez–3. Jan', '22,5'),
    ('fr', 'lundi 21 décembre', '21 décembre', '21–27 déc.', '28 déc.–3 janv.', '22,5'),
  ]) {
    testWidgets('formats in $code', (tester) async {
      final fmt = await fmtFor(tester, Locale(code), (_) => const SizedBox());
      expect(fmt.date(DateTime(2026, 12, 21)), date);
      expect(fmt.dayMonth(DateTime(2026, 12, 21)), day);
      expect(fmt.weekRange(DateTime(2026, 12, 21)), week);
      expect(fmt.weekRange(DateTime(2026, 12, 28)), weeks);
      expect(fmt.number(22.5), number);
      expect(fmt.midSentence('Set'), code == 'de' ? 'Set' : 'set');
      const own = Exercise(id: 'custom_1', name: 'x', equipment: ['dumbbell'], primaryMuscles: []);
      expect(fmt.exerciseSubtitle(own), code == 'de' ? 'Kurzhanteln' : fmt.equipment('dumbbell').toLowerCase());
    });
  }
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
