import 'dart:async' show unawaited;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show LicenseEntry, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/app_state.dart';
import 'data/exercise_catalog.dart';
import 'data/health_sync.dart';
import 'data/incoming_file.dart';
import 'data/local_store.dart';
import 'data/profile_store.dart';
import 'l10n/app_localizations.dart';
import 'models/app_language.dart';
import 'models/profile.dart';
import 'pro/pro.dart';
import 'pro/pro_features.dart';
import 'screens/alerts_intro_screen.dart';
import 'screens/home_shell.dart';
import 'screens/import_screen.dart';
import 'screens/info_screens.dart';
import 'screens/onboarding_screen.dart';
import 'screens/tutorial_intro_screen.dart';
import 'theme/color_set.dart';
import 'theme/stillset_theme.dart';
import 'widgets/format.dart';
import 'widgets/launch_ring.dart';
import 'widgets/tap_away.dart';
import 'workout/alert_permissions.dart';

void main() => runStillset();

/// Starts the app. The Play Store build passes its store-backed [pro] and
/// the [features] that come with it; a build from this repository alone has
/// neither.
void runStillset({Pro? pro, ProFeatures? features}) {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  runApp(StillsetApp(
    pro: pro != null && TestUnlockPro.enabled ? TestUnlockPro(pro) : pro ?? NoPro(),
    features: features,
    // Health Connect opens the app on its privacy policy (see MainActivity).
    showPrivacyOnly: PlatformDispatcher.instance.defaultRouteName == privacyRoute,
    profileStore: ProfileStore(SharedPreferencesAsync(), directory: getApplicationSupportDirectory),
    loadState: () async => AppState.load(
      catalog: await ExerciseCatalog.load(rootBundle),
      store: LocalStore(await getApplicationSupportDirectory()),
      health: HealthConnectSync(),
    ),
  ));
}

/// The route MainActivity starts on when Health Connect asks for the policy.
const privacyRoute = '/privacy';

/// The bundled fonts' licences, next to the packages' ones in Crediti.
Stream<LicenseEntry> _fontLicenses() async* {
  for (final (name, file) in [('Inter', 'OFL-Inter.txt'), ('Space Grotesk', 'OFL-SpaceGrotesk.txt')]) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/$file'));
  }
}

class StillsetApp extends StatefulWidget {
  const StillsetApp({
    super.key,
    required this.profileStore,
    required this.loadState,
    this.showPrivacyOnly = false,
    this.pro,
    this.features,
    this.alertPermissions = const LocalAlertPermissions(),
    this.incomingFile = takeIncomingFile,
  });

  final ProfileStore profileStore;

  /// Stillset Pro; null means a build without it.
  final Pro? pro;

  /// Features plugged in by the build, started once the data has loaded.
  final ProFeatures? features;

  /// Opened from Health Connect: shows only the privacy policy.
  final bool showPrivacyOnly;

  /// Loads the catalog and the saved routines; replaced in tests.
  final Future<AppState> Function() loadState;

  /// The phone's permissions for the workout's alerts.
  final AlertPermissions alertPermissions;

  /// The file another app has sent here, once.
  final Future<Uint8List?> Function() incomingFile;

  @override
  State<StillsetApp> createState() => _StillsetAppState();
}

/// Loads the profile and the saved data. Until a profile exists it greets,
/// asks the first-launch questions and makes the first routine; then it offers
/// the alerts and shows the tabs.
class _StillsetAppState extends State<StillsetApp> with WidgetsBindingObserver {
  late final Future<(Profile?, AppState, AppLanguage)> _loading =
      (widget.profileStore.load(), widget.loadState(), widget.profileStore.loadLanguage()).wait
          .then((loaded) async {
    // Health Connect's permission belongs to the old phone.
    if (widget.profileStore.arrivedByTransfer) await loaded.$2.setHealthConnect(false);
    _chosen = loaded.$1?.colors ?? ColorSet.blue;
    StillsetColors.set = _colors;
    return (loaded.$1, loaded.$2, loaded.$3);
  });
  Profile? _profile;

  /// Null on the very first screen, then whether the tutorial is on.
  bool? _tutorial;

  /// The permissions to offer once the first questions are answered: none
  /// when their screen is done.
  List<AlertPermission> _alertsIntro = const [];

  /// Whether the first screen or the questions are open.
  bool _firstLaunch = false;

  /// The first routine is on its days before Settimana opens; the alerts
  /// are offered in between, when what they are for is clear.
  Future<void> _finishOnboarding(FirstAnswers answers) async {
    final (:profile, :routine, :days) = answers;
    final missing = await widget.alertPermissions.missing();
    if (routine != null) await (await _loading).$2.saveRoutine(routine, days: days);
    if (!mounted) return;
    setState(() => _alertsIntro = missing);
    await _saveProfile(profile);
  }

  final _navigator = GlobalKey<NavigatorState>();

  /// The questions are over and the first routine is being made.
  bool _makingRoutine = false;

  /// Whether the tutorial is on: from the first screen to the first routine.
  bool get _inTutorial => _firstLaunch && (_tutorial ?? true);

  /// Android's back button or swipe, before any screen hears of it. While the
  /// first routine is being made it asks whether to leave the tutorial; the
  /// arrow at the top still goes back a step. The questions about the person
  /// are needed: there both go back a step, and from the first screen back
  /// closes the app. Over a dialog or another screen it closes that.
  @override
  Future<bool> didPopRoute() async {
    if (!_inTutorial || !_makingRoutine || (_navigator.currentState?.canPop() ?? true)) return false;
    unawaited(_askToLeave());
    return true;
  }

