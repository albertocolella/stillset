import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/health_sync.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/session_log.dart';

import 'history_stats_test.dart' show session;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

class FakeHealth implements HealthSync {
  HealthAvailability available = HealthAvailability.ready;
  bool grant = true;
  final written = <String>[];
  final deleted = <String>[];

  @override
  bool get supported => true;

  @override
  Future<HealthAvailability> availability() async => available;

  @override
  Future<void> install() async {}

  @override
  Future<bool> connect() async => grant;

  @override
  Future<bool> writeSession(SessionLog log) async {
    written.add(log.id);
    return true;
  }

  @override
  Future<void> deleteSession(String id) async => deleted.add(id);
}

void main() {
  late FakeHealth health;
  // Test sessions have ids like "s2026-12-08T18:00:00.000a": keep the letter.
  List<String> letters(List<String> ids) => [for (final id in ids) id.substring(id.length - 1)];
  late AppState state;

  setUp(() async {
    health = FakeHealth();
    state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore(), health: health);
    await state.saveSession(session(DateTime(2026, 12, 8, 18), squatKg: 20, id: 'a'));
    await state.saveSession(session(DateTime(2026, 12, 15, 18), squatKg: 20, id: 'b'));
  });

  test('nothing is sent until Health Connect is turned on', () {
    expect(health.written, isEmpty);
    expect(state.healthConnect, isFalse);
  });

  test('turning it on sends the history, then every new workout', () async {
    final result = await state.setHealthConnect(true);
    expect(result.outcome, HealthConnectOutcome.connected);
    expect(result.sent, 2);
    expect(state.healthConnect, isTrue);
    expect((state.store as MemoryStore).saved!.healthConnect, isTrue);

    await state.saveSession(session(DateTime(2026, 12, 18, 18), squatKg: 22.5, id: 'c'));
    expect(letters(health.written), ['a', 'b', 'c']);
    await state.deleteSession(state.sessions[1].id);
    expect(letters(health.deleted), ['b']);

    await state.setHealthConnect(false);
    await state.saveSession(session(DateTime(2026, 12, 19, 18), squatKg: 22.5, id: 'd'));
    expect(letters(health.written), ['a', 'b', 'c'], reason: 'turned off: nothing more is sent');
  });

  test('no permission, no Health Connect: the switch stays off', () async {
    health.grant = false;
    expect((await state.setHealthConnect(true)).outcome, HealthConnectOutcome.denied);
    health.available = HealthAvailability.needsInstall;
    expect((await state.setHealthConnect(true)).outcome, HealthConnectOutcome.needsInstall);
    health.available = HealthAvailability.unavailable;
    expect((await state.setHealthConnect(true)).outcome, HealthConnectOutcome.unavailable);
    expect(state.healthConnect, isFalse);
    expect(health.written, isEmpty);
  });

  testWidgets('the switch in Profilo connects and says how many workouts were sent', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    await tester.pumpWidget(AppScope(
      state: state,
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
    await tester.scrollUntilVisible(find.byKey(const Key('profile.health')), 200);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile.health')));
    await tester.pumpAndSettle();
    expect(find.text('Collegato: 2 allenamenti inviati'), findsOneWidget);
    expect(state.healthConnect, isTrue);
  });
}
