import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/alerts_intro_screen.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/profile_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/alert_permissions.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';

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

  /// A workout with one set, already past its "Pronto".
  Future<WorkoutEngine> openWorkout(WidgetTester tester, FakePermissions permissions, {bool timed = true}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final engine = WorkoutEngine(
      now: DateTime.now(),
      firstReady: Duration.zero,
      routines: [
        Routine(id: 'r', name: 'R', exercises: [
          RoutineExercise(
            exerciseId: 'e',
            name: 'E',
            kind: timed ? ExerciseKind.time : ExerciseKind.reps,
            sets: [timed ? const PlannedSet.timed(Duration(minutes: 5)) : const PlannedSet.reps(10)],
          ),
        ]),
      ],
    );
    await pump(
      tester,
      PlayerScreen(
        key: UniqueKey(),
        routines: engine.routines,
        restored: engine,
        units: UnitSystem.metric,
        alerts: const SilentRestAlerts(),
        alertPermissions: permissions,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    return engine;
  }

  Future<void> leaveAndComeBack(WidgetTester tester) async {
    for (final s in const [
      AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, //
      AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  final screen = find.byType(AlertsIntroScreen);

  testWidgets('coming back to a running timer asks once, and the workout waits', (tester) async {
    final permissions = FakePermissions({...both});
    final engine = await openWorkout(tester, permissions);
    expect(screen, findsNothing, reason: 'nothing is asked when a workout starts');
    await leaveAndComeBack(tester);
    expect(screen, findsOneWidget);
    expect(find.textContaining('Sveglie e promemoria'), findsOneWidget);
    expect(engine.isPaused, isTrue);
    expect(permissions.calls, isEmpty, reason: 'Android asks only after "Attiva"');
    await tap(tester, allow);
    expect(permissions.calls, ['ask', 'settings exactAlarms']);
    expect(screen, findsNothing);
    expect(engine.isPaused, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"Non ora" is not asked again, whatever is still missing', (tester) async {
    final permissions = FakePermissions({...both});
    final engine = await openWorkout(tester, permissions);
    await leaveAndComeBack(tester);
    await tap(tester, skip);
    expect(screen, findsNothing);
    expect(engine.isPaused, isFalse);
    await leaveAndComeBack(tester);
    expect(screen, findsNothing);
    expect(permissions.calls, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nothing is asked without a timer, or with nothing to allow', (tester) async {
    await openWorkout(tester, FakePermissions({...both}), timed: false);
    await leaveAndComeBack(tester);
    expect(screen, findsNothing);
    final engine = await openWorkout(tester, FakePermissions({}));
    await leaveAndComeBack(tester);
    expect(screen, findsNothing);
    expect(engine.isPaused, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a refusal, or a phone without exact alarms to allow, ends with the notifications', (tester) async {
    for (final permissions in [
      FakePermissions({...both}, says: false),
      FakePermissions({AlertPermission.notifications}),
    ]) {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      await openWorkout(tester, permissions);
      await leaveAndComeBack(tester);
      await tap(tester, allow);
      expect(permissions.calls, ['ask']);
      expect(screen, findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with the notifications already on, only exact alarms are asked for', (tester) async {
    final permissions = FakePermissions({AlertPermission.exactAlarms});
    await openWorkout(tester, permissions);
    await leaveAndComeBack(tester);
    await tap(tester, allow);
    expect(permissions.calls, ['settings exactAlarms']);
    await tester.pumpWidget(const SizedBox());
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
