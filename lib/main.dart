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
import 'data/local_store.dart';
import 'data/profile_store.dart';
import 'l10n/app_localizations.dart';
import 'models/app_language.dart';
import 'models/profile.dart';
import 'pro/pro.dart';
import 'pro/pro_features.dart';
import 'screens/alerts_intro_screen.dart';
import 'screens/home_shell.dart';
import 'screens/info_screens.dart';
import 'screens/onboarding_screen.dart';
import 'screens/tutorial_intro_screen.dart';
import 'theme/color_set.dart';
import 'theme/stillset_theme.dart';
import 'widgets/first_run_guide.dart';
import 'widgets/format.dart';
import 'widgets/guide_veil.dart';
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

  @override
  State<StillsetApp> createState() => _StillsetAppState();
}

/// Loads the profile and the saved data. Until a profile exists it announces
/// the tutorial, offers the alerts and asks the first-launch questions; after
/// that it shows the tabs.
class _StillsetAppState extends State<StillsetApp> with WidgetsBindingObserver {
  late final Future<(Profile?, AppState, AppLanguage)> _loading =
      (widget.profileStore.load(), widget.loadState(), widget.profileStore.loadLanguage(), _loadGuide()).wait
          .then((loaded) async {
    // Health Connect's permission belongs to the old phone.
    if (widget.profileStore.arrivedByTransfer) await loaded.$2.setHealthConnect(false);
    _chosen = loaded.$1?.colors ?? ColorSet.lime;
    StillsetColors.set = _colors;
    return (loaded.$1, loaded.$2, loaded.$3);
  });
  late final _guide = FirstRunGuide(onChanged: widget.profileStore.saveGuideStep);

  Future<void> _loadGuide() async {
    final step = await widget.profileStore.loadGuideStep();
    if (step != null) _guide.resume(step);
  }
  Profile? _profile;

  /// Null on the very first screen, then whether the tutorial is on.
  bool? _tutorial;

  /// The permissions to offer before the first questions: none once their
  /// screen is done.
  List<AlertPermission> _alertsIntro = const [];

  /// Leaves the first screen, with the tutorial or without.
  Future<void> _afterIntro({required bool tutorial}) async {
    final missing = await widget.alertPermissions.missing();
    if (!mounted) return;
    setState(() {
      _alertsIntro = missing;
      _tutorial = tutorial;
    });
  }

  /// Whether the screens before the first questions, or those, are open.
  bool _firstLaunch = false;

  Future<void> _finishOnboarding(Profile profile) async {
    if (_tutorial ?? false) _guide.begin();
    await _saveProfile(profile);
  }

  final _navigator = GlobalKey<NavigatorState>();

  /// Whether the tutorial is on: from the first screen, through the first
  /// questions, to the end of the guide.
  bool get _inTutorial => _guide.step != null || _firstLaunch && (_tutorial ?? true);

  /// The same as of the last build of the app.
  bool _builtInTutorial = false;

  void _onGuide() {
    if (_inTutorial != _builtInTutorial) setState(() {});
  }

  /// Android's back button or swipe, before any screen hears of it. During
  /// the tutorial it asks whether to leave it; the arrows at the top still go
  /// back, and so does this one over a dialog or a screen without the guide.
  @override
  Future<bool> didPopRoute() async {
    // The screens before the questions have no shade to go by.
    final onIntro = _firstLaunch && (_tutorial == null || _alertsIntro.isNotEmpty) && !_asking;
    if (!_inTutorial || !GuideVeil.onTop && !onIntro) return false;
    unawaited(_askToLeave());
    return true;
  }

  /// Whether the question is open.
  bool _asking = false;

  Future<void> _askToLeave() async {
    _asking = true;
    // From the first screen it goes on to the next one.
    final staysHere = !_firstLaunch || _tutorial != null;
    final leave = await showDialog<bool>(
      context: _navigator.currentContext!,
      builder: (context) => AlertDialog(
        // Lighter than the page: it has to stand out on the shade.
        backgroundColor: StillsetColors.surfaceRaised,
        title: Text(context.l10n.tutorialLeaveTitle),
        content: staysHere ? Text(context.l10n.tutorialLeaveBody) : null,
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
    _asking = false;
    if (!(leave ?? false) || !mounted) return;
    _guide.finish();
    // Among the first questions: the form goes on without shade and halo.
    staysHere ? setState(() => _tutorial = false) : await _afterIntro(tutorial: false);
  }

  AppLanguage? _language;
  late final Pro _pro = widget.pro ?? NoPro();
  AppDataAccess? _access;

  /// The set in the profile. It stays there, unused, while there is no Pro.
  ColorSet _chosen = ColorSet.lime;

  /// The colours come with Pro; without it the app is lime.
  ColorSet get _colors => _pro.unlocked ? _chosen : ColorSet.lime;

  void _showColors() => useColorSet(_colors, context);

  @override
  void initState() {
    super.initState();
    // Before the navigator's own, so that back comes here first.
    WidgetsBinding.instance.addObserver(this);
    _guide.addListener(_onGuide);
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
    _guide.dispose();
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
        final inTutorial = _builtInTutorial = _inTutorial;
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
          if (_tutorial == null) {
            home = TutorialIntroScreen(onStart: () => _afterIntro(tutorial: true));
          } else if (_alertsIntro.isNotEmpty) {
            home = AlertsIntroScreen(
              missing: _alertsIntro,
              permissions: widget.alertPermissions,
              skipLabel: (l) => l.skip,
              onDone: () => setState(() => _alertsIntro = const []),
            );
          } else {
            home = OnboardingScreen(guided: _tutorial!, onDone: _finishOnboarding);
          }
        } else {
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
              child: GuideScope(
                guide: _guide,
                child: TapAwayEndsTyping(
                  child: state == null ? child! : AppScope(state: state, child: child!),
                ),
              ),
            ),
          ),
          ),
          // Android closes the app by itself on a back that nothing waits for.
          home: PopScope(canPop: !inTutorial, child: home),
        );
      },
    );
  }
}
