import 'package:flutter/widgets.dart';

/// The app's language: the phone's, or one chosen in Profile.
enum AppLanguage {
  system,
  italian,
  english,
  spanish,
  portuguese,
  german,
  french;

  /// The locale to force, or null to follow the phone.
  Locale? get locale => switch (this) {
        AppLanguage.system => null,
        AppLanguage.italian => const Locale('it'),
        AppLanguage.english => const Locale('en'),
        AppLanguage.spanish => const Locale('es'),
        AppLanguage.portuguese => const Locale('pt'),
        AppLanguage.german => const Locale('de'),
        AppLanguage.french => const Locale('fr'),
      };

  /// The phone's language when the app has it, English everywhere else.
  static Locale resolve(Locale? device) {
    for (final language in values) {
      final locale = language.locale;
      if (locale != null && locale.languageCode == device?.languageCode) return locale;
    }
    return const Locale('en');
  }
}
