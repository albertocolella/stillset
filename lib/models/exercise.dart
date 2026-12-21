/// How a set of an exercise ends: the person taps "Fatto" after a number of
/// reps, or a timer runs out by itself.
enum ExerciseKind { reps, time }

/// An exercise from the bundled catalog or one the person created.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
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
  final List<Muscle> primaryMuscles;
  final List<Muscle> secondaryMuscles;
  final String? equipment;
  final String? category;
  final bool custom;

  factory Exercise.fromCatalogJson(Map<String, Object?> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String?,
        equipment: json['equipment'] as String?,
        primaryMuscles: _muscles(json['primary']),
        secondaryMuscles: _muscles(json['secondary']),
      );

  /// Stretches and holds start as timed sets, everything else as reps.
  ExerciseKind get defaultKind {
    if (category == 'stretching') return ExerciseKind.time;
    final n = name.toLowerCase();
    const timed = ['plank', 'hold', 'wall sit', 'hang', 'stretch'];
    return timed.any(n.contains) ? ExerciseKind.time : ExerciseKind.reps;
  }

  /// A short description under the name: main muscle and equipment.
  String get subtitle => [
        if (primaryMuscles.isNotEmpty) primaryMuscles.first.label,
        ?equipment,
      ].join(' · ');

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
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

/// Muscle groups as named in the catalog, with the Italian label and the
/// broader group used by the search filter chips.
enum Muscle {
  abdominals('abdominals', 'Addominali', MuscleGroup.core),
  abductors('abductors', 'Abduttori', MuscleGroup.legs),
  adductors('adductors', 'Adduttori', MuscleGroup.legs),
  biceps('biceps', 'Bicipiti', MuscleGroup.arms),
  calves('calves', 'Polpacci', MuscleGroup.legs),
  chest('chest', 'Petto', MuscleGroup.chest),
  forearms('forearms', 'Avambracci', MuscleGroup.arms),
  glutes('glutes', 'Glutei', MuscleGroup.legs),
  hamstrings('hamstrings', 'Femorali', MuscleGroup.legs),
  lats('lats', 'Dorsali', MuscleGroup.back),
  lowerBack('lower back', 'Lombari', MuscleGroup.back),
  middleBack('middle back', 'Schiena media', MuscleGroup.back),
  neck('neck', 'Collo', MuscleGroup.shoulders),
  quadriceps('quadriceps', 'Quadricipiti', MuscleGroup.legs),
  shoulders('shoulders', 'Spalle', MuscleGroup.shoulders),
  traps('traps', 'Trapezi', MuscleGroup.back),
  triceps('triceps', 'Tricipiti', MuscleGroup.arms);

  const Muscle(this.catalogName, this.label, this.group);

  final String catalogName;
  final String label;
  final MuscleGroup group;

  static Muscle? fromCatalog(String name) {
    for (final m in values) {
      if (m.catalogName == name) return m;
    }
    return null;
  }
}

/// The filter chips of the exercise search.
enum MuscleGroup {
  legs('Gambe'),
  core('Core'),
  chest('Petto'),
  back('Schiena'),
  shoulders('Spalle'),
  arms('Braccia');

  const MuscleGroup(this.label);
  final String label;
}
