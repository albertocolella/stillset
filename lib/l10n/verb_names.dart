import '../models/ring_verb.dart';
import 'app_localizations.dart';

extension VerbNames on AppLocalizations {
  /// "Spingi", "Corri": informal and in the imperative, like the exercises' steps.
  String verb(RingVerb verb) => switch (verb) {
        RingVerb.push => verbPush,
        RingVerb.pull => verbPull,
        RingVerb.lift => verbLift,
        RingVerb.squeeze => verbSqueeze,
        RingVerb.twist => verbTwist,
        RingVerb.hold => verbHold,
        RingVerb.jump => verbJump,
        RingVerb.run => verbRun,
        RingVerb.walk => verbWalk,
        RingVerb.pedal => verbPedal,
        RingVerb.row => verbRow,
        RingVerb.climb => verbClimb,
        RingVerb.swim => verbSwim,
        RingVerb.toss => verbToss,
        RingVerb.breathe => verbBreathe,
        RingVerb.go => verbGo,
      };
}
