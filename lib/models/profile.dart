/// The gender given on first launch or changed in Profilo: a basis for calorie estimates, and for
/// the exercise drawings until others are chosen ([Profile.drawings]).
enum Sex { male, female, nonBinary }

enum UnitSystem {
  /// kg and cm.
  metric,

  /// lb and ft/in.
  imperial;

  /// The usual one in a country (an ISO code, such as "US").
  static UnitSystem of(String? country) => const {'US', 'LR', 'MM'}.contains(country) ? imperial : metric;
}

/// The person using the app, asked once on first launch.
///
/// The questions can be skipped: an empty [name] and the nulls are answers
/// not given.
///
/// Height and weight are always stored in metric; [units] only changes how
/// they are shown and typed.
class Profile {
  const Profile({
    this.name = '',
    this.sex,
    required this.units,
    this.heightCm,
    this.weightKg,
    this.birthDate,
    this.drawingsChoice,
  });

  final String name;
  final Sex? sex;
  final UnitSystem units;
  final double? heightCm;
  final double? weightKg;

  /// The day of birth, at midnight. Null in profiles made before it was asked.
  final DateTime? birthDate;

  /// Full years on [today], or null without a [birthDate].
  int? ageOn(DateTime today) {
    final born = birthDate;
    if (born == null) return null;
    final beforeBirthday = today.month < born.month || (today.month == born.month && today.day < born.day);
    return today.year - born.year - (beforeBirthday ? 1 : 0);
  }

  /// The body of the exercise drawings, once chosen in Profilo.
  final Sex? drawingsChoice;

  /// The body of the exercise drawings, [Sex.male] or [Sex.female]: the one
  /// chosen, else by gender, with the male one for [Sex.nonBinary] or none.
  Sex get drawings => drawingsChoice ?? (sex == Sex.female ? Sex.female : Sex.male);

  Profile copyWith({
    String? name,
    Sex? sex,
    UnitSystem? units,
    double? heightCm,
    double? weightKg,
    DateTime? birthDate,
    Sex? drawingsChoice,
  }) =>
      Profile(
        name: name ?? this.name,
        sex: sex ?? this.sex,
        units: units ?? this.units,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        birthDate: birthDate ?? this.birthDate,
        drawingsChoice: drawingsChoice ?? this.drawingsChoice,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'sex': ?sex?.name,
        'units': units.name,
        'height_cm': ?heightCm,
        'weight_kg': ?weightKg,
        'birth_date': ?_day(birthDate),
        'drawings': ?drawingsChoice?.name,
      };

  /// 1990-05-07: a day, with no time zone to shift it.
  static String? _day(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  factory Profile.fromJson(Map<String, Object?> json) => Profile(
        name: json['name'] as String? ?? '',
        sex: Sex.values.asNameMap()[json['sex']],
        units: UnitSystem.values.byName(json['units'] as String),
        heightCm: (json['height_cm'] as num?)?.toDouble(),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        birthDate: switch (json['birth_date']) { final String day => DateTime.tryParse(day), _ => null },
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
      other.birthDate == birthDate &&
      other.drawingsChoice == drawingsChoice;

  @override
  int get hashCode => Object.hash(name, sex, units, heightCm, weightKg, birthDate, drawingsChoice);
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
