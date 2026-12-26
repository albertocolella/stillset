import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/screens/exercise_detail_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/body_muscles.dart';
import 'package:stillset/widgets/exercise_drawing.dart';
import 'package:stillset/widgets/muscle_section.dart';

import 'routine_flow_test.dart' show MemoryStore;

/// Made-up figures and drawing: the real ones are not in this repository.
class _Bundle extends CachingAssetBundle {
  _Bundle({required this.drawings});

  final bool drawings;

  @override
  Future<ByteData> load(String key) async {
    if (drawings && key == BodyMuscles.asset) {
      const body = {
        'front': {'lines': 'M0 0l9 0', 'muscles': {'chest': 'M0 0l50 0l0 50z', 'shoulders': 'M0 0l9 0l0 9z'}},
        'back': {'lines': 'M0 0l9 0', 'muscles': {'triceps': 'M0 0l50 0l0 50z'}},
      };
      return ByteData.sublistView(utf8.encode(jsonEncode({'female': body, 'male': body})));
    }
    if (drawings && key == ExerciseDrawingData.assetFor('Press')) {
      return ByteData.sublistView(utf8.encode(jsonEncode({'female': ['M0 0l9 0'], 'male': ['M0 0l9 0']})));
    }
    throw FlutterError('Unable to load asset: $key');
  }
}

void main() {
  const press = Exercise(
    id: 'Press',
    name: 'Press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.chest, Muscle.shoulders, Muscle.triceps],
  );

  Future<void> open(WidgetTester tester, {required bool drawings, Exercise exercise = press}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: DefaultAssetBundle(
          bundle: _Bundle(drawings: drawings),
          child: ExerciseDetailScreen.choosing(catalogEntry: exercise, picked: false),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder inSection(Finder f) => find.descendant(of: find.byType(MuscleSection), matching: f);

  testWidgets('front and back, with each muscle named once', (tester) async {
    await open(tester, drawings: true);
    final [front, back] = tester
        .widgetList<CustomPaint>(inSection(find.byType(CustomPaint)))
        .map((p) => p.painter)
        .whereType<BodyPainter>()
        .toList();
    expect((front.primary.length, front.secondary.length), (1, 1));
    expect((back.primary.length, back.secondary.length), (0, 1));
    for (final text in ['MUSCOLI', 'Davanti', 'Dietro', 'Principale', 'Petto', 'Secondari', 'Spalle', 'Tricipiti']) {
      expect(inSection(find.text(text)), findsOneWidget, reason: text);
    }
  });

  testWidgets('a tap on the small figure goes to the muscles', (tester) async {
    await open(tester, drawings: true);
    final names = inSection(find.text('Tricipiti'));
    expect(names.hitTestable(), findsNothing);
    await tester.tap(find.byType(BodyMuscles));
    await tester.pumpAndSettle();
    expect(names.hitTestable(), findsOneWidget);
  });

  testWidgets('without the drawings only the names', (tester) async {
    await open(tester, drawings: false);
    expect(inSection(find.text('Davanti')), findsNothing);
    expect(inSection(find.text('Petto')), findsOneWidget);
  });

  testWidgets('nothing for an exercise without muscles', (tester) async {
    await open(tester, drawings: true, exercise: const Exercise(id: 'custom_1', name: 'Mio', primaryMuscles: []));
    expect(find.text('MUSCOLI'), findsNothing);
  });
}
