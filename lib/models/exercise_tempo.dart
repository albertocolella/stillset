import 'package:flutter/foundation.dart' show visibleForTesting;

import 'exercise.dart';
import 'movements.dart';

/// How fast the drawing of an exercise moves, from the first pose to the last
/// and back.
enum ExerciseTempo {
  /// Jumps, throws, Olympic lifts, carries and cardio.
  quick(Duration(milliseconds: 2400)),

  /// Nearly all the others: about two seconds each way, as they are done.
  steady(Duration(milliseconds: 4000)),

  /// As slow as [steady], for the drawings with two movements each way: one
  /// side and then the other, or a lift in two parts.
  twofold(Duration(milliseconds: 8000)),

  /// The drawings with a push held at each end: long enough for it to last
  /// about three seconds, with an unhurried movement in between.
  held(Duration(milliseconds: 12000)),

  /// Several repetitions each way, with a walk of the hands in between.
  long(Duration(milliseconds: 16000));

  const ExerciseTempo(this.cycle);

  final Duration cycle;

  /// A whole turn of the drawings that go round, like a stride with both legs:
  /// a little slower than a real one, to see how it is done.
  static const turn = Duration(milliseconds: 1600);

  static ExerciseTempo of(Exercise? exercise) {
    if (exercise == null) return steady;
    final id = exercise.id;
    if (_held.contains(id)) return held;
    if (_long.contains(id)) return long;
    if (_twofold.contains(id)) return twofold;
    if (_steady.contains(id)) return steady;
    final quickly = exercise.category == 'cardio' ||
        _quick.contains(id) ||
        _quickMovements.any((m) => movements[m]!.common.contains(id) || movements[m]!.others.contains(id));
    return quickly ? quick : steady;
  }

  static const _quickMovements = [Movement.olympic, Movement.jump, Movement.throws, Movement.carry];

  /// The quick ones among the other movements.
  static const _quick = {
    'Battling_Ropes', 'Clean_Shrug', 'Double_Kettlebell_Push_Press', 'Drop_Push', 'Flutter_Kicks', //
    'Incline_Push-Up_Depth_Jump', 'Kettlebell_Figure_8', 'Kettlebell_Pass_Between_The_Legs', //
    'Kettlebell_Sumo_High_Pull', 'Kettlebell_Swing', 'Kipping_Muscle_Up', 'Lunge_Sprint', //
    'One-Arm_Kettlebell_Push_Press', 'One-Arm_Kettlebell_Swings', 'Plyo_Kettlebell_Pushups', //
    'Plyo_Push-up', 'Push_Press', 'Push_Press_-_Behind_the_Neck', 'Snatch_Shrug', //
    'Speed_Band_Overhead_Triceps', 'Speed_Box_Squat', 'Speed_Squats', //
  };

  /// Quick lifts, but one arm and then the other in the same cycle.
  static const _steady = {'Alternating_Hang_Clean', 'Double_Kettlebell_Alternating_Hang_Clean'};

  @visibleForTesting
  static const listed = {..._quick, ..._steady, ..._twofold, ..._held, ..._long};

  /// The hands stay on the head, which pushes against them.
  static const _held = {
    'Isometric_Neck_Exercise_-_Front_And_Back', 'Isometric_Neck_Exercise_-_Sides', //
  };

  /// A push-up on one side, one in the middle, one on the other side.
  static const _long = {'Clock_Push-Up'};

  /// Get-ups are among the Olympic lifts, but they are slow.
  static const _twofold = {
    'Alternate_Hammer_Curl', 'Alternate_Heel_Touchers', 'Alternate_Incline_Dumbbell_Curl', //
    'Alternating_Cable_Shoulder_Press', //
    'Alternating_Deltoid_Raise', 'Alternating_Floor_Press', 'Alternating_Kettlebell_Press', //
    'Alternating_Kettlebell_Row', 'Alternating_Renegade_Row', //
    'Archer_Pull-Up', 'Archer_Push-Up', 'Barbell_Side_Bend', 'Barbell_Walking_Lunge', //
    'Bodyweight_Walking_Lunge', 'Bradford_Rocky_Presses', 'Cross-Body_Crunch', //
    'Cross_Body_Hammer_Curl', 'Dead_Bug', //
    'Dumbbell_Alternate_Bicep_Curl', 'Dumbbell_Side_Bend', 'Iron_Crosses_stretch', 'Kettlebell_Seesaw_Press', //
    'Kettlebell_Turkish_Get-Up_Lunge_style', 'Kettlebell_Turkish_Get-Up_Squat_style', //
    'Kneeling_Cable_Crunch_With_Alternating_Oblique_Twists', 'Lunge_Pass_Through', 'Muscle_Up', //
    'Plank_Arm_Lift', 'Plank_Shoulder_Tap', 'Push_Up_to_Side_Plank', 'Pushups_Close_and_Wide_Hand_Positions', //
    'See-Saw_Press_Alternating_Side_Press', 'Side_Laterals_to_Front_Raise', 'Side_To_Side_Chins', //
    'Spider_Crawl', 'Squat_with_Plate_Movers', 'Standing_Alternating_Dumbbell_Press', //
    'Standing_Bradford_Press', 'Windmills', //
  };
}
