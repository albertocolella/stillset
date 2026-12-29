import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/database.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/models/body_weight.dart';
import 'package:stillset/models/common_exercises.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/sides.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/workout/session_log.dart';

SessionLog workout(int n) => SessionLog(
      id: 'session_$n',
      routineIds: ['legs', 'core'],
      title: "Gambe e core d'inverno 💪",
      startedAt: DateTime.utc(2026, 1, 1, 7, 30, 0, 0, 123).add(Duration(days: n)).toLocal(),
      endedAt: DateTime.utc(2026, 1, 1, 8, 15).add(Duration(days: n)).toLocal(),
      activeTime: const Duration(minutes: 41, seconds: 7),
      plannedExercises: 3,
      sets: [
        PerformedSet(exerciseId: 'Squat', name: 'Squat', setIndex: 0, reps: 12, weightKg: 20, type: SetType.warmUp),
        PerformedSet(exerciseId: 'Squat', name: 'Squat', setIndex: 1, reps: 8, weightKg: 62.5 + n),
        const PerformedSet(exerciseId: 'Lunge', name: 'Affondi', setIndex: 0, reps: 10, side: BodySide.left),
        const PerformedSet(
            exerciseId: 'Plank', name: 'Plank', setIndex: 0, duration: Duration(seconds: 45), insteadOf: 'Crunch'),
      ],
    );

Routine routine(String id, {String name = 'Gambe'}) => Routine(id: id, name: name, exercises: [
      RoutineExercise(
        exerciseId: 'Squat',
        name: 'Squat',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(8, weightKg: 62.5)],
        note: 'Talloni giù',
      ),
    ]);

