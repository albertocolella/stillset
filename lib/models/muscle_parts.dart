import 'exercise.dart';

/// The single muscles under each group of the muscle filter, from the top of
/// the body down. The neck has none. Most are the catalog's own; it has only
/// one word for the shoulders, the chest and the abdominals, which are divided
/// here by exercise.
enum MusclePart {
  frontDelts(Muscle.shoulders),
  sideDelts(Muscle.shoulders),
  rearDelts(Muscle.shoulders),
  upperChest(Muscle.chest),
  middleChest(Muscle.chest),
  lowerChest(Muscle.chest),
  traps(Muscle.traps),
  middleBack(Muscle.middleBack),
  lats(Muscle.lats),
  lowerBack(Muscle.lowerBack),
  biceps(Muscle.biceps),
  triceps(Muscle.triceps),
  forearms(Muscle.forearms),
  abdominals(Muscle.abdominals),
  obliques(Muscle.abdominals),
  glutes(Muscle.glutes),
  abductors(Muscle.abductors),
  adductors(Muscle.adductors),
  quadriceps(Muscle.quadriceps),
  hamstrings(Muscle.hamstrings),
  calves(Muscle.calves);

  const MusclePart(this.muscle);

  final Muscle muscle;

  MuscleGroup get group => muscle.group;

  static List<MusclePart> of(MuscleGroup group) => [
        for (final p in values)
          if (p.group == group) p,
      ];

  /// Whether [e] trains it as a main muscle.
  bool isMainIn(Exercise e) =>
      e.primaryMuscles.contains(muscle) &&
      switch (this) {
        // Whatever is not for the obliques is for the rest of the abdominals.
        abdominals => !partExercises[obliques]!.contains(e.id),
        _ => partExercises[this]?.contains(e.id) ?? true,
      };
}

/// Whether the muscle filter finds [e] with [chosen], [MuscleGroup]s and the
/// [MusclePart]s that narrow them: a group with none of its own counts whole.
bool matchesMuscles(Exercise e, Set<Enum> chosen) => chosen.whereType<MuscleGroup>().any((g) {
      final parts = chosen.whereType<MusclePart>().where((p) => p.group == g);
      return parts.isEmpty ? e.primaryMuscles.any((m) => m.group == g) : parts.any((p) => p.isMainIn(e));
    });

