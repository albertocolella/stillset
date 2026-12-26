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
  Future<AlertPermission?> missing() async => AlertPermission.values.where(lacking.contains).firstOrNull;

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

  Future<void> answerQuestions(WidgetTester tester, FakePermissions permissions, {bool skip = false}) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // The guide's halo never stops: with the animations off it settles.
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(StillsetApp(
      profileStore: ProfileStore(SharedPreferencesAsync()),
      loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      alertPermissions: permissions,
    ));
    await tester.pumpAndSettle();
    if (skip) {
      await tester.tap(find.byKey(const Key('onboarding.skip')));
    } else {
      tester.widget<OnboardingScreen>(find.byType(OnboardingScreen)).onDone(profile);
    }
    await tester.pumpAndSettle();
  }

  Future<List<bool>> asked() async => [for (final p in AlertPermission.values) await AlertPermissions.asked(p)];

  testWidgets('"Attiva" asks Android, then for exact alarms, then goes on to the tutorial', (tester) async {
    final permissions = FakePermissions({...both});
    await answerQuestions(tester, permissions);
    expect(find.byType(HomeShell), findsNothing);
    expect(permissions.calls, isEmpty, reason: 'Android asks only after "Attiva"');
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect(permissions.calls, ['ask']);
    expect(find.byType(AlertsIntroScreen), findsOneWidget);
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect(permissions.calls, ['ask', 'settings exactAlarms']);
    expect(find.byType(TutorialIntroScreen), findsOneWidget);
    expect(await asked(), [true, true]);
  });

  testWidgets('"Non ora" goes on to the tutorial without Android asking anything', (tester) async {
    final permissions = FakePermissions({...both});
    await answerQuestions(tester, permissions);
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(permissions.calls, isEmpty);
    expect(find.byType(TutorialIntroScreen), findsOneWidget);
    expect(await asked(), [true, true]);
  });

  testWidgets('a refusal, or a phone without exact alarms to allow, skips the second page', (tester) async {
    for (final permissions in [
      FakePermissions({...both}, says: false),
      FakePermissions({AlertPermission.notifications}),
    ]) {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      await answerQuestions(tester, permissions);
      await tester.tap(allow);
      await tester.pumpAndSettle();
      expect(permissions.calls, ['ask']);
      expect(find.byType(TutorialIntroScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('with nothing to allow the questions lead straight to the tutorial', (tester) async {
    await answerQuestions(tester, FakePermissions({}));
    expect(find.byType(TutorialIntroScreen), findsOneWidget);
  });

  testWidgets('"Salta" leads on in the same way, and the questions do not come back', (tester) async {
    await answerQuestions(tester, FakePermissions({...both}), skip: true);
    expect(find.byType(AlertsIntroScreen), findsOneWidget);
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(find.byType(TutorialIntroScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(StillsetApp(
      profileStore: ProfileStore(SharedPreferencesAsync()),
      loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      alertPermissions: FakePermissions({}),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(TutorialIntroScreen), findsOneWidget);
  });

  testWidgets('the tutorial is announced until it is started or skipped, and starts or goes with it', (tester) async {
    final start = find.byKey(const Key('tutorial.start'));
    final skip = find.byKey(const Key('tutorial.skip'));
    final halo = find.byKey(const Key('guide.halo.today'));
    Future<void> reopen() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(StillsetApp(
        profileStore: ProfileStore(SharedPreferencesAsync()),
        loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        alertPermissions: FakePermissions({}),
      ));
      await tester.pumpAndSettle();
    }

    await answerQuestions(tester, FakePermissions({}));
    // Closed before choosing: it is still there.
    await reopen();
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.byType(HomeShell), findsOneWidget);
    expect(halo, findsOneWidget);

    await reopen();
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(find.byType(HomeShell), findsOneWidget);
    expect(halo, findsNothing);
    await reopen();
    expect(find.byType(TutorialIntroScreen), findsNothing);
    expect(halo, findsNothing);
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
