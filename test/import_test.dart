import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/stored_data.dart';
import 'package:stillset/import/import_plan.dart';
import 'package:stillset/import/other_apps.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/import_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

const strongCsv = '''Date,Workout Name,Duration,Exercise Name,Set Order,Weight,Reps,Distance,Seconds,Notes,Workout Notes,RPE
2026-12-14 18:02:11,Gambe,1h 5m,Squat (Barbell),W,40,10,0,0,,,
2026-12-14 18:02:11,Gambe,1h 5m,Squat (Barbell),1,80,8,0,0,,,
2026-12-14 18:02:11,Gambe,1h 5m,Squat (Barbell),2,80,7,0,0,,,
2026-12-14 18:02:11,Gambe,1h 5m,Plank,1,0,0,0,60,,,
2026-12-16 07:30:00,"Petto, spalle",45m,Bench Press (Barbell),1,60,10,0,0,"nota, con virgola",,
''';

const hevyCsv = '''"title","start_time","end_time","description","exercise_title","superset_id","exercise_notes","set_index","set_type","weight_kg","reps","distance_km","duration_seconds","rpe"
"Push","21 Dec 2026, 18:00","21 Dec 2026, 19:10","","Bench Press (Barbell)","","",0,"warmup",40,10,,,
"Push","21 Dec 2026, 18:00","21 Dec 2026, 19:10","","Bench Press (Barbell)","","",1,"normal",70,8,,,
"Push","21 Dec 2026, 18:00","21 Dec 2026, 19:10","","Bench Press (Barbell)","","",2,"failure",70,6,,,
"Push","21 Dec 2026, 18:00","21 Dec 2026, 19:10","","Dead Hang","","",0,"normal",,,,45,
''';

const fitNotesCsv = '''Date,Exercise,Category,Weight (lbs),Reps,Distance,Distance Unit,Time
2026-12-10,Barbell Curl,Biceps,100,10,,,
2026-12-10,Barbell Curl,Biceps,100,9,,,
2026-12-11,Running (Treadmill),Cardio,,,5,km,0:30:00
''';

const genericCsv = '''data;esercizio;ripetizioni;peso
21/12/2026;Squat bulgaro;10;12,5
21/12/2026;Squat bulgaro;10;12,5
''';

Map<String, Object?> gymManeBackup() => {
      'profile': {},
      'custom': [
        {'id': 'c1', 'n': 'Hip Thrust Machine', 'p': 'glutes', 'e': 'Machine'},
      ],
      'routines': [
        {
          'id': 'r1',
          'n': 'Gambe',
          'ex': ['sq', 'c1', 'unknown', 'sq#2'],
          's': {'sq': 4},
          'p': {
            'c1': [
              {'r': 12, 'w': 50.0},
              {'r': 10, 'w': 55.0},
            ],
          },
          'r': {'c1': 120},
          'notes': {'sq': 'Talloni giù'},
        },
        {'id': 'r2', 'n': 'Vecchia', 'ex': ['sq'], 'a': true},
      ],
      'weeklyPlan': {'1': 'r1', '3': 'r1'},
      'sessions': [
        {
          'd': '2026-12-14T18:00:00.000',
          'dur': 3600,
          'r': 'r1',
          'ex': [
            {
              'id': 'sq',
              'n': 'Barbell Squat',
              'p': 'quads',
              's': [
                {'r': 10, 'w': 40.0, 'k': 1},
                {'r': 8, 'w': 80.0},
                {'r': 8, 'w': 80.0},
              ],
            },
            {
              'id': 'pl',
              'n': 'Plank',
              'p': 'abs',
              's': [
                {'r': 0, 'w': 0, 't': 60},
              ],
            },
          ],
        },
      ],
    };

