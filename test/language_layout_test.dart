import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/history/history_stats.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/pro/pro_screen.dart';
import 'package:stillset/screens/alerts_intro_screen.dart';
import 'package:stillset/screens/body_weight_screen.dart';
import 'package:stillset/screens/edit_profile_screen.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/screens/exercise_detail_screen.dart';
import 'package:stillset/screens/exercise_picker_screen.dart';
import 'package:stillset/screens/exercise_sheet.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/screens/import_screen.dart';
import 'package:stillset/screens/info_screens.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/screens/session_detail_screen.dart';
import 'package:stillset/screens/week_recap_screen.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/screens/tutorial_intro_screen.dart';
import 'package:stillset/widgets/common.dart';
import 'package:stillset/widgets/days_ring.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/format.dart';
import 'package:stillset/widgets/hold_button.dart';
import 'package:stillset/workout/alert_permissions.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/session_log.dart';

import 'pro_test.dart' show FakePro;
import 'routine_flow_test.dart' show MemoryStore;

/// Opens the screens in every language on a small phone, with the app's own
/// fonts, and fails when a text doesn't fit. To look at them too:
/// `flutter test test/language_layout_test.dart --dart-define=SHOTS=folder`.
void main() {
  const shots = String.fromEnvironment('SHOTS');
  const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);
  final now = DateTime(2026, 12, 21, 9);
  late ExerciseCatalog catalog;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (family, file) in [('Inter', 'Inter'), ('SpaceGrotesk', 'SpaceGrotesk')]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
    catalog = await ExerciseCatalog.load(rootBundle);
  });

  // In Italian and German (long words) also with the largest text Android has.
  for (final (locale, textScale) in [
    for (final locale in AppLocalizations.supportedLocales) (locale, 1.0),
    (const Locale('it'), 2.0),
    (const Locale('de'), 2.0),
  ]) {
    final code = '${locale.languageCode}${textScale == 1 ? '' : '-large'}';
    testWidgets('every screen fits in $code', (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(720, 1440);
      addTearDown(tester.view.reset);

      final problems = <String>[];
      var place = '';
      final before = FlutterError.onError;
      FlutterError.onError = (d) => problems.add('$place: ${d.exceptionAsString().split('\n').first}');

      RoutineExercise ex(String id, List<PlannedSet> sets) => RoutineExercise(
          exerciseId: id, name: catalog.byId(id)!.nameFor(locale.languageCode), kind: sets.first.kind, sets: sets);
      final legs = Routine(id: 'legs', name: 'Legs and core', exercises: [
        ex('Goblet_Squat', List.filled(4, const PlannedSet.reps(10, weightKg: 20))),
        ex('Barbell_Bench_Press_-_Medium_Grip', List.filled(3, const PlannedSet.reps(8, weightKg: 52.5))),
        ex('Plank', List.filled(3, const PlannedSet.timed(Duration(seconds: 45)))),
      ]);
      final mobility = Routine(id: 'mob', name: 'Mobility', exercises: [
        ex('Plank', const [PlannedSet.timed(Duration(seconds: 60))]),
      ]);
      final state = AppState(
        catalog: catalog,
        store: MemoryStore(),
        data: StoredData(
          weekPlan: WeekPlan()
              .setWeekday(DateTime.monday, const DayPlan(routineIds: ['legs', 'mob'], linkedToNext: {0}))
              .setWeekday(DateTime.friday, const DayPlan(routineIds: ['legs'])),
        ),
      );
      await state.saveRoutine(legs);
      await state.saveRoutine(mobility);
      for (var w = 5; w >= 1; w--) {
        for (final d in [0, 4]) {
          final at = DateTime(2026, 12, 21 - 7 * w + d, 18, 10);
          await state.saveSession(SessionLog(
            id: 's$w$d',
            routineIds: const ['legs'],
            title: legs.name,
            startedAt: at,
            endedAt: at.add(const Duration(minutes: 46)),
            activeTime: const Duration(minutes: 46),
            plannedExercises: 3,
            sets: [
              for (final e in legs.exercises)
                for (final (k, s) in e.sets.indexed)
                  PerformedSet(
                    exerciseId: e.exerciseId,
                    name: e.name,
                    setIndex: k,
                    reps: s.reps,
                    duration: s.duration,
                    weightKg: s.weightKg == null ? null : s.weightKg! + 2.5 * (5 - w) + d,
                  ),
            ],
          ));
        }
      }
      await state.markRecapShown(DateTime(2026, 12, 14));

      final key = GlobalKey();
      Future<void> pump(Widget home, {bool pro = false}) => tester.pumpWidget(ProScope(
            pro: FakePro(unlocked: pro),
            child: AppScope(
              state: state,
              child: RepaintBoundary(
                key: key,
                child: MaterialApp(
                  key: UniqueKey(),
                  debugShowCheckedModeBanner: false,
                  locale: locale,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: buildStillsetTheme(),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
                    child: child!,
                  ),
                  home: home,
                ),
              ),
            ),
          ));

      Future<void> look(String name) async {
        place = name;
        await tester.pump(const Duration(milliseconds: 400));
        if (shots.isEmpty) return;
        for (final p in tester.allRenderObjects.whereType<RenderParagraph>()) {
          // Bold icons and long names are meant to be cut; the list helps to
          // spot a label that isn't.
          if (p.didExceedMaxLines) debugPrint('$code $name cut: ${p.text.toPlainText()}');
        }
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/$name-$code.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      Future<void> open(String name, Widget screen, {bool scroll = false}) async {
        place = name;
        await pump(screen);
        await look(name);
        if (!scroll) return;
        // Rows below the fold are laid out only once they are reached.
        for (var i = 2; i < 5; i++) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
          await look('$name$i');
        }
      }

      const skipped = Profile(units: UnitSystem.metric);
      Widget home([Profile shown = profile]) => HomeShell(
            profile: shown,
            onProfileChanged: (_) {},
            language: AppLanguage.values.firstWhere((l) => l.locale == locale),
            onLanguageChanged: (_) {},
            clock: () => now,
          );
      final l = await AppLocalizations.delegate.load(locale);

      // The first launch, step by step to the first routine.
      place = 'first';
      final before2 = state.profile;
      await pump(OnboardingScreen(onDone: (_) {}, stepsAfter: 1));
      await look('first1');
      final next = find.byKey(const Key('onboarding.next'));
      Future<void> choose(double x, double y) async {
        final ring = tester.getRect(find.byKey(const Key('ring.choice')));
        await tester.tapAt(ring.center + Offset(x, y) * ring.width * .45);
      }

      // The longest one, at eight o'clock; then the one at the bottom.
      await choose(-.87, .5);
      await look('first1-chosen');
      await tester.tap(next);
      await look('first2');
      await choose(0, 1);
      await look('first2-chosen');
      await tester.tap(next);
      for (final n in [3, 4, 5]) {
        await look('first$n');
        await tester.ensureVisible(find.byKey(const Key('ring.number')));
        final ring = tester.getRect(find.byKey(const Key('ring.number')));
        await tester.tapAt(ring.centerRight - Offset(ring.width * .08, 0));
        await look('first$n-chosen');
        await tester.tap(next);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await look('first6');
      // As long as it can be, and wide.
      await tester.enterText(find.byKey(const Key('onboarding.name')), 'Mmmmmmmmm Mmmmmmmmm Mmmmmmmmm Mmmmmmmmmm');
      await look('first6-long');
      await tester.tap(next);
      await look('first7');
      final days = tester.getRect(find.byType(DaysRing));
      await tester.tapAt(days.centerRight - Offset(days.width * .16, 0));
      await tester.tapAt(days.centerLeft + Offset(days.width * .16, 0));
      await look('first7-chosen');
      await tester.tap(next);
      await look('first8');
      await tester.tap(find.byType(SurfaceCard).first);
      await look('first8-chosen');
      state.profile = before2;
      await open(
        'alerts',
        AlertsIntroScreen(missing: AlertPermission.values, permissions: const LocalAlertPermissions(), onDone: () {}),
      );
      await open('tutorial', TutorialIntroScreen(onStart: () {}));
      await open('week', home(), scroll: true);
      for (final (name, tab) in [('routines', l.tabRoutines), ('history', l.tabHistory), ('profile', l.tabProfile)]) {
        place = name;
        await pump(home());
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text(tab).last);
        await look(name);
        if (name == 'routines') {
          await tester.tap(find.byKey(const Key('routines.exercises')));
          await look('exercises');
        }
        for (var i = 2; i < 5; i++) {
          await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -520));
          await look('$name$i');
        }
      }
      place = 'profileSkipped';
      await pump(home(skipped));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(l.tabProfile).last);
      await look('profileSkipped');
      await pump(home(), pro: true);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(l.tabProfile).last);
      await tester.pump(const Duration(milliseconds: 400));
      // Larger text pushes it further down the list.
      for (var i = 0; i < 10 && find.byKey(const Key('profile.language'), skipOffstage: false).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -300));
        await tester.pump();
      }
      await look('profileApp');
      await tester.ensureVisible(find.byKey(const Key('profile.colors'), skipOffstage: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile.colors')));
      await tester.pumpAndSettle();
      await look('colors');
      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('profile.language'), skipOffstage: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      await look('language');

      await open('weekEdit', Scaffold(body: WeekScreen(units: UnitSystem.metric, today: now)));
      await tester.ensureVisible(find.byKey(const Key('week.edit'), skipOffstage: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('week.edit')));
      await tester.pumpAndSettle();
      await look('dayMenu');
      await tester.tap(find.byKey(const Key('dayMenu.edit')));
      await tester.pumpAndSettle();
      for (var i = 2; i < 5; i++) {
        await look('weekEdit$i');
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -520));
      }
      // The pause: its button let go too early, then during and after.
      Widget week(int day) => Scaffold(body: WeekScreen(units: UnitSystem.metric, today: DateTime(2026, 12, day, 9)));
      await open('weekMissed', week(22));
      place = 'weekPause';
      await pump(home());
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.tabProfile).last);
      await tester.pumpAndSettle();
      final pause = find.byKey(const Key('profile.pause'), skipOffstage: false);
      for (var i = 0; i < 20 && pause.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(pause);
      await tester.pumpAndSettle();
      final held = await tester.startGesture(tester.getCenter(find.byType(HoldButton)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await held.up();
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('hold.otherWay'), skipOffstage: false));
      await look('weekPause');
      await tester.tap(find.byKey(const Key('hold.otherWay')));
      await tester.pumpAndSettle();
      await look('weekPauseConfirm');
      await state.pause(now);
      await open('weekPaused', week(23), scroll: true);
      await state.endPause(now);
      await open('editor', RoutineEditorScreen(routine: legs, units: UnitSystem.metric), scroll: true);
      for (final (name, info) in [('editorOptions', false), ('editorInfo', true)]) {
        await open(name, RoutineEditorScreen(routine: legs.copyWith(rounds: 2), units: UnitSystem.metric));
        await tester.tap(find.byKey(const Key('routine.options')));
        await tester.pumpAndSettle();
        if (info) {
          final ready = find.byIcon(Icons.info_outline_rounded).at(2);
          await tester.ensureVisible(ready);
          await tester.pumpAndSettle();
          await tester.tap(ready);
          await tester.pumpAndSettle();
        }
        await look(name);
        if (info) continue;
        for (var i = 2; i < 5; i++) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
          await look('$name$i');
        }
      }
      await open('newRoutine', const RoutineEditorScreen(units: UnitSystem.metric));
      await open('config', ExerciseConfigScreen(
          exercise: legs.exercises.first, units: UnitSystem.metric, routineRest: legs.restBetweenSets, hasNext: true), scroll: true);
      final treadmill = ex('Running_Treadmill_Incline', const [
        PlannedSet.timed(Duration(minutes: 10), incline: 1),
        PlannedSet.timed(Duration(minutes: 2), incline: 12.5),
      ]);
      await open('configIncline', ExerciseConfigScreen(
          exercise: treadmill, units: UnitSystem.metric, routineRest: legs.restBetweenSets, hasNext: false), scroll: true);
      await open('picker', const ExercisePickerScreen(), scroll: true);
      await open('pickerSingle', const ExercisePickerScreen(single: true));
      for (final filter in ['type', 'muscle', 'equipment']) {
        await open('filter.$filter', const ExercisePickerScreen());
        await tester.tap(find.byKey(Key('picker.$filter')));
        await tester.pump();
        await look('filter.$filter');
        if (filter == 'muscle') {
          // Every group open, with its single muscles.
          final fmt = Fmt.of(tester.element(find.byKey(const Key('filter.show'))));
          for (final g in MuscleGroup.values) {
            final tile = find.text(fmt.group(g)).last;
            await tester.ensureVisible(tile);
            await tester.tap(tile);
            await tester.pump();
            await look('filter.muscle.${g.name}');
          }
        }
        await tester.pumpWidget(const SizedBox());
      }
      await open('detail', ExerciseDetailScreen(
          exercise: legs.exercises[1], catalogEntry: catalog.byId(legs.exercises[1].exerciseId), header: '${l.setOfLong(2, 3)} · ${l.paused}'.toUpperCase(), goal: '${l.repCount(12)} · 102,5 kg', onNote: (_) {}, onSwap: (_) {}), scroll: true);
      await open('weight', LogWeightScreen(profile: profile, weights: const [], today: now));
      await open('editProfile', EditProfileScreen(profile: profile.copyWith(birthDate: const BirthDate.full(1990, 9, 27))), scroll: true);
      await open('editSkipped', const EditProfileScreen(profile: skipped, startAtWeight: true));
      await open('birthDate', EditProfileScreen(profile: profile.copyWith(birthDate: const BirthDate.full(1990, 9, 27))));
      await tester.tap(find.byKey(const Key('editProfile.birthDay')));
      await tester.pump();
      await look('birthDate');
      await tester.pumpWidget(const SizedBox());
      await open('import', const ImportScreen(units: UnitSystem.metric));
      // A file where every kind of thing differs.
      final other = AppState(catalog: catalog, store: MemoryStore(), data: state.storedData);
      await other.saveRoutine(legs.copyWith(name: '${legs.name} 2', rounds: 3), days: {1, 2, 3, 4, 5, 6, 7});
      await open('importConflicts', ImportScreen(
          units: UnitSystem.metric,
          pickFile: () async => BackupFile.encode(other.storedData, profile: profile.copyWith(name: 'A'), now: now)));
      await tester.tap(find.byKey(const Key('import.choose')));
      await tester.pump();
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await look('importConflicts$i');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
        await tester.pump();
      }
      expect(find.byKey(const Key('import.conflicts')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open('pro', const ProScreen(), scroll: true);
      await open('privacy', const PrivacyScreen(), scroll: true);
      await open('privacy_free', ProScope(pro: NoPro(), child: const PrivacyScreen()), scroll: true);
      await open('credits', const CreditsScreen(), scroll: true);
      await open('session', SessionDetailScreen(session: state.sessions.last, units: UnitSystem.metric), scroll: true);
      await open('recap', WeekRecapScreen(
          summary: HistoryStats(state.sessions, plan: state.weekPlan).week(DateTime(2026, 12, 14)),
          units: UnitSystem.metric), scroll: true);

      var t = now;
      Future<void> wait(int seconds, String name) async {
        t = t.add(Duration(seconds: seconds));
        await look(name);
      }

      place = 'playerIncline';
      await pump(PlayerScreen(routines: [Routine(id: 'run', name: 'Run', exercises: [treadmill])],
          units: UnitSystem.metric, alerts: const SilentRestAlerts(), clock: () => t));
      await wait(6, 'incline');
      await tester.pumpWidget(const SizedBox());

      place = 'player';
      final warmUp = Routine.fromJson({...legs.toJson(), 'id': 'skip'}).copyWith(isWarmUp: true, prependToEveryWorkout: true);
      await pump(PlayerScreen(
          key: UniqueKey(), routines: [warmUp, legs], units: UnitSystem.metric, alerts: const SilentRestAlerts(), clock: () => t));
      await tester.tap(find.byKey(const Key('player.menu')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await look('exerciseMenuWarmUp');
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final finger = await tester.startGesture(tester.getCenter(find.byKey(const Key('player.next'))));
      await tester.pump(const Duration(milliseconds: 1100));
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await look('skipRoutine');
      await tester.tap(find.byKey(const Key('player.skipRoutine')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await pump(PlayerScreen(
          key: UniqueKey(), routines: [legs], units: UnitSystem.metric, alerts: const SilentRestAlerts(), clock: () => t));
      await look('ready');
      await tester.tap(find.byKey(const Key('player.stats')));
      await tester.pump();
      await look('addWeight');
      await tester.tap(find.text(l.notNow));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await wait(6, 'reps');
      await tester.tap(find.byTooltip(l.moreReps));
      await tester.tap(find.byKey(const Key('player.weight')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await look('typeWeight');
      await tester.tap(find.text(l.cancel));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byTooltip(l.moreWeight));
      await tester.pump();
      await look('repsChanged');
      await tester.tap(find.byKey(const Key('player.menu')));
      await tester.pump();
      await look('exerciseMenu');
      await tester.tap(find.byKey(const Key('exerciseMenu.swap')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await look('alternatives');
      await tester.tap(find.descendant(
          of: find.byKey(const Key('alternatives.list')), matching: find.byIcon(Icons.swap_horiz_rounded)).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await look('swapped');
      await tester.tap(find.byKey(const Key('player.menu')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await look('exerciseMenuSwapped');
      await tester.tap(find.byKey(const Key('exerciseMenu.addSet')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(find.byKey(const Key('player.done')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      await wait(20, 'rest');
      await tester.tap(find.byKey(const Key('player.main')));
      await look('paused');
      // Paused, the ring keeps breathing: nothing ever settles.
      await tester.tap(find.byKey(const Key('player.stop')));
      await tester.pump();
      await look('stop');
      await tester.tap(find.byKey(const Key('player.saveAndEnd')));
      await tester.pump(const Duration(seconds: 1));
      await look('summary');
      await tester.pumpWidget(const SizedBox());

      place = 'warmUp';
      t = now;
      await pump(PlayerScreen(
          routines: [mobility.copyWith(isWarmUp: true, prependToEveryWorkout: true), legs],
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => t));
      await wait(6, 'warmUp');
      await wait(80, 'warmUpDone');
      expect(find.text(l.warmUpDoneTitle), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await open('warmUpRoutine',
          RoutineEditorScreen(routine: mobility.copyWith(isWarmUp: true, prependToEveryWorkout: true), units: UnitSystem.metric),
          scroll: true);

      const own = Exercise(
          id: 'custom_1', name: 'Bulgarian split squat', custom: true, equipment: ['dumbbell', 'bands'], primaryMuscles: [Muscle.quadriceps]);
      await open('ownExercise', Builder(
          builder: (context) => Scaffold(
              body: TextButton(onPressed: () => showExerciseSheet(context, exercise: own), child: const Text('open')))));
      await tester.tap(find.text('open'));
      await tester.pump();
      await look('ownExercise');
      final sheet = find.descendant(of: find.byType(BottomSheet), matching: find.byType(SingleChildScrollView));
      for (var i = 2; i < 5; i++) {
        await tester.drag(sheet, const Offset(0, -400));
        await look('ownExercise$i');
      }
      await tester.tap(find.byKey(const Key('exercise.delete')));
      await tester.pump();
      await look('ownExerciseDelete');
      await tester.pumpWidget(const SizedBox());

      FlutterError.onError = before;
      expect(problems, isEmpty);
    });
  }
}
