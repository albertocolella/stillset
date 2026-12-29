import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../l10n/app_localizations.dart';
import '../l10n/side_names.dart';
import '../models/exercise.dart';
import '../models/muscle_parts.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/sides.dart';
import '../workout/session_log.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Dates, numbers and workout amounts in the app's language.
class Fmt {
  Fmt(this.l10n, this.locale, {this.sides = const SidePrefs()});

  factory Fmt.of(BuildContext context) =>
      Fmt(
        AppLocalizations.of(context),
        Localizations.localeOf(context).toLanguageTag(),
        sides: AppScope.maybeOf(context)?.workoutPrefs.sides ?? const SidePrefs(),
      );

  final AppLocalizations l10n;
  final String locale;

  /// The sides trained, as chosen in Profilo.
  final SidePrefs sides;

  /// "lunedì 21 dicembre" / "Monday, December 21".
  String date(DateTime d) => DateFormat.MMMMEEEEd(locale).format(d);

  /// "22 dicembre" / "December 22".
  String dayMonth(DateTime d) => DateFormat.MMMMd(locale).format(d);

  /// "dicembre" / "December", from 1 to 12.
  String month(int month) => DateFormat.LLLL(locale).format(DateTime(2000, month));

  /// Whether the language says the day before the month.
  bool get dayFirst {
    final pattern = DateFormat.MMMMd(locale).pattern!;
    return pattern.indexOf('d') < pattern.indexOf('M');
  }

  /// "3 gen 2025" / "Jan 3, 2025".
  String shortDate(DateTime d) => DateFormat.yMMMd(locale).format(d).replaceAll('.', '');

  /// "LUN" / "MON".
  String weekdayShort(DateTime d) => DateFormat.E(locale).format(d).replaceAll('.', '').toUpperCase();

  /// "venerdì" / "Friday", for 1 = Monday … 7 = Sunday.
  String weekday(int weekday) => DateFormat.EEEE(locale).format(_aDate(weekday));

  /// "V" / "F".
  String weekdayLetter(int weekday) => DateFormat.EEEEE(locale).format(_aDate(weekday)).toUpperCase();

  // 1 January 2024 was a Monday.
  static DateTime _aDate(int weekday) => DateTime(2024, 1, weekday);