void main() {
  final known = [
    const Exercise(id: 'Barbell_Squat', name: 'Barbell Squat', primaryMuscles: [Muscle.quadriceps]),
    const Exercise(id: 'Barbell_Bench_Press', name: 'Barbell Bench Press', primaryMuscles: [Muscle.chest]),
    const Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], category: 'strength'),
  ];
  var counter = 0;
  String newId(String prefix) => '${prefix}_${counter++}';

  ImportPlan plan(ImportedData data,
          {List<Routine> routines = const [], WeekPlan? week, List<SessionLog> history = const []}) =>
      ImportPlan.build(data,
          mine: StoredData(sessions: history, routines: routines, weekPlan: week), catalog: known, newId: newId);

  group('reading other apps', () {
    test('Strong: one workout per date and name, warm-ups left out', () {
      final data = parseOtherAppExport(bytes(strongCsv));
      expect(data.source, ImportSource.strong);
      expect(data.workouts, hasLength(2));
      final legs = data.workouts.first;
      expect(legs.title, 'Gambe');
      expect(legs.start, DateTime(2026, 12, 14, 18, 2, 11));
      expect(legs.end, DateTime(2026, 12, 14, 19, 7, 11));
      expect(legs.sets.map((s) => s.reps), [8, 7, null]);
      expect(legs.sets.last.seconds, 60);
      expect(legs.sets.first.weightKg, 80);
      expect(data.workouts.last.title, 'Petto, spalle');
    });

    test('Strong weights without a unit follow the profile units', () {
      final data = parseOtherAppExport(bytes(strongCsv), units: UnitSystem.imperial);
      expect(data.workouts.first.sets.first.weightKg, closeTo(36.29, 0.01));
    });

    test('Hevy: dates like "21 Dec 2026, 18:00", timed sets, warm-ups out', () {
      final data = parseOtherAppExport(bytes(hevyCsv));
      expect(data.source, ImportSource.hevy);
      final w = data.workouts.single;
      expect(w.start, DateTime(2026, 12, 21, 18));
      expect(w.end, DateTime(2026, 12, 21, 19, 10));
      expect(w.sets.map((s) => s.exercise), ['Bench Press (Barbell)', 'Bench Press (Barbell)', 'Dead Hang']);
      expect(w.sets.last.seconds, 45);
    });

    test('FitNotes: pounds become kilos, one workout per day', () {
      final data = parseOtherAppExport(bytes(fitNotesCsv));
      expect(data.source, ImportSource.fitnotes);
      expect(data.workouts, hasLength(2));
      expect(data.workouts.first.sets.first.weightKg, closeTo(45.36, 0.01));
      expect(data.workouts.first.sets.first.muscle, 'Biceps');
      expect(data.workouts.last.sets.single.seconds, 1800);
    });

    test('a CSV with Italian columns, semicolons and decimal commas', () {
      final data = parseOtherAppExport(bytes(genericCsv));
      expect(data.source, ImportSource.generic);
      final w = data.workouts.single;
      expect(w.start, DateTime(2026, 12, 21));
      expect(w.sets.map((s) => s.weightKg), [12.5, 12.5]);
    });

    test('GymMane backup: sessions, routines and the weekly plan', () {
      final data = parseOtherAppExport(bytes(jsonEncode(gymManeBackup())));
      expect(data.source, ImportSource.gymmane);
      final w = data.workouts.single;
      expect(w.title, 'Gambe', reason: 'named after its routine');
      expect(w.end, DateTime(2026, 12, 14, 19));
      expect(w.sets.map((s) => s.reps), [8, 8, null]);
      expect(w.sets.last.seconds, 60);

      final r = data.routines.single;
      expect(r.name, 'Gambe');
      expect(r.exercises.map((e) => e.name), ['Barbell Squat', 'Hip Thrust Machine', 'Barbell Squat'],
          reason: 'exercises never logged nor custom have no name and are left out');
      expect(r.exercises.first.sets, hasLength(4));
      expect(r.exercises.first.note, 'Talloni giù');
      expect(r.exercises[1].sets.map((s) => s.weightKg), [50, 55]);
      expect(r.exercises[1].restSeconds, 120);
      expect(data.weekdays, {1: ['r1'], 3: ['r1']});
    });

    test('GymMane .zip backup', () {
      final archive = Archive()..add(ArchiveFile.string('gymmane.json', jsonEncode(gymManeBackup())));
      final zip = Uint8List.fromList(ZipEncoder().encode(archive));
      expect(parseOtherAppExport(zip).routines, hasLength(1));
    });

    test('files that are none of these are refused', () {
      expect(() => parseOtherAppExport(bytes('ciao,mondo\n1,2\n')), throwsFormatException);
      expect(() => parseOtherAppExport(bytes('{"foo": 1}')), throwsFormatException);
    });
  });

  group('import plan', () {
    test("GymMane's CSV has only history, and the plan says so", () {
      const csv = 'date,exercise,muscle,set,reps,weight_kg,volume_kg,est_1rm_kg,distance_km,duration_s,set_type,rpe,rir,note\n'
          '2026-12-14,Banded Row,back,1,15,20,300,30,,,normal,,,\n'
          '2026-12-15,Side Plank,obliques,1,0,0,0,0,,20,normal,,,\n';
      final p = plan(parseOtherAppExport(bytes(csv)));
      expect(p.source, ImportSource.gymmane);
      expect(p.sessions, hasLength(2));
      expect(p.fileHasRoutines, isFalse);
      expect(plan(parseOtherAppExport(bytes(jsonEncode(gymManeBackup())))).fileHasRoutines, isTrue);
    });

    test('names match the catalog however they are written; others become yours once', () {
      final p = plan(parseOtherAppExport(bytes(strongCsv)));
      expect(p.sessions, hasLength(2));
      final ids = {for (final s in p.sessions) for (final set in s.sets) set.exerciseId};
      expect(ids, containsAll(['Barbell_Squat', 'Plank', 'Barbell_Bench_Press']));
      expect(p.newExercises, isEmpty);

      final g = plan(parseOtherAppExport(bytes(genericCsv)));
      expect(g.newExercises.single.name, 'Squat bulgaro');
      expect(g.sessions.single.sets.map((s) => s.setIndex), [0, 1]);
    });

    test('the same file twice adds nothing the second time', () {
      final data = parseOtherAppExport(bytes(hevyCsv));
      final first = plan(data);
      final second = plan(data, history: first.sessions);
      expect(second.sessions, isEmpty);
      expect(second.skippedWorkouts, 1);
      expect(second.isEmpty, isTrue);
    });

    test('a routine and a weekday already used are asked about; free weekdays are set', () {
      final data = parseOtherAppExport(bytes(jsonEncode(gymManeBackup())));
      final p = plan(data);
      final r = p.routines.single;
      expect(r.exercises.first.exerciseId, 'Barbell_Squat');
      expect(r.exercises[1].restBetweenSets, const Duration(seconds: 120));
      expect(r.exercises.first.restBetweenSets, isNull);
      expect(p.newExercises.map((e) => e.name), ['Hip Thrust Machine']);
      expect(p.newExercises.single.primaryMuscles, [Muscle.glutes]);
      expect(p.weekdays.keys, [1, 3]);

      final existing = Routine(id: 'mine', name: 'gambe', exercises: const []);
      final busy = WeekPlan().setWeekday(3, const DayPlan(routineIds: ['other']));
      final again = plan(data, routines: [existing], week: busy);
      expect(again.routines, isEmpty);
      expect(again.weekdays, {1: const DayPlan(routineIds: ['mine'])});
      expect(again.conflicts.map((c) => c.kind), [ImportConflictKind.routine, ImportConflictKind.weekday]);
      expect(again.proposal, isEmpty, reason: 'what is on the phone is proposed');

      final (kept, _) = again.resolve(again.proposal);
      expect(kept.routines.single.exercises, isEmpty);
      expect(kept.weekPlan.forWeekday(3).routineIds, ['other']);
      expect(kept.customExercises, isEmpty, reason: 'only the routine left out used it');

      final (taken, _) = again.resolve({...again.conflicts});
      expect(taken.routines.single.id, 'mine');
      expect(taken.routines.single.exercises, hasLength(3));
      expect(taken.customExercises.single.name, 'Hip Thrust Machine');
      expect(taken.weekPlan.forWeekday(3).routineIds, ['mine']);
    });
  });

  Future<void> openImport(WidgetTester tester, AppState state, FileReader pickFile) async {
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => ImportScreen(units: UnitSystem.metric, pickFile: pickFile),
              )),
              child: const Text('apri'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
  }

  testWidgets('pick a file, see what it holds, import it', (tester) async {
    final state = AppState(catalog: ExerciseCatalog(known), store: MemoryStore());
    var file = bytes('non è un export');
    await openImport(tester, state, () async => file);

    await tester.tap(find.byKey(const Key('import.choose')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('import.error')), findsOneWidget);

    file = bytes(strongCsv);
    await tester.tap(find.byKey(const Key('import.choose')));
    await tester.pumpAndSettle();
    expect(find.text('DATI DI STRONG'), findsOneWidget);
    expect(find.textContaining('2 allenamenti'), findsOneWidget);

    await tester.tap(find.byKey(const Key('import.confirm')));
    await tester.pumpAndSettle();
    expect(state.sessions, hasLength(2));
    expect(find.text('Importazione fatta'), findsOneWidget);
  });

  testWidgets('a Stillset file adds to what is there, and asks about what differs', (tester) async {
    Routine routine(String id, int reps) => Routine(id: id, name: id, exercises: [
          RoutineExercise(
            exerciseId: 'Plank',
            name: 'Plank',
            kind: ExerciseKind.reps,
            sets: List.filled(reps, const PlannedSet.reps(10)),
          ),
        ]);
    final source = AppState(catalog: ExerciseCatalog(known), store: MemoryStore());
    for (final r in [routine('Gambe', 4), routine('Petto', 4), routine('Nuova', 3)]) {
      await source.saveRoutine(r);
    }
    var file = BackupFile.encode(source.storedData, now: DateTime(2026, 12, 21));

    final state = AppState(catalog: ExerciseCatalog(known), store: MemoryStore());
    await state.saveRoutine(routine('Gambe', 2));
    await state.saveRoutine(routine('Petto', 2));
    await openImport(tester, state, () async => file);

    await tester.tap(find.byKey(const Key('import.choose')));
    await tester.pumpAndSettle();
    expect(find.text('DATI DI STILLSET'), findsOneWidget);
    expect(find.text('1 routine'), findsOneWidget);
    expect(find.text('2 cose sono diverse da quelle che hai qui'), findsOneWidget);
    expect(find.text('Qui: 1 esercizio, 2 serie\nNel file: 1 esercizio, 4 serie'), findsNWidgets(2));
    expect(state.routines, hasLength(2), reason: 'nothing is saved before the yes');

    // Made by a newer Stillset: refused, not read as something else.
    final stillset = file;
    file = bytes('{"format":"stillset-backup","version":99,"data":{}}');
    await tester.tap(find.text('Scegli un altro file'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('import.error')), findsOneWidget);

    file = stillset;
    await tester.tap(find.byKey(const Key('import.choose')));
    await tester.pumpAndSettle();
    final second = find.descendant(of: find.byKey(const Key('import.conflict.1')), matching: find.text('Dal file'));
    await tester.ensureVisible(second);
    await tester.pumpAndSettle();
    await tester.tap(second);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('import.confirm')));
    await tester.pumpAndSettle();
    expect({for (final r in state.routines) r.name: r.exercises.single.sets.length}, {'Gambe': 2, 'Petto': 4, 'Nuova': 3});
    expect(find.text('Importazione fatta'), findsOneWidget);
  });
}
