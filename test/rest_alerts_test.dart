import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/l10n/app_localizations_en.dart';
import 'package:stillset/l10n/app_localizations_it.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';

void main() {
  final at = DateTime(2026, 12, 21, 18);
  final it = AppLocalizationsIt();

  test('alert texts say what starts', () {
    expect(
      alertTexts(UpcomingAlert(at: at, kind: AlertKind.work, exerciseName: 'Panca piana', setNumber: 2, setCount: 3), it),
      ('Panca piana', 'Serie 2 di 3 · tocca a te'),
    );
    expect(
      alertTexts(UpcomingAlert(at: at, kind: AlertKind.work, exerciseName: 'Plank', setNumber: 1, setCount: 1), it),
      ('Plank', 'Tocca a te'),
    );
    expect(
      alertTexts(
        UpcomingAlert(
          at: at,
          kind: AlertKind.rest,
          exerciseName: 'Panca piana',
          setNumber: 2,
          restLength: const Duration(seconds: 90),
        ),
        it,
      ),
      ('Recupero 1:30', 'Poi: Panca piana · serie 2'),
    );
    expect(alertTexts(UpcomingAlert(at: at, kind: AlertKind.finished), AppLocalizationsEn()).$1, 'Workout finished');
  });
}
