/// How an exercise moves. Two with the same movement and similar muscles can
/// take each other's place.
enum Movement {
  /// Bench and chest presses, push-ups.
  chestPress,
  fly,
  dip,
  /// Pullovers and straight-arm pulldowns.
  pullover,
  /// Pull-ups and lat pulldowns.
  pullUp,
  row,
  shrug,
  overheadPress,
  lateralRaise,
  frontRaise,
  /// Reverse flyes and face pulls.
  rearFly,
  uprightRow,
  shoulderRotation,
  curl,
  /// Presses with a close or reverse grip.
  tricepsPress,
  tricepsExtension,
  /// Wrists, forearms and grip.
  wrist,
  squat,
  legPress,
  lunge,
  legExtension,
  legCurl,
  deadlift,
  /// Straight-leg deadlifts, good mornings, swings.
  hinge,
  hipThrust,
  /// Leg kicked back or lifted for the glutes.
  kickback,
  abduction,
  adduction,
  calfRaise,
  backExtension,
  crunch,
  legRaise,
  rollout,
  /// Planks and other holds for the abs.
  plank,
  /// Twists, side bends and side planks.
  side,
  /// Bodyweight holds: front lever, handstand.
  static,
  neck,
  /// Cleans, snatches and jerks, with thrusters and get-ups.
  olympic,
  jump,
  throws,
  /// Carries, sleds and strongman events.
  carry,

  /// These two go by the category of the exercise and are not in [movements].
  stretching,
  cardio,
}

