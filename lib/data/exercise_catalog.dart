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

  /// The names as the search compares them, kept from one letter to the next.
  final _normalized = <Exercise, Map<String, String>>{};

  List<Exercise> get all => _exercises;

  static Future<ExerciseCatalog> load(AssetBundle bundle) async {
    final raw = jsonDecode(await bundle.loadString(assetPath)) as List;
    return ExerciseCatalog([
      for (final e in raw) Exercise.fromCatalogJson((e as Map).cast<String, Object?>()),
    ]);
  }

  /// Exercises whose name, in any of the app's languages, contains every word
  /// of [query] (case and accents ignored), optionally limited to a muscle
  /// [group]. Names in [languageCode] that start with the query come first,
  /// then the others found in that language or in English, then the rest;
  /// each by [place], the lowest first, and then in alphabetical order,
  /// from the last when [reversed].
  List<Exercise> search(
    String query, {
    MuscleGroup? group,
    String languageCode = 'en',
    int Function(Exercise)? place,
    bool reversed = false,
  }) {
    final words = _normalize(query).split(' ').where((w) => w.isNotEmpty).toList();
    final q = words.join(' ');
    bool found(String name) => words.every(name.contains);
    final hits = <({int rank, int place, String shown, Exercise exercise})>[];
    for (final e in _exercises) {
      if (group != null && !e.primaryMuscles.any((m) => m.group == group)) continue;
      final names = _normalized[e] ??= {
        'en': _normalize(e.name),
        for (final MapEntry(:key, :value) in e.translatedNames.entries) key: _normalize(value),
      };
      final english = names['en']!;
      final shown = names[languageCode] ?? english;
      final rank = shown.startsWith(q)
          ? 0
          : found(shown) || found(english)
              ? 1
              : names.values.any(found)
                  ? 2
                  : null;
      if (rank != null) hits.add((rank: rank, place: place?.call(e) ?? 0, shown: shown, exercise: e));
    }
    hits.sort((a, b) => a.rank != b.rank
        ? a.rank - b.rank
        : a.place != b.place
            ? a.place - b.place
            : reversed
                ? b.shown.compareTo(a.shown)
                : a.shown.compareTo(b.shown));
    return [for (final hit in hits) hit.exercise];
  }

  Exercise? byId(String id) => (_byId ??= {for (final e in _exercises) e.id: e})[id];
  Map<String, Exercise>? _byId;

  static String _normalize(String s) {
    const from = 'àáâãäèéêëìíîïòóôõöùúûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final lower = s.toLowerCase().replaceAll('ß', 'ss').replaceAll('œ', 'oe');
    final buffer = StringBuffer();
    for (final ch in lower.split('')) {
      final i = from.indexOf(ch);
      buffer.write(i >= 0 ? to[i] : (RegExp(r'[a-z0-9]').hasMatch(ch) ? ch : ' '));
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
