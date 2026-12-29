import 'exercise_equipment.dart';
import 'exercise_types.dart';

/// How a set of an exercise ends: the person taps "Fatto" after a number of
/// reps, or a timer runs out by itself.
enum ExerciseKind { reps, time }

/// An exercise from the bundled catalog or one the person created.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    this.translatedNames = const {},
    this.formerNames = const [],
    this.otherNames = const [],
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    this.equipment = const [],
    this.category,
    this.ownTypes = const [],
    this.custom = false,
    this.photo,
  });

  /// Stable id; catalog ids come from free-exercise-db, or are Stillset's own
  /// for the few it lacks; custom ones start with `custom_`.
  final String id;
  final String name;

  /// The names of a catalog exercise in the app's other languages, by
  /// language code; custom ones have only [name].
  final Map<String, String> translatedNames;

  /// Names a catalog exercise had before, in any language. Routines and
  /// history were saved with them.
  final List<String> formerNames;

  /// Other names the same exercise goes by elsewhere, in any language. They
  /// are never shown: imports and older data are matched with them.
  final List<String> otherNames;
  final List<Muscle> primaryMuscles;
  final List<Muscle> secondaryMuscles;

  /// What it is done with: the catalog's own words ("dumbbell", see
  /// [Equipment] and [RareEquipment]) or, on custom exercises, also free text.
  final List<String> equipment;
  final String? category;

  /// The types chosen for one of the person's own exercises; when empty,
  /// [types] goes by [category].
  final List<ExerciseType> ownTypes;
  final bool custom;

  /// The file name of the person's photo, in the app's private folder.
  final String? photo;

  factory Exercise.fromCatalogJson(Map<String, Object?> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        translatedNames: {
          for (final code in _translations)
            if (json['name_$code'] case final String name) code: name,
        },
        formerNames: [...?(json['former'] as List?)?.cast<String>()],
        otherNames: [...?(json['also'] as List?)?.cast<String>()],
        category: json['category'] as String?,
        equipment: equipmentById[json['id']] ?? _equipment(json['equipment']),
        primaryMuscles: _muscles(json['primary']),
        secondaryMuscles: _muscles(json['secondary']),
      );

  static const _translations = ['it', 'es', 'pt', 'de', 'fr'];

  /// The name to show in [languageCode] ("it", "en").
  String nameFor(String languageCode) => translatedNames[languageCode] ?? name;

  /// Whether [text] is this exercise's name, now or before, in any of the
  /// app's languages.
  bool isNamed(String text) =>
      text == name || translatedNames.containsValue(text) || formerNames.contains(text);

  /// Stretches, cardio and holds start as timed sets, everything else as reps.
  ExerciseKind get defaultKind =>
      category == 'stretching' || category == 'cardio' || _hold.hasMatch(name) && !_movement.hasMatch(name)
          ? ExerciseKind.time
          : ExerciseKind.reps;

  /// "Dead hang" is a hold; "Hang clean" and "Hanging leg raise" are not.
  static final _hold = RegExp(
    r'plank|side bridge|hold|wall sit|hang$|stretch|handstand|[lv]-sit$|front lever$|planche$|human flag',
    caseSensitive: false,
  );

  /// "Push Up to Side Plank" and "Handstand Push-Ups" go through the hold.
  static final _movement = RegExp(r'push[ -]?up', caseSensitive: false);

  /// Every type the filter finds it under. Weightlifting and strongman are
  /// strength too, and so is what has no category.
  Set<ExerciseType> get types => ownTypes.isNotEmpty
      ? ownTypes.toSet()
      : {
          ...switch (category) {
            'stretching' => {isSelfMassage(id) ? ExerciseType.selfMassage : ExerciseType.stretching},
            'cardio' => {ExerciseType.cardio},
            'plyometrics' => {ExerciseType.plyometrics},
            'powerlifting' => {ExerciseType.strength, ExerciseType.powerlifting},
            'olympic weightlifting' => {ExerciseType.strength, ExerciseType.olympicLifting},
            'strongman' => {ExerciseType.strength, ExerciseType.strongman},
            _ => {ExerciseType.strength},
          },
          if (!custom)
            for (final MapEntry(:key, :value) in extraTypes.entries)
              if (value.contains(id)) key,
        };

  /// The catalog category nearest to [types]: calories and how a new set
  /// starts follow it.
  static String? categoryFor(Iterable<ExerciseType> types) => _categoryFor(types.toSet()..remove(ExerciseType.withPartner));

  static String? _categoryFor(Set<ExerciseType> types) => switch (types) {
        _ when types.isEmpty || types.contains(ExerciseType.strength) => null,
        _ when types.contains(ExerciseType.cardio) => 'cardio',
        _ when types.contains(ExerciseType.plyometrics) => 'plyometrics',
        _ when types.every(_still.contains) => 'stretching',
        _ => null,
      };

  static const _still = {ExerciseType.stretching, ExerciseType.yoga, ExerciseType.selfMassage};

  /// Cardio done in one long go, like a run, rather than in short bursts.
  bool get isEndurance => category == 'cardio' && !_bursts.contains(id);

  static const _bursts = {
    'Bear_Crawl', 'Burpees', 'Butt_Kicks', 'High_Knees', 'Hill_Sprints', 'Jumping_Jacks', 'Prowler_Sprint', //
    'Rope_Jumping', 'Shadow_Boxing', 'Shuttle_Runs', 'Sprints',
  };

  /// Whether its sets have an incline in the place of the weight.
  bool get hasIncline => _onTreadmill.contains(id);

  static const _onTreadmill = {
    'Jogging_Treadmill', 'Running_Treadmill', 'Running_Treadmill_Incline', 'Walking_Treadmill', //
  };

  Exercise withPhoto(String? photo) => Exercise(
        id: id,
        name: name,
        translatedNames: translatedNames,
        formerNames: formerNames,
        otherNames: otherNames,
        primaryMuscles: primaryMuscles,
        secondaryMuscles: secondaryMuscles,
        equipment: equipment,
        category: category,
        ownTypes: ownTypes,
        custom: custom,
        photo: photo,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        for (final MapEntry(:key, :value) in translatedNames.entries) 'name_$key': value,
        if (category != null) 'category': category,
        if (ownTypes.isNotEmpty) 'types': [for (final t in ownTypes) t.name],
        if (equipment.isNotEmpty) 'equipment': equipment.length == 1 ? equipment.single : equipment,
        'primary': [for (final m in primaryMuscles) m.catalogName],
        'secondary': [for (final m in secondaryMuscles) m.catalogName],
        if (custom) 'custom': true,
        'photo': ?photo,
      };

  factory Exercise.fromJson(Map<String, Object?> json) {
    final e = Exercise.fromCatalogJson(json);
    if (json['custom'] != true) return e;
    return Exercise(
      id: e.id,
      name: e.name,
      category: e.category,
      ownTypes: [
        // One this version does not know is left out.
        for (final t in json['types'] as List? ?? const []) ?ExerciseType.values.asNameMap()[t],
      ],
      equipment: e.equipment,
      primaryMuscles: e.primaryMuscles,
      secondaryMuscles: e.secondaryMuscles,
      custom: true,
      photo: json['photo'] as String?,
    );
  }

  /// One word, a list, or the free text of older files ("manubri, elastico").
  static List<String> _equipment(Object? raw) => [
        for (final s in raw is List ? raw.cast<String>() : (raw as String? ?? '').split(','))
          if (s.trim().isNotEmpty) s.trim(),
      ];

  static List<Muscle> _muscles(Object? raw) => [
        for (final m in (raw as List? ?? const [])) ?Muscle.fromCatalog(m as String),
      ];
}

