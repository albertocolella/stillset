import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/main.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/alerts_intro_screen.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/widgets/first_run_guide.dart';
import 'package:stillset/workout/alert_permissions.dart';

import 'alert_permissions_test.dart' show FakePermissions;
import 'routine_flow_test.dart' show MemoryStore;

/// Android's back during the tutorial.
void main() {
  final stay = find.byKey(const Key('tutorial.stay'));
  final leave = find.byKey(const Key('tutorial.leave'));
  final today = find.byKey(Key('week.day.${DateTime.now().weekday}'));
  final lit = find.byWidgetPredicate((w) => w is PulsingHalo && w.lit);

  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  Future<ProfileStore> open(WidgetTester tester, {bool known = false, GuideStep? step, FakePermissions? permissions}) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final store = ProfileStore(SharedPreferencesAsync());
    if (known) await store.save(const Profile(units: UnitSystem.metric));
    if (step != null) await store.saveGuideStep(step);
    await tester.pumpWidget(StillsetApp(
      profileStore: store,
      loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      alertPermissions: permissions ?? FakePermissions({}),
    ));
    await tester.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  /// Whether Android closes the app on a back from the first page.
  bool closesApp(WidgetTester tester) {
    final home = tester.widget<PopScope>(find.byWidgetPredicate((w) => w is PopScope, skipOffstage: false).first);
    return home.canPop;
  }

  testWidgets('back asks, and leaving keeps the page and what was typed', (tester) async {
    final store = await open(tester, known: true, step: GuideStep.today);
    expect(closesApp(tester), isFalse);
    await tap(tester, today);
    await tap(tester, find.byKey(const Key('assign.newRoutine')));
    final name = find.byKey(const Key('routine.name'));
    await tester.enterText(name, 'Gambe');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(lit, findsWidgets);

    await back(tester);
    expect(leave, findsOneWidget);
    await back(tester);
    expect(leave, findsNothing, reason: 'back closes the question, and stays');
    expect(lit, findsWidgets);
    await back(tester);
    await tap(tester, stay);
    expect(await store.loadGuideStep(), isNotNull);

    await back(tester);
    await tap(tester, leave);
    expect(find.byType(RoutineEditorScreen), findsOneWidget);
    expect(tester.widget<TextField>(name).controller!.text, 'Gambe');
    expect(lit, findsNothing);
    expect(await store.loadGuideStep(), isNull);
    expect(closesApp(tester), isTrue);

    // From here on it is the usual back, with the usual question.
    await back(tester);
    expect(leave, findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('the arrow at the top goes back without asking', (tester) async {
    await open(tester, known: true, step: GuideStep.today);
    await tap(tester, today);
    await tap(tester, find.byType(BackButton));
    expect(leave, findsNothing);
    expect(today, findsOneWidget);
    expect(lit, findsOneWidget);
  });

  testWidgets('among the first questions the answers stay, and all are still needed', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('tutorial.start')));
    expect(closesApp(tester), isFalse);
    await tap(tester, find.text('kg · cm'));
    await tester.enterText(find.byKey(const Key('onboarding.height')), '178');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    // Over a sheet, back closes the sheet.
    await tap(tester, find.byKey(const Key('onboarding.birthYear')));
    await back(tester);
    expect(find.byKey(const Key('birth.done')), findsNothing);
    expect(leave, findsNothing);

    await back(tester);
    await tap(tester, leave);
    expect(tester.widget<OnboardingScreen>(find.byType(OnboardingScreen)).guided, isFalse);
    expect(find.text('178'), findsOneWidget);
    expect(lit, findsNothing);
    expect(closesApp(tester), isTrue);
  });

  testWidgets('from the first screen, back asks too and leads to the questions without halo', (tester) async {
    final store = await open(tester);
    expect(closesApp(tester), isFalse);
    await back(tester);
    expect(leave, findsOneWidget);
    await back(tester);
    expect(leave, findsNothing);
    expect(find.byKey(const Key('tutorial.start')), findsOneWidget);
    await back(tester);
    await tap(tester, leave);
    final questions = tester.widget<OnboardingScreen>(find.byType(OnboardingScreen));
    expect(questions.guided, isFalse);
    expect(lit, findsNothing);
    expect(closesApp(tester), isTrue);

    questions.onDone(const Profile(units: UnitSystem.metric));
    await tester.pumpAndSettle();
    expect(today, findsOneWidget);
    expect(lit, findsNothing);
    expect(await store.loadGuideStep(), isNull);
  });

  testWidgets('the questions lead to the guide', (tester) async {
    final store = await open(tester);
    await tap(tester, find.byKey(const Key('tutorial.start')));
    tester.widget<OnboardingScreen>(find.byType(OnboardingScreen)).onDone(const Profile(units: UnitSystem.metric));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('guide.halo.today')), findsOneWidget);
    expect(await store.loadGuideStep(), GuideStep.today);
    expect(closesApp(tester), isFalse);
  });

  testWidgets('the alerts come between the first screen and the questions, and can be skipped', (tester) async {
    final both = AlertPermission.values.toSet();
    final permissions = FakePermissions({...both});
    await open(tester, permissions: permissions);
    await tap(tester, find.byKey(const Key('tutorial.start')));
    expect(find.byType(AlertsIntroScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    // Back asks here too, once at a time, and leaves the screen where it is.
    await back(tester);
    await back(tester);
    expect(leave, findsNothing);
    await back(tester);
    await tap(tester, leave);
    expect(find.byType(AlertsIntroScreen), findsOneWidget);
    expect(closesApp(tester), isTrue);

    await tap(tester, find.byKey(const Key('alerts.skip')));
    expect(tester.widget<OnboardingScreen>(find.byType(OnboardingScreen)).guided, isFalse);
    expect(permissions.calls, isEmpty);
    expect(await AlertPermissions.asked(), isFalse, reason: 'a workout may ask once more');
  });

  testWidgets('"Attiva" asks Android for both, and a workout asks no more', (tester) async {
    final permissions = FakePermissions(AlertPermission.values.toSet());
    await open(tester, permissions: permissions);
    await tap(tester, find.byKey(const Key('tutorial.start')));
    await tap(tester, find.byKey(const Key('alerts.allow')));
    expect(permissions.calls, ['ask', 'settings exactAlarms']);
    expect(tester.widget<OnboardingScreen>(find.byType(OnboardingScreen)).guided, isTrue);
    expect(await AlertPermissions.asked(), isTrue);
  });

  testWidgets('once the guide has ended by itself, back is the usual one', (tester) async {
    await open(tester, known: true, step: GuideStep.today);
    tester.widget<GuideScope>(find.byType(GuideScope)).notifier!.finish();
    await tester.pumpAndSettle();
    expect(closesApp(tester), isTrue);
  });
}
