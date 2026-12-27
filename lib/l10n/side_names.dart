import '../models/sides.dart';
import 'app_localizations.dart';

/// The names of the two sides, which in some languages change with what they
/// are about.
extension SideNames on AppLocalizations {
  /// "Gamba destra", "Braccio sinistro", "Lato destro".
  String sideName(BodySide side, Limb limb) => switch ((side, limb)) {
        (BodySide.left, Limb.legs) => legLeft,
        (BodySide.right, Limb.legs) => legRight,
        (BodySide.left, Limb.arms) => armLeft,
        (BodySide.right, Limb.arms) => armRight,
        (BodySide.left, Limb.trunk) => bodyLeft,
        (BodySide.right, Limb.trunk) => bodyRight,
      };

  /// "Destra" for a leg, "Destro" for an arm or a side.
  String sideShort(BodySide side, Limb limb) => switch ((side, limb)) {
        (BodySide.left, Limb.legs) => legLeftShort,
        (BodySide.right, Limb.legs) => legRightShort,
        (BodySide.left, _) => sideLeftShort,
        (BodySide.right, _) => sideRightShort,
      };

  /// "Ora a destra", between the two sides of a timed set.
  String nowSide(BodySide side) => side == BodySide.left ? nowLeft : nowRight;

  /// "Inizia dalla destra".
  String startFrom(BodySide side) => side == BodySide.left ? startFromLeft : startFromRight;
}
