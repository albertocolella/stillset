/// Which set of exercise images to show, and the basis for calorie estimates.
/// Picks the exercise images: male ones for [male] and [nonBinary].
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
  });

  final String name;
  final Sex sex;
  final UnitSystem units;
  final double heightCm;
  final double weightKg;

  Profile copyWith({
    String? name,
    Sex? sex,
    UnitSystem? units,
    double? heightCm,
    double? weightKg,
  }) =>
      Profile(
        name: name ?? this.name,
        sex: sex ?? this.sex,
        units: units ?? this.units,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'sex': sex.name,
        'units': units.name,
        'height_cm': heightCm,
        'weight_kg': weightKg,
      };

  factory Profile.fromJson(Map<String, Object?> json) => Profile(
        name: json['name'] as String,
        sex: Sex.values.byName(json['sex'] as String),
        units: UnitSystem.values.byName(json['units'] as String),
        heightCm: (json['height_cm'] as num).toDouble(),
        weightKg: (json['weight_kg'] as num).toDouble(),
      );

  @override
  bool operator ==(Object other) =>
      other is Profile &&
      other.name == name &&
      other.sex == sex &&
      other.units == units &&
      other.heightCm == heightCm &&
      other.weightKg == weightKg;

  @override
  int get hashCode => Object.hash(name, sex, units, heightCm, weightKg);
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
