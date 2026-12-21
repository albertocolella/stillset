import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/profile.dart';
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

  testWidgets('Italian formats', (tester) async {
    final fmt = await fmtFor(tester, const Locale('it'), (_) => const SizedBox());
    expect(fmt.number(22.5), '22,5');
    expect(fmt.date(DateTime(2026, 12, 21)), 'lunedì 21 dicembre');
    expect(fmt.weekdayShort(DateTime(2026, 12, 21)), 'LUN');
    expect(fmt.everyWeekday(DateTime.sunday), 'Tutte le domeniche');
    expect(fmt.exercises(6), '6 esercizi');
  });
}
