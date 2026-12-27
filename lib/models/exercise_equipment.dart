/// What a catalog exercise is done with, by id, where free-exercise-db says
/// only "other" or leaves out something needed: a pull-up is bodyweight, but
/// takes a bar. The words are those of [Equipment] and [RareEquipment]; the
/// first one counts the most.
final equipmentById = {
  for (final (equipment, ids) in _groups)
    for (final id in ids) id: equipment,
};

const _groups = <(List<String>, List<String>)>[
  (['body only', 'pull-up bar'], [
    'Archer_Pull-Up', 'Body_Tricep_Press', 'Bodyweight_Mid_Row', 'Chin-Up', 'Front_Lever', 'Gironda_Sternum_Chins', //
    'Gorilla_Chin_Crunch', 'Hanging_Leg_Raise', 'Hanging_Pike', 'Inverted_Row', 'Mixed_Grip_Chin', //
    'One_Arm_Chin-Up', 'One_Handed_Hang', 'Pullups', 'Rocky_Pull-Ups_Pulldowns', 'Scapular_Pull-Up', //
    'Side_To_Side_Chins', 'Skin_the_Cat', 'V-Bar_Pullup', 'Wide-Grip_Rear_Pull-Up', 'Wind_Sprints', //
  ]),
  (['body only', 'parallel bars'], [
    'Dips_-_Chest_Version', 'Dips_-_Triceps_Version', 'Knee_Hip_Raise_On_Parallel_Bars', 'Parallel_Bar_Dip', //
  ]),
  (['body only'], [
    'Behind_Head_Chest_Stretch', 'Couch_Stretch', 'Doorway_Chest_Stretch', 'Lying_Bent_Leg_Groin', //
    'Lying_Hamstring', 'Overhead_Lat', 'Standing_Biceps_Stretch', //
  ]),
  (['body only', 'box'], ['Decline_Push-Up', 'Oblique_Crunches', 'Step-up_with_Knee_Raise']),
  (['box'], [
    'Bench_Sprint', 'Box_Jump_Multiple_Response', 'Box_Skip', 'Depth_Jump_Leap', 'Donkey_Calf_Raises', //
    'Drop_Push', 'Front_Box_Jump', 'Incline_Push-Up_Depth_Jump', 'Lateral_Box_Jump', 'Linear_Depth_Jump', //
    'Quick_Leap', 'Side_to_Side_Box_Shuffle', 'Single-Leg_Stride_Jump', 'Single_Leg_Push-off', //
    'Standing_Elevated_Quad_Stretch', 'Standing_Gastrocnemius_Calf_Stretch', 'Stride_Jump_Crossover', //
  ]),
  (['box', 'suspension straps'], ['Single-Leg_High_Box_Squat']),
  (['barbell', 'box'], [
    'Barbell_Step_Ups', 'Box_Squat', 'Box_Squat_with_Bands', 'Box_Squat_with_Chains', 'Deficit_Deadlift', //
    'Elevated_Back_Lunge', 'Reverse_Band_Box_Squat', 'Seated_Good_Mornings', 'Speed_Box_Squat', //
  ]),
  (['dumbbell', 'box'], ['Dumbbell_Seated_Box_Jump', 'Dumbbell_Step_Ups']),
  (['weight plates'], [
    'Car_Drivers', 'Front_Plate_Raise', 'Lying_Face_Down_Plate_Neck_Resistance', //
    'Lying_Face_Up_Plate_Neck_Resistance', 'Otis-Up', 'Plate_Pinch', 'Plate_Twist', 'Reverse_Plate_Curls', //
    'Standing_Olympic_Plate_Hand_Squeeze', 'Svend_Press', 'Weighted_Sissy_Squat', //
  ]),
  (['weight plates', 'head harness'], [
    'Seated_Head_Harness_Neck_Resistance', //
  ]),
  (['weight plates', 'bench'], ['Weighted_Bench_Dip']),
  (['pull-up bar', 'weight plates', 'dip belt'], ['Weighted_Pull_Ups']),
  (['weight plates', 'dip belt'], ['Weighted_Squat']),
  (['suspension straps'], [
    'Inverted_Row_with_Straps', 'Suspended_Fallout', 'Suspended_Push-Up', 'Suspended_Reverse_Crunch', //
    'Suspended_Row', 'Suspended_Split_Squat', //
  ]),
  (['stretching strap'], [
    'Hamstring_Stretch', 'IT_Band_and_Glute_Stretch', 'Intermediate_Groin_Stretch', //
    'Intermediate_Hip_Flexor_and_Quad_Stretch', 'Peroneals_Stretch', 'Posterior_Tibialis_Stretch', //
    'Quad_Stretch', 'Seated_Calf_Stretch', 'Seated_Hamstring_and_Calf_Stretch', //
    'Standing_Hamstring_and_Calf_Stretch', //
  ]),
  (['sled'], [
    'Backward_Drag', 'Forward_Drag_with_Press', 'Prowler_Sprint', 'Sled_Overhead_Backward_Walk', //
    'Sled_Overhead_Triceps_Extension', 'Sled_Push', 'Sled_Reverse_Flye', 'Sled_Row', //
  ]),
  (['sled', 'harness'], ['Bear_Crawl_Sled_Drags', 'Sled_Drag_-_Harness']),
  (['cones'], [
    'Lateral_Cone_Hops', 'Shuttle_Runs', 'Side_Hop-Sprint', 'Single-Cone_Sprint_Drill', //
    'Single-Leg_Hop_Progression', 'Single-Leg_Lateral_Hop', //
  ]),
  (['cones', 'hurdles'], [
    'Front_Cone_Hops_or_hurdle_hops', //
  ]),
  (['bands', 'pull-up bar'], ['Band_Assisted_Pull-Up']),
  (['bands', 'bench'], ['Seated_Band_Hamstring_Curl', 'Weighted_Sit-Ups_-_With_Bands']),
  (['foam roll'], ['Foot-SMR', 'Neck-SMR']),
  (['chair'], [
    'Chair_Leg_Extended_Stretch', 'Chair_Lower_Back_Stretch', 'Chair_Upper_Body_Stretch', 'Spinal_Stretch', //
  ]),
  (['rings'], [
    'Kipping_Muscle_Up', 'Muscle_Up', 'Ring_Dips', //
  ]),
  (['pool'], [
    'Swimming_Backstroke', 'Swimming_Breaststroke', 'Swimming_Butterfly', 'Swimming_Freestyle', //
  ]),
  (['kickboard', 'pool'], ['Kickboard_Swimming']),
  (['flotation belt', 'pool'], ['Aqua_Jogging']),
  (['deadlift frame'], [
    'Car_Deadlift', 'Rickshaw_Carry', 'Rickshaw_Deadlift', //
  ]),
  (['chains', 'bench'], ['Chain_Handle_Extension', 'Chain_Press']),
  (['stick'], [
    'Chest_And_Front_Of_Shoulder_Stretch', 'Round_The_World_Shoulder_Stretch', //
  ]),
  (['climbing rope'], ['London_Bridges', 'Rope_Climb']),
  (['sledgehammer', 'tire'], ['Sledgehammer_Swings']),
  (['backpack', 'trekking poles'], ['Hiking']),
  (['body only', 'bench'], [
    'Bench_Dips', 'Bench_Jump', 'Decline_Crunch', 'Decline_Oblique_Crunch', 'Decline_Reverse_Crunch', //
    'Flat_Bench_Leg_Pull-In', 'Flat_Bench_Lying_Leg_Raise', 'Flutter_Kicks', //
    'Hyperextensions_With_No_Hyperextension_Bench', 'Incline_Push-Up', 'Push-Ups_With_Feet_Elevated', //
    'Seated_Flat_Bench_Leg_Pull-In', 'Seated_Leg_Tucks', //
  ]),
  (['body only', 'chair'], ['Front_Leg_Raises', 'Leg_Lift', 'Side_Leg_Raises']),
  // The bar of a Smith machine, locked; the pads of a machine.
  (['body only', 'machine'], [
    'Incline_Push-Up_Close-Grip', 'Incline_Push-Up_Medium', 'Incline_Push-Up_Reverse_Grip', //
    'Incline_Push-Up_Wide', 'Natural_Glute_Ham_Raise', //
  ]),
  (['body only', 'dumbbell'], ['Close-Grip_Push-Up_off_of_a_Dumbbell']),
  (['body only', 'barbell'], ['Floor_Glute-Ham_Raise']),
  (['body only', 'towel'], ['Standing_Towel_Triceps_Extension']),
  (['ab wheel'], ['Ab_Roller']),
  (['massage stick'], ['Anterior_Tibialis-SMR']),
  (['atlas stone trainer'], ['Atlas_Stone_Trainer']),
  (['atlas stone'], ['Atlas_Stones']),
  (['thick bar'], ['Axle_Deadlift']),
  (['balance board'], ['Balance_Board']),
  (['battle rope'], ['Battling_Ropes']),
  (['bicycle'], ['Bicycling']),
  (['circus dumbbell'], ['Circus_Bell']),
  (["conan's wheel"], ['Conans_Wheel']),
  (['sledgehammer'], ['Crucifix']),
  (["farmer's walk handles"], ['Farmers_Walk']),
  (['heavy bag'], ['Heavy_Bag_Thrust']),
  (['pole'], ['Human_Flag']),
  (['hurdles'], ['Hurdle_Hops']),
  (['back extension bench'], [
    'Hyperextensions_Back_Extensions', //
  ]),
  (['keg'], ['Keg_Load']),
  (['log'], ['Log_Lift']),
  (['bench'], ['On-Your-Back_Quad_Stretch']),
  (['slider'], ['Platform_Hamstring_Slides']),
  (['weight with a handle'], ['Power_Stairs']),
  (['jump rope'], ['Rope_Jumping']),
  (['rowing boat'], ['Rowing_On_Water']),
  (['backpack'], ['Rucking']),
  (['sandbag'], ['Sandbag_Load']),
  (['skates'], ['Skating']),
  (['tire'], ['Tire_Flip']),
  (['trap bar'], ['Trap_Bar_Deadlift']),
  (['wrist roller'], ['Wrist_Roller']),
  (['yoke'], ['Yoke_Walk']),
];
