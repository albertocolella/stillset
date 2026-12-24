/// The gender given on first launch: the basis for calorie estimates, and for
/// the exercise drawings until others are chosen ([Profile.drawings]).
enum Sex { male, female, nonBinary }

enum UnitSystem {
  /// kg and cm.
  metric,

  /// lb and ft/in.
  imperial,
}

/// The person using the app, asked once on first launch.
///
/// Height and weight are always stored in metric; [units] only changes how
/// they are shown and typed.
class Profile {
  const Profile({
    required this.name,
    required this.sex,
    required this.units,
    required this.heightCm,
    required this.weightKg,
    this.drawingsChoice,
  });

  final String name;
  final Sex sex;
  final UnitSystem units;
  final double heightCm;
  final double weightKg;

  /// The body of the exercise drawings, once chosen in Profilo.
  final Sex? drawingsChoice;

  /// The body of the exercise drawings, [Sex.male] or [Sex.female]: the one
  /// chosen, else by gender, with the male one for [Sex.nonBinary].
  Sex get drawings => drawingsChoice ?? (sex == Sex.female ? Sex.female : Sex.male);

  Profile copyWith({
    String? name,
    Sex? sex,
    UnitSystem? units,
    double? heightCm,
    double? weightKg,
    Sex? drawingsChoice,
  }) =>
      Profile(
        name: name ?? this.name,
        sex: sex ?? this.sex,
        units: units ?? this.units,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        drawingsChoice: drawingsChoice ?? this.drawingsChoice,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'sex': sex.name,
        'units': units.name,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'drawings': ?drawingsChoice?.name,
      };

  factory Profile.fromJson(Map<String, Object?> json) => Profile(
        name: json['name'] as String,
        sex: Sex.values.byName(json['sex'] as String),
        units: UnitSystem.values.byName(json['units'] as String),
        heightCm: (json['height_cm'] as num).toDouble(),
        weightKg: (json['weight_kg'] as num).toDouble(),
        drawingsChoice: Sex.values.asNameMap()[json['drawings']],
      );

  @override
  bool operator ==(Object other) =>
      other is Profile &&
      other.name == name &&
      other.sex == sex &&
      other.units == units &&
      other.heightCm == heightCm &&
      other.weightKg == weightKg &&
      other.drawingsChoice == drawingsChoice;

  @override
  int get hashCode => Object.hash(name, sex, units, heightCm, weightKg, drawingsChoice);
}

/// Conversions used when the profile is shown or typed in imperial units.
abstract final class Units {
  static const kgPerLb = 0.45359237;
  static const cmPerInch = 2.54;

  static double lbToKg(double lb) => lb * kgPerLb;
  static double kgToLb(double kg) => kg / kgPerLb;
  static double inchToCm(double inch) => inch * cmPerInch;
  static double cmToInch(double cm) => cm / cmPerInch;
}
