import 'sides.dart';

/// How a catalog exercise uses the two sides of the body, by id: the ones not
/// here are done with both together.
final Map<String, ExerciseSides> sidesById = {
  for (final (mode, limb, ids) in _groups)
    for (final id in ids) id: (mode: mode, limb: limb),
};

/// The side at work in the drawing of an exercise done one side at a time;
/// null when the drawing does not tell, or for any other exercise.
BodySide? drawnSide(String exerciseId) => switch (sidesById[exerciseId]) {
      (mode: SideMode.oneAtATime, limb: _) when !_drawnEitherWay.contains(exerciseId) =>
        _drawnLeft.contains(exerciseId) ? BodySide.left : BodySide.right,
      _ => null,
    };

const _groups = <(SideMode, Limb, List<String>)>[
  (SideMode.oneAtATime, Limb.legs, [
    '90_90_Hamstring', 'Adductor', 'All_Fours_Quad_Stretch', 'Ankle_Circles', 'Ankle_On_The_Knee', //
    'Anterior_Tibialis-SMR', 'Band_Hip_Adductions', 'Bodyweight_Split_Squat', 'Box_Skip', //
    'Cable_Hip_Adduction', 'Calf_Raise_On_A_Dumbbell', 'Calf_Stretch_Hands_Against_Wall', 'Calves-SMR', //
    'Chair_Leg_Extended_Stretch', 'Couch_Stretch', 'Curtsy_Squat', 'Dancers_Stretch', //
    'Dumbbell_Seated_One-Leg_Calf_Raise', 'Elbow_to_Knee', 'Elevated_Back_Lunge', 'Foot-SMR', //
    'Front_Leg_Raises', 'Glute_Kickback', 'Half_Split_Stretch', 'Hamstring-SMR', 'Hamstring_Stretch', //
    'Hip_Circles_prone', 'Hip_Extension_with_Bands', 'Hip_Flexion_with_Band', 'IT_Band_and_Glute_Stretch', //
    'Iliotibial_Tract-SMR', 'Intermediate_Groin_Stretch', 'Intermediate_Hip_Flexor_and_Quad_Stretch', //
    'Jerk_Balance', 'Kettlebell_One-Legged_Deadlift', 'Kettlebell_Pistol_Squat', 'Knee_Across_The_Body', //
    'Kneeling_Hip_Flexor', 'Leg-Up_Hamstring_Stretch', 'Leg_Lift', 'Lying_Bent_Leg_Groin', //
    'Lying_Crossover', 'Lying_Glute', 'Lying_Hamstring', 'Lying_Prone_Quadriceps', 'Moving_Claw_Series', //
    'On-Your-Back_Quad_Stretch', 'On_Your_Side_Quad_Stretch', 'One-Legged_Cable_Kickback', //
    'One_Half_Locust', 'One_Knee_To_Chest', 'One_Leg_Barbell_Squat', 'Peroneals-SMR', 'Peroneals_Stretch', //
    'Pigeon_Stretch', 'Piriformis-SMR', 'Pistol_Squat', 'Platform_Hamstring_Slides', //
    'Posterior_Tibialis_Stretch', 'Prone_Manual_Hamstring', 'Quad_Stretch', 'Rear_Leg_Raises', //
    'Runners_Stretch', 'Seated_Calf_Stretch', 'Seated_Floor_Hamstring_Stretch', 'Seated_Glute', //
    'Seated_Hamstring_and_Calf_Stretch', 'Side_Leg_Raises', 'Side_Lying_Groin_Stretch', //
    'Single-Leg_Dumbbell_Deadlift', 'Single-Leg_High_Box_Squat', 'Single-Leg_Hop_Progression', //
    'Single-Leg_Lateral_Hop', 'Single-Leg_Leg_Extension', 'Single-Leg_Stride_Jump', 'Single_Leg_Butt_Kick', //
    'Single_Leg_Glute_Bridge', 'Single_Leg_Push-off', 'Smith_Machine_Pistol_Squat', //
    'Smith_Single-Leg_Split_Squat', 'Split_Jump', 'Split_Squat_with_Dumbbells', //
    'Standing_Elevated_Quad_Stretch', 'Standing_Gastrocnemius_Calf_Stretch', //
    'Standing_Hamstring_and_Calf_Stretch', 'Standing_Hip_Circles', 'Standing_Hip_Flexors', //
    'Standing_Leg_Curl', 'Standing_Quad_Stretch', 'Standing_Soleus_And_Achilles_Stretch', //
    'Step-up_with_Knee_Raise', 'Suspended_Split_Squat', 'Windmills', 'Worlds_Greatest_Stretch', //
  ]),
  (SideMode.oneAtATime, Limb.arms, [
    'Advanced_Kettlebell_Windmill', 'Bent_Over_Low-Pulley_Side_Lateral', 'Bent_Over_One-Arm_Long_Bar_Row', //
    'Bent_Press', 'Bottoms-Up_Clean_From_The_Hang_Position', 'Brachialis-SMR', 'Cable_Internal_Rotation', //
    'Cable_One_Arm_Tricep_Extension', 'Chest_Stretch_on_Stability_Ball', 'Concentration_Curls', //
    'Double_Kettlebell_Windmill', 'Dumbbell_Lying_One-Arm_Rear_Lateral_Raise', 'Dumbbell_Lying_Pronation', //
    'Dumbbell_Lying_Supination', 'Dumbbell_One-Arm_Shoulder_Press', 'Dumbbell_One-Arm_Triceps_Extension', //
    'Dumbbell_One-Arm_Upright_Row', 'Dumbbell_Side_Bend', 'Extended_Range_One-Arm_Kettlebell_Floor_Press', //
    'External_Rotation', 'External_Rotation_with_Band', 'External_Rotation_with_Cable', //
    'Front_Cable_Raise', 'Heavy_Bag_Thrust', 'Internal_Rotation_with_Band', 'Kettlebell_Arnold_Press', //
    'Kettlebell_Dead_Clean', 'Kettlebell_Hang_Clean', 'Kettlebell_Seated_Press', //
    'Kettlebell_Turkish_Get-Up_Lunge_style', 'Kettlebell_Turkish_Get-Up_Squat_style', //
    'Kettlebell_Windmill', 'Kneeling_Single-Arm_High_Pulley_Row', 'Landmine_Lateral_Raise', //
    'Latissimus_Dorsi-SMR', 'Leg-Over_Floor_Press', 'Lying_One-Arm_Lateral_Raise', 'One-Arm_Dumbbell_Row', //
    'One-Arm_Flat_Bench_Dumbbell_Flye', 'One-Arm_Incline_Lateral_Raise', 'One-Arm_Kettlebell_Clean', //
    'One-Arm_Kettlebell_Clean_and_Jerk', 'One-Arm_Kettlebell_Floor_Press', 'One-Arm_Kettlebell_Jerk', //
    'One-Arm_Kettlebell_Military_Press_To_The_Side', 'One-Arm_Kettlebell_Para_Press', //
    'One-Arm_Kettlebell_Push_Press', 'One-Arm_Kettlebell_Row', 'One-Arm_Kettlebell_Snatch', //
    'One-Arm_Kettlebell_Split_Jerk', 'One-Arm_Kettlebell_Split_Snatch', 'One-Arm_Kettlebell_Swings', //
    'One-Arm_Long_Bar_Row', 'One-Arm_Medicine_Ball_Slam', 'One-Arm_Open_Palm_Kettlebell_Clean', //
    'One-Arm_Overhead_Kettlebell_Squats', 'One-Arm_Side_Deadlift', 'One-Arm_Side_Laterals', //
    'One_Arm_Against_Wall', 'One_Arm_Chin-Up', 'One_Arm_Dumbbell_Bench_Press', //
    'One_Arm_Dumbbell_Preacher_Curl', 'One_Arm_Floor_Press', 'One_Arm_Lat_Pulldown', //
    'One_Arm_Pronated_Dumbbell_Triceps_Extension', 'One_Arm_Supinated_Dumbbell_Triceps_Extension', //
    'One_Handed_Hang', 'Overhead_Lat', 'Overhead_Triceps', 'Plate_Pinch', //
    'Seated_Bent-Over_One-Arm_Dumbbell_Triceps_Extension', 'Seated_One-Arm_Dumbbell_Palms-Down_Wrist_Curl', //
    'Seated_One-Arm_Dumbbell_Palms-Up_Wrist_Curl', 'Seated_One-arm_Cable_Pulley_Rows', 'Shotgun_Row', //
    'Shoulder_Stretch', 'Side_Wrist_Pull', 'Single-Arm_Linear_Jammer', 'Single-Arm_Push-Up', //
    'Smith_Machine_One-Arm_Upright_Row', 'Standing_Bent-Over_One-Arm_Dumbbell_Triceps_Extension', //
    'Standing_Concentration_Curl', 'Standing_Low-Pulley_Deltoid_Raise', //
    'Standing_Low-Pulley_One-Arm_Triceps_Extension', 'Standing_One-Arm_Cable_Curl', //
    'Standing_One-Arm_Dumbbell_Curl_Over_Incline_Bench', 'Standing_One-Arm_Dumbbell_Triceps_Extension', //
    'Standing_Palm-In_One-Arm_Dumbbell_Press', 'Supine_One-Arm_Overhead_Throw', 'Tricep_Side_Stretch', //
    'Triceps_Stretch', //
  ]),
  (SideMode.oneAtATime, Limb.trunk, [
    'Banded_Lateral_Walk', 'Cable_Judo_Flip', 'Cable_Russian_Twists', 'Carioca_Quick_Step', //
    'Chair_Lower_Back_Stretch', 'Decline_Oblique_Crunch', 'Human_Flag', 'Isometric_Neck_Exercise_-_Sides', //
    'Jefferson_Squats', 'Oblique_Crunches', 'Oblique_Crunches_-_On_The_Floor', //
    'One-Arm_High-Pulley_Cable_Side_Bends', 'Open_Book_Stretch', 'Pallof_Press', //
    'Pallof_Press_With_Rotation', 'Seated_Overhead_Stretch', 'Side-Lying_Floor_Stretch', 'Side_Bridge', //
    'Side_Jackknife', 'Side_Neck_Stretch', 'Sledgehammer_Swings', 'Standing_Cable_Lift', //
    'Standing_Cable_Wood_Chop', 'Standing_Lateral_Stretch', 'Thread_the_Needle', 'Weighted_Ball_Side_Bend', //
  ]),
  (SideMode.alternating, Limb.legs, [
    'Alternate_Leg_Diagonal_Bound', 'Barbell_Lunge', 'Barbell_Side_Split_Squat', 'Barbell_Step_Ups', //
    'Barbell_Walking_Lunge', 'Bench_Sprint', 'Bodyweight_Walking_Lunge', 'Crossover_Reverse_Lunge', //
    'Dumbbell_Lunges', 'Dumbbell_Rear_Lunge', 'Dumbbell_Step_Ups', 'Fast_Skipping', 'Flutter_Kicks', //
    'High_Knees', 'Iron_Crosses_stretch', 'Lateral_Bound', 'Linear_Acceleration_Wall_Drill', //
    'Lunge_Pass_Through', 'Lunge_Sprint', 'Mountain_Climbers', 'Scissor_Kick', 'Scissors_Jump', //
    'Side_Lunge_Stretch', 'Side_to_Side_Box_Shuffle', 'Skating', 'Split_Squats', 'Stride_Jump_Crossover', //
  ]),
  (SideMode.alternating, Limb.arms, [
    'Alternate_Hammer_Curl', 'Alternate_Incline_Dumbbell_Curl', 'Alternating_Cable_Shoulder_Press', //
    'Alternating_Floor_Press', 'Alternating_Hang_Clean', 'Alternating_Kettlebell_Press', //
    'Alternating_Kettlebell_Row', 'Alternating_Renegade_Row', 'Archer_Pull-Up', 'Archer_Push-Up', //
    'Cross_Body_Hammer_Curl', 'Double_Kettlebell_Alternating_Hang_Clean', 'Dumbbell_Alternate_Bicep_Curl', //
    'Front_Dumbbell_Raise', 'Kettlebell_Seesaw_Press', 'Plank_Arm_Lift', 'Plank_Shoulder_Tap', //
    'See-Saw_Press_Alternating_Side_Press', 'Side_To_Side_Chins', 'Single-Arm_Cable_Crossover', //
    'Standing_Alternating_Dumbbell_Press', //
  ]),
  (SideMode.alternating, Limb.trunk, [
    'Air_Bike', 'Alternate_Heel_Touchers', 'Barbell_Side_Bend', 'Bear_Crawl', 'Bird_Dog', //
    'Bosu_Ball_Cable_Crunch_With_Side_Bends', 'Car_Drivers', 'Cross-Body_Crunch', 'Dead_Bug', //
    'Isometric_Wipers', 'Kettlebell_Figure_8', 'Kettlebell_Halo', 'Kettlebell_Pass_Between_The_Legs', //
    'Kettlebell_Pirate_Ships', 'Kneeling_Cable_Crunch_With_Alternating_Oblique_Twists', 'Landmine_180s', //
    'Middle_Back_Stretch', 'Plate_Twist', 'Plyo_Kettlebell_Pushups', 'Push_Up_to_Side_Plank', //
    'Russian_Twist', 'Seated_Barbell_Twist', 'Spell_Caster', 'Spider_Crawl', 'Spinal_Stretch', //
    'Supine_Spinal_Twist', 'Torso_Rotation', 'Wind_Sprints', //
  ]),
];