/// The equipment many exercises need: offered as tags, and in the filter.
enum Equipment {
  bodyOnly('body only'),
  dumbbell('dumbbell'),
  barbell('barbell'),
  kettlebells('kettlebells'),
  bands('bands'),
  cable('cable'),
  machine('machine'),
  ezBar('e-z curl bar'),
  medicineBall('medicine ball'),
  exerciseBall('exercise ball'),
  foamRoll('foam roll'),
  pullUpBar('pull-up bar'),
  parallelBars('parallel bars'),
  plates('weight plates'),
  box('box'),
  suspension('suspension straps'),
  stretchStrap('stretching strap'),
  sled('sled'),
  cones('cones');

  const Equipment(this.catalogName);

  final String catalogName;

  static Equipment? fromCatalog(String name) {
    for (final e in values) {
      if (e.catalogName == name) return e;
    }
    return null;
  }
}

/// Equipment of a few catalog exercises only: shown with them, but not a
/// filter of its own.
enum RareEquipment {
  abWheel('ab wheel'),
  atlasStone('atlas stone'),
  atlasTrainer('atlas stone trainer'),
  thickBar('thick bar'),
  backExtensionBench('back extension bench'),
  backpack('backpack'),
  balanceBoard('balance board'),
  battleRope('battle rope'),
  bench('bench'),
  bicycle('bicycle'),
  chains('chains'),
  chair('chair'),
  circusBell('circus dumbbell'),
  climbingRope('climbing rope'),
  conansWheel("conan's wheel"),
  deadliftFrame('deadlift frame'),
  dipBelt('dip belt'),
  farmersHandles("farmer's walk handles"),
  flotationBelt('flotation belt'),
  harness('harness'),
  headHarness('head harness'),
  heavyBag('heavy bag'),
  hurdles('hurdles'),
  jumpRope('jump rope'),
  keg('keg'),
  kickboard('kickboard'),
  liftingBlock('weight with a handle'),
  log('log'),
  massageStick('massage stick'),
  pole('pole'),
  pool('pool'),
  rings('rings'),
  rowingBoat('rowing boat'),
  sandbag('sandbag'),
  skates('skates'),
  sledgehammer('sledgehammer'),
  slider('slider'),
  stick('stick'),
  tire('tire'),
  towel('towel'),
  trapBar('trap bar'),
  trekkingPoles('trekking poles'),
  wristRoller('wrist roller'),
  yoke('yoke');

  const RareEquipment(this.catalogName);

  final String catalogName;

  static RareEquipment? fromCatalog(String name) {
    for (final e in values) {
      if (e.catalogName == name) return e;
    }
    return null;
  }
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
  neck('neck', MuscleGroup.neck),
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

/// What kind of training an exercise is, as in the filter of the exercise
/// search. Files name them: keep the names.
enum ExerciseType {
  strength,
  powerlifting,
  olympicLifting,
  strongman,
  calisthenics,
  functional,
  cardio,
  plyometrics,
  stretching,
  yoga,
  pilates,
  selfMassage,

  /// A second person is needed, not just handy.
  withPartner,
}

/// The muscle filter of the exercise search, from the top of the body down.
/// Labels come from the translations.
enum MuscleGroup { neck, shoulders, chest, back, arms, core, legs }
