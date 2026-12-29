import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:sqlite3/sqlite3.dart';

import '../models/body_weight.dart';
import '../workout/session_log.dart';
import 'stored_data.dart';

/// The rows of the lists that grow, as the database numbered them.
typedef RowIds = ({List<int> sessions, List<int> weights});

/// What one save writes: only what changed since the one before.
class DataChanges {
  const DataChanges({
    required this.documents,
    this.addedSessions = const [],
    this.removedSessions = const [],
    this.addedWeights = const [],
    this.removedWeights = const [],
  });

  /// Everything in [data], for a new file.
  DataChanges.all(StoredData data)
      : this(documents: documentsOf(data), addedSessions: data.sessions, addedWeights: data.weights);

  /// JSON by name; null takes the document away.
  final Map<String, String?> documents;

  final List<SessionLog> addedSessions;
  final List<int> removedSessions;
  final List<WeightEntry> addedWeights;
  final List<int> removedWeights;

  bool get isEmpty =>
      documents.isEmpty &&
      addedSessions.isEmpty &&
      removedSessions.isEmpty &&
      addedWeights.isEmpty &&
      removedWeights.isEmpty;
}

/// Everything but the workouts and the weigh-ins, as JSON by name.
Map<String, String> documentsOf(StoredData data) =>
    {for (final e in data.documentsJson().entries) e.key: jsonEncode(e.value)};

/// The database file, made by a Stillset newer than this one: it is left as
/// it is.
class NewerDatabase implements Exception {
  @override
  String toString() => 'Data saved by a newer version of Stillset: update the app';
}

/// The file is damaged, or is not a database.
class BrokenDatabase implements Exception {
  BrokenDatabase(this.reason);
  final Object reason;

  @override
  String toString() => 'Broken database: $reason';
}

/// The person's data in SQLite, in [directory]:
///
/// - `stillset.db`, the data. Beside it SQLite keeps `stillset.db-journal`
///   while it writes; after a crash that file undoes the half-done save, so
///   the two always go together.
/// - `stillset-copy.db`, a checked copy as of the last save, used when the
///   first one is broken or missing.
/// - `stillset-broken.db`, the last file found broken, put aside.
/// - `stillset.json`, the data of the versions before the database. It is read
///   once and never written or deleted.
///
/// Workouts, their sets and the weigh-ins have tables, because they grow; the
/// rest is JSON in `documents`, in the format of the backup file.
///
/// Every method opens the file, does its work and closes it, so nothing is
/// left half-way when Android copies the folder to a new phone. They block:
/// [LocalStore] runs them in another isolate, one at a time.
class DataFiles {
  const DataFiles(this.directory);

  final String directory;

  String get _data => '$directory/stillset.db';
  String get _copy => '$directory/stillset-copy.db';
  String get _broken => '$directory/stillset-broken.db';
  String get _json => '$directory/stillset.json';

  /// Goes up with every change to [_schema], with a step in [_upgrade] that
  /// brings the older files up to date.
  static const schemaVersion = 2;

  // The columns have the names of the JSON fields: see [_insert] and [_fields].
  static const _schema = '''
CREATE TABLE documents (
  name TEXT PRIMARY KEY,
  json TEXT NOT NULL
);
CREATE TABLE sessions (
  row INTEGER PRIMARY KEY AUTOINCREMENT,
  id TEXT NOT NULL,
  routines TEXT NOT NULL,
  title TEXT NOT NULL,
  started_at TEXT NOT NULL,
  ended_at TEXT NOT NULL,
  active_s INTEGER NOT NULL,
  planned_exercises INTEGER NOT NULL
);
CREATE TABLE sets (
  session INTEGER NOT NULL REFERENCES sessions(row) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  exercise_id TEXT NOT NULL,
  name TEXT NOT NULL,
  "set" INTEGER NOT NULL,
  reps INTEGER,
  duration_s INTEGER,
  weight_kg REAL,
  incline REAL,
  type TEXT,
  instead_of TEXT,
  side TEXT,
  PRIMARY KEY (session, position)
) WITHOUT ROWID;
CREATE TABLE body_weights (
  row INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT NOT NULL,
  kg REAL NOT NULL
);
''';

