import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/backup_file.dart';
import '../models/profile.dart';
import '../widgets/format.dart';
import '../workout/session_log.dart';
import 'pro.dart';
import 'pro_screen.dart';

/// Features that live outside this repository, in the package that the
/// Play Store build plugs in through [runStillset]'s `features` argument.
abstract class ProFeatures {
  /// Called once, when the saved data has loaded.
  void start(AppDataAccess data);

  /// Rows added to Profilo → Dati, each a card as wide as the others.
  List<Widget> dataTiles(BuildContext context);
}

/// A [ProFeatures] that also has the charts behind "Progressi" in the
/// Storico tab.
abstract interface class ProCharts {
  Widget progress(BuildContext context);
}

/// What the app lets [ProFeatures] do with the person's data. Notifies when
/// the data, the profile or Pro change.
class AppDataAccess extends ChangeNotifier {
  AppDataAccess({required this._state, required this._pro, required this._saveProfile}) {
    _state.addListener(notifyListeners);
    _pro.addListener(notifyListeners);
  }

  final AppState _state;
  final Pro _pro;
  final Future<void> Function(Profile) _saveProfile;

  bool get proUnlocked => _pro.unlocked;

  /// False until the first-launch questions are answered.
  bool get hasProfile => _state.profile != null;

  int get routineCount => _state.routines.length;
  int get sessionCount => _state.sessions.length;

  /// Every saved workout.
  List<SessionLog> get sessions => _state.sessions;

  /// Metric until the profile exists.
  UnitSystem get units => _state.profile?.units ?? UnitSystem.metric;

  /// The name of an exercise in the app's language, [saved] when it is in
  /// neither the catalog nor the person's own.
  String exerciseName(BuildContext context, String id, String saved) => context.exerciseName(id, saved);

  /// "Quadricipiti, glutei", the main muscles first; empty when unknown.
  String exerciseMuscles(BuildContext context, String id) {
    final exercise = _state.exerciseById(id);
    final fmt = Fmt.of(context);
    return [
      ...?exercise?.primaryMuscles.map(fmt.muscle),
      ...?exercise?.secondaryMuscles.map((m) => fmt.muscle(m).toLowerCase()),
    ].join(', ');
  }

  /// Everything the person built, as "Esporta i dati" writes it.
  Uint8List export(DateTime now) =>
      BackupFile.encode(_state.storedData, profile: _state.profile, photos: _state.readPhotos(), now: now);

  /// Reads bytes made by [export]; throws a [FormatException] when they are
  /// something else.
  BackupContents read(Uint8List bytes) => BackupFile.decode(bytes);

  /// Replaces the data and the profile on this phone.
  Future<void> restore(BackupContents contents) async {
    await _state.restore(contents.data, photos: contents.photos);
    final profile = contents.profile;
    if (profile != null) await _saveProfile(profile);
  }

  /// A copy is safe outside the phone, so the monthly reminder to export
  /// can wait.
  Future<void> markBackedUp(DateTime now) => _state.markExported(now);

  /// The profile was saved.
  void profileChanged() => notifyListeners();

  /// Shows what Pro offers, for a row that needs it.
  void openPro(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProScreen()));

  @override
  void dispose() {
    _state.removeListener(notifyListeners);
    _pro.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Gives the screens the build's [ProFeatures], if it has any.
class ProFeaturesScope extends InheritedWidget {
  const ProFeaturesScope({super.key, required this.features, required super.child});

  final ProFeatures? features;

  static ProFeatures? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProFeaturesScope>()?.features;

  @override
  bool updateShouldNotify(ProFeaturesScope old) => features != old.features;
}