  Future<void> _askToLeave() async {
    final leave = await showDialog<bool>(
      context: _navigator.currentContext!,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.tutorialLeaveTitle),
        actions: [
          TextButton(
            key: const Key('tutorial.stay'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.tutorialLeaveStay),
          ),
          TextButton(
            key: const Key('tutorial.leave'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.tutorialLeaveConfirm),
          ),
        ],
      ),
    );
    if (!(leave ?? false) || !mounted) return;
    setState(() => _tutorial = false);
  }

  /// Whether the tabs are on the screen, or under another one.
  bool _atHome = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_openIncoming());
  }

  /// Opens "Importa i dati" on a file sent by another app. During the first
  /// launch the file waits for the tabs.
  Future<void> _openIncoming() async {
    if (!_atHome) return;
    final file = await widget.incomingFile();
    final profile = _profile ?? (await _loading).$1;
    if (file == null || profile == null || !mounted) return;
    unawaited(_navigator.currentState?.push(MaterialPageRoute<void>(
      builder: (_) => ImportScreen(units: profile.units, file: file),
    )));
  }

  AppLanguage? _language;
  late final Pro _pro = widget.pro ?? NoPro();
  AppDataAccess? _access;

  /// The set in the profile. One that needs Pro stays there, unused, while
  /// there is none.
  ColorSet _chosen = ColorSet.blue;

  ColorSet get _colors => _chosen.allowed(pro: _pro.unlocked);

  void _showColors() => useColorSet(_colors, context);

  @override
  void initState() {
    super.initState();
    // Before the navigator's own, so that back comes here first.
    WidgetsBinding.instance.addObserver(this);
    _pro.addListener(_showColors);
    final features = widget.features;
    if (features == null || widget.showPrivacyOnly) return;
    _loading.then((loaded) {
      if (!mounted) return;
      final (profile, state, _) = loaded;
      state.profile ??= profile;
      features.start(_access = AppDataAccess(state: state, pro: _pro, saveProfile: _saveProfile));
      // The loading error, if any, is shown by build.
    }, onError: (_) {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pro.removeListener(_showColors);
    _access?.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(Profile profile) async {
    setState(() => _profile = profile);
    _chosen = profile.colors;
    _showColors();
    (await _loading).$2.profile = profile;
    await widget.profileStore.save(profile);
    _access?.profileChanged();
  }

  Future<void> _saveLanguage(AppLanguage language) async {
    setState(() => _language = language);
    await widget.profileStore.saveLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(Profile?, AppState, AppLanguage)>(
      future: _loading,
      builder: (context, snapshot) {
        final loaded = snapshot.connectionState == ConnectionState.done && !snapshot.hasError;
        final state = loaded ? snapshot.requireData.$2 : null;
        final profile = _profile ?? (loaded ? snapshot.requireData.$1 : null);
        final language = _language ?? (loaded ? snapshot.requireData.$3 : AppLanguage.system);
        _firstLaunch = loaded && profile == null && !widget.showPrivacyOnly;
        final inTutorial = _inTutorial;
        state?.profile = profile;
        state?.onProfileChanged = _saveProfile;

        final Widget home;
        if (widget.showPrivacyOnly) {
          home = const PrivacyScreen();
        } else if (snapshot.hasError) {
          home = Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Stillset: ${snapshot.error}', textAlign: TextAlign.center),
              ),
            ),
          );
        } else if (!loaded) {
          // The launch ring covers it until the data is loaded.
          home = const Scaffold();
        } else if (profile == null) {
          home = _tutorial == null
              ? TutorialIntroScreen(onStart: () => setState(() => _tutorial = true))
              : OnboardingScreen(
                  // Someone with routines, brought from another phone, has
                  // nothing to make.
                  withRoutine: _tutorial! && state!.routines.isEmpty,
                  stepsAfter: _tutorial! ? 1 : 0,
                  onFirstBack: _tutorial! ? () => setState(() => _tutorial = null) : null,
                  onRoutine: (making) => _makingRoutine = making,
                  onDone: _finishOnboarding,
                );
        } else if (_alertsIntro.isNotEmpty) {
          home = AlertsIntroScreen(
            missing: _alertsIntro,
            permissions: widget.alertPermissions,
            skipLabel: (l) => l.skip,
            onDone: () => setState(() => _alertsIntro = const []),
          );
        } else {
          if (!_atHome) {
            _atHome = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => _openIncoming());
          }
          home = HomeShell(
            profile: profile,
            onProfileChanged: _saveProfile,
            language: language,
            onLanguageChanged: _saveLanguage,
          );
        }

        return MaterialApp(
          title: 'Stillset',
          navigatorKey: _navigator,
          debugShowCheckedModeBanner: false,
          theme: buildStillsetTheme(swipeBack: !inTutorial),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: language.locale,
          localeResolutionCallback: (locale, _) => AppLanguage.resolve(locale),
          // Above the navigator, so every pushed screen can reach the data.
          builder: (context, child) => LaunchRing(
            ready: loaded || snapshot.hasError || widget.showPrivacyOnly,
            child: ProScope(
            pro: _pro,
            child: ProFeaturesScope(
              features: widget.features,
              child: TapAwayEndsTyping(
                child: state == null ? child! : AppScope(state: state, child: child!),
              ),
            ),
          ),
          ),
          // Android closes the app by itself on a back that nothing waits for.
          home: PopScope(canPop: !inTutorial || _tutorial == null, child: home),
        );
      },
    );
  }
}