/// The movement of the exercises of the catalog, by id: first the [common]
/// ones, found in most gyms and routines, then the others. A few with a
/// movement of their own are missing.
const movements = <Movement, ({Set<String> common, Set<String> others})>{
  Movement.chestPress: (
    common: {
      'Band_Chest_Press', 'Barbell_Bench_Press_-_Medium_Grip', 'Barbell_Incline_Bench_Press_-_Medium_Grip', //
      'Cable_Chest_Press', 'Decline_Barbell_Bench_Press', 'Decline_Dumbbell_Bench_Press', 'Decline_Push-Up', //
      'Dumbbell_Bench_Press', 'Dumbbell_Floor_Press', 'Floor_Press', 'Incline_Dumbbell_Press', //
      'Incline_Push-Up', 'Leverage_Chest_Press', 'Leverage_Incline_Chest_Press', 'Machine_Bench_Press', //
      'Pushups', 'Smith_Machine_Bench_Press', 'Smith_Machine_Incline_Bench_Press', //
    },
    others: {
      'Alternating_Floor_Press', 'Archer_Push-Up', 'Barbell_Guillotine_Bench_Press', //
      'Bench_Press_-_Powerlifting', 'Bench_Press_-_With_Bands', 'Bench_Press_with_Chains', 'Board_Press', //
      'Chain_Press', 'Clock_Push-Up', 'Decline_Smith_Press', 'Drop_Push', //
      'Dumbbell_Bench_Press_with_Neutral_Grip', 'Extended_Range_One-Arm_Kettlebell_Floor_Press', //
      'Floor_Press_with_Chains', 'Hammer_Grip_Incline_DB_Bench_Press', 'Incline_Cable_Chest_Press', //
      'Incline_Dumbbell_Bench_With_Palms_Facing_In', 'Incline_Push-Up_Depth_Jump', 'Incline_Push-Up_Medium', //
      'Incline_Push-Up_Reverse_Grip', 'Incline_Push-Up_Wide', 'Isometric_Chest_Squeezes', //
      'Isometric_Wipers', 'Leg-Over_Floor_Press', 'Leverage_Decline_Chest_Press', 'Neck_Press', //
      'One-Arm_Kettlebell_Floor_Press', 'One_Arm_Dumbbell_Bench_Press', 'One_Arm_Floor_Press', //
      'Pin_Presses', 'Plyo_Kettlebell_Pushups', 'Plyo_Push-up', 'Push-Up_Wide', //
      'Push-Ups_With_Feet_Elevated', 'Push-Ups_With_Feet_On_An_Exercise_Ball', 'Push_Up_to_Side_Plank', //
      'Pushups_Close_and_Wide_Hand_Positions', 'Reverse_Band_Bench_Press', 'Single-Arm_Push-Up', //
      'Smith_Machine_Decline_Press', 'Standing_Cable_Chest_Press', 'Suspended_Push-Up', 'Svend_Press', //
      'Wide-Grip_Barbell_Bench_Press', 'Wide-Grip_Decline_Barbell_Bench_Press', //
    },
  ),
  Movement.fly: (
    common: {
      'Butterfly', 'Cable_Crossover', 'Cross_Over_-_With_Bands', 'Dumbbell_Flyes', 'Flat_Bench_Cable_Flyes', //
      'Incline_Cable_Flye', 'Incline_Dumbbell_Flyes', 'Low_Cable_Crossover', //
    },
    others: {
      'Around_The_Worlds', 'Bodyweight_Flyes', 'Cable_Iron_Cross', 'Decline_Dumbbell_Flyes', //
      'Incline_Dumbbell_Flyes_-_With_A_Twist', 'One-Arm_Flat_Bench_Dumbbell_Flye', //
      'Single-Arm_Cable_Crossover', //
    },
  ),
  Movement.dip: (
    common: {
      'Bench_Dips', 'Dip_Machine', 'Dips_-_Chest_Version', 'Dips_-_Triceps_Version', 'Parallel_Bar_Dip', //
    },
    others: {
      'Ring_Dips', 'Weighted_Bench_Dip', //
    },
  ),
  Movement.pullover: (
    common: {
      'Bent-Arm_Dumbbell_Pullover', 'Rope_Straight-Arm_Pulldown', 'Straight-Arm_Dumbbell_Pullover', //
      'Straight-Arm_Pulldown', //
    },
    others: {
      'Bent-Arm_Barbell_Pullover', 'Cable_Incline_Pushdown', 'Front_Raise_And_Pullover', //
      'Wide-Grip_Decline_Barbell_Pullover', //
    },
  ),
  Movement.pullUp: (
    common: {
      'Band_Assisted_Pull-Up', 'Chin-Up', 'Close-Grip_Front_Lat_Pulldown', 'One_Arm_Lat_Pulldown', //
      'Pullups', 'Underhand_Cable_Pulldowns', 'V-Bar_Pulldown', 'Weighted_Pull_Ups', //
      'Wide-Grip_Lat_Pulldown', //
    },
    others: {
      'Archer_Pull-Up', 'Full_Range-Of-Motion_Lat_Pulldown', 'Gironda_Sternum_Chins', 'Kipping_Muscle_Up', //
      'London_Bridges', 'Mixed_Grip_Chin', 'Muscle_Up', 'One_Arm_Chin-Up', 'Rocky_Pull-Ups_Pulldowns', //
      'Rope_Climb', 'Scapular_Pull-Up', 'Side_To_Side_Chins', 'V-Bar_Pullup', //
      'Wide-Grip_Pulldown_Behind_The_Neck', 'Wide-Grip_Rear_Pull-Up', //
    },
  ),
  Movement.row: (
    common: {
      'Banded_Row', 'Bent_Over_Barbell_Row', 'Bent_Over_Two-Dumbbell_Row', 'Dumbbell_Incline_Row', //
      'Inverted_Row', 'Leverage_High_Row', 'Leverage_Iso_Row', 'Lying_T-Bar_Row', 'One-Arm_Dumbbell_Row', //
      'One-Arm_Kettlebell_Row', 'Pendlay_Row', 'Reverse_Grip_Bent-Over_Rows', 'Seated_Cable_Rows', //
      'Seated_One-arm_Cable_Pulley_Rows', 'Smith_Machine_Bent_Over_Row', 'Suspended_Row', //
      'T-Bar_Row_with_Handle', 'Two-Arm_Kettlebell_Row', //
    },
    others: {
      'Alternating_Kettlebell_Row', 'Alternating_Renegade_Row', 'Bent_Over_One-Arm_Long_Bar_Row', //
      'Bent_Over_Two-Arm_Long_Bar_Row', 'Bent_Over_Two-Dumbbell_Row_With_Palms_In', 'Bodyweight_Mid_Row', //
      'Elevated_Cable_Rows', 'Incline_Bench_Pull', 'Inverted_Row_with_Straps', 'Kneeling_High_Pulley_Row', //
      'Kneeling_Single-Arm_High_Pulley_Row', 'Lying_Cambered_Barbell_Row', 'One-Arm_Long_Bar_Row', //
      'Shotgun_Row', 'Sled_Row', 'Straight_Bar_Bench_Mid_Rows', //
    },
  ),
  Movement.shrug: (
    common: {
      'Barbell_Shrug', 'Cable_Shrugs', 'Dumbbell_Shrug', 'Leverage_Shrug', //
    },
    others: {
      'Barbell_Shrug_Behind_The_Back', 'Calf-Machine_Shoulder_Shrug', 'Clean_Shrug', 'Middle_Back_Shrug', //
      'Smith_Machine_Behind_the_Back_Shrug', 'Snatch_Shrug', //
    },
  ),
  Movement.overheadPress: (
    common: {
      'Arnold_Dumbbell_Press', 'Barbell_Shoulder_Press', 'Cable_Shoulder_Press', 'Dumbbell_Shoulder_Press', //
      'Leverage_Shoulder_Press', 'Machine_Shoulder_Military_Press', 'Pike_Push-Up', 'Push_Press', //
      'Seated_Barbell_Military_Press', 'Seated_Dumbbell_Press', 'Shoulder_Press_-_With_Bands', //
      'Smith_Machine_Overhead_Shoulder_Press', 'Standing_Dumbbell_Press', 'Standing_Military_Press', //
      'Two-Arm_Kettlebell_Military_Press', //
    },
    others: {
      'Alternating_Cable_Shoulder_Press', 'Alternating_Kettlebell_Press', 'Anti-Gravity_Press', //
      'Bradford_Rocky_Presses', 'Circus_Bell', 'Double_Kettlebell_Push_Press', //
      'Dumbbell_One-Arm_Shoulder_Press', 'Handstand_Push-Ups', 'Kettlebell_Arnold_Press', //
      'Kettlebell_Seated_Press', 'Kettlebell_Seesaw_Press', 'Landmine_Linear_Jammer', 'Log_Lift', //
      'One-Arm_Kettlebell_Military_Press_To_The_Side', 'One-Arm_Kettlebell_Para_Press', //
      'One-Arm_Kettlebell_Push_Press', 'Push_Press_-_Behind_the_Neck', 'Seated_Cable_Shoulder_Press', //
      'See-Saw_Press_Alternating_Side_Press', 'Single-Arm_Linear_Jammer', //
      'Standing_Alternating_Dumbbell_Press', 'Standing_Barbell_Press_Behind_Neck', //
      'Standing_Bradford_Press', 'Standing_Palm-In_One-Arm_Dumbbell_Press', //
      'Standing_Palms-In_Dumbbell_Press', //
    },
  ),
  Movement.lateralRaise: (
    common: {
      'Lateral_Raise_-_With_Bands', 'Machine_Lateral_Raise', 'One-Arm_Side_Laterals', //
      'Seated_Side_Lateral_Raise', 'Side_Lateral_Raise', 'Standing_Low-Pulley_Deltoid_Raise', //
    },
    others: {
      'Alternating_Deltoid_Raise', 'Cable_Seated_Lateral_Raise', 'Crucifix', 'Dumbbell_Scaption', //
      'Iron_Cross', 'Landmine_Lateral_Raise', 'Lying_One-Arm_Lateral_Raise', //
      'One-Arm_Incline_Lateral_Raise', 'Power_Partials', 'Side_Laterals_to_Front_Raise', //
    },
  ),
  Movement.frontRaise: (
    common: {
      'Front_Cable_Raise', 'Front_Dumbbell_Raise', 'Front_Plate_Raise', 'Front_Two-Dumbbell_Raise', //
    },
    others: {
      'Barbell_Incline_Shoulder_Raise', 'Car_Drivers', 'Dumbbell_Incline_Shoulder_Raise', //
      'Front_Incline_Dumbbell_Raise', 'Single_Dumbbell_Raise', 'Smith_Incline_Shoulder_Raise', //
      'Standing_Dumbbell_Straight-Arm_Front_Delt_Raise_Above_Head', //
      'Standing_Front_Barbell_Raise_Over_Head', 'Straight_Raises_on_Incline_Bench', //
    },
  ),
  Movement.rearFly: (
    common: {
      'Back_Flyes_-_With_Bands', 'Band_Pull_Apart', 'Banded_Face_Pull', 'Cable_Rear_Delt_Fly', 'Face_Pull', //
      'Reverse_Flyes', 'Reverse_Machine_Flyes', 'Seated_Bent-Over_Rear_Delt_Raise', //
    },
    others: {
      'Banded_Overhead_Pull_Apart', 'Barbell_Rear_Delt_Row', //
      'Bent_Over_Dumbbell_Rear_Delt_Raise_With_Head_On_Bench', 'Bent_Over_Low-Pulley_Side_Lateral', //
      'Cable_Rope_Rear-Delt_Rows', 'Dumbbell_Lying_One-Arm_Rear_Lateral_Raise', //
      'Dumbbell_Lying_Rear_Lateral_Raise', 'Low_Pulley_Row_To_Neck', 'Lying_Rear_Delt_Raise', //
      'Prone_Y-W_Raise', 'Reverse_Flyes_With_External_Rotation', 'Sled_Reverse_Flye', //
    },
  ),
  Movement.uprightRow: (
    common: {
      'Smith_Machine_Upright_Row', 'Standing_Dumbbell_Upright_Row', 'Upright_Barbell_Row', //
      'Upright_Cable_Row', 'Upright_Row_-_With_Bands', //
    },
    others: {
      'Dumbbell_One-Arm_Upright_Row', 'Dumbbell_Raise', 'Kettlebell_Sumo_High_Pull', //
      'Smith_Machine_One-Arm_Upright_Row', //
    },
  ),
  Movement.shoulderRotation: (
    common: {
      'Cable_Internal_Rotation', 'External_Rotation', 'External_Rotation_with_Band', //
      'External_Rotation_with_Cable', 'Internal_Rotation_with_Band', //
    },
    others: {
      'Cuban_Press', 'Kettlebell_Halo', 'Kettlebell_Halo_With_Overhead_Extension', //
    },
  ),
  Movement.curl: (
    common: {
      'Alternate_Hammer_Curl', 'Band_Biceps_Curl', 'Band_Hammer_Curl', 'Barbell_Curl', //
      'Cable_Hammer_Curls_-_Rope_Attachment', 'Cable_Preacher_Curl', 'Concentration_Curls', //
      'Dumbbell_Alternate_Bicep_Curl', 'Dumbbell_Bicep_Curl', 'EZ-Bar_Curl', 'Hammer_Curls', //
      'Incline_Dumbbell_Curl', 'Machine_Bicep_Curl', 'Machine_Preacher_Curls', //
      'One_Arm_Dumbbell_Preacher_Curl', 'Preacher_Curl', 'Reverse_Barbell_Curl', 'Seated_Dumbbell_Curl', //
      'Spider_Curl', 'Standing_Biceps_Cable_Curl', //
    },
    others: {
      'Alternate_Incline_Dumbbell_Curl', 'Barbell_Curls_Lying_Against_An_Incline', //
      'Close-Grip_EZ-Bar_Curl_with_Band', 'Close-Grip_EZ_Bar_Curl', 'Close-Grip_Standing_Barbell_Curl', //
      'Cross_Body_Hammer_Curl', 'Drag_Curl', 'Dumbbell_Prone_Incline_Curl', 'Flexor_Incline_Dumbbell_Curls', //
      'High_Cable_Curls', 'Incline_Hammer_Curls', 'Incline_Inner_Biceps_Curl', 'Lying_Cable_Curl', //
      'Lying_Close-Grip_Bar_Curl_On_High_Pulley', 'Lying_High_Bench_Barbell_Curl', //
      'Lying_Supine_Dumbbell_Curl', 'Overhead_Cable_Curl', 'Preacher_Hammer_Dumbbell_Curl', //
      'Reverse_Barbell_Preacher_Curls', 'Reverse_Cable_Curl', 'Reverse_Plate_Curls', //
      'Seated_Close-Grip_Concentration_Barbell_Curl', 'Seated_Dumbbell_Inner_Biceps_Curl', //
      'Standing_Concentration_Curl', 'Standing_Dumbbell_Reverse_Curl', 'Standing_Inner-Biceps_Curl', //
      'Standing_One-Arm_Cable_Curl', 'Standing_One-Arm_Dumbbell_Curl_Over_Incline_Bench', //
      'Two-Arm_Dumbbell_Preacher_Curl', 'Wide-Grip_Standing_Barbell_Curl', 'Zottman_Curl', //
      'Zottman_Preacher_Curl', //
    },
  ),
  Movement.tricepsPress: (
    common: {
      'Close-Grip_Barbell_Bench_Press', 'Close-Grip_Dumbbell_Press', 'Push-Ups_-_Close_Triceps_Position', //
      'Smith_Machine_Close-Grip_Bench_Press', //
    },
    others: {
      'Close-Grip_EZ-Bar_Press', 'Close-Grip_Push-Up_off_of_a_Dumbbell', 'Incline_Push-Up_Close-Grip', //
      'JM_Press', 'Reverse_Triceps_Bench_Press', //
    },
  ),
  Movement.tricepsExtension: (
    common: {
      'Band_Skull_Crusher', 'Cable_Rope_Overhead_Triceps_Extension', 'EZ-Bar_Skullcrusher', //
      'Kettlebell_Overhead_Triceps_Extension', 'Lying_Dumbbell_Tricep_Extension', 'Lying_Triceps_Press', //
      'Machine_Triceps_Extension', 'Seated_Triceps_Press', 'Speed_Band_Overhead_Triceps', //
      'Standing_Dumbbell_Triceps_Extension', 'Tricep_Dumbbell_Kickback', //
      'Triceps_Overhead_Extension_with_Rope', 'Triceps_Pushdown', 'Triceps_Pushdown_-_Rope_Attachment', //
      'Triceps_Pushdown_-_V-Bar_Attachment', //
    },
    others: {
      'Body-Up', 'Body_Tricep_Press', 'Cable_Incline_Triceps_Extension', 'Cable_Lying_Triceps_Extension', //
      'Cable_One_Arm_Tricep_Extension', 'Chain_Handle_Extension', //
      'Decline_Close-Grip_Bench_To_Skull_Crusher', 'Decline_Dumbbell_Triceps_Extension', //
      'Decline_EZ_Bar_Triceps_Extension', 'Dumbbell_One-Arm_Triceps_Extension', //
      'Dumbbell_Tricep_Extension_-Pronated_Grip', 'Incline_Barbell_Triceps_Extension', //
      'Kneeling_Cable_Triceps_Extension', 'Low_Cable_Triceps_Extension', //
      'Lying_Close-Grip_Barbell_Triceps_Extension_Behind_The_Head', //
      'Lying_Close-Grip_Barbell_Triceps_Press_To_Chin', 'One_Arm_Pronated_Dumbbell_Triceps_Extension', //
      'One_Arm_Supinated_Dumbbell_Triceps_Extension', 'Reverse_Grip_Triceps_Pushdown', //
      'Seated_Bent-Over_One-Arm_Dumbbell_Triceps_Extension', //
      'Seated_Bent-Over_Two-Arm_Dumbbell_Triceps_Extension', 'Sled_Overhead_Triceps_Extension', //
      'Standing_Bent-Over_One-Arm_Dumbbell_Triceps_Extension', //
      'Standing_Bent-Over_Two-Arm_Dumbbell_Triceps_Extension', //
      'Standing_Low-Pulley_One-Arm_Triceps_Extension', 'Standing_One-Arm_Dumbbell_Triceps_Extension', //
      'Standing_Overhead_Barbell_Triceps_Extension', 'Standing_Towel_Triceps_Extension', 'Tate_Press', //
    },
  ),
  Movement.wrist: (
    common: {
      'Cable_Wrist_Curl', 'Palms-Down_Wrist_Curl_Over_A_Bench', 'Palms-Up_Barbell_Wrist_Curl_Over_A_Bench', //
      'Seated_Dumbbell_Palms-Down_Wrist_Curl', 'Seated_Dumbbell_Palms-Up_Wrist_Curl', 'Wrist_Roller', //
    },
    others: {
      'Dumbbell_Lying_Pronation', 'Dumbbell_Lying_Supination', 'Finger_Curls', //
      'Palms-Down_Dumbbell_Wrist_Curl_Over_A_Bench', 'Palms-Up_Dumbbell_Wrist_Curl_Over_A_Bench', //
      'Plate_Pinch', 'Seated_One-Arm_Dumbbell_Palms-Down_Wrist_Curl', //
      'Seated_One-Arm_Dumbbell_Palms-Up_Wrist_Curl', 'Seated_Palm-Up_Barbell_Wrist_Curl', //
      'Seated_Palms-Down_Barbell_Wrist_Curl', 'Seated_Two-Arm_Palms-Up_Low-Pulley_Wrist_Curl', //
      'Standing_Olympic_Plate_Hand_Squeeze', 'Standing_Palms-Up_Barbell_Behind_The_Back_Wrist_Curl', //
      'Wrist_Rotations_with_Straight_Bar', //
    },
  ),
  Movement.squat: (
    common: {
      'Barbell_Full_Squat', 'Barbell_Squat', 'Bodyweight_Squat', 'Box_Squat', 'Dumbbell_Squat', //
      'Front_Barbell_Squat', 'Goblet_Squat', 'Hack_Squat', 'Lying_Machine_Squat', 'Plie_Dumbbell_Squat', //
      'Smith_Machine_Squat', 'Squats_-_With_Bands', //
    },
    others: {
      'Barbell_Hack_Squat', 'Barbell_Squat_To_A_Bench', 'Box_Squat_with_Bands', 'Box_Squat_with_Chains', //
      'Chair_Squat', 'Curtsy_Squat', 'Dumbbell_Squat_To_A_Bench', 'Frankenstein_Squat', //
      'Front_Barbell_Squat_To_A_Bench', 'Front_Squat_Clean_Grip', 'Front_Squats_With_Two_Kettlebells', //
      'Jefferson_Squats', 'Kettlebell_Pistol_Squat', 'Kneeling_Squat', 'Narrow_Stance_Hack_Squats', //
      'Narrow_Stance_Squats', 'Olympic_Squat', 'One-Arm_Overhead_Kettlebell_Squats', //
      'One_Leg_Barbell_Squat', 'Overhead_Squat', 'Pistol_Squat', 'Reverse_Band_Box_Squat', //
      'Reverse_Band_Power_Squat', 'Single-Leg_High_Box_Squat', 'Smith_Machine_Pistol_Squat', //
      'Speed_Box_Squat', 'Speed_Squats', 'Squat_with_Bands', 'Squat_with_Chains', 'Squat_with_Plate_Movers', //
      'Weighted_Sissy_Squat', 'Weighted_Squat', 'Wide_Stance_Barbell_Squat', 'Zercher_Squats', //
    },
  ),
  Movement.legPress: (
    common: {
      'Leg_Press', 'Narrow_Stance_Leg_Press', 'Smith_Machine_Leg_Press', //
    },
    others: {},
  ),
  Movement.lunge: (
    common: {
      'Barbell_Lunge', 'Barbell_Step_Ups', 'Barbell_Walking_Lunge', 'Bodyweight_Split_Squat', //
      'Bodyweight_Walking_Lunge', 'Dumbbell_Lunges', 'Dumbbell_Rear_Lunge', 'Dumbbell_Step_Ups', //
      'Smith_Single-Leg_Split_Squat', 'Split_Squat_with_Dumbbells', //
    },
    others: {
      'Barbell_Side_Split_Squat', 'Elevated_Back_Lunge', 'Lunge_Pass_Through', 'Lunge_Sprint', //
      'Step-up_with_Knee_Raise', 'Suspended_Split_Squat', //
    },
  ),
  Movement.legExtension: (
    common: {
      'Leg_Extensions', 'Single-Leg_Leg_Extension', //
    },
    others: {},
  ),
  Movement.legCurl: (
    common: {
      'Ball_Leg_Curl', 'Glute_Ham_Raise', 'Lying_Leg_Curls', 'Seated_Band_Hamstring_Curl', //
      'Seated_Leg_Curl', 'Standing_Leg_Curl', //
    },
    others: {
      'Floor_Glute-Ham_Raise', 'Natural_Glute_Ham_Raise', 'Platform_Hamstring_Slides', //
      'Prone_Manual_Hamstring', //
    },
  ),
  Movement.deadlift: (
    common: {
      'Barbell_Deadlift', 'Leverage_Deadlift', 'Rack_Pulls', 'Sumo_Deadlift', 'Trap_Bar_Deadlift', //
    },
    others: {
      'Axle_Deadlift', 'Cable_Deadlifts', 'Car_Deadlift', 'Clean_Deadlift', 'Deadlift_with_Bands', //
      'Deadlift_with_Chains', 'Deficit_Deadlift', 'One-Arm_Side_Deadlift', 'Rack_Pull_with_Bands', //
      'Reverse_Band_Deadlift', 'Reverse_Band_Sumo_Deadlift', 'Rickshaw_Deadlift', 'Snatch_Deadlift', //
      'Sumo_Deadlift_with_Bands', 'Sumo_Deadlift_with_Chains', //
    },
  ),
  Movement.hinge: (
    common: {
      'Band_Good_Morning', 'Good_Morning', 'Kettlebell_Swing', 'Pull_Through', 'Romanian_Deadlift', //
      'Single-Leg_Dumbbell_Deadlift', 'Smith_Machine_Stiff-Legged_Deadlift', //
      'Stiff-Legged_Barbell_Deadlift', 'Stiff-Legged_Dumbbell_Deadlift', //
    },
    others: {
      'Band_Good_Morning_Pull_Through', 'Good_Morning_off_Pins', 'Hanging_Bar_Good_Morning', //
      'Kettlebell_One-Legged_Deadlift', 'One-Arm_Kettlebell_Swings', 'Romanian_Deadlift_from_Deficit', //
      'Seated_Good_Mornings', 'Stiff_Leg_Barbell_Good_Morning', 'Wide_Stance_Stiff_Legs', //
    },
  ),
  Movement.hipThrust: (
    common: {
      'Barbell_Glute_Bridge', 'Barbell_Hip_Thrust', 'Butt_Lift_Bridge', 'Hip_Lift_with_Band', //
      'Physioball_Hip_Bridge', 'Single_Leg_Glute_Bridge', //
    },
    others: {},
  ),
  Movement.kickback: (
    common: {
      'Glute_Kickback', 'Hip_Extension_with_Bands', 'Leg_Lift', 'One-Legged_Cable_Kickback', //
    },
    others: {
      'Downward_Facing_Balance', 'Flutter_Kicks', //
    },
  ),
  Movement.abduction: (
    common: {
      'Banded_Lateral_Walk', 'Monster_Walk', 'Thigh_Abductor', //
    },
    others: {},
  ),
  Movement.adduction: (
    common: {
      'Band_Hip_Adductions', 'Cable_Hip_Adduction', 'Thigh_Adductor', //
    },
    others: {},
  ),
  Movement.calfRaise: (
    common: {
      'Barbell_Seated_Calf_Raise', 'Bodyweight_Standing_Calf_Raise', 'Calf_Press_On_The_Leg_Press_Machine', //
      'Calf_Raises_-_With_Bands', 'Seated_Calf_Raise', 'Smith_Machine_Calf_Raise', //
      'Standing_Barbell_Calf_Raise', 'Standing_Calf_Raises', 'Standing_Dumbbell_Calf_Raise', //
    },
    others: {
      'Calf_Press', 'Calf_Raise_On_A_Dumbbell', 'Donkey_Calf_Raises', 'Dumbbell_Seated_One-Leg_Calf_Raise', //
      'Rocking_Standing_Calf_Raise', 'Smith_Machine_Reverse_Calf_Raises', //
    },
  ),
  Movement.backExtension: (
    common: {
      'Bird_Dog', 'Hyperextensions_Back_Extensions', 'Reverse_Hyperextension', //
      'Weighted_Ball_Hyperextension', //
    },
    others: {
      'Hyperextensions_With_No_Hyperextension_Bench', //
    },
  ),
  Movement.crunch: (
    common: {
      'Ab_Crunch_Machine', 'Air_Bike', 'Cable_Crunch', 'Cross-Body_Crunch', 'Crunches', 'Decline_Crunch', //
      'Exercise_Ball_Crunch', 'Sit-Up', 'Weighted_Crunches', //
    },
    others: {
      '3_4_Sit-Up', 'Cable_Seated_Crunch', 'Cocoons', 'Crunch_-_Hands_Overhead', //
      'Crunch_-_Legs_On_Exercise_Ball', 'Elbow_to_Knee', 'Frog_Sit-Ups', 'Gorilla_Chin_Crunch', //
      'Jackknife_Sit-Up', 'Janda_Sit-Up', 'McGill_Curl-Up', 'Otis-Up', 'Press_Sit-Up', 'Rope_Crunch', //
      'Standing_Rope_Crunch', 'Tuck_Crunch', 'Weighted_Sit-Ups_-_With_Bands', //
    },
  ),
  Movement.legRaise: (
    common: {
      'Bent-Knee_Hip_Raise', 'Flat_Bench_Lying_Leg_Raise', 'Hanging_Leg_Raise', //
      'Knee_Hip_Raise_On_Parallel_Bars', 'Reverse_Crunch', //
    },
    others: {
      'Bottoms_Up', 'Butt-Ups', 'Cable_Reverse_Crunch', 'Decline_Reverse_Crunch', 'Exercise_Ball_Pull-In', //
      'Flat_Bench_Leg_Pull-In', 'Hanging_Pike', 'Leg_Pull-In', 'Seated_Flat_Bench_Leg_Pull-In', //
      'Seated_Leg_Tucks', 'Smith_Machine_Hip_Raise', 'Suspended_Reverse_Crunch', 'Wind_Sprints', //
    },
  ),
  Movement.rollout: (
    common: {
      'Ab_Roller', 'Barbell_Ab_Rollout_-_On_Knees', //
    },
    others: {
      'Barbell_Ab_Rollout', 'Barbell_Rollout_from_Bench', 'Suspended_Fallout', //
    },
  ),
  Movement.plank: (
    common: {
      'Dead_Bug', 'Plank', 'Plank_Shoulder_Tap', //
    },
    others: {
      'L-Sit', 'Plank_Arm_Lift', 'Spider_Crawl', 'V-Sit', //
    },
  ),
  Movement.side: (
    common: {
      'Alternate_Heel_Touchers', 'Cable_Russian_Twists', 'Dumbbell_Side_Bend', 'Oblique_Crunches', //
      'Pallof_Press', 'Russian_Twist', 'Side_Bridge', 'Standing_Cable_Wood_Chop', //
    },
    others: {
      'Advanced_Kettlebell_Windmill', 'Barbell_Side_Bend', 'Bent_Press', //
      'Bosu_Ball_Cable_Crunch_With_Side_Bends', 'Cable_Judo_Flip', 'Decline_Oblique_Crunch', //
      'Double_Kettlebell_Windmill', 'Kettlebell_Figure_8', 'Kettlebell_Pass_Between_The_Legs', //
      'Kettlebell_Windmill', 'Kneeling_Cable_Crunch_With_Alternating_Oblique_Twists', 'Landmine_180s', //
      'Oblique_Crunches_-_On_The_Floor', 'One-Arm_High-Pulley_Cable_Side_Bends', //
      'Pallof_Press_With_Rotation', 'Plate_Twist', 'Seated_Barbell_Twist', 'Side_Jackknife', 'Spell_Caster', //
      'Standing_Cable_Lift', 'Weighted_Ball_Side_Bend', //
    },
  ),
  Movement.static: (
    common: {},
    others: {
      'Front_Lever', 'Full_Planche', 'Handstand', 'Human_Flag', 'Skin_the_Cat', //
    },
  ),
  Movement.neck: (
    common: {},
    others: {
      'Isometric_Neck_Exercise_-_Front_And_Back', 'Isometric_Neck_Exercise_-_Sides', //
      'Lying_Face_Down_Plate_Neck_Resistance', 'Lying_Face_Up_Plate_Neck_Resistance', //
      'Seated_Head_Harness_Neck_Resistance', //
    },
  ),
  Movement.olympic: (
    common: {
      'Barbell_Thruster', 'Clean_and_Jerk', 'Clean_and_Press', 'Dumbbell_Clean', 'Hang_Clean', //
      'Kettlebell_Thruster', 'One-Arm_Kettlebell_Clean', 'One-Arm_Kettlebell_Snatch', 'Power_Clean', //
      'Snatch', //
    },
    others: {
      'Alternating_Hang_Clean', 'Bottoms-Up_Clean_From_The_Hang_Position', 'Clean', 'Clean_Pull', //
      'Clean_from_Blocks', 'Double_Kettlebell_Alternating_Hang_Clean', 'Double_Kettlebell_Jerk', //
      'Double_Kettlebell_Snatch', 'Hang_Clean_-_Below_the_Knees', 'Hang_Snatch', //
      'Hang_Snatch_-_Below_Knees', 'Heaving_Snatch_Balance', 'Jerk_Balance', 'Jerk_Dip_Squat', //
      'Kettlebell_Dead_Clean', 'Kettlebell_Hang_Clean', 'Kettlebell_Turkish_Get-Up_Lunge_style', //
      'Kettlebell_Turkish_Get-Up_Squat_style', 'Muscle_Snatch', 'One-Arm_Kettlebell_Clean_and_Jerk', //
      'One-Arm_Kettlebell_Jerk', 'One-Arm_Kettlebell_Split_Jerk', 'One-Arm_Kettlebell_Split_Snatch', //
      'One-Arm_Open_Palm_Kettlebell_Clean', 'Open_Palm_Kettlebell_Clean', 'Power_Clean_from_Blocks', //
      'Power_Jerk', 'Power_Snatch', 'Power_Snatch_from_Blocks', 'Rack_Delivery', //
      'Smith_Machine_Hang_Power_Clean', 'Snatch_Balance', 'Snatch_Pull', 'Snatch_from_Blocks', //
      'Split_Clean', 'Split_Jerk', 'Split_Snatch', 'Squat_Jerk', 'Two-Arm_Kettlebell_Clean', //
      'Two-Arm_Kettlebell_Jerk', //
    },
  ),
  Movement.jump: (
    common: {
      'Freehand_Jump_Squat', 'Front_Box_Jump', 'Mountain_Climbers', 'Split_Jump', 'Standing_Long_Jump', //
      'Star_Jump', //
    },
    others: {
      'Alternate_Leg_Diagonal_Bound', 'Bench_Jump', 'Bench_Sprint', 'Box_Jump_Multiple_Response', //
      'Box_Skip', 'Carioca_Quick_Step', 'Depth_Jump_Leap', 'Double_Leg_Butt_Kick', //
      'Dumbbell_Seated_Box_Jump', 'Fast_Skipping', 'Frog_Hops', 'Front_Cone_Hops_or_hurdle_hops', //
      'Hurdle_Hops', 'Knee_Tuck_Jump', 'Kneeling_Arm_Drill', 'Kneeling_Jump_Squat', 'Lateral_Bound', //
      'Lateral_Box_Jump', 'Lateral_Cone_Hops', 'Linear_3-Part_Start_Technique', //
      'Linear_Acceleration_Wall_Drill', 'Linear_Depth_Jump', 'Moving_Claw_Series', 'Quick_Leap', //
      'Rocket_Jump', 'Scissors_Jump', 'Side_Hop-Sprint', 'Side_Standing_Long_Jump', //
      'Side_to_Side_Box_Shuffle', 'Single-Cone_Sprint_Drill', 'Single-Leg_Hop_Progression', //
      'Single-Leg_Lateral_Hop', 'Single-Leg_Stride_Jump', 'Single_Leg_Butt_Kick', 'Single_Leg_Push-off', //
      'Split_Squats', 'Stride_Jump_Crossover', 'Vertical_Swing', 'Weighted_Jump_Squat', //
    },
  ),
  Movement.throws: (
    common: {
      'Medicine_Ball_Chest_Pass', 'One-Arm_Medicine_Ball_Slam', 'Overhead_Slam', //
    },
    others: {
      'Backward_Medicine_Ball_Throw', 'Catch_and_Overhead_Throw', 'Chest_Push_from_3_point_stance', //
      'Chest_Push_multiple_response', 'Chest_Push_single_response', 'Chest_Push_with_Run_Release', //
      'Heavy_Bag_Thrust', 'Medicine_Ball_Full_Twist', 'Medicine_Ball_Scoop_Throw', //
      'Return_Push_from_Stance', 'Sledgehammer_Swings', 'Standing_Two-Arm_Overhead_Throw', //
      'Supine_Chest_Throw', 'Supine_One-Arm_Overhead_Throw', 'Supine_Two-Arm_Overhead_Throw', //
    },
  ),
  Movement.carry: (
    common: {
      'Farmers_Walk', 'Sled_Push', //
    },
    others: {
      'Atlas_Stone_Trainer', 'Atlas_Stones', 'Backward_Drag', 'Bear_Crawl_Sled_Drags', 'Conans_Wheel', //
      'Forward_Drag_with_Press', 'Keg_Load', 'Power_Stairs', 'Rickshaw_Carry', 'Sandbag_Load', //
      'Sled_Drag_-_Harness', 'Sled_Overhead_Backward_Walk', 'Tire_Flip', 'Yoke_Walk', //
    },
  ),
};