  /// Reads the data: from the database; failing that from its copy, which
  /// takes its place; failing that from the file of the older versions, which
  /// becomes a database. [RowIds] is null when there is nothing yet.
  (StoredData, RowIds?) load() {
    Object? error;
    StackTrace? trace;
    // A file SQLite can read but this app can't: older data must not take its
    // place in silence.
    var unreadable = false;
    for (final path in [_data, _copy]) {
      if (!File(path).existsSync()) continue;
      try {
        final loaded = _using(path, _read);
        if (path == _copy) _tryTo(() => _replaceData(from: _copy));
        return loaded;
      } on NewerDatabase {
        rethrow;
      } on BrokenDatabase catch (e, s) {
        error ??= e;
        trace ??= s;
      } on SqliteException {
        // Not the file's fault: no space, or no access. Trying later is safer.
        rethrow;
      } on FileSystemException {
        rethrow;
      } catch (e, s) {
        unreadable = true;
        error ??= e;
        trace ??= s;
      }
    }
    final json = File(_json);
    if (!unreadable && json.existsSync()) {
      final data = StoredData.fromJson((jsonDecode(json.readAsStringSync()) as Map).cast<String, Object?>());
      final sorted = data.copyWith(sessions: _oldestFirst(data.sessions));
      RowIds? ids;
      _tryTo(() => ids = create(sorted));
      return (sorted, ids);
    }
    if (error != null) Error.throwWithStackTrace(error, trace!);
    return (StoredData(), null);
  }

  /// For what can wait, as with a full disk: the data has been read, and the
  /// next save, or the next launch, tries again.
  void _tryTo(void Function() work) {
    try {
      work();
    } catch (e) {
      debugPrint('Could not write the database: $e');
    }
  }

  /// Writes [changes], all or nothing, and gives the numbers of the new rows.
  /// Null when the file is broken or missing: [create] makes a new one.
  RowIds? save(DataChanges changes, {required bool copy}) {
    if (!File(_data).existsSync()) return null;
    final RowIds ids;
    try {
      ids = _using(_data, (db) => _write(db, changes));
    } on BrokenDatabase {
      return null;
    }
    return copy && !refreshCopy() ? null : ids;
  }

  /// Makes a new database with [data] and puts it in the place of the old one.
  RowIds create(StoredData data) {
    Directory(directory).createSync(recursive: true);
    final path = '$_data.new';
    _delete(path);
    final ids = _using(path, (db) => _write(db, DataChanges.all(data)), isNew: true);
    _replaceData(from: path, move: true);
    refreshCopy();
    return ids;
  }

  /// Copies the data to the copy. A broken database never takes the place of
  /// a good copy; without space the copy stays as it was. False when the data
  /// is found broken, maybe in a part that the last save did not touch.
  bool refreshCopy() {
    final path = '$_copy.new';
    var readable = false;
    try {
      _delete(path);
      _using(_data, _check);
      readable = true;
      _using(_data, (db) => db.execute('VACUUM INTO ?', [path]));
      _using(path, _check);
      _flush(path);
      File(path).renameSync(_copy);
    } catch (e) {
      if (e is BrokenDatabase && !readable) return false;
      // The data itself is saved; the next save tries again.
      debugPrint('Could not copy the database: $e');
      _tryTo(() => _delete(path));
    }
    return true;
  }

  /// Puts [from] in the place of the data, and the old file aside. A crash
  /// half-way leaves no data file, and [load] starts again from the copy.
  void _replaceData({required String from, bool move = false}) {
    if (File(_data).existsSync()) File(_data).renameSync(_broken);
    // Left there, it would be applied to the new file.
    _deleteJournal(_data);
    if (!move) {
      final path = '$_data.new';
      _delete(path);
      File(from).copySync(path);
      _flush(path);
      from = path;
    }
    File(from).renameSync(_data);
  }

  void _delete(String path) {
    if (File(path).existsSync()) File(path).deleteSync();
    _deleteJournal(path);
  }

  void _deleteJournal(String path) {
    final journal = File('$path-journal');
    if (journal.existsSync()) journal.deleteSync();
  }

  /// Waits until the file is really on the disk.
  void _flush(String path) {
    final file = File(path).openSync(mode: FileMode.append);
    try {
      file.flushSync();
    } finally {
      file.closeSync();
    }
  }

  /// Opens [path], does [action] on it and closes it.
  T _using<T>(String path, T Function(Database db) action, {bool isNew = false}) {
    Database? db;
    try {
      db = sqlite3.open(path, mode: isNew ? OpenMode.readWriteCreate : OpenMode.readWrite);
      // The app can be open twice for a moment, as when Health Connect asks
      // for the privacy policy.
      db.execute('PRAGMA busy_timeout = 5000');
      db.execute('PRAGMA synchronous = EXTRA');
      db.execute('PRAGMA foreign_keys = ON');
      if (isNew) {
        db.execute(_schema);
        db.userVersion = schemaVersion;
      }
      final version = db.userVersion;
      if (version > schemaVersion) throw NewerDatabase();
      // An empty file opens as an empty database.
      if (version < 1) throw BrokenDatabase('no data in it');
      if (version < schemaVersion) _upgrade(db);
      return action(db);
    } on SqliteException catch (e) {
      if (e.resultCode == SqlError.SQLITE_CORRUPT || e.resultCode == SqlError.SQLITE_NOTADB) throw BrokenDatabase(e);
      rethrow;
    } finally {
      db?.close();
    }
  }

