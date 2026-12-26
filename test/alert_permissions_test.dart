import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/main.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/alerts_intro_screen.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/screens/tutorial_intro_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/alert_permissions.dart';
import 'package:stillset/workout/rest_alerts.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

class FakePermissions extends AlertPermissions {
  FakePermissions(this.lacking, {this.says = true});

  final Set<AlertPermission> lacking;

  /// The answer to Android's request.
  final bool says;
  final calls = <String>[];

  @override
  Future<List<AlertPermission>> missing() async => AlertPermission.values.where(lacking.contains).toList();

  @override
  Future<bool> askNotifications() async {
    calls.add('ask');
    if (says) lacking.remove(AlertPermission.notifications);
    return says;
  }

  @override
  Future<void> openSettings(AlertPermission permission) async {
    calls.add('settings ${permission.name}');
    lacking.remove(permission);
  }
}

class RecordingAlerts extends SilentRestAlerts {
  final asked = <bool>[];

  @override
  Future<void> prepare({bool ask = true}) async => asked.add(ask);
}

const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);

void main() {
  const both = {AlertPermission.notifications, AlertPermission.exactAlarms};
  final allow = find.byKey(const Key('alerts.allow'));
  final skip = find.byKey(const Key('alerts.skip'));

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The app's own fonts: the test font is far wider.
    for (final (family, file) in [('Inter', 'Inter'), ('SpaceGrotesk', 'SpaceGrotesk')]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  /// Opens the app for the first time and answers the tutorial's screen.
  Future<void> openFirst(WidgetTester tester, FakePermissions permissions, {bool tutorial = true}) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // The guide's halo never stops: with the animations off it settles.
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(StillsetApp(
      profileStore: ProfileStore(SharedPreferencesAsync()),
      loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      alertPermissions: permissions,
    ));
    await tester.pumpAndSettle();
    if (find.byType(TutorialIntroScreen).evaluate().isEmpty) return;
    await tester.tap(find.byKey(Key(tutorial ? 'tutorial.start' : 'tutorial.skip')));
    await tester.pumpAndSettle();
  }

  Future<List<bool>> asked() async => [for (final p in AlertPermission.values) await AlertPermissions.asked(p)];

  testWidgets('one "Attiva" asks for notifications, then for exact alarms, then goes on to the questions', (tester) async {
    final permissions = FakePermissions({...both});
    await openFirst(tester, permissions);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(permissions.calls, isEmpty, reason: 'Android asks only after "Attiva"');
    expect(find.textContaining('Alarms & reminders'), findsOneWidget);
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect(permissions.calls, ['ask', 'settings exactAlarms']);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(await asked(), [true, true]);
  });

  testWidgets('"Non ora" goes on to the questions without Android asking anything', (tester) async {
    final permissions = FakePermissions({...both});
    await openFirst(tester, permissions);
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(permissions.calls, isEmpty);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(await asked(), [true, true]);
  });

  testWidgets('a refusal, or a phone without exact alarms to allow, ends with the notifications', (tester) async {
    for (final permissions in [
      FakePermissions({...both}, says: false),
      FakePermissions({AlertPermission.notifications}),
    ]) {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      await openFirst(tester, permissions);
      await tester.tap(allow);
      await tester.pumpAndSettle();
      expect(permissions.calls, ['ask']);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('with the notifications already on, only exact alarms are asked for', (tester) async {
    final permissions = FakePermissions({AlertPermission.exactAlarms});
    await openFirst(tester, permissions);
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect(permissions.calls, ['settings exactAlarms']);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('with nothing to allow the questions come at once', (tester) async {
    await openFirst(tester, FakePermissions({}));
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('the tutorial can be skipped, the alerts and the questions cannot', (tester) async {
    for (final tutorial in [true, false]) {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      await openFirst(tester, FakePermissions({...both}), tutorial: tutorial);
      expect(find.byType(AlertsIntroScreen), findsOneWidget);
      await tester.tap(skip);
      await tester.pumpAndSettle();
      final questions = tester.widget<OnboardingScreen>(find.byType(OnboardingScreen));
      expect(questions.guided, tutorial);

      // Closed halfway, it starts over; the alerts are not asked again.
      await openFirst(tester, FakePermissions({}), tutorial: tutorial);
      tester.widget<OnboardingScreen>(find.byType(OnboardingScreen)).onDone(profile);
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);
      final halo = find.byKey(const Key('guide.halo.today'));
      expect(halo, tutorial ? findsOneWidget : findsNothing);

      // From then on the app opens on Settimana.
      await openFirst(tester, FakePermissions({}));
      expect(find.byType(HomeShell), findsOneWidget);
      expect(halo, tutorial ? findsOneWidget : findsNothing);
    }
  });

  Future<void> pump(WidgetTester tester, Widget home) => tester.pumpWidget(AppScope(
        state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: home,
        ),
      ));

  testWidgets('a workout asks only people who were never asked, once', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final alerts = RecordingAlerts();
    final routine = Routine(id: 'r', name: 'R', exercises: [
      RoutineExercise(exerciseId: 'e', name: 'E', kind: ExerciseKind.reps, sets: const [PlannedSet.reps(10)]),
    ]);
    for (var i = 0; i < 2; i++) {
      await pump(tester, PlayerScreen(key: UniqueKey(), routines: [routine], units: UnitSystem.metric, alerts: alerts));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
    }
    expect(alerts.asked, [true, false]);
  });

  testWidgets('Profilo says that alerts are off and opens the settings', (tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final permissions = FakePermissions({...both});
    await pump(
      tester,
      Scaffold(
        body: ProfileScreen(
          profile: profile,
          onProfileChanged: (_) {},
          language: AppLanguage.system,
          onLanguageChanged: (_) {},
          alertPermissions: permissions,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final note = find.byKey(const Key('prefs.alerts.off'));
    Future<void> comeBack() async {
      await tester.tap(find.byKey(const Key('prefs.alerts.openSettings')));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    expect(find.descendant(of: note, matching: find.textContaining('spente')), findsOneWidget);
    await comeBack();
    expect(find.descendant(of: note, matching: find.textContaining('in ritardo')), findsOneWidget);
    await comeBack();
    expect(note, findsNothing);
    expect(permissions.calls, ['settings notifications', 'settings exactAlarms']);
  });
}
