import '../data/alternatives.dart' show movementOf;
import 'exercise.dart';
import 'movements.dart';

/// The word above the number in the workout's ring: what to do, said to the
/// person who is doing it.
enum RingVerb {
  push,
  pull,
  lift,
  squeeze,
  twist,
  hold,
  jump,
  run,
  walk,
  pedal,
  row,
  climb,
  swim,
  toss,
  breathe,
  go;

  /// The verb of an exercise. [go] fits anything: it is for the few without a
  /// better one, the person's own exercises and the ones no longer there.
  static RingVerb of(Exercise? exercise) {
    if (exercise == null) return go;
    if (exercise.custom) return exercise.types.contains(ExerciseType.stretching) ? breathe : go;
    for (final MapEntry(key: verb, value: ids) in _byId.entries) {
      if (ids.contains(exercise.id)) return verb;
    }
    return switch (movementOf(exercise)) {
      Movement.chestPress ||
      Movement.dip ||
      Movement.overheadPress ||
      Movement.tricepsPress ||
      Movement.tricepsExtension ||
      Movement.squat ||
      Movement.legPress ||
      Movement.lunge ||
      Movement.legExtension ||
      Movement.hipThrust ||
      Movement.kickback ||
      Movement.abduction ||
      Movement.calfRaise =>
        push,
      Movement.pullover ||
      Movement.pullUp ||
      Movement.row ||
      Movement.rearFly ||
      Movement.uprightRow ||
      Movement.legCurl =>
        pull,
      Movement.shrug ||
      Movement.lateralRaise ||
      Movement.frontRaise ||
      Movement.curl ||
      Movement.deadlift ||
      Movement.hinge ||
      Movement.backExtension ||
      Movement.legRaise ||
      Movement.olympic ||
      Movement.carry =>
        lift,
      Movement.fly || Movement.wrist || Movement.adduction || Movement.crunch || Movement.side => squeeze,
      Movement.shoulderRotation => twist,
      Movement.rollout || Movement.plank || Movement.static || Movement.neck => hold,
      Movement.jump => jump,
      Movement.throws => toss,
      Movement.stretching => breathe,
      Movement.cardio || null => go,
    };
  }

