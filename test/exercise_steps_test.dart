import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_detail_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/exercise_steps.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  test('every file has 2 to 4 short steps for exercises of the catalog', () {
    final ids = {for (final e in jsonDecode(File('assets/data/exercises.json').readAsStringSync()) as List) e['id']};
    final files = Directory('assets/data').listSync().whereType<File>().where((f) => f.path.contains('steps_'));
    expect(files, isNotEmpty);
    for (final file in files) {
      final all = (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
      expect(all.keys.toSet().difference(ids), isEmpty, reason: file.path);
      for (final MapEntry(:key, :value) in all.entries) {
        final steps = (value as List).cast<String>();
        expect(steps.length, inInclusiveRange(2, 4), reason: key);
        for (final step in steps) {
          expect(step.trim(), allOf(step, isNotEmpty, endsWith('.')), reason: key);
          expect(step.length, lessThanOrEqualTo(120), reason: '$key: $step');
        }
      }
    }
  });

  Future<void> open(WidgetTester tester, String id, Locale locale) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1600);
    addTearDown(tester.view.reset);
    // A file this big is decoded in an isolate, which needs real time.
    await tester.runAsync(() => ExerciseSteps.load(rootBundle, locale.languageCode, id));
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: ExerciseDetailScreen(
          exercise: RoutineExercise(
            exerciseId: id,
            name: id,
            kind: ExerciseKind.reps,
            sets: const [PlannedSet.reps(5)],
            note: 'La mia nota',
          ),
          catalogEntry: null,
          header: '',
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the notes are above how to do the exercise', (tester) async {
    await open(tester, 'Pushups', const Locale('it'));
    final step = find.textContaining('Piega i gomiti');
    expect(step, findsOneWidget);
    expect(tester.getTopLeft(step).dy, greaterThan(tester.getTopLeft(find.text('La mia nota')).dy));
    // Under the steps: they are general guidance.
    final notice = find.textContaining('indicazioni generali');
    expect(tester.getTopLeft(notice).dy, greaterThan(tester.getTopLeft(step).dy));
  });

  testWidgets('without the steps there are only the notes', (tester) async {
    await open(tester, 'custom_1', const Locale('it'));
    expect(find.text('COME SI FA'), findsNothing);
    expect(find.text('Come si fa'), findsNothing);
    expect(find.textContaining('indicazioni generali'), findsNothing);
    expect(find.text('La mia nota'), findsOneWidget);
  });
}