/// Drawn with the left side at work; the others show the right one.
const _drawnLeft = {
  'Band_Hip_Adductions', 'Chair_Leg_Extended_Stretch', 'Curtsy_Squat', 'Dumbbell_Lying_Supination', //
  'Dumbbell_Seated_One-Leg_Calf_Raise', 'Dumbbell_Side_Bend', 'Elevated_Back_Lunge', 'External_Rotation', //
  'Front_Cable_Raise', 'Intermediate_Groin_Stretch', 'Knee_Across_The_Body', 'Kneeling_Hip_Flexor', //
  'Landmine_Lateral_Raise', 'On_Your_Side_Quad_Stretch', 'One-Arm_Dumbbell_Row', //
  'One-Arm_Incline_Lateral_Raise', 'Quad_Stretch', 'Side_Jackknife', 'Side_Lying_Groin_Stretch', //
  'Single-Leg_Stride_Jump', 'Single_Leg_Glute_Bridge', 'Standing_Low-Pulley_Deltoid_Raise', //
  'Step-up_with_Knee_Raise', //
};

/// Drawings that look the same for both sides, or where the side at work
/// can't be told: they are not mirrored.
const _drawnEitherWay = {
  'Adductor', 'Anterior_Tibialis-SMR', 'Banded_Lateral_Walk', 'Cable_Judo_Flip', 'Cable_Russian_Twists', //
  'Carioca_Quick_Step', 'Chair_Lower_Back_Stretch', 'Dancers_Stretch', 'Decline_Oblique_Crunch', //
  'Elbow_to_Knee', 'Human_Flag', 'Isometric_Neck_Exercise_-_Sides', 'Jefferson_Squats', 'Jerk_Balance', //
  'Lying_Bent_Leg_Groin', 'Moving_Claw_Series', 'Oblique_Crunches', 'Oblique_Crunches_-_On_The_Floor', //
  'Open_Book_Stretch', 'Pallof_Press', 'Pallof_Press_With_Rotation', 'Seated_Hamstring_and_Calf_Stretch', //
  'Seated_One-arm_Cable_Pulley_Rows', 'Seated_Overhead_Stretch', 'Shoulder_Stretch', //
  'Side-Lying_Floor_Stretch', 'Side_Neck_Stretch', 'Side_Wrist_Pull', 'Sledgehammer_Swings', //
  'Standing_Cable_Lift', 'Standing_Cable_Wood_Chop', 'Standing_Lateral_Stretch', //
  'Standing_Low-Pulley_One-Arm_Triceps_Extension', 'Thread_the_Needle', 'Weighted_Ball_Side_Bend', //
};