  /// The exercises whose verb is not the one of their movement.
  static const _byId = {
    push: {
      'Band_Good_Morning_Pull_Through', 'Barbell_Thruster', 'Chest_Push_from_3_point_stance', //
      'Chest_Push_multiple_response', 'Chest_Push_single_response', 'Chest_Push_with_Run_Release', //
      'Double_Kettlebell_Jerk', 'Forward_Drag_with_Press', 'Heavy_Bag_Thrust', 'Jerk_Balance', 'Jerk_Dip_Squat', //
      'Kettlebell_Swing', 'Kettlebell_Thruster', 'One-Arm_Kettlebell_Jerk', 'One-Arm_Kettlebell_Split_Jerk', //
      'One-Arm_Kettlebell_Swings', 'Power_Jerk', 'Prowler_Sprint', 'Pull_Through', 'Return_Push_from_Stance', //
      'Sled_Push', 'Split_Jerk', 'Squat_Jerk', 'Two-Arm_Kettlebell_Jerk', //
    },
    pull: {
      'Backward_Drag', 'Bear_Crawl_Sled_Drags', 'Ski_Ergometer', 'Sled_Drag_-_Harness', //
    },
    lift: {
      'Advanced_Kettlebell_Windmill', 'Bent_Over_Dumbbell_Rear_Delt_Raise_With_Head_On_Bench', //
      'Bent_Over_Low-Pulley_Side_Lateral', 'Bent_Press', 'Cuban_Press', 'Double_Kettlebell_Windmill', //
      'Dumbbell_Lying_One-Arm_Rear_Lateral_Raise', 'Dumbbell_Lying_Rear_Lateral_Raise', 'Flutter_Kicks', //
      'Front_Leg_Raises', 'Hip_Flexion_with_Band', 'Kettlebell_Windmill', 'Lying_Rear_Delt_Raise', //
      'Prone_Y-W_Raise', 'Rear_Leg_Raises', 'Seated_Bent-Over_Rear_Delt_Raise', 'Side_Leg_Raises', //
      'Vertical_Swing', //
    },
    squeeze: {
      'Back_Flyes_-_With_Bands', 'Cable_Rear_Delt_Fly', 'Cable_Reverse_Crunch', 'Decline_Reverse_Crunch', //
      'Exercise_Ball_Pull-In', 'Flat_Bench_Leg_Pull-In', 'Isometric_Chest_Squeezes', 'Leg_Pull-In', //
      'Reverse_Crunch', 'Reverse_Flyes', 'Reverse_Flyes_With_External_Rotation', 'Reverse_Machine_Flyes', //
      'Seated_Flat_Bench_Leg_Pull-In', 'Seated_Leg_Tucks', 'Sled_Reverse_Flye', 'Suspended_Reverse_Crunch', //
      'Svend_Press', //
    },
    twist: {
      'Cable_Judo_Flip', 'Cable_Russian_Twists', 'Dumbbell_Lying_Pronation', 'Dumbbell_Lying_Supination', //
      'Kettlebell_Figure_8', 'Kettlebell_Pass_Between_The_Legs', 'Kettlebell_Pirate_Ships', 'Landmine_180s', //
      'Pallof_Press_With_Rotation', 'Plate_Twist', 'Russian_Twist', 'Seated_Barbell_Twist', 'Spell_Caster', //
      'Standing_Cable_Lift', 'Standing_Cable_Wood_Chop', 'Wrist_Roller', 'Wrist_Rotations_with_Straight_Bar', //
    },
    hold: {
      'Balance_Board', 'Bird_Dog', 'Crucifix', 'Downward_Facing_Balance', 'Iron_Cross', 'Isometric_Wipers', //
      'One_Handed_Hang', 'Pallof_Press', 'Plate_Pinch', 'Side_Bridge', 'Superman', //
    },
    jump: {
      'Burpees', 'Jumping_Jacks', 'Rope_Jumping', //
    },
    run: {
      'Aqua_Jogging', 'Assault_Runner', 'Butt_Kicks', 'Carioca_Quick_Step', 'High_Knees', 'Hill_Sprints', //
      'Jogging_Treadmill', 'Linear_3-Part_Start_Technique', 'Linear_Acceleration_Wall_Drill', 'Lunge_Sprint', //
      'Mountain_Climbers', 'Running_Outdoor', 'Running_Treadmill', 'Running_Treadmill_Incline', 'Shuttle_Runs', //
      'Single-Cone_Sprint_Drill', 'Sprints', 'Trail_Running_Walking', //
    },
    walk: {
      'Banded_Lateral_Walk', 'Barbell_Walking_Lunge', 'Bodyweight_Walking_Lunge', 'Conans_Wheel', 'Farmers_Walk', //
      'Hiking', 'Monster_Walk', 'Rickshaw_Carry', 'Rucking', 'Sled_Overhead_Backward_Walk', 'Walking_Outdoor', //
      'Walking_Treadmill', 'Yoke_Walk', //
    },
    pedal: {
      'Air_Bike', 'Bicycling', 'Bicycling_Stationary', 'Fan_Bike', 'Recumbent_Bike', //
    },
    row: {
      'Rowing_On_Water', 'Rowing_Stationary', //
    },
    climb: {
      'Rope_Climb', 'Stairmaster', 'Step_Mill', //
    },
    swim: {
      'Kickboard_Swimming', 'Swimming_Backstroke', 'Swimming_Breaststroke', 'Swimming_Butterfly', //
      'Swimming_Freestyle', //
    },
    go: {
      'Kneeling_Arm_Drill', 'Moving_Claw_Series', 'Sledgehammer_Swings', 'Spider_Crawl', //
    },
  };

  /// For the test that they are in the catalog, once each.
  static Iterable<String> get listed => _byId.values.expand((ids) => ids);
}
