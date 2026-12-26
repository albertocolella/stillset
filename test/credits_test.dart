import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/screens/info_screens.dart';
import 'package:stillset/widgets/body_muscles.dart';

/// An app with the exercise drawings, or without: they are not in this repository.
class _Bundle extends CachingAssetBundle {
  _Bundle({required this.drawings});

  final bool drawings;

  @override
  Future<ByteData> load(String key) async {
    if (drawings && key == BodyMuscles.asset) return ByteData.sublistView(utf8.encode('{}'));
    throw FlutterError('Unable to load asset: $key');
  }
}

void main() {
  for (final drawings in [true, false]) {
    testWidgets('credits ${drawings ? 'name' : 'leave out'} the drawings when the build has ${drawings ? 'them' : 'none'}',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DefaultAssetBundle(bundle: _Bundle(drawings: drawings), child: const CreditsScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('open source, under the Apache'), findsOneWidget);
      expect(find.textContaining('drawings are © Alberto Colella'), drawings ? findsOneWidget : findsNothing);
    });
  }
}
