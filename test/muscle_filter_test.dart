import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/muscle_parts.dart';
import 'package:stillset/screens/exercise_picker_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExerciseCatalog catalog;
  setUpAll(() async => catalog = await ExerciseCatalog.load(rootBundle));

  Set<String> found(Set<Enum> chosen) => {
        for (final e in catalog.all)
          if (matchesMuscles(e, chosen)) e.id,
      };

  test('every divided exercise is in the catalog, under its muscle', () {
    for (final MapEntry(key: part, value: ids) in partExercises.entries) {
      for (final id in ids) {
        expect(catalog.byId(id)?.primaryMuscles, contains(part.muscle), reason: '$id in ${part.name}');
      }
    }
  });

  test('a group counts whole until one of its muscles is chosen', () {
    final legs = found({MuscleGroup.legs});
    final glutes = found({MuscleGroup.legs, MusclePart.glutes});
    expect(legs, containsAll(glutes));
    expect(glutes, contains('Barbell_Hip_Thrust'));
    expect(glutes, isNot(contains('Barbell_Squat')), reason: 'only a secondary muscle there');
    expect(found({MuscleGroup.legs, MusclePart.glutes, MuscleGroup.neck}),
        glutes.union(found({MuscleGroup.neck})), reason: 'another group is not narrowed');
  });

  test('abdominals and obliques make the core', () {
    final abs = found({MuscleGroup.core, MusclePart.abdominals});
    final obliques = found({MuscleGroup.core, MusclePart.obliques});
    expect(abs.intersection(obliques), isEmpty);
    expect(abs.union(obliques), found({MuscleGroup.core}));
  });

  testWidgets('a group opens its muscles, and closing it lets them go', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: catalog, store: MemoryStore()),
      child: MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: const ExercisePickerScreen(),
      ),
    ));
    await tester.tap(find.byKey(const Key('picker.muscle')));
    await tester.pumpAndSettle();
    expect(find.text('Glutei'), findsNothing);

    Future<void> tap(String text) async {
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    String shown(Set<Enum> chosen) => 'Mostra ${found(chosen).length} esercizi';
    await tap('Gambe');
    expect(find.text('dietro la coscia'), findsOneWidget);
    expect(find.text(shown({MuscleGroup.legs})), findsOneWidget);
    await tap('Glutei');
    expect(find.text(shown({MuscleGroup.legs, MusclePart.glutes})), findsOneWidget);
    await tap('Glutei');
    expect(find.text(shown({MuscleGroup.legs})), findsOneWidget);
    await tap('Glutei');
    await tap('Gambe');
    expect(find.text('Glutei'), findsNothing);
    expect(find.text('Mostra ${catalog.all.length} esercizi'), findsOneWidget);
  });
}