  /// Brings an older file up to date, all of it or nothing.
  void _upgrade(Database db) {
    db.execute('BEGIN IMMEDIATE');
    try {
      // Read again: the app open twice may have done it meanwhile.
      if (db.userVersion < 2) db.execute('ALTER TABLE sets ADD COLUMN incline REAL');
      db.userVersion = schemaVersion;
      db.execute('COMMIT');
    } catch (_) {
      if (!db.autocommit) db.execute('ROLLBACK');
      rethrow;
    }
  }

  void _check(Database db) {
    final result = db.select('PRAGMA quick_check').first.values.first;
    if (result != 'ok') throw BrokenDatabase(result!);
  }

  (StoredData, RowIds) _read(Database db) {
    _check(db);
    // One moment for all the tables.
    db.execute('BEGIN');
    final sets = <int, List<Map<String, Object?>>>{};
    for (final row in db.select('SELECT * FROM sets ORDER BY session, position')) {
      (sets[row['session'] as int] ??= []).add(_fields(row));
    }
    final sessions = db.select('SELECT * FROM sessions ORDER BY started_at, row');
    final weights = db.select('SELECT * FROM body_weights ORDER BY date, row');
    final json = <String, Object?>{
      for (final row in db.select('SELECT * FROM documents')) row['name'] as String: jsonDecode(row['json'] as String),
      'sessions': [
        for (final row in sessions)
          {..._fields(row), 'routines': jsonDecode(row['routines'] as String), 'sets': sets[row['row']] ?? const []},
      ],
      'body_weights': [for (final row in weights) _fields(row)],
    };
    db.execute('COMMIT');
    return (
      StoredData.fromJson(json),
      (sessions: [for (final row in sessions) row['row'] as int], weights: [for (final row in weights) row['row'] as int]),
    );
  }

  /// A row as the JSON it was made from: empty columns are missing fields.
  static Map<String, Object?> _fields(Row row) => {
        for (final MapEntry(:key, :value) in row.entries) key: ?value,
      };

  RowIds _write(Database db, DataChanges changes) {
    db.execute('BEGIN IMMEDIATE');
    try {
      for (final MapEntry(key: name, value: json) in changes.documents.entries) {
        json == null
            ? db.execute('DELETE FROM documents WHERE name = ?', [name])
            : db.execute('INSERT OR REPLACE INTO documents (name, json) VALUES (?, ?)', [name, json]);
      }
      for (final row in changes.removedSessions) {
        db.execute('DELETE FROM sessions WHERE row = ?', [row]);
      }
      for (final row in changes.removedWeights) {
        db.execute('DELETE FROM body_weights WHERE row = ?', [row]);
      }
      final ids = (
        sessions: [for (final s in changes.addedSessions) _insertSession(db, s)],
        weights: [for (final w in changes.addedWeights) _insert(db, 'body_weights', w.toJson())],
      );
      db.execute('COMMIT');
      return ids;
    } catch (_) {
      // Some errors have already undone it.
      if (!db.autocommit) db.execute('ROLLBACK');
      rethrow;
    }
  }

  int _insertSession(Database db, SessionLog session) {
    final json = session.toJson()..remove('sets');
    final row = _insert(db, 'sessions', {...json, 'routines': jsonEncode(json['routines'])});
    for (final (i, set) in session.sets.indexed) {
      _insert(db, 'sets', {'session': row, 'position': i, ...set.toJson()});
    }
    return row;
  }

  /// Fails on a field without a column, so a new one can't be lost in silence.
  int _insert(Database db, String table, Map<String, Object?> json) {
    db.execute(
      'INSERT INTO $table (${json.keys.map((k) => '"$k"').join(', ')}) VALUES (${json.keys.map((_) => '?').join(', ')})',
      [...json.values],
    );
    return db.lastInsertRowId;
  }

  /// In the order the database gives them back.
  static List<SessionLog> _oldestFirst(List<SessionLog> sessions) {
    final sorted = [...sessions.indexed]..sort((a, b) {
        final byStart = a.$2.startedAt.compareTo(b.$2.startedAt);
        return byStart != 0 ? byStart : a.$1.compareTo(b.$1);
      });
    return [for (final (_, s) in sorted) s];
  }
}
