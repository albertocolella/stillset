import '../theme/color_set.dart';

/// The gender given on first launch or changed in Profilo: a basis for calorie estimates, and for
/// the exercise drawings until others are chosen ([Profile.drawings]).
enum Sex { male, female, nonBinary }

enum UnitSystem {
  /// kg and cm.
  metric,

  /// lb and ft/in.
  imperial
}

/// When someone was born: the year, asked on first launch, and the day and
/// month only if they were added in "I tuoi dati". A day never given stays
/// unknown.
class BirthDate {
  const BirthDate(this.year) : month = null, day = null;
  const BirthDate.full(this.year, int this.month, int this.day);

  final int year;

  /// Both given or both null.
  final int? month;
  final int? day;

  /// Another year with the same day, unless it has no 29 February.
  BirthDate inYear(int year) => switch ((month, day)) {
        (final m?, final d?) when d <= daysIn(year, m) => BirthDate.full(year, m, d),
        _ => BirthDate(year),
      };

  static int daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  /// Full years on [today]. From the year alone, the age reached within that
  /// year.
  int ageOn(DateTime today) {
    final beforeBirthday = switch ((month, day)) {
      (final m?, final d?) => today.month < m || (today.month == m && today.day < d),
      _ => false,
    };
    return today.year - year - (beforeBirthday ? 1 : 0);
  }

  /// "1990", or "1990-05-07": a day, with no time zone to shift it. The app
  /// before years alone reads "1990" as no date.
  String toJson() {
    final y = year.toString().padLeft(4, '0');
    if (month == null || day == null) return y;
    return '$y-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  /// Null when [json] is not a year or a day.
  static BirthDate? fromJson(Object? json) {
    if (json is! String) return null;
    if (RegExp(r'^\d{4}$').hasMatch(json)) return BirthDate(int.parse(json));
    final date = DateTime.tryParse(json);
    return date == null ? null : BirthDate.full(date.year, date.month, date.day);
  }

  @override
  bool operator ==(Object other) =>
      other is BirthDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

/// The person using the app, asked once on first launch.
///
/// An empty [name] and the nulls are answers not given: they can be taken
/// away later, and older versions let people skip the questions.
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
    this.colors = ColorSet.blue,
  });

  final String name;
  final Sex? sex;
  final UnitSystem units;
  final double? heightCm;
  final double? weightKg;

  /// Null in profiles made before it was asked.
  final BirthDate? birthDate;

  /// Full years on [today], or null without a [birthDate].
  int? ageOn(DateTime today) => birthDate?.ageOn(today);

  /// The body of the exercise drawings, once chosen in Profilo.
  final Sex? drawingsChoice;

  /// The body of the exercise drawings, [Sex.male] or [Sex.female]: the one
  /// chosen, else by gender, with the male one for [Sex.nonBinary] or none.
  Sex get drawings => drawingsChoice ?? (sex == Sex.female ? Sex.female : Sex.male);

  /// The colours chosen for the app. Without Pro only the free sets
  /// are used ([ColorSet.allowed]).
  final ColorSet colors;

  Profile copyWith({
    String? name,
    Sex? sex,
    UnitSystem? units,
    double? heightCm,
    double? weightKg,
    BirthDate? birthDate,
    Sex? drawingsChoice,
    ColorSet? colors,
  }) =>
      Profile(
        name: name ?? this.name,
        sex: sex ?? this.sex,
        units: units ?? this.units,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        birthDate: birthDate ?? this.birthDate,
        drawingsChoice: drawingsChoice ?? this.drawingsChoice,
        colors: colors ?? this.colors,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'sex': ?sex?.name,
        'units': units.name,
        'height_cm': ?heightCm,
        'weight_kg': ?weightKg,
        'birth_date': ?birthDate?.toJson(),
        'drawings': ?drawingsChoice?.name,
        if (colors != ColorSet.blue) 'colors': colors.name,
      };

  factory Profile.fromJson(Map<String, Object?> json) => Profile(
        name: json['name'] as String? ?? '',
        sex: Sex.values.asNameMap()[json['sex']],
        units: UnitSystem.values.byName(json['units'] as String),
        heightCm: (json['height_cm'] as num?)?.toDouble(),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        birthDate: BirthDate.fromJson(json['birth_date']),
        drawingsChoice: Sex.values.asNameMap()[json['drawings']],
        colors: ColorSet.values.asNameMap()[json['colors']] ?? ColorSet.blue,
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
      other.drawingsChoice == drawingsChoice &&
      other.colors == colors;

  @override
  int get hashCode => Object.hash(name, sex, units, heightCm, weightKg, birthDate, drawingsChoice, colors);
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
