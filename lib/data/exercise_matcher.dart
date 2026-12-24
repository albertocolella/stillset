import '../models/exercise.dart';
import '../models/routine.dart';
import '../workout/session_log.dart';
import 'exercise_catalog.dart';
import 'local_store.dart';

/// Finds the catalog exercise a name stands for, in any of the app's
/// languages. A name that fits more than one exercise finds none.
class ExerciseMatcher {
  ExerciseMatcher(Iterable<Exercise> exercises) {
    void add(Map<String, Exercise?> index, String key, Exercise e) {
      if (index.containsKey(key) && index[key]?.id != e.id) {
        index[key] = null;
      } else {
        index[key] = e;
      }
    }

    for (final e in exercises) {
      for (final name in [e.name, ...e.translatedNames.values, ...e.formerNames, ...e.otherNames]) {
        add(_exact, _plain(name), e);
        add(_byKey, key(name), e);
      }
    }
  }

  /// Null where a name belongs to more than one exercise.
  final _exact = <String, Exercise?>{};
  final _byKey = <String, Exercise?>{};

  Exercise? find(String name) => _exact[_plain(name)] ?? _byKey[key(name)];

  /// Letters of any alphabet, so names written in others stay apart.
  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  static String _plain(String name) => name.trim().toLowerCase();

  /// Names that differ only in case, accents, punctuation, word order or
  /// brackets are the same exercise: "Bench Press (Barbell)" matches
  /// "Barbell Bench Press".
  static String key(String name) {
    const from = 'àáâãäèéêëìíîïòóôõöùúûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final buffer = StringBuffer();
    for (final ch in name.toLowerCase().replaceAll('ß', 'ss').replaceAll('œ', 'oe').split('')) {
      final i = from.indexOf(ch);
      buffer.write(i >= 0 ? to[i] : (_letter.hasMatch(ch) ? ch : ' '));
    }
    final words = buffer.toString().split(' ').where((w) => w.isNotEmpty).toList()..sort();
    return words.join(' ');
  }
}

/// Replaces the person's own exercises that the catalog has too, by name,
/// with the catalog's: they come from imports and from data saved before the
/// catalog had them. Routines and history move to the catalog's exercise with
/// everything else they hold unchanged.
///
/// Left as they are: exercises with a photo, those with equipment the
/// catalog's does not use, and names that are not clearly one exercise.
/// Returns [data] itself when there is nothing to link.
StoredData linkToCatalog(StoredData data, ExerciseCatalog catalog) {
  final own = {for (final e in data.customExercises) e.id: e};
  // Built only when there is a name to look up.
  late final matcher = ExerciseMatcher(catalog.all);
  final linked = <String, Exercise>{};

  for (final e in data.customExercises) {
    if (e.photo != null) continue;
    final match = matcher.find(e.name);
    if (match == null) continue;
    if (e.equipment.isNotEmpty && !e.equipment.any(match.equipment.contains)) continue;
    linked[e.id] = match;
  }

  // One deleted from the list lives on in routines and history, by the name
  // saved there.
  Exercise? target(String id, String name) {
    if (own.containsKey(id)) return linked[id];
    return id.startsWith('custom_') && catalog.byId(id) == null ? matcher.find(name) : null;
  }

  var changed = linked.isNotEmpty;

  Routine routine(Routine r) {
    var touched = false;
    final exercises = [
      for (final e in r.exercises)
        if (target(e.exerciseId, e.name) case final to?)
          () {
            touched = true;
            return RoutineExercise.fromJson({...e.toJson(), 'exercise_id': to.id, 'name': to.name});
          }()
        else
          e,
    ];
    if (!touched) return r;
    changed = true;
    return r.copyWith(exercises: exercises);
  }

  SessionLog session(SessionLog s) {
    if (!s.sets.any((p) => target(p.exerciseId, p.name) != null)) return s;
    changed = true;
    final sets = [
      for (final p in s.sets)
        if (target(p.exerciseId, p.name) case final to?)
          PerformedSet.fromJson({...p.toJson(), 'exercise_id': to.id, 'name': to.name})
        else
          p,
    ];
    // Two entries that were the same exercise become one: its sets are
    // counted on, and the workout planned one exercise less.
    final merged =
        {for (final p in s.sets) p.exerciseId}.length - {for (final p in sets) p.exerciseId}.length;
    final counts = <String, int>{};
    return SessionLog.fromJson({
      ...s.toJson(),
      if (merged > 0) 'planned_exercises': s.plannedExercises - merged,
      'sets': [
        for (final p in sets)
          if (merged > 0)
            {...p.toJson(), 'set': counts.update(p.exerciseId, (n) => n + 1, ifAbsent: () => 0)}
          else
            p.toJson(),
      ],
    });
  }

  final routines = [for (final r in data.routines) routine(r)];
  final sessions = [for (final s in data.sessions) session(s)];
  if (!changed) return data;
  return data.copyWith(
    routines: routines,
    sessions: sessions,
    customExercises: [for (final e in data.customExercises) if (!linked.containsKey(e.id)) e],
  );
}
