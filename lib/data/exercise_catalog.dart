import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/exercise.dart';

/// The searchable exercise list. Built-in entries come from free-exercise-db
/// (names, muscles and equipment only; its photos have no clear licence and
/// are not bundled).
class ExerciseCatalog {
  ExerciseCatalog(List<Exercise> exercises)
      : _exercises = List.unmodifiable(exercises);

  static const assetPath = 'assets/data/exercises.json';

  final List<Exercise> _exercises;

  List<Exercise> get all => _exercises;

  static Future<ExerciseCatalog> load(AssetBundle bundle) async {
    final raw = jsonDecode(await bundle.loadString(assetPath)) as List;
    return ExerciseCatalog([
      for (final e in raw) Exercise.fromCatalogJson((e as Map).cast<String, Object?>()),
    ]);
  }

  /// Exercises whose name contains every word of [query] (case and accents
  /// ignored), optionally limited to a muscle [group]. Names that start with
  /// the query come first, then alphabetical order.
  List<Exercise> search(String query, {MuscleGroup? group}) {
    final words = _normalize(query).split(' ').where((w) => w.isNotEmpty).toList();
    final q = words.join(' ');
    final hits = _exercises.where((e) {
      if (group != null && !e.primaryMuscles.any((m) => m.group == group)) {
        return false;
      }
      final name = _normalize(e.name);
      return words.every(name.contains);
    }).toList();

    hits.sort((a, b) {
      final aStarts = _normalize(a.name).startsWith(q);
      final bStarts = _normalize(b.name).startsWith(q);
      if (aStarts != bStarts) return aStarts ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return hits;
  }

  static String _normalize(String s) {
    const from = 'àáâäèéêëìíîïòóôöùúûüç';
    const to = 'aaaaeeeeiiiioooouuuuc';
    final lower = s.toLowerCase();
    final buffer = StringBuffer();
    for (final ch in lower.split('')) {
      final i = from.indexOf(ch);
      buffer.write(i >= 0 ? to[i] : (RegExp(r'[a-z0-9]').hasMatch(ch) ? ch : ' '));
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
