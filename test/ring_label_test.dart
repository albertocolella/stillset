import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/l10n/verb_names.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/ring_verb.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/sides.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/workout/rest_alerts.dart';

import 'routine_flow_test.dart' show MemoryStore;

/// "Gamba destra", "Spingi" and the like, in every language: whole, on one line, inside
/// the ring and never so small as to be hard to read from afar.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExerciseCatalog catalog;
  setUpAll(() async {
    catalog = await ExerciseCatalog.load(rootBundle);
    for (final f in ['Inter', 'SpaceGrotesk']) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      await (FontLoader(f)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final (size, scale) in [(const Size(384, 800), 1.0), (const Size(360, 640), 1.0), (const Size(360, 780), 1.5)]) {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('the side fits in the ring: $locale, $size, text x$scale', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        // The longest verb of the language, on a real exercise.
        final l = lookupAppLocalizations(locale);
        double width(RingVerb v) => (TextPainter(
              text: TextSpan(text: l.verb(v).toUpperCase(), style: StillsetFonts.label().copyWith(fontSize: 17)),
              textDirection: TextDirection.ltr,
            )..layout())
                .width;
        final longest = RingVerb.values.reduce((a, b) => width(a) >= width(b) ? a : b);
        final verbId = catalog.all.firstWhere((e) => RingVerb.of(e) == longest).id;
        for (final (id, kind) in [
          (verbId, ExerciseKind.reps),
          (verbId, ExerciseKind.time),
          ('Bodyweight_Split_Squat', ExerciseKind.reps),
          ('One-Arm_Dumbbell_Row', ExerciseKind.reps),
          ('Side_Bridge', ExerciseKind.time),
          ('Dumbbell_Lunges', ExerciseKind.reps),
        ]) {
          var now = DateTime(2026, 12, 27, 9);
          final alternating = id == 'Dumbbell_Lunges';
          final verb = id == verbId;
          await tester.pumpWidget(AppScope(
            key: UniqueKey(),
            state: AppState(catalog: catalog, store: MemoryStore()),
            child: MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildStillsetTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: PlayerScreen(
                routines: [
                  Routine(id: 'r', name: 'R', readyCountdown: const Duration(seconds: 5), exercises: [
                    RoutineExercise(
                      exerciseId: id,
                      name: 'X',
                      kind: kind,
                      sets: [
                        kind == ExerciseKind.reps
                            ? const PlannedSet.reps(113)
                            : const PlannedSet.timed(Duration(seconds: 30)),
                      ],
                      sideMode: switch (id) {
                        _ when verb => SideMode.together,
                        _ when alternating => SideMode.alternating,
                        _ => SideMode.oneAtATime,
                      },
                    ),
                  ]),
                ],
                units: UnitSystem.metric,
                alerts: const SilentRestAlerts(),
                clock: () => now,
              ),
            ),
          ));

          void check() {
            final ring = tester.getRect(find.byType(ProgressRing).first);
            final inner = ring.width / 2 * .925 - 12;
            final texts = [
              find.byKey(const Key('player.ringLabel')),
              if (alternating) find.textContaining('56-57'),
            ];
            for (final text in texts) {
              final box = tester.getRect(text);
              final said = tester.widget<Text>(text);
              final drawn = box.height / tester.getSize(text).height * said.style!.fontSize!;
              final where = '"${said.data}": ${drawn.toStringAsFixed(1)} px, ring ${ring.width.round()}';
              for (final corner in [box.topLeft, box.topRight, box.bottomLeft, box.bottomRight]) {
                expect((corner - ring.center).distance, lessThan(inner), reason: where);
              }
              // On a very short screen the whole ring is small, whatever it says.
              if (ring.width > 200) expect(drawn, greaterThan(said.style!.fontSize! * .68), reason: where);
            }
            expect(tester.takeException(), isNull);
          }

          Future<void> later(int ms) async {
            now = now.add(Duration(milliseconds: ms));
            await tester.pump(Duration(milliseconds: ms));
            await tester.pump(const Duration(milliseconds: 300));
          }

          await later(100);
          await later(5500);
          check();
          if (verb) {
            expect(find.text(l.verb(longest).toUpperCase()), findsOneWidget);
            continue;
          }
          if (kind == ExerciseKind.time) {
            await later(30000);
            check();
          }
          if (!alternating) {
            await tester.tap(find.byTooltip(AppLocalizations.of(tester.element(find.byType(ProgressRing).first)).skip));
            await later(700);
            check();
          }
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }
}
