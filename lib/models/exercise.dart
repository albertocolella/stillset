/// How a set of an exercise ends: the person taps "Fatto" after a number of
/// reps, or a timer runs out by itself.
enum ExerciseKind { reps, time }

/// An exercise from the bundled catalog or one the person created.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    this.translatedNames = const {},
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    this.equipment,
    this.category,
    this.custom = false,
  });

  /// Stable id; catalog ids come from free-exercise-db, custom ones start
  /// with `custom_`.
  final String id;
  final String name;

  /// The names of a catalog exercise in the app's other languages, by
  /// language code; custom ones have only [name].
  final Map<String, String> translatedNames;
  final List<Muscle> primaryMuscles;
  final List<Muscle> secondaryMuscles;
  final String? equipment;
  final String? category;
  final bool custom;

  factory Exercise.fromCatalogJson(Map<String, Object?> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        translatedNames: {
          for (final code in _translations)
            if (json['name_$code'] case final String name) code: name,
        },
        category: json['category'] as String?,
        equipment: json['equipment'] as String?,
        primaryMuscles: _muscles(json['primary']),
        secondaryMuscles: _muscles(json['secondary']),
      );

  static const _translations = ['it', 'es', 'pt', 'de', 'fr'];

  /// The name to show in [languageCode] ("it", "en").
  String nameFor(String languageCode) => translatedNames[languageCode] ?? name;

  /// Whether [text] is this exercise's name in any of the app's languages.
  bool isNamed(String text) => text == name || translatedNames.containsValue(text);

  /// Stretches and holds start as timed sets, everything else as reps.
  ExerciseKind get defaultKind {
    if (category == 'stretching') return ExerciseKind.time;
    final n = name.toLowerCase();
    const timed = ['plank', 'hold', 'wall sit', 'hang', 'stretch'];
    return timed.any(n.contains) ? ExerciseKind.time : ExerciseKind.reps;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        for (final MapEntry(:key, :value) in translatedNames.entries) 'name_$key': value,
        if (category != null) 'category': category,
        if (equipment != null) 'equipment': equipment,
        'primary': [for (final m in primaryMuscles) m.catalogName],
        'secondary': [for (final m in secondaryMuscles) m.catalogName],
        if (custom) 'custom': true,
      };

  factory Exercise.fromJson(Map<String, Object?> json) {
    final e = Exercise.fromCatalogJson(json);
    if (json['custom'] != true) return e;
    return Exercise(
      id: e.id,
      name: e.name,
      category: e.category,
      equipment: e.equipment,
      primaryMuscles: e.primaryMuscles,
      secondaryMuscles: e.secondaryMuscles,
      custom: true,
    );
  }

  static List<Muscle> _muscles(Object? raw) => [
        for (final m in (raw as List? ?? const [])) ?Muscle.fromCatalog(m as String),
      ];
}

/// Muscles as named in the catalog, with the broader group used by the search filter chips.
enum Muscle {
  abdominals('abdominals', MuscleGroup.core),
  abductors('abductors', MuscleGroup.legs),
  adductors('adductors', MuscleGroup.legs),
  biceps('biceps', MuscleGroup.arms),
  calves('calves', MuscleGroup.legs),
  chest('chest', MuscleGroup.chest),
  forearms('forearms', MuscleGroup.arms),
  glutes('glutes', MuscleGroup.legs),
  hamstrings('hamstrings', MuscleGroup.legs),
  lats('lats', MuscleGroup.back),
  lowerBack('lower back', MuscleGroup.back),
  middleBack('middle back', MuscleGroup.back),
  neck('neck', MuscleGroup.shoulders),
  quadriceps('quadriceps', MuscleGroup.legs),
  shoulders('shoulders', MuscleGroup.shoulders),
  traps('traps', MuscleGroup.back),
  triceps('triceps', MuscleGroup.arms);

  const Muscle(this.catalogName, this.group);

  final String catalogName;
  final MuscleGroup group;

  static Muscle? fromCatalog(String name) {
    for (final m in values) {
      if (m.catalogName == name) return m;
    }
    return null;
  }
}

/// The filter chips of the exercise search. Labels come from the
/// translations.
enum MuscleGroup { legs, core, chest, back, shoulders, arms }
