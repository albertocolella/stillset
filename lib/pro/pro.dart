import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// The store's order number of the purchase; null when Pro isn't owned or
  /// the store gave none.
  String? get orderId;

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
  String? get orderId => null;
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

/// Test builds only (`--dart-define=STILLSET_TEST_BUILD=true`): wraps the
/// store's [Pro] so a long press on the version in Profile turns a pretend
/// Pro on and off, to try the Pro features before the store sells them.
/// Release builds never wrap it.
class TestUnlockPro extends ChangeNotifier implements Pro {
  TestUnlockPro(this._inner, {SharedPreferencesAsync? prefs}) : _prefs = prefs ?? SharedPreferencesAsync() {
    _inner.addListener(notifyListeners);
    _prefs.getBool(_key).then((v) {
      if (v ?? false) {
        _pretend = true;
        notifyListeners();
      }
    });
  }

  static const enabled = bool.fromEnvironment('STILLSET_TEST_BUILD');
  static const _key = 'test_pro_unlocked';

  final Pro _inner;
  final SharedPreferencesAsync _prefs;
  bool _pretend = false;

  /// Turns the pretend Pro on or off and returns the new state.
  Future<bool> toggle() async {
    _pretend = !_pretend;
    notifyListeners();
    await _prefs.setBool(_key, _pretend);
    return _pretend;
  }

  @override
  bool get available => _inner.available;
  @override
  bool get unlocked => _pretend || _inner.unlocked;
  @override
  String? get price => _inner.price;
  @override
  String? get orderId => _inner.orderId;
  @override
  bool get busy => _inner.busy;
  @override
  Future<void> buy() => _inner.buy();
  @override
  Future<void> restore() => _inner.restore();
}