/// The exercises of each part the catalog does not tell apart, by id. One can
/// be in more than one, or in none: stretches, throws and the like are found
/// under the whole group only.
const partExercises = <MusclePart, Set<String>>{
  MusclePart.upperChest: {
    'Barbell_Guillotine_Bench_Press', 'Barbell_Incline_Bench_Press_-_Medium_Grip', 'Decline_Push-Up', //
    'Hammer_Grip_Incline_DB_Bench_Press', 'Incline_Cable_Chest_Press', 'Incline_Cable_Flye', //
    'Incline_Dumbbell_Bench_With_Palms_Facing_In', 'Incline_Dumbbell_Flyes', //
    'Incline_Dumbbell_Flyes_-_With_A_Twist', 'Incline_Dumbbell_Press', 'Leverage_Incline_Chest_Press', //
    'Low_Cable_Crossover', 'Neck_Press', 'Push-Ups_With_Feet_Elevated', //
    'Push-Ups_With_Feet_On_An_Exercise_Ball', 'Smith_Machine_Incline_Bench_Press', //
  },
  MusclePart.middleChest: {
    'Alternating_Floor_Press', 'Archer_Push-Up', 'Around_The_Worlds', 'Band_Chest_Press', //
    'Barbell_Bench_Press_-_Medium_Grip', 'Bench_Press_-_With_Bands', 'Bent-Arm_Dumbbell_Pullover', //
    'Bodyweight_Flyes', 'Butterfly', 'Cable_Chest_Press', 'Cable_Crossover', 'Chain_Press', 'Clock_Push-Up', //
    'Cross_Over_-_With_Bands', 'Drop_Push', 'Dumbbell_Bench_Press', //
    'Dumbbell_Bench_Press_with_Neutral_Grip', 'Dumbbell_Flyes', //
    'Extended_Range_One-Arm_Kettlebell_Floor_Press', 'Flat_Bench_Cable_Flyes', 'Front_Raise_And_Pullover', //
    'Incline_Push-Up_Reverse_Grip', 'Isometric_Chest_Squeezes', 'Isometric_Wipers', 'Leg-Over_Floor_Press', //
    'Leverage_Chest_Press', 'Machine_Bench_Press', 'One-Arm_Flat_Bench_Dumbbell_Flye', //
    'One-Arm_Kettlebell_Floor_Press', 'One_Arm_Dumbbell_Bench_Press', 'Plyo_Kettlebell_Pushups', //
    'Plyo_Push-up', 'Push-Up_Wide', 'Push_Up_to_Side_Plank', 'Pushups', //
    'Pushups_Close_and_Wide_Hand_Positions', 'Single-Arm_Cable_Crossover', 'Single-Arm_Push-Up', //
    'Smith_Machine_Bench_Press', 'Standing_Cable_Chest_Press', 'Straight-Arm_Dumbbell_Pullover', //
    'Suspended_Push-Up', 'Svend_Press', 'Wide-Grip_Barbell_Bench_Press', //
  },
  MusclePart.lowerChest: {
    'Cable_Iron_Cross', 'Decline_Barbell_Bench_Press', 'Decline_Dumbbell_Bench_Press', //
    'Decline_Dumbbell_Flyes', 'Decline_Smith_Press', 'Dips_-_Chest_Version', 'Incline_Push-Up', //
    'Incline_Push-Up_Depth_Jump', 'Incline_Push-Up_Medium', 'Incline_Push-Up_Wide', //
    'Leverage_Decline_Chest_Press', 'Smith_Machine_Decline_Press', 'Wide-Grip_Decline_Barbell_Bench_Press', //
    'Wide-Grip_Decline_Barbell_Pullover', //
  },
  MusclePart.frontDelts: {
    'Alternating_Cable_Shoulder_Press', 'Alternating_Deltoid_Raise', 'Alternating_Kettlebell_Press', //
    'Anti-Gravity_Press', 'Arnold_Dumbbell_Press', 'Barbell_Shoulder_Press', 'Barbell_Thruster', //
    'Bradford_Rocky_Presses', 'Cable_Shoulder_Press', 'Car_Drivers', 'Circus_Bell', 'Clean_and_Jerk', //
    'Clean_and_Press', 'Cuban_Press', 'Double_Kettlebell_Jerk', 'Double_Kettlebell_Push_Press', //
    'Dumbbell_One-Arm_Shoulder_Press', 'Dumbbell_Scaption', 'Dumbbell_Shoulder_Press', 'Front_Cable_Raise', //
    'Front_Dumbbell_Raise', 'Front_Incline_Dumbbell_Raise', 'Front_Plate_Raise', 'Front_Two-Dumbbell_Raise', //
    'Full_Planche', 'Handstand', 'Handstand_Push-Ups', 'Jerk_Balance', 'Kettlebell_Arnold_Press', //
    'Kettlebell_Seated_Press', 'Kettlebell_Seesaw_Press', 'Kettlebell_Thruster', 'Landmine_Linear_Jammer', //
    'Leverage_Shoulder_Press', 'Log_Lift', 'Machine_Shoulder_Military_Press', //
    'One-Arm_Kettlebell_Clean_and_Jerk', 'One-Arm_Kettlebell_Jerk', //
    'One-Arm_Kettlebell_Military_Press_To_The_Side', 'One-Arm_Kettlebell_Para_Press', //
    'One-Arm_Kettlebell_Push_Press', 'One-Arm_Kettlebell_Split_Jerk', 'Pike_Push-Up', 'Push_Press', //
    'Push_Press_-_Behind_the_Neck', 'Seated_Barbell_Military_Press', 'Seated_Cable_Shoulder_Press', //
    'Seated_Dumbbell_Press', 'Seated_Front_Deltoid', 'See-Saw_Press_Alternating_Side_Press', //
    'Shoulder_Press_-_With_Bands', 'Side_Laterals_to_Front_Raise', 'Single-Arm_Linear_Jammer', //
    'Single_Dumbbell_Raise', 'Smith_Machine_Overhead_Shoulder_Press', 'Standing_Alternating_Dumbbell_Press', //
    'Standing_Barbell_Press_Behind_Neck', 'Standing_Bradford_Press', 'Standing_Dumbbell_Press', //
    'Standing_Dumbbell_Straight-Arm_Front_Delt_Raise_Above_Head', 'Standing_Front_Barbell_Raise_Over_Head', //
    'Standing_Military_Press', 'Standing_Palm-In_One-Arm_Dumbbell_Press', //
    'Standing_Palms-In_Dumbbell_Press', 'Straight_Raises_on_Incline_Bench', 'Two-Arm_Kettlebell_Jerk', //
    'Two-Arm_Kettlebell_Military_Press', //
  },
  MusclePart.sideDelts: {
    'Alternating_Deltoid_Raise', 'Cable_Seated_Lateral_Raise', 'Crucifix', 'Cuban_Press', //
    'Dumbbell_One-Arm_Upright_Row', 'Dumbbell_Raise', 'Dumbbell_Scaption', 'Iron_Cross', //
    'Landmine_Lateral_Raise', 'Lateral_Raise_-_With_Bands', 'Machine_Lateral_Raise', //
    'One-Arm_Incline_Lateral_Raise', 'One-Arm_Side_Laterals', 'Power_Partials', 'Seated_Side_Lateral_Raise', //
    'Side_Lateral_Raise', 'Side_Laterals_to_Front_Raise', 'Smith_Machine_One-Arm_Upright_Row', //
    'Standing_Low-Pulley_Deltoid_Raise', 'Upright_Barbell_Row', //
  },
  MusclePart.rearDelts: {
    'Back_Flyes_-_With_Bands', 'Band_Pull_Apart', 'Banded_Face_Pull', 'Banded_Overhead_Pull_Apart', //
    'Barbell_Rear_Delt_Row', 'Bent_Over_Dumbbell_Rear_Delt_Raise_With_Head_On_Bench', //
    'Bent_Over_Low-Pulley_Side_Lateral', 'Cable_Rear_Delt_Fly', 'Cable_Rope_Rear-Delt_Rows', //
    'Dumbbell_Lying_One-Arm_Rear_Lateral_Raise', 'Dumbbell_Lying_Rear_Lateral_Raise', 'Face_Pull', //
    'Low_Pulley_Row_To_Neck', 'Lying_One-Arm_Lateral_Raise', 'Lying_Rear_Delt_Raise', 'Reverse_Flyes', //
    'Reverse_Flyes_With_External_Rotation', 'Reverse_Machine_Flyes', 'Seated_Bent-Over_Rear_Delt_Raise', //
    'Sled_Reverse_Flye', //
  },
  MusclePart.obliques: {
    'Advanced_Kettlebell_Windmill', 'Air_Bike', 'Alternate_Heel_Touchers', 'Barbell_Side_Bend', //
    'Bent_Press', 'Bosu_Ball_Cable_Crunch_With_Side_Bends', 'Cable_Judo_Flip', 'Cable_Russian_Twists', //
    'Cross-Body_Crunch', 'Decline_Oblique_Crunch', 'Double_Kettlebell_Windmill', 'Dumbbell_Side_Bend', //
    'Elbow_to_Knee', 'Human_Flag', 'Kettlebell_Windmill', //
    'Kneeling_Cable_Crunch_With_Alternating_Oblique_Twists', 'Landmine_180s', 'Medicine_Ball_Full_Twist', //
    'Oblique_Crunches', 'Oblique_Crunches_-_On_The_Floor', 'One-Arm_High-Pulley_Cable_Side_Bends', //
    'Pallof_Press', 'Pallof_Press_With_Rotation', 'Plate_Twist', 'Russian_Twist', 'Seated_Barbell_Twist', //
    'Side_Bridge', 'Side_Jackknife', 'Spell_Caster', 'Spider_Crawl', 'Standing_Cable_Lift', //
    'Standing_Cable_Wood_Chop', 'Standing_Lateral_Stretch', 'Torso_Rotation', 'Weighted_Ball_Side_Bend', //
  },
};
