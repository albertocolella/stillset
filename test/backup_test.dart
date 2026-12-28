import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/backup_actions.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final now = DateTime(2026, 12, 21, 18);
  const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 180, weightKg: 78);

  SessionLog log(String id, DateTime at) => SessionLog(
        id: id,
        routineIds: const ['legs'],
        title: 'Gambe',
        startedAt: at,
        endedAt: at.add(const Duration(hours: 1)),
        activeTime: const Duration(hours: 1),
        sets: const [PerformedSet(exerciseId: 'Squat', name: 'Squat', setIndex: 0, reps: 10, weightKg: 60)],
        plannedExercises: 1,
      );

  Future<AppState> filled() async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore())..profile = profile;
    await state.saveRoutine(Routine(id: 'legs', name: 'Gambe', exercises: [
      RoutineExercise(exerciseId: 'Squat', name: 'Squat', kind: ExerciseKind.reps, sets: const [PlannedSet.reps(10)]),
    ]));
    for (var i = 0; i < 3; i++) {
      await state.saveSession(log('s$i', now.subtract(Duration(days: 10 - i))));
    }
    return state;
  }

  test('a backup file holds everything and reads back', () async {
    final state = await filled();
    final bytes = BackupFile.encode(state.storedData, profile: profile, now: now);
    final back = BackupFile.decode(bytes);
    expect(back.data.routines.single.name, 'Gambe');
    expect(back.data.sessions, hasLength(3));
    expect(back.profile!.weightKg, 78);
    expect(String.fromCharCodes(bytes), contains('"openset_routines"'));
    expect(BackupFile.fileName(now), 'stillset-2026-12-21.json');
  });

  test('a profile with skipped questions reads back as it was, and so does an old one', () async {
    final data = (await filled()).storedData;
    const skipped = Profile(units: UnitSystem.metric);
    expect(BackupFile.decode(BackupFile.encode(data, profile: skipped, now: now)).profile, skipped);
    // Written before the questions could be skipped.
    expect(
      Profile.fromJson(const {'name': 'Alberto', 'sex': 'male', 'units': 'metric', 'height_cm': 180, 'weight_kg': 78}),
      profile,
    );
  });

  test('other files are refused', () {
    expect(() => BackupFile.decode(Uint8List.fromList('hello'.codeUnits)), throwsFormatException);
    expect(() => BackupFile.decode(Uint8List.fromList('{"format":"x"}'.codeUnits)), throwsFormatException);
  });

  test('restore replaces the data but keeps this phone\'s settings', () async {
    final source = await filled();
    final bytes = BackupFile.encode(source.storedData, now: now);
    final target = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await target.markExported(now);
    await target.restore(BackupFile.decode(bytes).data);
    expect(target.routines.single.id, 'legs');
    expect(target.sessions, hasLength(3));
    expect(target.storedData.lastExport, now);
  });

  test('the reminder comes after a few workouts, at most once a month', () async {
    final state = await filled();
    expect(state.backupReminderDue(now), isTrue);
    await state.dismissBackupReminder(now);
    expect(state.backupReminderDue(now.add(const Duration(days: 29))), isFalse);
    expect(state.backupReminderDue(now.add(const Duration(days: 31))), isTrue);
    await state.markExported(now.add(const Duration(days: 31)));
    expect(state.backupReminderDue(now.add(const Duration(days: 40))), isFalse);
  });

  testWidgets('the reminder on the week screen exports the data', (tester) async {
    final state = await filled();
    String? savedName;
    BackupActions.save = (name, bytes) async {
      savedName = name;
      return true;
    };
    BackupActions.clock = () => now;
    addTearDown(() => BackupActions.clock = DateTime.now);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: Scaffold(body: WeekScreen(units: UnitSystem.metric, today: now)),
      ),
    ));
    expect(find.text('Metti al sicuro i tuoi dati'), findsOneWidget);
    expect(find.textContaining('Il backup di Android non include Stillset'), findsOneWidget);
    expect(find.textContaining('Con Pro'), findsNothing, reason: 'this build has no Pro to buy');
    await tester.ensureVisible(find.byKey(const Key('week.backupExport')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week.backupExport')));
    await tester.pumpAndSettle();
    expect(savedName, 'stillset-2026-12-21.json');
    expect(find.text('Dati esportati'), findsOneWidget);
    expect(find.byKey(const Key('week.backupReminder')), findsNothing);
  });
}
