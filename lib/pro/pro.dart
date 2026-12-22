import 'package:material_ui/material_ui.dart';

/// Stillset Pro, a one-time purchase.
///
/// This open source app only knows this interface. The store purchase and
/// the Pro features live in the private stillset_pro package, which the
/// Play Store build plugs in through [runStillset]'s `pro` argument. A build
/// from this repository alone uses [NoPro] and shows no Pro screen.
abstract class Pro implements Listenable {
  /// Whether this build can sell Pro at all.
  bool get available;

  /// Whether this account owns Pro.
  bool get unlocked;

  /// The store's price, such as "4,99 €"; null until the store answers.
  String? get price;

  /// A purchase or a check is under way.
  bool get busy;

  /// Starts the store purchase. [unlocked] changes when the store confirms.
  Future<void> buy();

  /// Asks the store again what this account owns.
  Future<void> restore();
}

/// The free build: no store, no Pro.
class NoPro extends ChangeNotifier implements Pro {
  @override
  bool get available => false;
  @override
  bool get unlocked => false;
  @override
  String? get price => null;
  @override
  bool get busy => false;
  @override
  Future<void> buy() async {}
  @override
  Future<void> restore() async {}
}

/// Gives every screen the app's [Pro].
class ProScope extends InheritedNotifier<Pro> {
  const ProScope({super.key, required Pro pro, required super.child}) : super(notifier: pro);

  static Pro of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProScope>()?.notifier ?? _none;

  static final Pro _none = NoPro();
}
