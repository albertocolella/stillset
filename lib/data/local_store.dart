import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../models/body_weight.dart';
import '../workout/session_log.dart';
import 'database.dart';
import 'stored_data.dart';

export 'stored_data.dart';

/// Keeps [StoredData] in a database in the app's private folder; see
/// [DataFiles] for the files. Saves happen one at a time, in the order they
/// were asked for, and each one is written whole or not at all.
///
/// The photos and the running workout are files of their own, so a button on
/// a notification, which works without the app, never opens the database.
class LocalStore {
  LocalStore(this.directory);

  final Directory directory;

  Future<void> _queue = Future.value();
  int _waiting = 0;

  /// What the database holds, by row; null until it is known.
  _Saved? _saved;

  Future<T> _inOrder<T>(Future<T> Function() work) {
    _waiting++;
    final result = _queue.then((_) => work()).whenComplete(() => _waiting--);
    // An error reaches whoever asked, and does not stop the ones after.
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<StoredData> load() => _inOrder(() async {
        final (data, rows) = await _load(directory.path);
        _saved = rows == null ? null : _Saved.all(data, rows);
        return data;
      });

  Future<void> save(StoredData data) => _inOrder(() async {
        final saved = _saved;
        if (saved != null) {
          final changes = saved.changesTo(data);
          if (changes.isEmpty) return;
          // With another save right behind, that one makes the copy.
          final rows = await _save(directory.path, changes, copy: _waiting == 1);
          if (rows != null) {
            _saved = saved.after(changes, rows);
            return;
          }
        }
        // No database yet, or a broken one: the app has all the data.
        _saved = _Saved.all(data, await _create(directory.path, data));
      });

  // Static, so that only their arguments go to the other isolate.
  static Future<(StoredData, RowIds?)> _load(String path) => Isolate.run(() => DataFiles(path).load());
  static Future<RowIds?> _save(String path, DataChanges changes, {required bool copy}) =>
      Isolate.run(() => DataFiles(path).save(changes, copy: copy));
  static Future<RowIds> _create(String path, StoredData data) => Isolate.run(() => DataFiles(path).create(data));

  Directory get _photos => Directory('${directory.path}/exercise_photos');

  static final _photoName = RegExp(r'^[A-Za-z0-9_-]+\.jpg$');

  /// The photo of a custom exercise. Names come from backup files too, so
  /// anything that is not a plain file name is refused.
  File? photoFile(String name) => _photoName.hasMatch(name) ? File('${_photos.path}/$name') : null;

  Future<void> savePhoto(String name, Uint8List bytes) async {
    final file = photoFile(name);
    if (file == null) return;
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  Future<void> deletePhoto(String name) async {
    final file = photoFile(name);
    if (file != null && await file.exists()) await file.delete();
  }

  /// The photo's bytes, or null when it is missing.
  Uint8List? readPhoto(String name) {
    final file = photoFile(name);
    return file != null && file.existsSync() ? file.readAsBytesSync() : null;
  }

  File get _activeFile => File('${directory.path}/active_workout.json');

  /// The workout that was running when the app was last closed, if any.
  Future<Map<String, Object?>?> loadActiveWorkout() async {
    try {
      final file = _activeFile;
      if (!await file.exists()) return null;
      return (jsonDecode(await file.readAsString()) as Map).cast<String, Object?>();
    } catch (_) {
      // A broken snapshot only loses the chance to resume.
      return null;
    }
  }

  /// Saves the running workout; null removes it once the workout ends.
  Future<void> saveActiveWorkout(Map<String, Object?>? json) async {
    final file = _activeFile;
    if (json == null) {
      if (await file.exists()) await file.delete();
      return;
    }
    await directory.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(json), flush: true);
    await tmp.rename(file.path);
  }
}

/// What the database holds. Workouts and weigh-ins never change once made, a
/// changed one is a new object, so the objects themselves say what is new.
class _Saved {
  _Saved(this.documents, this.sessions, this.weights);

  _Saved.all(StoredData data, RowIds rows)
      : this(documentsOf(data), _byObject(data.sessions, rows.sessions), _byObject(data.weights, rows.weights));

  final Map<String, String> documents;
  final Map<SessionLog, int> sessions;
  final Map<WeightEntry, int> weights;

  static Map<T, int> _byObject<T>(List<T> items, List<int> rows) =>
      Map.identity()..addAll({for (final (i, item) in items.indexed) item: rows[i]});

  DataChanges changesTo(StoredData data) {
    final now = documentsOf(data);
    final (addedSessions, removedSessions) = _changes(sessions, data.sessions);
    final (addedWeights, removedWeights) = _changes(weights, data.weights);
    return DataChanges(
      documents: {
        for (final name in documents.keys)
          if (!now.containsKey(name)) name: null,
        for (final MapEntry(key: name, value: json) in now.entries)
          if (documents[name] != json) name: json,
      },
      addedSessions: addedSessions,
      removedSessions: removedSessions,
      addedWeights: addedWeights,
      removedWeights: removedWeights,
    );
  }

  static (List<T>, List<int>) _changes<T>(Map<T, int> saved, List<T> items) {
    final now = Set<T>.identity()..addAll(items);
    return (
      [for (final item in items) if (!saved.containsKey(item)) item],
      [for (final MapEntry(key: item, value: row) in saved.entries) if (!now.contains(item)) row],
    );
  }

  _Saved after(DataChanges changes, RowIds rows) => _Saved(
        {
          for (final e in {...documents, ...changes.documents}.entries) e.key: ?e.value,
        },
        _after(sessions, changes.removedSessions, changes.addedSessions, rows.sessions),
        _after(weights, changes.removedWeights, changes.addedWeights, rows.weights),
      );

  static Map<T, int> _after<T>(Map<T, int> saved, List<int> removed, List<T> added, List<int> rows) {
    final gone = {...removed};
    return Map.identity()
      ..addAll(saved)
      ..removeWhere((_, row) => gone.contains(row))
      ..addAll(_byObject(added, rows));
  }
}