/// Something in every part of the data.
StoredData everything({int workouts = 5}) => StoredData(
      routines: [routine('legs'), routine('core', name: 'Core')],
      weekPlan: WeekPlan().setWeekday(DateTime.monday, const DayPlan(routineIds: ['legs', 'core'], linkedToNext: {0})),
      customExercises: const [
        Exercise(id: 'custom_1', name: 'Sacco', primaryMuscles: [Muscle.glutes], custom: true, photo: 'photo_1.jpg'),
      ],
      sessions: [for (var i = 0; i < workouts; i++) workout(i)],
      weights: [for (var i = 1; i < 6; i++) WeightEntry(day: DateTime(2026, 12, i), kg: 70 + i / 10)],
      lastRecapWeek: DateTime(2026, 12, 14),
      healthConnect: true,
      lastExport: DateTime(2026, 12, 2, 10),
      lastBackupReminder: DateTime(2026, 12, 3, 10),
      swipesLearned: {SwipeRow.sets},
      ringTurned: true,
      exerciseOrder: ExerciseOrder.values.last,
    );

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('stillset_db'));
  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File('${dir.path}/$name');
  Future<StoredData> reopen() => LocalStore(dir).load();
  AppState appState(LocalStore store, StoredData data) =>
      AppState(catalog: ExerciseCatalog(const []), store: store, data: data);

  /// Looks into the database as it is on the disk.
  T look<T>(T Function(Database db) action) {
    final db = sqlite3.open('${dir.path}/stillset.db');
    try {
      return action(db);
    } finally {
      db.close();
    }
  }

  Future<LocalStore> saved(StoredData data) async {
    final store = LocalStore(dir);
    await store.save(data);
    return store;
  }

  group('from the file of the older versions', () {
    test('everything moves, and the old file stays as it was', () async {
      final old = everything();
      final text = jsonEncode(old.toJson());
      file('stillset.json').writeAsStringSync(text);

      expect((await LocalStore(dir).load()).toJson(), old.toJson());
      expect((await reopen()).toJson(), old.toJson(), reason: 'now from the database');
      expect(file('stillset.json').readAsStringSync(), text);
    });

    test('it is read only once', () async {
      file('stillset.json').writeAsStringSync(jsonEncode(everything().toJson()));
      final store = LocalStore(dir);
      final state = appState(store, await store.load());
      await state.deleteSession('session_2');
      expect((await reopen()).sessions.map((s) => s.id), ['session_0', 'session_1', 'session_3', 'session_4']);
    });

    test('a move cut short starts again', () async {
      file('stillset.json').writeAsStringSync(jsonEncode(everything().toJson()));
      file('stillset.db.new').writeAsStringSync('half a file');
      expect((await LocalStore(dir).load()).toJson(), everything().toJson());
      expect((await reopen()).sessions, hasLength(5));
    });

    test('a workout with the id of another one is kept', () async {
      final twice = StoredData(sessions: [workout(1), workout(1)]);
      file('stillset.json').writeAsStringSync(jsonEncode(twice.toJson()));
      await LocalStore(dir).load();
      expect((await reopen()).sessions, hasLength(2));
    });

    test('a database that cannot be written does not close the app out', () async {
      file('stillset.json').writeAsStringSync(jsonEncode(everything().toJson()));
      // A folder in its place, like a full disk, makes the writing fail.
      Directory('${dir.path}/stillset.db.new/x').createSync(recursive: true);
      final store = LocalStore(dir);
      final data = await store.load();
      expect(data.sessions, hasLength(5));

      Directory('${dir.path}/stillset.db.new').deleteSync(recursive: true);
      await appState(store, data).saveSession(workout(9));
      expect((await reopen()).sessions, hasLength(6));
    });
  });

  group('saving', () {
    test('the first save makes the database, with everything', () async {
      await saved(everything());
      expect((await reopen()).toJson(), everything().toJson());
    });

    test('a finished workout is added without touching the others', () async {
      final store = await saved(everything());
      List<Object?> rows() => look((db) => [for (final r in db.select('SELECT row, id FROM sessions')) r.values]);
      final before = rows();
      // Whoever rewrites or deletes an old workout fails.
      look((db) => db.execute('''
        CREATE TRIGGER a BEFORE DELETE ON sessions BEGIN SELECT RAISE(ABORT, 'deleted'); END;
        CREATE TRIGGER b BEFORE UPDATE ON sessions BEGIN SELECT RAISE(ABORT, 'changed'); END;
      '''));
      final state = appState(store, await store.load());
      await state.saveSession(workout(7));
      expect(rows().take(5), before);
      expect(rows(), hasLength(6));
    });

    test('changes and deletions reach the database', () async {
      final store = await saved(everything());
      final state = appState(store, await store.load());
      await state.saveSession(workout(8), replaces: 'session_4');
      await state.deleteSession('session_0');
      await state.logWeight(DateTime(2026, 12, 3), 99);
      await state.deleteRoutine('core');
      await state.deleteCustomExercise(state.customExercises.single);
      final back = await reopen();
      expect(back.toJson(), state.storedData.toJson());
      expect(back.sessions.map((s) => s.id), ['session_1', 'session_2', 'session_3', 'session_8']);
      expect(back.weights, hasLength(5));
      expect(look((db) => db.select('SELECT count(DISTINCT session) AS n FROM sets').single['n']), 4,
          reason: 'the sets go with their workout');
    });

    test('many at the same moment go in order and lose nothing', () async {
      final store = await saved(StoredData());
      final state = appState(store, await store.load());
      await Future.wait([
        for (var i = 0; i < 25; i++) ...[
          state.saveSession(workout(i)),
          state.saveRoutine(routine('r', name: 'Name $i')),
        ],
      ]);
      final back = await reopen();
      expect(back.sessions.map((s) => s.id), [for (var i = 0; i < 25; i++) 'session_$i']);
      expect(back.routines.single.name, 'Name 24');
      file('stillset.db').deleteSync();
      expect((await reopen()).toJson(), back.toJson(), reason: 'the copy is of the last one');
    });

    test('one that fails says so, changes nothing, and the next one makes up for it', () async {
      final store = await saved(everything());
      final state = appState(store, await store.load());
      look((db) => db.execute(
          "CREATE TRIGGER full BEFORE INSERT ON sets WHEN NEW.position = 2 BEGIN SELECT RAISE(ABORT, 'full'); END"));
      await expectLater(state.saveSession(workout(7)), throwsA(isA<SqliteException>()));
      expect((await reopen()).sessions, hasLength(5));
      look((db) => db.execute('DROP TRIGGER full'));
      await state.logWeight(DateTime(2026, 12, 20), 71);
      expect((await reopen()).sessions, hasLength(6));
    });

    test('a backup made before the database can be restored', () async {
      final store = await saved(StoredData(routines: [routine('other')], sessions: [workout(50)]));
      final state = appState(store, await store.load());
      final bytes = BackupFile.encode(everything(), now: DateTime(2026, 12, 20));
      await state.restore(BackupFile.decode(bytes).data);
      final back = await reopen();
      expect(back.sessions.map((s) => s.id), [for (var i = 0; i < 5; i++) 'session_$i']);
      expect(back.toJson(), state.storedData.toJson());
      Map<String, Object?> exported(List<int> bytes) =>
          (jsonDecode(utf8.decode(bytes)) as Map)['data'] as Map<String, Object?>
            ..remove('swipes_learned')
            ..remove('ring_turned');
      expect(exported(BackupFile.encode(back, now: DateTime(2026, 12, 21))), exported(bytes));
    });
  });

  group('a broken database', () {
    final damages = <String, void Function(File)>{
      'overwritten': (f) => f.writeAsStringSync('not a database at all' * 100),
      'empty': (f) => f.writeAsBytesSync([]),
      'cut in half': (f) => f.writeAsBytesSync(f.readAsBytesSync().sublist(0, f.lengthSync() ~/ 2)),
      'with a page of zeros': (f) {
        final bytes = f.readAsBytesSync();
        bytes.fillRange(4096, 8192, 0);
        f.writeAsBytesSync(bytes);
      },
      'missing': (f) => f.deleteSync(),
    };
    for (final MapEntry(key: name, value: damage) in damages.entries) {
      test('$name: the app starts again from the copy', () async {
        final store = await saved(everything(workouts: 60));
        final state = appState(store, await store.load());
        await state.saveSession(workout(70));
        damage(file('stillset.db'));

        expect((await reopen()).toJson(), state.storedData.toJson());
        expect((await reopen()).sessions, hasLength(61), reason: 'the copy has taken its place');
        expect(file('stillset-broken.db').existsSync(), name != 'missing', reason: 'put aside');
      });

      test('$name while the app is open: the next save writes it anew', () async {
        final store = await saved(everything(workouts: 60));
        final state = appState(store, await store.load());
        damage(file('stillset.db'));
        await state.saveSession(workout(70));
        expect((await reopen()).toJson(), state.storedData.toJson());
      });
    }

    test('never becomes the copy', () async {
      await saved(everything());
      file('stillset.db').writeAsStringSync('broken');
      final copy = file('stillset-copy.db').readAsBytesSync();
      DataFiles(dir.path).refreshCopy();
      expect(file('stillset-copy.db').readAsBytesSync(), copy);
      expect(file('stillset-copy.db.new').existsSync(), isFalse);
    });

    test('with a broken copy too, the old file is the last resort', () async {
      file('stillset.json').writeAsStringSync(jsonEncode(everything().toJson()));
      await LocalStore(dir).load();
      file('stillset.db').writeAsStringSync('broken');
      file('stillset-copy.db').writeAsStringSync('broken');
      expect((await reopen()).sessions, hasLength(5));
    });

    test('with nothing else, the app says so instead of starting empty', () async {
      await saved(everything());
      file('stillset.db').writeAsStringSync('broken');
      file('stillset-copy.db').writeAsStringSync('broken');
      await expectLater(reopen(), throwsA(isA<BrokenDatabase>()));
      expect(file('stillset.db').readAsStringSync(), 'broken');
    });
  });

  test('a database of a newer version is left alone', () async {
    file('stillset.json').writeAsStringSync(jsonEncode(everything().toJson()));
    final store = LocalStore(dir);
    final data = await store.load();
    look((db) => db.userVersion = 99);
    final bytes = file('stillset.db').readAsBytesSync();
    await expectLater(reopen(), throwsA(isA<NewerDatabase>()));
    await expectLater(appState(store, data).saveSession(workout(9)), throwsA(isA<NewerDatabase>()));
    expect(file('stillset.db').readAsBytesSync(), bytes);
  });

  test('the data of the first databases stays, and takes the incline of the sets', () async {
    final before = everything();
    await saved(before);
    // As version 1 left them, the copy too.
    for (final name in ['stillset.db', 'stillset-copy.db']) {
      final db = sqlite3.open('${dir.path}/$name');
      db.execute('ALTER TABLE sets DROP COLUMN incline');
      db.userVersion = 1;
      db.close();
    }
    expect((await reopen()).toJson(), before.toJson());

    const set = PerformedSet(
        exerciseId: 'Running_Treadmill', name: 'Corsa', setIndex: 0, duration: Duration(minutes: 5), incline: 4);
    final store = LocalStore(dir);
    await appState(store, await store.load())
        .saveSession(SessionLog.fromJson({...workout(9).toJson(), 'sets': [set.toJson()]}));
    expect((await reopen()).sessions.last.sets.single.incline, 4);
  });

  test('a save cut short is undone, on this phone and on the one it is moved to', () async {
    await saved(everything(workouts: 60));
    final db = sqlite3.open('${dir.path}/stillset.db');
    // Little memory: the changes reach the file before the save ends.
    db.execute('PRAGMA cache_size = 1');
    db.execute('BEGIN');
    db.execute('DELETE FROM sets WHERE session > 3');
    db.execute("UPDATE sessions SET title = 'half done'");
    final other = Directory('${dir.path}/other')..createSync();
    for (final name in ['stillset.db', 'stillset.db-journal']) {
      file(name).copySync('${other.path}/$name');
    }
    db.execute('ROLLBACK');
    db.close();

    expect(sqlite3.open('${other.path}/stillset.db', mode: OpenMode.readWrite)..close(), isNotNull);
    expect((await LocalStore(other).load()).toJson(), everything(workouts: 60).toJson());
  });

  test('every field of a set has its column', () async {
    // All fields filled in: one without a column makes the save fail.
    final set = PerformedSet(
      exerciseId: 'a', name: 'b', setIndex: 1, reps: 2, duration: const Duration(seconds: 3), weightKg: 4.5, incline: 6,
      type: SetType.values.last, insteadOf: 'c', side: BodySide.right);
    final json = {...workout(1).toJson(), 'sets': [set.toJson()]};
    await saved(StoredData(sessions: [SessionLog.fromJson(json)]));
    expect((await reopen()).sessions.single.toJson(), json);
  });
}
