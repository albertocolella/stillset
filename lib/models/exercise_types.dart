import 'exercise.dart';

/// The types a catalog exercise has beside the one of its category, by id:
/// yoga, Pilates and the like are not in free-exercise-db. An exercise can be
/// in more than one.
const extraTypes = <ExerciseType, Set<String>>{
  // The lifts of a meet; their variants have the category.
  ExerciseType.powerlifting: {'Barbell_Bench_Press_-_Medium_Grip', 'Barbell_Deadlift', 'Barbell_Squat'},
  ExerciseType.olympicLifting: {'Clean_and_Press', 'Power_Clean', 'Snatch_Pull', 'Squat_Jerk'},
  ExerciseType.calisthenics: {
    'Archer_Pull-Up', 'Archer_Push-Up', 'Band_Assisted_Pull-Up', 'Bench_Dips', 'Body-Up', //
    'Body_Tricep_Press', 'Bodyweight_Mid_Row', 'Bodyweight_Split_Squat', 'Bodyweight_Squat', //
    'Bodyweight_Walking_Lunge', 'Burpees', 'Chin-Up', 'Clock_Push-Up', 'Decline_Push-Up', //
    'Dips_-_Chest_Version', 'Dips_-_Triceps_Version', 'Front_Lever', 'Full_Planche', //
    'Gironda_Sternum_Chins', 'Gorilla_Chin_Crunch', 'Handstand', 'Handstand_Push-Ups', 'Hanging_Leg_Raise', //
    'Hanging_Pike', 'Human_Flag', 'Incline_Push-Up', 'Incline_Push-Up_Close-Grip', 'Incline_Push-Up_Medium', //
    'Incline_Push-Up_Reverse_Grip', 'Incline_Push-Up_Wide', 'Inverted_Row', 'Inverted_Row_with_Straps', //
    'Isometric_Wipers', 'Kipping_Muscle_Up', 'Knee_Hip_Raise_On_Parallel_Bars', 'L-Sit', 'Mixed_Grip_Chin', //
    'Muscle_Up', 'Natural_Glute_Ham_Raise', 'One_Arm_Chin-Up', 'Parallel_Bar_Dip', 'Pike_Push-Up', //
    'Pistol_Squat', 'Plank', 'Plank_Shoulder_Tap', 'Plyo_Push-up', 'Pullups', 'Push-Up_Wide', //
    'Push-Ups_-_Close_Triceps_Position', 'Push-Ups_With_Feet_Elevated', 'Push_Up_to_Side_Plank', 'Pushups', //
    'Pushups_Close_and_Wide_Hand_Positions', 'Ring_Dips', 'Scapular_Pull-Up', 'Side_Bridge', //
    'Side_To_Side_Chins', 'Single-Arm_Push-Up', 'Skin_the_Cat', 'Suspended_Push-Up', 'Suspended_Row', //
    'V-Bar_Pullup', 'V-Sit', 'Weighted_Pull_Ups', 'Wide-Grip_Rear_Pull-Up', 'Wind_Sprints', //
  },
  ExerciseType.functional: {
    'Alternating_Hang_Clean', 'Alternating_Renegade_Row', 'Assault_Runner', 'Atlas_Stone_Trainer', //
    'Atlas_Stones', 'Backward_Medicine_Ball_Throw', 'Barbell_Deadlift', 'Barbell_Thruster', //
    'Battling_Ropes', 'Bear_Crawl', 'Bear_Crawl_Sled_Drags', 'Bodyweight_Squat', 'Bodyweight_Walking_Lunge', //
    'Box_Jump_Multiple_Response', 'Burpees', 'Catch_and_Overhead_Throw', 'Chin-Up', 'Clean', //
    'Clean_and_Jerk', 'Clean_and_Press', 'Double_Kettlebell_Jerk', 'Double_Kettlebell_Push_Press', //
    'Double_Kettlebell_Snatch', 'Dumbbell_Clean', 'Fan_Bike', 'Farmers_Walk', 'Freehand_Jump_Squat', //
    'Front_Barbell_Squat', 'Front_Box_Jump', 'Front_Squat_Clean_Grip', 'Front_Squats_With_Two_Kettlebells', //
    'Goblet_Squat', 'Handstand', 'Handstand_Push-Ups', 'Hang_Clean', 'Hang_Snatch', 'High_Knees', //
    'Inchworm', 'Inverted_Row_with_Straps', 'Jumping_Jacks', 'Keg_Load', 'Kettlebell_Dead_Clean', //
    'Kettlebell_Figure_8', 'Kettlebell_Halo', 'Kettlebell_Hang_Clean', 'Kettlebell_One-Legged_Deadlift', //
    'Kettlebell_Pass_Between_The_Legs', 'Kettlebell_Pistol_Squat', 'Kettlebell_Sumo_High_Pull', //
    'Kettlebell_Swing', 'Kettlebell_Thruster', 'Kettlebell_Turkish_Get-Up_Lunge_style', //
    'Kettlebell_Turkish_Get-Up_Squat_style', 'Kettlebell_Windmill', 'Kipping_Muscle_Up', 'Knee_Tuck_Jump', //
    'Lateral_Box_Jump', 'Log_Lift', 'Medicine_Ball_Chest_Pass', 'Medicine_Ball_Scoop_Throw', //
    'Mountain_Climbers', 'Muscle_Up', 'One-Arm_Kettlebell_Clean', 'One-Arm_Kettlebell_Clean_and_Jerk', //
    'One-Arm_Kettlebell_Jerk', 'One-Arm_Kettlebell_Push_Press', 'One-Arm_Kettlebell_Snatch', //
    'One-Arm_Kettlebell_Swings', 'One-Arm_Medicine_Ball_Slam', 'One-Arm_Overhead_Kettlebell_Squats', //
    'Overhead_Slam', 'Overhead_Squat', 'Pistol_Squat', 'Plyo_Kettlebell_Pushups', 'Plyo_Push-up', //
    'Power_Clean', 'Power_Jerk', 'Power_Snatch', 'Prowler_Sprint', 'Pullups', 'Push_Press', 'Pushups', //
    'Rickshaw_Carry', 'Ring_Dips', 'Rope_Climb', 'Rope_Jumping', 'Rowing_Stationary', 'Rucking', //
    'Sandbag_Load', 'Shuttle_Runs', 'Sit-Up', 'Ski_Ergometer', 'Sled_Drag_-_Harness', 'Sled_Push', //
    'Sledgehammer_Swings', 'Snatch', 'Spider_Crawl', 'Split_Jerk', 'Split_Jump', 'Squat_Jerk', 'Star_Jump', //
    'Step-up_with_Knee_Raise', 'Sumo_Deadlift', 'Suspended_Push-Up', 'Suspended_Row', 'Tire_Flip', //
    'Two-Arm_Kettlebell_Clean', 'Two-Arm_Kettlebell_Jerk', 'Yoke_Walk', //
  },
  ExerciseType.yoga: {
    'Butt_Lift_Bridge', 'Butterfly_Stretch', 'Cat_Cow', 'Cat_Stretch', 'Childs_Pose', 'Cobra_Stretch', //
    'Dancers_Stretch', 'Deep_Squat_Stretch', 'Downward_Dog', 'Extended_Childs_Pose', 'Frog_Stretch', 'Half_Split_Stretch', //
    'Handstand', 'Happy_Baby', 'Hug_Knees_To_Chest', 'Kneeling_Hip_Flexor', 'One_Half_Locust', //
    'Pelvic_Tilt_Into_Bridge', 'Pigeon_Stretch', 'Plank', 'Seated_Floor_Hamstring_Stretch', 'Side_Bridge', //
    'Sphinx_Stretch', 'Standing_Lateral_Stretch', 'Standing_Toe_Touches', 'Superman', 'Supine_Spinal_Twist', //
    'The_Straddle', 'Thread_the_Needle', //
  },
  ExerciseType.pilates: {
    'Air_Bike', 'Bent-Knee_Hip_Raise', 'Bird_Dog', 'Butt_Lift_Bridge', 'Cat_Cow', 'Dead_Bug', //
    'Exercise_Ball_Pull-In', 'Glute_Kickback', 'Hip_Circles_prone', 'Jackknife_Sit-Up', 'Leg_Pull-In', //
    'Lower_Back_Curl', 'Pelvic_Tilt_Into_Bridge', 'Physioball_Hip_Bridge', 'Plank', 'Plank_Arm_Lift', //
    'Rear_Leg_Raises', 'Scissor_Kick', 'Side_Bridge', 'Side_Jackknife', 'Single_Leg_Glute_Bridge', //
    'Superman', 'Toe_Touchers', 'V-Sit', //
  },
  // Only those that cannot be done alone: a ball that can go against a wall
  // and a lift that is safer with a spotter stay out.
  ExerciseType.withPartner: {
    'Adductor_Groin', 'Behind_Head_Chest_Stretch', 'Hyperextensions_With_No_Hyperextension_Bench', //
    'Lying_Bent_Leg_Groin', 'Lying_Crossover', 'Lying_Glute', 'Lying_Hamstring', 'Lying_Prone_Quadriceps', //
    'Medicine_Ball_Full_Twist', 'Overhead_Lat', 'Overhead_Triceps', 'Prone_Manual_Hamstring', //
    'Return_Push_from_Stance', 'Seated_Biceps', 'Seated_Front_Deltoid', 'Seated_Glute', 'Seated_Hamstring', //
    'Standing_Towel_Triceps_Extension', //
  },
};

/// Foam roller and ball: self-massage, though the category says stretching.
bool isSelfMassage(String id) => id.endsWith('-SMR') || id == 'Adductor';