  /// "45 s" under a minute, otherwise "1:30".
  static String duration(Duration d) {
    final s = d.inSeconds;
    if (s < 60) return '$s s';
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  /// "circa 40 min" / "about 40 min".
  String minutes(Duration d) => l10n.aboutMinutes((d.inSeconds / 60).ceil().clamp(1, 999));

  /// A number with the local decimal mark and no trailing zero.
  String number(double v) => NumberFormat('0.#', locale).format(v);

  /// A stored weight (always kg) in the person's units.
  static double weightValue(double kg, UnitSystem units) =>
      units == UnitSystem.metric ? kg : Units.kgToLb(kg);

  /// The stored weight after one step of − or + from [kg]: the next multiple of
  /// 2.5 kg or 5 lb, or of 10 kg or 20 lb when [large]. Null is no weight.
  static double? nextWeight(double? kg, int direction, UnitSystem units, {bool large = false}) {
    final step = (units == UnitSystem.metric ? 2.5 : 5) * (large ? 4 : 1);
    // A hair of tolerance: pounds are stored in kilos.
    final at = weightValue(kg ?? 0, units) / step;
    final next = (direction > 0 ? (at + 1e-6).floor() + 1 : (at - 1e-6).ceil() - 1) * step;
    return typedWeight(next.toDouble(), units);
  }

  /// The stored weight for a number written in the person's units, with one
  /// decimal as it is shown. Null is no weight.
  static double? typedWeight(double value, UnitSystem units) {
    final shown = (value * 10).round().clamp(0, 9999) / 10;
    if (shown == 0) return null;
    return units == UnitSystem.metric ? shown : Units.lbToKg(shown);
  }

  /// The incline after one step of − or + from [percent]: the next whole one,
  /// or multiple of 5 when [large]. Null is no incline.
  static double? nextIncline(double? percent, int direction, {bool large = false}) {
    final step = large ? 5 : 1, at = (percent ?? 0) / step;
    return typedIncline((direction > 0 ? at.floor() + 1 : at.ceil() - 1) * step.toDouble());
  }

  /// The incline for a number written by hand, up to 40%.
  static double? typedIncline(double value) {
    final shown = (value * 10).round().clamp(0, 400) / 10;
    return shown == 0 ? null : shown;
  }

  /// The reps after one step from [reps], or at the next multiple of 5 when
  /// [large].
  static int nextReps(int reps, int direction, {bool large = false}) =>
      (large ? (direction > 0 ? reps ~/ 5 + 1 : (reps / 5).ceil() - 1) * 5 : reps + direction).clamp(1, 999);

  static String weightUnit(UnitSystem units) => units == UnitSystem.metric ? 'kg' : 'lb';

  /// "4%", or "4 %" where the language wants a space.
  String incline(double percent) =>
      (NumberFormat.percentPattern(locale)..maximumFractionDigits = 1).format(percent / 100);

  /// The weight of a set or, on a treadmill, its incline.
  String? load(double? kg, double? percent, UnitSystem units) =>
      percent != null ? incline(percent) : (kg == null ? null : weight(kg, units));

  String weight(double kg, UnitSystem units) => '${number(weightValue(kg, units))} ${weightUnit(units)}';

  /// "4 × 10 · 20 kg", "3 × 45 s", "3 × 10 per lato". With mixed values the
  /// first set is shown.
  String sets(RoutineExercise e, UnitSystem units) {
    final first = e.setToDo(e.sets.first, sides);
    final amount = first.reps != null ? '${first.reps}' : duration(first.duration!);
    final w = switch (load(first.weightKg, first.incline, units)) { null => '', final v => ' · $v' };
    final summary = l10n.setsSummary('${e.sets.length}', amount);
    final only = e.onlySide(sides);
    if (only != null) return '$summary · ${onlySide(only, e.limb)}$w';
    if (e.isOneAtATime) return '${l10n.perSide(summary)}$w';
    if (e.isAlternating) return '${l10n.inTotal(summary)}$w';
    return '$summary$w';
  }

  /// "solo sinistra".
  String onlySide(BodySide side, Limb limb) => l10n.onlySide(midSentence(l10n.sideShort(side, limb)));

  /// The reps of each side when they alternate: "6 per lato", or "6-7 per
  /// lato" for an odd number.
  String eachSide(int reps) => l10n.perSide(reps.isEven ? '${reps ~/ 2}' : '${reps ~/ 2}-${reps ~/ 2 + 1}');

  /// A set as it was done: "24 kg × 10", "16 ripetizioni", "1:15".
  String performed(PerformedSet s, UnitSystem units) {
    if (s.duration case final d?) return duration(d);
    if (s.weightKg case final kg?) return '${weight(kg, units)} × ${s.reps ?? 0}';
    return l10n.repCount(s.reps ?? 0);
  }

  /// What [best] beat, without repeating what the two have in common:
  /// "20 kg", "× 8" at the same weight, "14" for reps alone, "1:10".
  String beaten(PerformedSet previous, PerformedSet best, UnitSystem units) {
    if (previous.duration != null || (previous.weightKg == null && best.weightKg != null)) {
      return performed(previous, units);
    }
    if (best.weightKg == null) return '${previous.reps ?? 0}';
    return previous.weightKg == best.weightKg ? '× ${previous.reps ?? 0}' : weight(previous.weightKg!, units);
  }

  /// A set before and after a change, only what differs: "20 kg" and
  /// "22,5 kg", "10" and "12 ripetizioni", "20 kg × 10" and "22,5 kg × 8".
  (String, String) change(PlannedSet from, PlannedSet to, UnitSystem units) {
    String carried(PlannedSet s) => load(s.weightKg, s.incline, units) ?? '—';
    if (from.reps == to.reps && from.duration == to.duration) return (carried(from), carried(to));
    if (from.hasLoadOf(to)) {
      return from.reps != null
          ? ('${from.reps}', l10n.repCount(to.reps!))
          : (duration(from.duration!), duration(to.duration!));
    }
    String both(PlannedSet s) => '${carried(s)} × ${s.reps ?? duration(s.duration!)}';
    return (both(from), both(to));
  }

  /// "1-3, 5" for 1, 2, 3 and 5.
  static String ranges(List<int> numbers) {
    final parts = <(int, int)>[];
    for (final n in numbers) {
      if (parts.isNotEmpty && parts.last.$2 == n - 1) {
        parts.last = (parts.last.$1, n);
      } else {
        parts.add((n, n));
      }
    }
    return [for (final (a, b) in parts) a == b ? '$a' : '$a-$b'].join(', ');
  }

  /// "6 esercizi" / "6 exercises".
  String exercises(int n) => l10n.exerciseCount(n);

  /// [text] as it goes on after other words: lower case, but German keeps
  /// the capitals of its nouns.
  String midSentence(String text) => locale.startsWith('de') ? text : text.toLowerCase();

  String muscle(Muscle m) => switch (m) {
        Muscle.abdominals => l10n.muscleAbdominals,
        Muscle.abductors => l10n.muscleAbductors,
        Muscle.adductors => l10n.muscleAdductors,
        Muscle.biceps => l10n.muscleBiceps,
        Muscle.calves => l10n.muscleCalves,
        Muscle.chest => l10n.muscleChest,
        Muscle.forearms => l10n.muscleForearms,
        Muscle.glutes => l10n.muscleGlutes,
        Muscle.hamstrings => l10n.muscleHamstrings,
        Muscle.lats => l10n.muscleLats,
        Muscle.lowerBack => l10n.muscleLowerBack,
        Muscle.middleBack => l10n.muscleMiddleBack,
        Muscle.neck => l10n.muscleNeck,
        Muscle.quadriceps => l10n.muscleQuadriceps,
        Muscle.shoulders => l10n.muscleShoulders,
        Muscle.traps => l10n.muscleTraps,
        Muscle.triceps => l10n.muscleTriceps,
      };

  /// A single muscle of the filter.
  String musclePart(MusclePart p) => switch (p) {
        MusclePart.upperChest => l10n.muscleUpperChest,
        MusclePart.middleChest => l10n.muscleMiddleChest,
        MusclePart.lowerChest => l10n.muscleLowerChest,
        MusclePart.frontDelts => l10n.muscleFrontDelts,
        MusclePart.sideDelts => l10n.muscleSideDelts,
        MusclePart.rearDelts => l10n.muscleRearDelts,
        MusclePart.obliques => l10n.muscleObliques,
        _ => muscle(p.muscle),
      };

  /// Where it is, in everyday words.
  String musclePartHint(MusclePart p) => switch (p) {
        MusclePart.quadriceps => l10n.hintQuadriceps,
        MusclePart.hamstrings => l10n.hintHamstrings,
        MusclePart.glutes => l10n.hintGlutes,
        MusclePart.calves => l10n.hintCalves,
        MusclePart.adductors => l10n.hintAdductors,
        MusclePart.abductors => l10n.hintAbductors,
        MusclePart.lats => l10n.hintLats,
        MusclePart.middleBack => l10n.hintMiddleBack,
        MusclePart.traps => l10n.hintTraps,
        MusclePart.lowerBack => l10n.hintLowerBack,
        MusclePart.upperChest => l10n.hintUpperChest,
        MusclePart.middleChest => l10n.hintMiddleChest,
        MusclePart.lowerChest => l10n.hintLowerChest,
        MusclePart.frontDelts => l10n.hintFrontDelts,
        MusclePart.sideDelts => l10n.hintSideDelts,
        MusclePart.rearDelts => l10n.hintRearDelts,
        MusclePart.biceps => l10n.hintBiceps,
        MusclePart.triceps => l10n.hintTriceps,
        MusclePart.forearms => l10n.hintForearms,
        MusclePart.abdominals => l10n.hintAbdominals,
        MusclePart.obliques => l10n.hintObliques,
      };

  String type(ExerciseType t) => switch (t) {
        ExerciseType.strength => l10n.typeStrength,
        ExerciseType.powerlifting => l10n.typePowerlifting,
        ExerciseType.olympicLifting => l10n.typeOlympicLifting,
        ExerciseType.strongman => l10n.typeStrongman,
        ExerciseType.calisthenics => l10n.typeCalisthenics,
        ExerciseType.functional => l10n.typeFunctional,
        ExerciseType.cardio => l10n.typeCardio,
        ExerciseType.plyometrics => l10n.typePlyometrics,
        ExerciseType.stretching => l10n.typeStretching,
        ExerciseType.yoga => l10n.typeYoga,
        ExerciseType.pilates => l10n.typePilates,
        ExerciseType.selfMassage => l10n.typeSelfMassage,
        ExerciseType.withPartner => l10n.typeWithPartner,
      };

  String group(MuscleGroup g) => switch (g) {
        MuscleGroup.legs => l10n.groupLegs,
        MuscleGroup.core => l10n.groupCore,
        MuscleGroup.chest => l10n.groupChest,
        MuscleGroup.back => l10n.groupBack,
        MuscleGroup.neck => l10n.muscleNeck,
        MuscleGroup.shoulders => l10n.groupShoulders,
        MuscleGroup.arms => l10n.groupArms,
      };

  /// Main muscle and equipment under an exercise name.
  String exerciseSubtitle(Exercise e) => [
        if (e.primaryMuscles.isNotEmpty) muscle(e.primaryMuscles.first),
        for (final q in e.equipment)
          if (q != 'other') equipmentMidSentence(q),
      ].join(' · ');

  /// The name of a piece of equipment on its own tag; free text stays as it
  /// was typed.
  String equipment(String q) => switch (Equipment.fromCatalog(q)) {
        null => _rareEquipment(q),
        Equipment.bodyOnly => l10n.equipmentBodyOnly,
        Equipment.dumbbell => l10n.equipmentDumbbell,
        Equipment.barbell => l10n.equipmentBarbell,
        Equipment.kettlebells => l10n.equipmentKettlebells,
        Equipment.bands => l10n.equipmentBands,
        Equipment.cable => l10n.equipmentCable,
        Equipment.machine => l10n.equipmentMachine,
        Equipment.ezBar => l10n.equipmentEzBar,
        Equipment.medicineBall => l10n.equipmentMedicineBall,
        Equipment.exerciseBall => l10n.equipmentExerciseBall,
        Equipment.foamRoll => l10n.equipmentFoamRoll,
        Equipment.pullUpBar => l10n.equipmentPullUpBar,
        Equipment.parallelBars => l10n.equipmentParallelBars,
        Equipment.plates => l10n.equipmentPlates,
        Equipment.box => l10n.equipmentBox,
        Equipment.suspension => l10n.equipmentSuspension,
        Equipment.stretchStrap => l10n.equipmentStretchStrap,
        Equipment.sled => l10n.equipmentSled,
        Equipment.cones => l10n.equipmentCones,
      };

  String _rareEquipment(String q) => switch (RareEquipment.fromCatalog(q)) {
        null => q,
        RareEquipment.abWheel => l10n.equipmentAbWheel,
        RareEquipment.atlasStone => l10n.equipmentAtlasStone,
        RareEquipment.atlasTrainer => l10n.equipmentAtlasTrainer,
        RareEquipment.thickBar => l10n.equipmentThickBar,
        RareEquipment.backExtensionBench => l10n.equipmentBackExtensionBench,
        RareEquipment.backpack => l10n.equipmentBackpack,
        RareEquipment.balanceBoard => l10n.equipmentBalanceBoard,
        RareEquipment.battleRope => l10n.equipmentBattleRope,
        RareEquipment.bench => l10n.equipmentBench,
        RareEquipment.bicycle => l10n.equipmentBicycle,
        RareEquipment.chains => l10n.equipmentChains,
        RareEquipment.chair => l10n.equipmentChair,
        RareEquipment.circusBell => l10n.equipmentCircusBell,
        RareEquipment.climbingRope => l10n.equipmentClimbingRope,
        RareEquipment.conansWheel => l10n.equipmentConansWheel,
        RareEquipment.deadliftFrame => l10n.equipmentDeadliftFrame,
        RareEquipment.dipBelt => l10n.equipmentDipBelt,
        RareEquipment.farmersHandles => l10n.equipmentFarmersHandles,
        RareEquipment.flotationBelt => l10n.equipmentFlotationBelt,
        RareEquipment.harness => l10n.equipmentHarness,
        RareEquipment.headHarness => l10n.equipmentHeadHarness,
        RareEquipment.heavyBag => l10n.equipmentHeavyBag,
        RareEquipment.hurdles => l10n.equipmentHurdles,
        RareEquipment.jumpRope => l10n.equipmentJumpRope,
        RareEquipment.keg => l10n.equipmentKeg,
        RareEquipment.kickboard => l10n.equipmentKickboard,
        RareEquipment.liftingBlock => l10n.equipmentLiftingBlock,
        RareEquipment.log => l10n.equipmentLog,
        RareEquipment.massageStick => l10n.equipmentMassageStick,
        RareEquipment.pole => l10n.equipmentPole,
        RareEquipment.pool => l10n.equipmentPool,
        RareEquipment.rings => l10n.equipmentRings,
        RareEquipment.rowingBoat => l10n.equipmentRowingBoat,
        RareEquipment.sandbag => l10n.equipmentSandbag,
        RareEquipment.skates => l10n.equipmentSkates,
        RareEquipment.sledgehammer => l10n.equipmentSledgehammer,
        RareEquipment.slider => l10n.equipmentSlider,
        RareEquipment.stick => l10n.equipmentStick,
        RareEquipment.tire => l10n.equipmentTire,
        RareEquipment.towel => l10n.equipmentTowel,
        RareEquipment.trapBar => l10n.equipmentTrapBar,
        RareEquipment.trekkingPoles => l10n.equipmentTrekkingPoles,
        RareEquipment.wristRoller => l10n.equipmentWristRoller,
        RareEquipment.yoke => l10n.equipmentYoke,
      };

  /// [equipment] after other words; free text stays as it was typed.
  String equipmentMidSentence(String q) {
    final name = equipment(q);
    final known = Equipment.fromCatalog(q) != null || RareEquipment.fromCatalog(q) != null;
    return known ? midSentence(name[0]) + name.substring(1) : name;
  }

  /// "2h 34m", or "47 min" under an hour.
  static String hoursMinutes(Duration d) {
    final m = (d.inSeconds / 60).round();
    if (m < 60) return '$m min';
    return '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}m';
  }

  /// Lifted volume: "850 kg", "12,4 t", or "27.3k lb" in imperial.
  String volume(double kg, UnitSystem units) {
    if (units == UnitSystem.imperial) {
      final lb = Units.kgToLb(kg);
      return lb >= 1000 ? '${number(lb / 1000)}k lb' : '${lb.round()} lb';
    }
    return kg >= 1000 ? '${number(kg / 1000)} t' : '${kg.round()} kg';
  }

  /// "+8%", "−3%".
  String percentChange(double change) {
    final p = (change * 100).round();
    return p >= 0 ? '+$p%' : '−${p.abs()}%';
  }

  /// "14–20 dic", or "28 dic–3 gen" across months.
  String weekRange(DateTime monday) {
    final sunday = monday.add(const Duration(days: 6));
    final month = DateFormat.MMM(locale);
    final same = monday.month == sunday.month;
    if (locale.startsWith('en')) {
      return same
          ? '${month.format(sunday)} ${monday.day}–${sunday.day}'
          : '${month.format(monday)} ${monday.day}–${month.format(sunday)} ${sunday.day}';
    }
    // Every other language puts the day first; German with a dot after it.
    final dot = locale.startsWith('de') ? '.' : '';
    return same
        ? '${monday.day}$dot–${sunday.day}$dot ${month.format(sunday)}'
        : '${monday.day}$dot ${month.format(monday)}–${sunday.day}$dot ${month.format(sunday)}';
  }

  /// "Ven 19" / "Fri 19".
  String dayShort(DateTime d) {
    final w = DateFormat.E(locale).format(d).replaceAll('.', '');
    return '${w[0].toUpperCase()}${w.substring(1)} ${d.day}';
  }

  /// "dicembre 2026", over the workouts of a month.
  String monthOf(DateTime d) => DateFormat.yMMMM(locale).format(d);

  /// Short month name for the weeks of Storico ("dic", "Dec").
  String monthShort(DateTime d) => DateFormat.MMM(locale).format(d).replaceAll('.', '');

  /// Elapsed workout time: "12:48" or "1:02:05".
  static String clock(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
  }
}
