import 'exercise.dart';

/// How the exercise list is ordered: the person's own and the common ones
/// first, or by name, from A or from Z.
enum ExerciseOrder { common, name, nameReversed }

/// The exercises most routines are made of, by muscle and from the most
/// common. Chosen by hand from several public lists: the app does not measure
/// what people do. To change the order of the list, change it here.
const _common = <List<String>>[
  // Chest.
  [
    'Barbell_Bench_Press_-_Medium_Grip', 'Dumbbell_Bench_Press', //
    'Barbell_Incline_Bench_Press_-_Medium_Grip', 'Incline_Dumbbell_Press', 'Pushups', 'Cable_Crossover', //
    'Machine_Bench_Press', 'Dumbbell_Flyes', 'Butterfly', 'Dips_-_Chest_Version', //
  ],
  // Quadriceps.
  [
    'Barbell_Squat', 'Leg_Press', 'Leg_Extensions', 'Dumbbell_Lunges', 'Split_Squat_with_Dumbbells', //
    'Goblet_Squat', 'Hack_Squat', 'Front_Barbell_Squat', 'Bodyweight_Squat', 'Dumbbell_Step_Ups', //
  ],
  // Back.
  [
    'Wide-Grip_Lat_Pulldown', 'Pullups', 'Bent_Over_Barbell_Row', 'Seated_Cable_Rows', //
    'One-Arm_Dumbbell_Row', 'Chin-Up', 'Close-Grip_Front_Lat_Pulldown', 'Bent_Over_Two-Dumbbell_Row', //
    'T-Bar_Row_with_Handle', 'Inverted_Row', 'Straight-Arm_Pulldown', 'Hyperextensions_Back_Extensions', //
    'Barbell_Shrug', 'Dumbbell_Shrug', //
  ],
  // Glutes.
  [
    'Barbell_Deadlift', 'Barbell_Hip_Thrust', 'Butt_Lift_Bridge', 'One-Legged_Cable_Kickback', //
    'Glute_Kickback', 'Pull_Through', //
  ],
  // Shoulders.
  [
    'Side_Lateral_Raise', 'Standing_Military_Press', 'Dumbbell_Shoulder_Press', 'Face_Pull', //
    'Machine_Shoulder_Military_Press', 'Arnold_Dumbbell_Press', 'Front_Dumbbell_Raise', 'Reverse_Flyes', //
    'Reverse_Machine_Flyes', 'Upright_Barbell_Row', //
  ],
  // Hamstrings.
  [
    'Romanian_Deadlift', 'Lying_Leg_Curls', 'Seated_Leg_Curl', 'Stiff-Legged_Barbell_Deadlift', //
    'Sumo_Deadlift', 'Good_Morning', 'Kettlebell_Swing', 'Glute_Ham_Raise', //
  ],
  // Biceps.
  [
    'Barbell_Curl', 'Dumbbell_Bicep_Curl', 'Hammer_Curls', 'EZ-Bar_Curl', 'Preacher_Curl', //
    'Incline_Dumbbell_Curl', 'Standing_Biceps_Cable_Curl', 'Concentration_Curls', //
  ],
  // Triceps.
  [
    'Triceps_Pushdown', 'Triceps_Pushdown_-_Rope_Attachment', 'EZ-Bar_Skullcrusher', //
    'Lying_Dumbbell_Tricep_Extension', 'Parallel_Bar_Dip', 'Close-Grip_Barbell_Bench_Press', //
    'Cable_Rope_Overhead_Triceps_Extension', 'Standing_Dumbbell_Triceps_Extension', 'Bench_Dips', //
  ],
  // Core.
  [
    'Crunches', 'Air_Bike', 'Plank', 'Hanging_Leg_Raise', 'Russian_Twist', 'Sit-Up', 'Cable_Crunch', //
    'Reverse_Crunch', 'Side_Bridge', 'Ab_Roller', //
  ],
  // Calves.
  [
    'Standing_Calf_Raises', 'Seated_Calf_Raise', 'Calf_Press_On_The_Leg_Press_Machine', //
    'Standing_Dumbbell_Calf_Raise', //
  ],
  // Abductors and adductors.
  [
    'Thigh_Abductor', 'Thigh_Adductor', //
  ],
  // Forearms.
  [
    'Palms-Up_Barbell_Wrist_Curl_Over_A_Bench', 'Palms-Down_Wrist_Curl_Over_A_Bench', 'Wrist_Roller', //
  ],
];

/// The first of each muscle, then the second of each and so on, so that the
/// list does not start with ten exercises for the chest: the muscles above go
/// from the most trained.
final _commonRank = {
  for (final (muscle, ids) in _common.indexed)
    for (final (i, id) in ids.indexed) id: i * _common.length + muscle,
};

/// The ids of [_common], for the tests.
Iterable<String> get commonExerciseIds => _common.expand((ids) => ids);

/// Where [e] goes in [ExerciseOrder.common], the lowest first: the [yours],
/// the common ones, all the others. The same number is ordered by name.
int commonPlace(Exercise e, Set<String> yours) =>
    e.custom || yours.contains(e.id) ? -1 : _commonRank[e.id] ?? _common.length * 1000;
