import 'package:flutter/widgets.dart';

/// The app's language: the phone's, or one chosen in Profile.
enum AppLanguage {
  system,
  italian,
  english;

  /// The locale to force, or null to follow the phone.
  Locale? get locale => switch (this) {
        AppLanguage.system => null,
        AppLanguage.italian => const Locale('it'),
        AppLanguage.english => const Locale('en'),
      };

  /// Italian on Italian phones, English everywhere else.
  static Locale resolve(Locale? device) =>
      device?.languageCode == 'it' ? const Locale('it') : const Locale('en');
}
