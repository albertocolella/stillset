import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @done.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get done;

  /// No description provided for @start.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get start;

  /// No description provided for @more.
  ///
  /// In it, this message translates to:
  /// **'Più'**
  String get more;

  /// No description provided for @less.
  ///
  /// In it, this message translates to:
  /// **'Meno'**
  String get less;

  /// No description provided for @moreOptions.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get moreOptions;

  /// No description provided for @restDay.
  ///
  /// In it, this message translates to:
  /// **'Riposo'**
  String get restDay;

  /// No description provided for @newRoutine.
  ///
  /// In it, this message translates to:
  /// **'Nuova routine'**
  String get newRoutine;

  /// No description provided for @male.
  ///
  /// In it, this message translates to:
  /// **'Uomo'**
  String get male;

  /// No description provided for @female.
  ///
  /// In it, this message translates to:
  /// **'Donna'**
  String get female;

  /// No description provided for @nonBinary.
  ///
  /// In it, this message translates to:
  /// **'Non binario / preferisco non dirlo'**
  String get nonBinary;

  /// No description provided for @unitsMetric.
  ///
  /// In it, this message translates to:
  /// **'kg · cm'**
  String get unitsMetric;

  /// No description provided for @unitsImperial.
  ///
  /// In it, this message translates to:
  /// **'lb · in'**
  String get unitsImperial;

  /// No description provided for @exerciseCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 esercizio} other{{count} esercizi}}'**
  String exerciseCount(int count);

  /// No description provided for @aboutMinutes.
  ///
  /// In it, this message translates to:
  /// **'circa {minutes} min'**
  String aboutMinutes(int minutes);

  /// No description provided for @setsSummary.
  ///
  /// In it, this message translates to:
  /// **'{sets} × {amount}'**
  String setsSummary(String sets, String amount);

  /// No description provided for @tabWeek.
  ///
  /// In it, this message translates to:
  /// **'Settimana'**
  String get tabWeek;

  /// No description provided for @tabRoutines.
  ///
  /// In it, this message translates to:
  /// **'Routine'**
  String get tabRoutines;

  /// No description provided for @tabExercises.
  ///
  /// In it, this message translates to:
  /// **'Esercizi'**
  String get tabExercises;

  /// No description provided for @tabHistory.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get tabHistory;

  /// No description provided for @tabProfile.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get tabProfile;

  /// No description provided for @alertsIntroTitle.
  ///
  /// In it, this message translates to:
  /// **'Ti avviso quando tocca a te'**
  String get alertsIntroTitle;

  /// No description provided for @alertsIntroBody.
  ///
  /// In it, this message translates to:
  /// **'Con una notifica, anche a schermo spento o in un\'altra app.'**
  String get alertsIntroBody;

  /// No description provided for @alertsIntroAllow.
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get alertsIntroAllow;

  /// No description provided for @alertsIntroExact.
  ///
  /// In it, this message translates to:
  /// **'Per avvisarti in orario, Android chiede anche il permesso «Sveglie e promemoria».'**
  String get alertsIntroExact;

  /// No description provided for @tutorialIntroTitle.
  ///
  /// In it, this message translates to:
  /// **'Ti mostro i primi passi'**
  String get tutorialIntroTitle;

  /// No description provided for @tutorialIntroTurn.
  ///
  /// In it, this message translates to:
  /// **'Trascina il punto lungo il cerchio\ne fai tutto il giro.'**
  String get tutorialIntroTurn;

  /// No description provided for @tutorialIntroStart.
  ///
  /// In it, this message translates to:
  /// **'Mostrami'**
  String get tutorialIntroStart;

  /// No description provided for @tutorialLeaveTitle.
  ///
  /// In it, this message translates to:
  /// **'Uscire dal tutorial?'**
  String get tutorialLeaveTitle;

  /// No description provided for @tutorialLeaveStay.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get tutorialLeaveStay;

  /// No description provided for @tutorialLeaveConfirm.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get tutorialLeaveConfirm;

  /// No description provided for @alertsOffNote.
  ///
  /// In it, this message translates to:
  /// **'Le notifiche sono spente: a schermo spento o in un\'altra app non ricevi gli avvisi dell\'allenamento.'**
  String get alertsOffNote;

  /// No description provided for @alertsLateNote.
  ///
  /// In it, this message translates to:
  /// **'Gli avvisi dell\'allenamento possono arrivare in ritardo. Consenti «Sveglie e promemoria».'**
  String get alertsLateNote;

  /// No description provided for @onboardingBody.
  ///
  /// In it, this message translates to:
  /// **'I dati servono a stimare le calorie e restano sul tuo telefono.'**
  String get onboardingBody;

  /// No description provided for @yourGender.
  ///
  /// In it, this message translates to:
  /// **'Il tuo genere'**
  String get yourGender;

  /// No description provided for @yourUnits.
  ///
  /// In it, this message translates to:
  /// **'Chilogrammi o libbre?'**
  String get yourUnits;

  /// No description provided for @yourUnitsBody.
  ///
  /// In it, this message translates to:
  /// **'Potrai cambiare idea in Profilo.'**
  String get yourUnitsBody;

  /// No description provided for @yourHeight.
  ///
  /// In it, this message translates to:
  /// **'La tua altezza'**
  String get yourHeight;

  /// No description provided for @slideToChoose.
  ///
  /// In it, this message translates to:
  /// **'Trascina il punto lungo il cerchio. Quando vedi la tua scelta, premi {button}.'**
  String slideToChoose(Object button);

  /// No description provided for @turnToChoose.
  ///
  /// In it, this message translates to:
  /// **'Trascina il punto lungo il cerchio, poi premi {button}.'**
  String turnToChoose(Object button);

  /// No description provided for @yourWeight.
  ///
  /// In it, this message translates to:
  /// **'Il tuo peso'**
  String get yourWeight;

  /// No description provided for @yourWeightBody.
  ///
  /// In it, this message translates to:
  /// **'Trascina il punto. Con − e + aggiusti i decimali.'**
  String get yourWeightBody;

  /// No description provided for @yourBirthYear.
  ///
  /// In it, this message translates to:
  /// **'Il tuo anno di nascita'**
  String get yourBirthYear;

  /// No description provided for @yourBirthYearBody.
  ///
  /// In it, this message translates to:
  /// **'Basta l\'anno.'**
  String get yourBirthYearBody;

  /// No description provided for @turnTheRing.
  ///
  /// In it, this message translates to:
  /// **'Gira il cerchio'**
  String get turnTheRing;

  /// No description provided for @turnForDays.
  ///
  /// In it, this message translates to:
  /// **'Trascina il punto per vedere gli altri giorni'**
  String get turnForDays;

  /// No description provided for @firstDaysTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli il primo giorno di allenamento'**
  String get firstDaysTitle;

  /// No description provided for @firstDaysBody.
  ///
  /// In it, this message translates to:
  /// **'Trascina il punto su un giorno e alza il dito. Ripeti se fai questa routine in più giorni.'**
  String get firstDaysBody;

  /// No description provided for @firstDaysNote.
  ///
  /// In it, this message translates to:
  /// **'Per gli altri giorni potrai creare altre routine nella schermata {week}.'**
  String firstDaysNote(Object week);

  /// No description provided for @daysWord.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{giorno} other{giorni}}'**
  String daysWord(int count);

  /// No description provided for @firstExercisesTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli gli esercizi'**
  String get firstExercisesTitle;

  /// No description provided for @firstExercisesBody.
  ///
  /// In it, this message translates to:
  /// **'Tocca quelli da mettere in “{name}”.'**
  String firstExercisesBody(Object name);

  /// No description provided for @firstRoutineTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea la tua prima routine'**
  String get firstRoutineTitle;

  /// No description provided for @firstRoutineBody.
  ///
  /// In it, this message translates to:
  /// **'Una routine raccoglie gli esercizi di un allenamento. Dalle un nome, o lascia questo.'**
  String get firstRoutineBody;

  /// No description provided for @firstRoutineNote.
  ///
  /// In it, this message translates to:
  /// **'Poi scegli i suoi giorni e i suoi esercizi.'**
  String get firstRoutineNote;

  /// No description provided for @myRoutine.
  ///
  /// In it, this message translates to:
  /// **'La mia routine'**
  String get myRoutine;

  /// No description provided for @goOn.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get goOn;

  /// No description provided for @stepOf.
  ///
  /// In it, this message translates to:
  /// **'Passo {step} di {total}'**
  String stepOf(int step, int total);

  /// No description provided for @name.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @gender.
  ///
  /// In it, this message translates to:
  /// **'Genere'**
  String get gender;

  /// No description provided for @birthYear.
  ///
  /// In it, this message translates to:
  /// **'Anno di nascita'**
  String get birthYear;

  /// No description provided for @birthYearHint.
  ///
  /// In it, this message translates to:
  /// **'Scegli l\'anno'**
  String get birthYearHint;

  /// No description provided for @birthDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno e mese'**
  String get birthDay;

  /// No description provided for @birthDayHint.
  ///
  /// In it, this message translates to:
  /// **'Facoltativi'**
  String get birthDayHint;

  /// No description provided for @addBirthYear.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi l\'anno di nascita'**
  String get addBirthYear;

  /// No description provided for @addName.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi il tuo nome'**
  String get addName;

  /// No description provided for @completeYourData.
  ///
  /// In it, this message translates to:
  /// **'Completa i tuoi dati'**
  String get completeYourData;

  /// No description provided for @addWeight.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi il peso'**
  String get addWeight;

  /// No description provided for @addWeightHint.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi il peso per stimare le calorie.'**
  String get addWeightHint;

  /// No description provided for @editProfile.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati'**
  String get editProfile;

  /// No description provided for @editProfileHint.
  ///
  /// In it, this message translates to:
  /// **'Genere, anno di nascita e altezza servono, insieme al peso, a stimare le calorie mentre ti alleni.'**
  String get editProfileHint;

  /// No description provided for @units.
  ///
  /// In it, this message translates to:
  /// **'Unità di misura'**
  String get units;

  /// No description provided for @height.
  ///
  /// In it, this message translates to:
  /// **'Altezza'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In it, this message translates to:
  /// **'Peso'**
  String get weight;

  /// No description provided for @thisWeek.
  ///
  /// In it, this message translates to:
  /// **'Questa settimana'**
  String get thisWeek;

  /// No description provided for @today.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get today;

  /// No description provided for @changeDay.
  ///
  /// In it, this message translates to:
  /// **'Cambia le routine di {day}'**
  String changeDay(String day);

  /// No description provided for @addToDay.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una routine a {day}'**
  String addToDay(String day);

  /// No description provided for @whatOnDay.
  ///
  /// In it, this message translates to:
  /// **'Cosa fai di {day}?'**
  String whatOnDay(String day);

  /// No description provided for @editDayHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca + per aggiungere, − per togliere.'**
  String get editDayHint;

  /// No description provided for @finishEditing.
  ///
  /// In it, this message translates to:
  /// **'Fine'**
  String get finishEditing;

  /// No description provided for @everyWeekday.
  ///
  /// In it, this message translates to:
  /// **'Ogni {day}'**
  String everyWeekday(String day);

  /// No description provided for @backToToday.
  ///
  /// In it, this message translates to:
  /// **'Torna a oggi'**
  String get backToToday;

  /// No description provided for @fromNextWeek.
  ///
  /// In it, this message translates to:
  /// **'Vale dalla prossima settimana.'**
  String get fromNextWeek;

  /// No description provided for @changesUndone.
  ///
  /// In it, this message translates to:
  /// **'Modifiche annullate'**
  String get changesUndone;

  /// No description provided for @addNamed.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi {name}'**
  String addNamed(String name);

  /// No description provided for @removeNamed.
  ///
  /// In it, this message translates to:
  /// **'Togli {name}'**
  String removeNamed(String name);

  /// No description provided for @routineDays.
  ///
  /// In it, this message translates to:
  /// **'Giorni'**
  String get routineDays;

  /// No description provided for @oneWorkout.
  ///
  /// In it, this message translates to:
  /// **'Un solo allenamento'**
  String get oneWorkout;

  /// No description provided for @separateWorkouts.
  ///
  /// In it, this message translates to:
  /// **'Allenamenti separati'**
  String get separateWorkouts;

  /// No description provided for @minutesWord.
  ///
  /// In it, this message translates to:
  /// **'minuti'**
  String get minutesWord;

  /// No description provided for @minutesDoneWord.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{minuto fatto} other{minuti fatti}}'**
  String minutesDoneWord(int count);

  /// No description provided for @nothingPlanned.
  ///
  /// In it, this message translates to:
  /// **'Niente in programma.'**
  String get nothingPlanned;

  /// No description provided for @sessionOf.
  ///
  /// In it, this message translates to:
  /// **'{index} di {total}'**
  String sessionOf(int index, int total);

  /// No description provided for @thenSession.
  ///
  /// In it, this message translates to:
  /// **'Poi: {names} · {exercises}'**
  String thenSession(String names, String exercises);

  /// No description provided for @thisWeekOnlyTag.
  ///
  /// In it, this message translates to:
  /// **'solo questa settimana'**
  String get thisWeekOnlyTag;

  /// No description provided for @linkToNext.
  ///
  /// In it, this message translates to:
  /// **'Superserie con il successivo'**
  String get linkToNext;

  /// No description provided for @thisWeekOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo questa settimana'**
  String get thisWeekOnly;

  /// No description provided for @allDays.
  ///
  /// In it, this message translates to:
  /// **'Tutti i giorni'**
  String get allDays;

  /// No description provided for @daysKept.
  ///
  /// In it, this message translates to:
  /// **'Questa settimana non cambia'**
  String get daysKept;

  /// No description provided for @noRoutines.
  ///
  /// In it, this message translates to:
  /// **'Crea la prima routine e scegli i giorni in cui farla.'**
  String get noRoutines;

  /// No description provided for @warmUpTag.
  ///
  /// In it, this message translates to:
  /// **'riscaldamento'**
  String get warmUpTag;

  /// No description provided for @startRoutine.
  ///
  /// In it, this message translates to:
  /// **'Inizia {name}'**
  String startRoutine(String name);

  /// No description provided for @editRoutine.
  ///
  /// In it, this message translates to:
  /// **'Modifica routine'**
  String get editRoutine;

  /// No description provided for @deleteRoutine.
  ///
  /// In it, this message translates to:
  /// **'Elimina routine'**
  String get deleteRoutine;

  /// No description provided for @deleteRoutineTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare la routine?'**
  String get deleteRoutineTitle;

  /// No description provided for @deleteRoutineBody.
  ///
  /// In it, this message translates to:
  /// **'«{name}» sparisce anche dai giorni a cui è assegnata.'**
  String deleteRoutineBody(String name);

  /// No description provided for @discardTitle.
  ///
  /// In it, this message translates to:
  /// **'Uscire senza salvare?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In it, this message translates to:
  /// **'Le modifiche a questa routine andranno perse.'**
  String get discardBody;

  /// No description provided for @stay.
  ///
  /// In it, this message translates to:
  /// **'Resta'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get leave;

  /// No description provided for @routineName.
  ///
  /// In it, this message translates to:
  /// **'Nome routine'**
  String get routineName;

  /// No description provided for @routineNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Gambe e core'**
  String get routineNameHint;

  /// No description provided for @routineOptions.
  ///
  /// In it, this message translates to:
  /// **'Tempi e opzioni'**
  String get routineOptions;

  /// No description provided for @optionsRests.
  ///
  /// In it, this message translates to:
  /// **'Recupero {sets} tra le serie, {exercises} tra gli esercizi'**
  String optionsRests(String sets, String exercises);

  /// No description provided for @optionsReady.
  ///
  /// In it, this message translates to:
  /// **'Preparazione {time}'**
  String optionsReady(String time);

  /// No description provided for @roundCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 giro} other{{count} giri}}'**
  String roundCount(int count);

  /// No description provided for @optionsWarmUp.
  ///
  /// In it, this message translates to:
  /// **'Riscaldamento di tutti i giorni'**
  String get optionsWarmUp;

  /// No description provided for @optionsWarmUpGoesOn.
  ///
  /// In it, this message translates to:
  /// **'poi subito l\'allenamento'**
  String get optionsWarmUpGoesOn;

  /// No description provided for @whatIsIt.
  ///
  /// In it, this message translates to:
  /// **'Che cos\'è: {name}'**
  String whatIsIt(String name);

  /// No description provided for @restBetweenSetsInfo.
  ///
  /// In it, this message translates to:
  /// **'La pausa dopo ogni serie, prima della successiva dello stesso esercizio. Se un esercizio ha un recupero suo, vale quello.'**
  String get restBetweenSetsInfo;

  /// No description provided for @restBetweenExercisesInfo.
  ///
  /// In it, this message translates to:
  /// **'La pausa quando finisci un esercizio, prima di passare al prossimo.'**
  String get restBetweenExercisesInfo;

  /// No description provided for @readyInfo.
  ///
  /// In it, this message translates to:
  /// **'Il conto alla rovescia per metterti in posizione prima di ogni esercizio.'**
  String get readyInfo;

  /// No description provided for @roundsInfo.
  ///
  /// In it, this message translates to:
  /// **'Quante volte ripeti tutta la routine, dal primo all\'ultimo esercizio.'**
  String get roundsInfo;

  /// No description provided for @restBetweenExercises.
  ///
  /// In it, this message translates to:
  /// **'Recupero tra esercizi'**
  String get restBetweenExercises;

  /// No description provided for @readyBeforeEach.
  ///
  /// In it, this message translates to:
  /// **'Preparazione'**
  String get readyBeforeEach;

  /// No description provided for @readyBeforeEachLong.
  ///
  /// In it, this message translates to:
  /// **'Preparazione prima di ogni esercizio'**
  String get readyBeforeEachLong;

  /// No description provided for @off.
  ///
  /// In it, this message translates to:
  /// **'No'**
  String get off;

  /// No description provided for @warmUpRoutine.
  ///
  /// In it, this message translates to:
  /// **'Usala come riscaldamento di tutti i giorni'**
  String get warmUpRoutine;

  /// No description provided for @prependWarmUpHint.
  ///
  /// In it, this message translates to:
  /// **'Parte da sola prima del primo allenamento del giorno'**
  String get prependWarmUpHint;

  /// No description provided for @continueAfterWarmUp.
  ///
  /// In it, this message translates to:
  /// **'Parti subito con l\'allenamento'**
  String get continueAfterWarmUp;

  /// No description provided for @continueAfterWarmUpHint.
  ///
  /// In it, this message translates to:
  /// **'Alla fine del riscaldamento, senza chiederti conferma'**
  String get continueAfterWarmUpHint;

  /// No description provided for @lastWarmUpSet.
  ///
  /// In it, this message translates to:
  /// **'Ultima serie del riscaldamento'**
  String get lastWarmUpSet;

  /// No description provided for @skipWarmUp.
  ///
  /// In it, this message translates to:
  /// **'Salta il riscaldamento'**
  String get skipWarmUp;

  /// No description provided for @skipRoutineTitle.
  ///
  /// In it, this message translates to:
  /// **'Saltare «{name}»?'**
  String skipRoutineTitle(String name);

  /// No description provided for @warmUpDoneTitle.
  ///
  /// In it, this message translates to:
  /// **'Riscaldamento terminato'**
  String get warmUpDoneTitle;

  /// No description provided for @warmUpDoneQuestion.
  ///
  /// In it, this message translates to:
  /// **'Vuoi iniziare l\'allenamento di oggi?'**
  String get warmUpDoneQuestion;

  /// No description provided for @startWorkout.
  ///
  /// In it, this message translates to:
  /// **'Inizia l\'allenamento'**
  String get startWorkout;

  /// No description provided for @endAfterWarmUp.
  ///
  /// In it, this message translates to:
  /// **'Salva il riscaldamento ed esci'**
  String get endAfterWarmUp;

  /// No description provided for @alertWarmUpDoneBody.
  ///
  /// In it, this message translates to:
  /// **'Apri Stillset per iniziare l\'allenamento'**
  String get alertWarmUpDoneBody;

  /// No description provided for @exercisesHeader.
  ///
  /// In it, this message translates to:
  /// **'Esercizi · {count}'**
  String exercisesHeader(int count);

  /// No description provided for @dragToReorder.
  ///
  /// In it, this message translates to:
  /// **'trascina per riordinare'**
  String get dragToReorder;

  /// No description provided for @swipeToDelete.
  ///
  /// In it, this message translates to:
  /// **'scorri a sinistra per eliminare'**
  String get swipeToDelete;

  /// No description provided for @addExercise.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi esercizio'**
  String get addExercise;

  /// No description provided for @removeExercise.
  ///
  /// In it, this message translates to:
  /// **'Togli esercizio'**
  String get removeExercise;

  /// No description provided for @viewExercise.
  ///
  /// In it, this message translates to:
  /// **'Vedi {name}'**
  String viewExercise(String name);

  /// No description provided for @kindRepsShort.
  ///
  /// In it, this message translates to:
  /// **'rip.'**
  String get kindRepsShort;

  /// No description provided for @kindTimeShort.
  ///
  /// In it, this message translates to:
  /// **'tempo'**
  String get kindTimeShort;

  /// No description provided for @addExercises.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi esercizi'**
  String get addExercises;

  /// No description provided for @searchExercise.
  ///
  /// In it, this message translates to:
  /// **'Cerca un esercizio'**
  String get searchExercise;

  /// No description provided for @clearSearch.
  ///
  /// In it, this message translates to:
  /// **'Cancella la ricerca'**
  String get clearSearch;

  /// No description provided for @filterMuscle.
  ///
  /// In it, this message translates to:
  /// **'Muscolo'**
  String get filterMuscle;

  /// No description provided for @filterEquipment.
  ///
  /// In it, this message translates to:
  /// **'Attrezzo'**
  String get filterEquipment;

  /// No description provided for @filterClear.
  ///
  /// In it, this message translates to:
  /// **'Azzera'**
  String get filterClear;

  /// No description provided for @filterType.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get filterType;

  /// No description provided for @typeStrength.
  ///
  /// In it, this message translates to:
  /// **'Forza'**
  String get typeStrength;

  /// No description provided for @typePowerlifting.
  ///
  /// In it, this message translates to:
  /// **'Powerlifting'**
  String get typePowerlifting;

  /// No description provided for @typeOlympicLifting.
  ///
  /// In it, this message translates to:
  /// **'Pesistica'**
  String get typeOlympicLifting;

  /// No description provided for @typeStrongman.
  ///
  /// In it, this message translates to:
  /// **'Strongman'**
  String get typeStrongman;

  /// No description provided for @typeCalisthenics.
  ///
  /// In it, this message translates to:
  /// **'Calisthenics'**
  String get typeCalisthenics;

  /// No description provided for @typeFunctional.
  ///
  /// In it, this message translates to:
  /// **'Funzionale'**
  String get typeFunctional;

  /// No description provided for @typeYoga.
  ///
  /// In it, this message translates to:
  /// **'Yoga'**
  String get typeYoga;

  /// No description provided for @typePilates.
  ///
  /// In it, this message translates to:
  /// **'Pilates'**
  String get typePilates;

  /// No description provided for @typeSelfMassage.
  ///
  /// In it, this message translates to:
  /// **'Automassaggio'**
  String get typeSelfMassage;

  /// No description provided for @typeWithPartner.
  ///
  /// In it, this message translates to:
  /// **'In coppia'**
  String get typeWithPartner;

  /// No description provided for @typeOptional.
  ///
  /// In it, this message translates to:
  /// **'Tipo (facoltativo)'**
  String get typeOptional;

  /// No description provided for @typeStretching.
  ///
  /// In it, this message translates to:
  /// **'Stretching'**
  String get typeStretching;

  /// No description provided for @typeCardio.
  ///
  /// In it, this message translates to:
  /// **'Cardio'**
  String get typeCardio;

  /// No description provided for @typePlyometrics.
  ///
  /// In it, this message translates to:
  /// **'Pliometria'**
  String get typePlyometrics;

  /// No description provided for @orderCommon.
  ///
  /// In it, this message translates to:
  /// **'Più comuni'**
  String get orderCommon;

  /// No description provided for @orderName.
  ///
  /// In it, this message translates to:
  /// **'A-Z'**
  String get orderName;

  /// No description provided for @orderNameReversed.
  ///
  /// In it, this message translates to:
  /// **'Z-A'**
  String get orderNameReversed;

  /// No description provided for @orderTooltip.
  ///
  /// In it, this message translates to:
  /// **'Ordina'**
  String get orderTooltip;

  /// No description provided for @exerciseCountOf.
  ///
  /// In it, this message translates to:
  /// **'{count} di {total} esercizi'**
  String exerciseCountOf(int count, int total);

  /// No description provided for @showNExercises.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessun esercizio} =1{Mostra 1 esercizio} other{Mostra {count} esercizi}}'**
  String showNExercises(int count);

  /// No description provided for @noExercisesFound.
  ///
  /// In it, this message translates to:
  /// **'Nessun esercizio con questi filtri.'**
  String get noExercisesFound;

  /// No description provided for @all.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get all;

  /// No description provided for @createNamed.
  ///
  /// In it, this message translates to:
  /// **'Non c\'è? Crea «{name}»'**
  String createNamed(String name);

  /// No description provided for @createHint.
  ///
  /// In it, this message translates to:
  /// **'foto, muscolo e attrezzi'**
  String get createHint;

  /// No description provided for @yours.
  ///
  /// In it, this message translates to:
  /// **'tuo'**
  String get yours;

  /// No description provided for @addNExercises.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Aggiungi 1 esercizio} other{Aggiungi {count} esercizi}}'**
  String addNExercises(int count);

  /// No description provided for @exerciseNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get exerciseNameLabel;

  /// No description provided for @newExercise.
  ///
  /// In it, this message translates to:
  /// **'Nuovo esercizio'**
  String get newExercise;

  /// No description provided for @mainMuscle.
  ///
  /// In it, this message translates to:
  /// **'Muscolo principale'**
  String get mainMuscle;

  /// No description provided for @equipmentOptional.
  ///
  /// In it, this message translates to:
  /// **'Attrezzi (facoltativi)'**
  String get equipmentOptional;

  /// No description provided for @equipmentBodyOnly.
  ///
  /// In it, this message translates to:
  /// **'Corpo libero'**
  String get equipmentBodyOnly;

  /// No description provided for @equipmentDumbbell.
  ///
  /// In it, this message translates to:
  /// **'Manubri'**
  String get equipmentDumbbell;

  /// No description provided for @equipmentBarbell.
  ///
  /// In it, this message translates to:
  /// **'Bilanciere'**
  String get equipmentBarbell;

  /// No description provided for @equipmentKettlebells.
  ///
  /// In it, this message translates to:
  /// **'Kettlebell'**
  String get equipmentKettlebells;

  /// No description provided for @equipmentBands.
  ///
  /// In it, this message translates to:
  /// **'Elastici'**
  String get equipmentBands;

  /// No description provided for @equipmentCable.
  ///
  /// In it, this message translates to:
  /// **'Cavi'**
  String get equipmentCable;

  /// No description provided for @equipmentMachine.
  ///
  /// In it, this message translates to:
  /// **'Macchina'**
  String get equipmentMachine;

  /// No description provided for @equipmentEzBar.
  ///
  /// In it, this message translates to:
  /// **'Bilanciere EZ'**
  String get equipmentEzBar;

  /// No description provided for @equipmentMedicineBall.
  ///
  /// In it, this message translates to:
  /// **'Palla medica'**
  String get equipmentMedicineBall;

  /// No description provided for @equipmentExerciseBall.
  ///
  /// In it, this message translates to:
  /// **'Fitball'**
  String get equipmentExerciseBall;

  /// No description provided for @equipmentFoamRoll.
  ///
  /// In it, this message translates to:
  /// **'Foam roller'**
  String get equipmentFoamRoll;

  /// No description provided for @equipmentPullUpBar.
  ///
  /// In it, this message translates to:
  /// **'Sbarra'**
  String get equipmentPullUpBar;

  /// No description provided for @equipmentParallelBars.
  ///
  /// In it, this message translates to:
  /// **'Parallele'**
  String get equipmentParallelBars;

  /// No description provided for @equipmentPlates.
  ///
  /// In it, this message translates to:
  /// **'Dischi'**
  String get equipmentPlates;

  /// No description provided for @equipmentBox.
  ///
  /// In it, this message translates to:
  /// **'Box o step'**
  String get equipmentBox;

  /// No description provided for @equipmentSuspension.
  ///
  /// In it, this message translates to:
  /// **'Cinghie da sospensione'**
  String get equipmentSuspension;

  /// No description provided for @equipmentStretchStrap.
  ///
  /// In it, this message translates to:
  /// **'Cinghia da stretching'**
  String get equipmentStretchStrap;

  /// No description provided for @equipmentSled.
  ///
  /// In it, this message translates to:
  /// **'Slitta'**
  String get equipmentSled;

  /// No description provided for @equipmentCones.
  ///
  /// In it, this message translates to:
  /// **'Coni'**
  String get equipmentCones;

  /// No description provided for @equipmentAbWheel.
  ///
  /// In it, this message translates to:
  /// **'Ruota per addominali'**
  String get equipmentAbWheel;

  /// No description provided for @equipmentAtlasStone.
  ///
  /// In it, this message translates to:
  /// **'Pietra di Atlante'**
  String get equipmentAtlasStone;

  /// No description provided for @equipmentAtlasTrainer.
  ///
  /// In it, this message translates to:
  /// **'Attrezzo per pietra di Atlante'**
  String get equipmentAtlasTrainer;

  /// No description provided for @equipmentThickBar.
  ///
  /// In it, this message translates to:
  /// **'Bilanciere spesso'**
  String get equipmentThickBar;

  /// No description provided for @equipmentBackExtensionBench.
  ///
  /// In it, this message translates to:
  /// **'Panca per iperestensioni'**
  String get equipmentBackExtensionBench;

  /// No description provided for @equipmentBackpack.
  ///
  /// In it, this message translates to:
  /// **'Zaino'**
  String get equipmentBackpack;

  /// No description provided for @equipmentBalanceBoard.
  ///
  /// In it, this message translates to:
  /// **'Tavoletta propriocettiva'**
  String get equipmentBalanceBoard;

  /// No description provided for @equipmentBattleRope.
  ///
  /// In it, this message translates to:
  /// **'Battle rope'**
  String get equipmentBattleRope;

  /// No description provided for @equipmentBench.
  ///
  /// In it, this message translates to:
  /// **'Panca'**
  String get equipmentBench;

  /// No description provided for @equipmentBicycle.
  ///
  /// In it, this message translates to:
  /// **'Bicicletta'**
  String get equipmentBicycle;

  /// No description provided for @equipmentChains.
  ///
  /// In it, this message translates to:
  /// **'Catene'**
  String get equipmentChains;

  /// No description provided for @equipmentChair.
  ///
  /// In it, this message translates to:
  /// **'Sedia'**
  String get equipmentChair;

  /// No description provided for @equipmentCircusBell.
  ///
  /// In it, this message translates to:
  /// **'Manubrio da circo'**
  String get equipmentCircusBell;

  /// No description provided for @equipmentClimbingRope.
  ///
  /// In it, this message translates to:
  /// **'Fune per arrampicata'**
  String get equipmentClimbingRope;

  /// No description provided for @equipmentConansWheel.
  ///
  /// In it, this message translates to:
  /// **'Ruota di Conan'**
  String get equipmentConansWheel;

  /// No description provided for @equipmentDeadliftFrame.
  ///
  /// In it, this message translates to:
  /// **'Telaio con maniglie'**
  String get equipmentDeadliftFrame;

  /// No description provided for @equipmentDipBelt.
  ///
  /// In it, this message translates to:
  /// **'Cintura per zavorra'**
  String get equipmentDipBelt;

  /// No description provided for @equipmentFarmersHandles.
  ///
  /// In it, this message translates to:
  /// **'Maniglie con pesi'**
  String get equipmentFarmersHandles;

  /// No description provided for @equipmentFlotationBelt.
  ///
  /// In it, this message translates to:
  /// **'Cintura galleggiante'**
  String get equipmentFlotationBelt;

  /// No description provided for @equipmentHarness.
  ///
  /// In it, this message translates to:
  /// **'Imbracatura'**
  String get equipmentHarness;

  /// No description provided for @equipmentHeadHarness.
  ///
  /// In it, this message translates to:
  /// **'Imbracatura per la testa'**
  String get equipmentHeadHarness;

  /// No description provided for @equipmentHeavyBag.
  ///
  /// In it, this message translates to:
  /// **'Sacco da boxe'**
  String get equipmentHeavyBag;

  /// No description provided for @equipmentHurdles.
  ///
  /// In it, this message translates to:
  /// **'Ostacoli'**
  String get equipmentHurdles;

  /// No description provided for @equipmentJumpRope.
  ///
  /// In it, this message translates to:
  /// **'Corda per saltare'**
  String get equipmentJumpRope;

  /// No description provided for @equipmentKeg.
  ///
  /// In it, this message translates to:
  /// **'Barile'**
  String get equipmentKeg;

  /// No description provided for @equipmentKickboard.
  ///
  /// In it, this message translates to:
  /// **'Tavoletta da nuoto'**
  String get equipmentKickboard;

  /// No description provided for @equipmentLiftingBlock.
  ///
  /// In it, this message translates to:
  /// **'Peso con maniglia'**
  String get equipmentLiftingBlock;

  /// No description provided for @equipmentLog.
  ///
  /// In it, this message translates to:
  /// **'Tronco'**
  String get equipmentLog;

  /// No description provided for @equipmentMassageStick.
  ///
  /// In it, this message translates to:
  /// **'Bastone per massaggio'**
  String get equipmentMassageStick;

  /// No description provided for @equipmentPole.
  ///
  /// In it, this message translates to:
  /// **'Palo'**
  String get equipmentPole;

  /// No description provided for @equipmentPool.
  ///
  /// In it, this message translates to:
  /// **'Piscina'**
  String get equipmentPool;

  /// No description provided for @equipmentRings.
  ///
  /// In it, this message translates to:
  /// **'Anelli'**
  String get equipmentRings;

  /// No description provided for @equipmentRowingBoat.
  ///
  /// In it, this message translates to:
  /// **'Barca a remi'**
  String get equipmentRowingBoat;

  /// No description provided for @equipmentSandbag.
  ///
  /// In it, this message translates to:
  /// **'Sacco di sabbia'**
  String get equipmentSandbag;

  /// No description provided for @equipmentSkates.
  ///
  /// In it, this message translates to:
  /// **'Pattini'**
  String get equipmentSkates;

  /// No description provided for @equipmentSledgehammer.
  ///
  /// In it, this message translates to:
  /// **'Mazza'**
  String get equipmentSledgehammer;

  /// No description provided for @equipmentSlider.
  ///
  /// In it, this message translates to:
  /// **'Pattino scorrevole'**
  String get equipmentSlider;

  /// No description provided for @equipmentStick.
  ///
  /// In it, this message translates to:
  /// **'Bastone'**
  String get equipmentStick;

  /// No description provided for @equipmentTire.
  ///
  /// In it, this message translates to:
  /// **'Pneumatico'**
  String get equipmentTire;

  /// No description provided for @equipmentTowel.
  ///
  /// In it, this message translates to:
  /// **'Asciugamano'**
  String get equipmentTowel;

  /// No description provided for @equipmentTrapBar.
  ///
  /// In it, this message translates to:
  /// **'Trap bar'**
  String get equipmentTrapBar;

  /// No description provided for @equipmentTrekkingPoles.
  ///
  /// In it, this message translates to:
  /// **'Bastoncini da trekking'**
  String get equipmentTrekkingPoles;

  /// No description provided for @equipmentWristRoller.
  ///
  /// In it, this message translates to:
  /// **'Rullo per polsi'**
  String get equipmentWristRoller;

  /// No description provided for @equipmentYoke.
  ///
  /// In it, this message translates to:
  /// **'Giogo'**
  String get equipmentYoke;

  /// No description provided for @equipmentTagHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca o scrivi un attrezzo'**
  String get equipmentTagHint;

  /// No description provided for @removeTag.
  ///
  /// In it, this message translates to:
  /// **'Togli {name}'**
  String removeTag(String name);

  /// No description provided for @addTag.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi «{name}»'**
  String addTag(String name);

  /// No description provided for @edit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get edit;

  /// No description provided for @swipeOwnHint.
  ///
  /// In it, this message translates to:
  /// **'Scorri a destra per modificare, a sinistra per eliminare'**
  String get swipeOwnHint;

  /// No description provided for @editExercise.
  ///
  /// In it, this message translates to:
  /// **'Modifica esercizio'**
  String get editExercise;

  /// No description provided for @deleteExercise.
  ///
  /// In it, this message translates to:
  /// **'Elimina esercizio'**
  String get deleteExercise;

  /// No description provided for @deleteExerciseTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare l\'esercizio?'**
  String get deleteExerciseTitle;

  /// No description provided for @deleteExerciseBody.
  ///
  /// In it, this message translates to:
  /// **'«{name}» sparisce dall\'elenco, con la sua foto. Lo storico resta.'**
  String deleteExerciseBody(String name);

  /// No description provided for @deleteExerciseInRoutines.
  ///
  /// In it, this message translates to:
  /// **'Resta nelle routine che lo usano: {names}. Se non lo vuoi più, toglilo da lì.'**
  String deleteExerciseInRoutines(String names);

  /// No description provided for @photoOptional.
  ///
  /// In it, this message translates to:
  /// **'Foto (facoltativa)'**
  String get photoOptional;

  /// No description provided for @photoTake.
  ///
  /// In it, this message translates to:
  /// **'Scatta'**
  String get photoTake;

  /// No description provided for @photoChoose.
  ///
  /// In it, this message translates to:
  /// **'Galleria'**
  String get photoChoose;

  /// No description provided for @photoRemove.
  ///
  /// In it, this message translates to:
  /// **'Togli foto'**
  String get photoRemove;

  /// No description provided for @photoFailed.
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad aprire la foto'**
  String get photoFailed;

  /// No description provided for @photoOf.
  ///
  /// In it, this message translates to:
  /// **'Foto di {name}'**
  String photoOf(String name);

  /// No description provided for @yourExercises.
  ///
  /// In it, this message translates to:
  /// **'Tuoi'**
  String get yourExercises;

  /// No description provided for @createExercise.
  ///
  /// In it, this message translates to:
  /// **'Crea esercizio'**
  String get createExercise;

  /// No description provided for @configureExercise.
  ///
  /// In it, this message translates to:
  /// **'Configura esercizio'**
  String get configureExercise;

  /// No description provided for @reps.
  ///
  /// In it, this message translates to:
  /// **'Ripetizioni'**
  String get reps;

  /// No description provided for @timed.
  ///
  /// In it, this message translates to:
  /// **'A tempo'**
  String get timed;

  /// No description provided for @duration.
  ///
  /// In it, this message translates to:
  /// **'Durata'**
  String get duration;

  /// No description provided for @incline.
  ///
  /// In it, this message translates to:
  /// **'Pendenza'**
  String get incline;

  /// No description provided for @repsOfSet.
  ///
  /// In it, this message translates to:
  /// **'Ripetizioni serie {n}'**
  String repsOfSet(int n);

  /// No description provided for @durationOfSet.
  ///
  /// In it, this message translates to:
  /// **'Durata serie {n}'**
  String durationOfSet(int n);

  /// No description provided for @weightOfSet.
  ///
  /// In it, this message translates to:
  /// **'Peso serie {n}'**
  String weightOfSet(int n);

  /// No description provided for @inclineOfSet.
  ///
  /// In it, this message translates to:
  /// **'Pendenza serie {n}'**
  String inclineOfSet(int n);

  /// No description provided for @swipeToRemoveSet.
  ///
  /// In it, this message translates to:
  /// **'Scorri una serie verso sinistra per toglierla'**
  String get swipeToRemoveSet;

  /// No description provided for @exerciseMenu.
  ///
  /// In it, this message translates to:
  /// **'Opzioni dell\'esercizio'**
  String get exerciseMenu;

  /// No description provided for @addSetDetail.
  ///
  /// In it, this message translates to:
  /// **'Da {from} a {to}, uguale all\'ultima'**
  String addSetDetail(int from, int to);

  /// No description provided for @addSet.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi serie'**
  String get addSet;

  /// No description provided for @restBetweenSets.
  ///
  /// In it, this message translates to:
  /// **'Recupero tra le serie'**
  String get restBetweenSets;

  /// No description provided for @restBetweenSetsShort.
  ///
  /// In it, this message translates to:
  /// **'recupero {time}'**
  String restBetweenSetsShort(String time);

  /// No description provided for @sectionData.
  ///
  /// In it, this message translates to:
  /// **'Dati'**
  String get sectionData;

  /// No description provided for @importTitle.
  ///
  /// In it, this message translates to:
  /// **'Importa i dati'**
  String get importTitle;

  /// No description provided for @importTileHint.
  ///
  /// In it, this message translates to:
  /// **'Da Stillset o da un\'altra app'**
  String get importTileHint;

  /// No description provided for @importIntro.
  ///
  /// In it, this message translates to:
  /// **'Porta qui storico e routine: quello che hai già resta, e si aggiunge quello che manca.'**
  String get importIntro;

  /// No description provided for @importFormats.
  ///
  /// In it, this message translates to:
  /// **'Vanno bene il file di Stillset, un file OpenSet di qualsiasi app, il backup di GymMane, il file esportato da Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts o Alpha Progression, il CSV di openGym, oppure un CSV con data, esercizio, ripetizioni e peso.\n\nSe l\'altra app ti fa condividere il file, scegli Stillset: si apre direttamente qui.'**
  String get importFormats;

  /// No description provided for @chooseFile.
  ///
  /// In it, this message translates to:
  /// **'Scegli il file'**
  String get chooseFile;

  /// No description provided for @importReading.
  ///
  /// In it, this message translates to:
  /// **'Leggo il file…'**
  String get importReading;

  /// No description provided for @importFrom.
  ///
  /// In it, this message translates to:
  /// **'Dati di {app}'**
  String importFrom(String app);

  /// No description provided for @importWorkouts.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 allenamento} other{{count} allenamenti}}'**
  String importWorkouts(int count);

  /// No description provided for @importRange.
  ///
  /// In it, this message translates to:
  /// **'dal {from} al {to}'**
  String importRange(String from, String to);

  /// No description provided for @importNewExercises.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 esercizio nuovo tra i tuoi} other{{count} esercizi nuovi tra i tuoi}}'**
  String importNewExercises(int count);

  /// No description provided for @importRoutines.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 routine} other{{count} routine}}'**
  String importRoutines(int count);

  /// No description provided for @importWeekdays.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 giorno della settimana assegnato} other{{count} giorni della settimana assegnati}}'**
  String importWeekdays(int count);

  /// No description provided for @importSkipped.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 allenamento c\'è già e lo salto} other{{count} allenamenti ci sono già e li salto}}'**
  String importSkipped(int count);

  /// No description provided for @importNothing.
  ///
  /// In it, this message translates to:
  /// **'Niente di nuovo da importare in questo file.'**
  String get importNothing;

  /// No description provided for @importWeights.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 peso corporeo} other{{count} pesi corporei}}'**
  String importWeights(int count);

  /// No description provided for @importUnsupported.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 esercizio non ha un posto in Stillset e lo salto} other{{count} esercizi non hanno un posto in Stillset e li salto}}'**
  String importUnsupported(int count);

  /// No description provided for @importConflicts.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 cosa è diversa da quella che hai qui} other{{count} cose sono diverse da quelle che hai qui}}'**
  String importConflicts(int count);

  /// No description provided for @importProposal.
  ///
  /// In it, this message translates to:
  /// **'Ho già segnato una scelta: cambiala dove vuoi.'**
  String get importProposal;

  /// No description provided for @importKeep.
  ///
  /// In it, this message translates to:
  /// **'Resta com\'è'**
  String get importKeep;

  /// No description provided for @importTake.
  ///
  /// In it, this message translates to:
  /// **'Dal file'**
  String get importTake;

  /// No description provided for @importAll.
  ///
  /// In it, this message translates to:
  /// **'Per tutte'**
  String get importAll;

  /// No description provided for @importHere.
  ///
  /// In it, this message translates to:
  /// **'Qui: {what}'**
  String importHere(String what);

  /// No description provided for @importInFile.
  ///
  /// In it, this message translates to:
  /// **'Nel file: {what}'**
  String importInFile(String what);

  /// No description provided for @importDetails.
  ///
  /// In it, this message translates to:
  /// **'Cambiano i dettagli'**
  String get importDetails;

  /// No description provided for @importProfile.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati e le impostazioni'**
  String get importProfile;

  /// No description provided for @importButton.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get importButton;

  /// No description provided for @importDone.
  ///
  /// In it, this message translates to:
  /// **'Importazione fatta'**
  String get importDone;

  /// No description provided for @importError.
  ///
  /// In it, this message translates to:
  /// **'Non riconosco questo file. Controlla che sia uno dei formati qui sopra.'**
  String get importError;

  /// No description provided for @chooseAnother.
  ///
  /// In it, this message translates to:
  /// **'Scegli un altro file'**
  String get chooseAnother;

  /// No description provided for @sameAsRoutine.
  ///
  /// In it, this message translates to:
  /// **'Come la routine'**
  String get sameAsRoutine;

  /// No description provided for @useRoutineRest.
  ///
  /// In it, this message translates to:
  /// **'Usa quello della routine ({time})'**
  String useRoutineRest(String time);

  /// No description provided for @notes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In it, this message translates to:
  /// **'Es. peso sui talloni, schiena dritta'**
  String get notesHint;

  /// No description provided for @removeFromRoutine.
  ///
  /// In it, this message translates to:
  /// **'Togli dalla routine'**
  String get removeFromRoutine;

  /// No description provided for @imageComing.
  ///
  /// In it, this message translates to:
  /// **'Immagine in arrivo'**
  String get imageComing;

  /// No description provided for @yourNotes.
  ///
  /// In it, this message translates to:
  /// **'Le tue note'**
  String get yourNotes;

  /// No description provided for @howTo.
  ///
  /// In it, this message translates to:
  /// **'Come si fa'**
  String get howTo;

  /// No description provided for @musclesTitle.
  ///
  /// In it, this message translates to:
  /// **'Muscoli'**
  String get musclesTitle;

  /// No description provided for @musclesMain.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Principale} other{Principali}}'**
  String musclesMain(int count);

  /// No description provided for @musclesSecondary.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Secondario} other{Secondari}}'**
  String musclesSecondary(int count);

  /// No description provided for @bodyFront.
  ///
  /// In it, this message translates to:
  /// **'Davanti'**
  String get bodyFront;

  /// No description provided for @bodyBack.
  ///
  /// In it, this message translates to:
  /// **'Dietro'**
  String get bodyBack;

  /// No description provided for @addNote.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una nota'**
  String get addNote;

  /// No description provided for @endWorkoutTitle.
  ///
  /// In it, this message translates to:
  /// **'Terminare l\'allenamento?'**
  String get endWorkoutTitle;

  /// No description provided for @endWorkoutBody.
  ///
  /// In it, this message translates to:
  /// **'{done} esercizi su {total} completati · {time}'**
  String endWorkoutBody(String done, int total, String time);

  /// No description provided for @saveAndEnd.
  ///
  /// In it, this message translates to:
  /// **'Salva e termina'**
  String get saveAndEnd;

  /// No description provided for @continueWorkout.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get continueWorkout;

  /// No description provided for @discardSession.
  ///
  /// In it, this message translates to:
  /// **'Esci senza salvare'**
  String get discardSession;

  /// No description provided for @exerciseOf.
  ///
  /// In it, this message translates to:
  /// **'Esercizio {index} di {total}'**
  String exerciseOf(int index, int total);

  /// No description provided for @nextOf.
  ///
  /// In it, this message translates to:
  /// **'Prossimo: {index} di {total}'**
  String nextOf(int index, int total);

  /// No description provided for @setOf.
  ///
  /// In it, this message translates to:
  /// **'Serie {index} / {total}'**
  String setOf(int index, int total);

  /// No description provided for @setOfLong.
  ///
  /// In it, this message translates to:
  /// **'Serie {index} di {total}'**
  String setOfLong(int index, int total);

  /// No description provided for @paused.
  ///
  /// In it, this message translates to:
  /// **'In pausa'**
  String get paused;

  /// No description provided for @ready.
  ///
  /// In it, this message translates to:
  /// **'Pronto'**
  String get ready;

  /// No description provided for @work.
  ///
  /// In it, this message translates to:
  /// **'Lavoro'**
  String get work;

  /// No description provided for @timeLeft.
  ///
  /// In it, this message translates to:
  /// **'tempo che manca'**
  String get timeLeft;

  /// No description provided for @rest.
  ///
  /// In it, this message translates to:
  /// **'Recupero'**
  String get rest;

  /// No description provided for @lastTime.
  ///
  /// In it, this message translates to:
  /// **'Ultima volta: {sets} × {amount}'**
  String lastTime(String sets, String amount);

  /// No description provided for @lastTimeWeight.
  ///
  /// In it, this message translates to:
  /// **'Ultima volta: {sets} × {amount} a {weight}'**
  String lastTimeWeight(String sets, String amount, String weight);

  /// No description provided for @fewerReps.
  ///
  /// In it, this message translates to:
  /// **'Meno ripetizioni'**
  String get fewerReps;

  /// No description provided for @moreReps.
  ///
  /// In it, this message translates to:
  /// **'Più ripetizioni'**
  String get moreReps;

  /// No description provided for @target.
  ///
  /// In it, this message translates to:
  /// **'obiettivo {reps}'**
  String target(String reps);

  /// No description provided for @ofTime.
  ///
  /// In it, this message translates to:
  /// **'di {time}'**
  String ofTime(String time);

  /// No description provided for @lessWeight.
  ///
  /// In it, this message translates to:
  /// **'Meno peso'**
  String get lessWeight;

  /// No description provided for @moreWeight.
  ///
  /// In it, this message translates to:
  /// **'Più peso'**
  String get moreWeight;

  /// No description provided for @lessIncline.
  ///
  /// In it, this message translates to:
  /// **'Meno pendenza'**
  String get lessIncline;

  /// No description provided for @moreIncline.
  ///
  /// In it, this message translates to:
  /// **'Più pendenza'**
  String get moreIncline;

  /// No description provided for @tapToResume.
  ///
  /// In it, this message translates to:
  /// **'Tocca ▶ per riprendere'**
  String get tapToResume;

  /// No description provided for @startsByItself.
  ///
  /// In it, this message translates to:
  /// **'Parte in automatico'**
  String get startsByItself;

  /// No description provided for @notifyWhenRestEnds.
  ///
  /// In it, this message translates to:
  /// **'Ti avviso con una notifica quando finisce'**
  String get notifyWhenRestEnds;

  /// No description provided for @firstRepSet.
  ///
  /// In it, this message translates to:
  /// **'{n, plural, =1{Fai 1 ripetizione, poi tocca la spunta} other{Fai {n} ripetizioni, poi tocca la spunta}}'**
  String firstRepSet(int n);

  /// No description provided for @lastSet.
  ///
  /// In it, this message translates to:
  /// **'Ultima serie'**
  String get lastSet;

  /// No description provided for @thenSet.
  ///
  /// In it, this message translates to:
  /// **'Poi: serie {n}'**
  String thenSet(int n);

  /// No description provided for @thenExercise.
  ///
  /// In it, this message translates to:
  /// **'Poi: {name}'**
  String thenExercise(String name);

  /// No description provided for @automatically.
  ///
  /// In it, this message translates to:
  /// **'{text} · in automatico'**
  String automatically(String text);

  /// No description provided for @endSession.
  ///
  /// In it, this message translates to:
  /// **'Termina allenamento'**
  String get endSession;

  /// No description provided for @resume.
  ///
  /// In it, this message translates to:
  /// **'Riprendi'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In it, this message translates to:
  /// **'Pausa'**
  String get pause;

  /// No description provided for @back.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get skip;

  /// No description provided for @summaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Fatto!'**
  String get summaryTitle;

  /// No description provided for @statTime.
  ///
  /// In it, this message translates to:
  /// **'tempo'**
  String get statTime;

  /// No description provided for @statExercises.
  ///
  /// In it, this message translates to:
  /// **'esercizi'**
  String get statExercises;

  /// No description provided for @statSets.
  ///
  /// In it, this message translates to:
  /// **'serie'**
  String get statSets;

  /// No description provided for @nothingSaved.
  ///
  /// In it, this message translates to:
  /// **'Nessuna serie completata: l\'allenamento non è stato salvato.'**
  String get nothingSaved;

  /// No description provided for @exercisesDone.
  ///
  /// In it, this message translates to:
  /// **'Esercizi completati: {done} di {total}'**
  String exercisesDone(String done, int total);

  /// No description provided for @restChannel.
  ///
  /// In it, this message translates to:
  /// **'Avvisi dell\'allenamento'**
  String get restChannel;

  /// No description provided for @restChannelDescription.
  ///
  /// In it, this message translates to:
  /// **'Avvisa quando inizia una serie o un recupero, anche in un\'altra app'**
  String get restChannelDescription;

  /// No description provided for @restOverTitle.
  ///
  /// In it, this message translates to:
  /// **'Recupero finito'**
  String get restOverTitle;

  /// No description provided for @restOverBody.
  ///
  /// In it, this message translates to:
  /// **'Ora: {next}'**
  String restOverBody(String next);

  /// No description provided for @nextSetOf.
  ///
  /// In it, this message translates to:
  /// **'{name} · serie {n}'**
  String nextSetOf(String name, int n);

  /// No description provided for @sectionApp.
  ///
  /// In it, this message translates to:
  /// **'App'**
  String get sectionApp;

  /// No description provided for @exerciseDrawings.
  ///
  /// In it, this message translates to:
  /// **'Disegni degli esercizi'**
  String get exerciseDrawings;

  /// No description provided for @color.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get color;

  /// No description provided for @colorHint.
  ///
  /// In it, this message translates to:
  /// **'Il bordo è il colore dell\'esercizio, il centro quello del recupero.'**
  String get colorHint;

  /// No description provided for @colorPink.
  ///
  /// In it, this message translates to:
  /// **'Rosa'**
  String get colorPink;

  /// No description provided for @colorOrange.
  ///
  /// In it, this message translates to:
  /// **'Arancio'**
  String get colorOrange;

  /// No description provided for @colorViolet.
  ///
  /// In it, this message translates to:
  /// **'Viola'**
  String get colorViolet;

  /// No description provided for @colorBlue.
  ///
  /// In it, this message translates to:
  /// **'Azzurro'**
  String get colorBlue;

  /// No description provided for @language.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In it, this message translates to:
  /// **'Come il telefono'**
  String get languageSystem;

  /// No description provided for @languageItalian.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @languageEnglish.
  ///
  /// In it, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In it, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languagePortuguese.
  ///
  /// In it, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortuguese;

  /// No description provided for @languageGerman.
  ///
  /// In it, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageFrench.
  ///
  /// In it, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @streakWeeks.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 settimana di fila} other{{count} settimane di fila}}'**
  String streakWeeks(int count);

  /// No description provided for @weekOf.
  ///
  /// In it, this message translates to:
  /// **'Settimana {range}'**
  String weekOf(String range);

  /// No description provided for @ofPlanned.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{di 1 previsto} other{di {count} previsti}}'**
  String ofPlanned(int count);

  /// No description provided for @workoutsWord.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{allenamento} other{allenamenti}}'**
  String workoutsWord(int count);

  /// No description provided for @weekRecap.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo della settimana'**
  String get weekRecap;

  /// No description provided for @allWorkouts.
  ///
  /// In it, this message translates to:
  /// **'Tutti gli allenamenti'**
  String get allWorkouts;

  /// No description provided for @statVolume.
  ///
  /// In it, this message translates to:
  /// **'volume'**
  String get statVolume;

  /// No description provided for @sessionLine.
  ///
  /// In it, this message translates to:
  /// **'{duration} · {exercises}'**
  String sessionLine(String duration, String exercises);

  /// No description provided for @noSessions.
  ///
  /// In it, this message translates to:
  /// **'Ancora nessun allenamento. Il primo apparirà qui.'**
  String get noSessions;

  /// No description provided for @recapHeader.
  ///
  /// In it, this message translates to:
  /// **'Lunedì · riepilogo'**
  String get recapHeader;

  /// No description provided for @recapTitle.
  ///
  /// In it, this message translates to:
  /// **'La tua settimana,\n{range}'**
  String recapTitle(String range);

  /// No description provided for @workoutsDone.
  ///
  /// In it, this message translates to:
  /// **'allenamenti fatti'**
  String get workoutsDone;

  /// No description provided for @totalTime.
  ///
  /// In it, this message translates to:
  /// **'tempo totale'**
  String get totalTime;

  /// No description provided for @volumeChange.
  ///
  /// In it, this message translates to:
  /// **'volume, {change}'**
  String volumeChange(String change);

  /// No description provided for @weeksInARow.
  ///
  /// In it, this message translates to:
  /// **'settimane di fila'**
  String get weeksInARow;

  /// No description provided for @improvements.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Miglioramento} other{Miglioramenti}}'**
  String improvements(int count);

  /// No description provided for @improvementText.
  ///
  /// In it, this message translates to:
  /// **'{name}: {best} (prima {previous})'**
  String improvementText(String name, String best, String previous);

  /// No description provided for @repCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 ripetizione} other{{count} ripetizioni}}'**
  String repCount(int count);

  /// No description provided for @progressTitle.
  ///
  /// In it, this message translates to:
  /// **'Progressi'**
  String get progressTitle;

  /// No description provided for @progressHint.
  ///
  /// In it, this message translates to:
  /// **'Grafici per settimana e per esercizio'**
  String get progressHint;

  /// No description provided for @seeNewWeek.
  ///
  /// In it, this message translates to:
  /// **'Vedi la settimana che inizia'**
  String get seeNewWeek;

  /// No description provided for @deleteWorkout.
  ///
  /// In it, this message translates to:
  /// **'Elimina allenamento'**
  String get deleteWorkout;

  /// No description provided for @deleteWorkoutTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questo allenamento?'**
  String get deleteWorkoutTitle;

  /// No description provided for @deleteWorkoutBody.
  ///
  /// In it, this message translates to:
  /// **'Sparisce dallo storico e dalle statistiche.'**
  String get deleteWorkoutBody;

  /// No description provided for @setsCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 serie} other{{count} serie}}'**
  String setsCount(int count);

  /// No description provided for @ongoingChannel.
  ///
  /// In it, this message translates to:
  /// **'Allenamento in corso'**
  String get ongoingChannel;

  /// No description provided for @ongoingChannelDescription.
  ///
  /// In it, this message translates to:
  /// **'Mostra esercizio e timer mentre usi un\'altra app'**
  String get ongoingChannelDescription;

  /// No description provided for @ongoingThen.
  ///
  /// In it, this message translates to:
  /// **'Poi: {next}'**
  String ongoingThen(String next);

  /// No description provided for @resumeTitle.
  ///
  /// In it, this message translates to:
  /// **'Allenamento interrotto'**
  String get resumeTitle;

  /// No description provided for @resumeBody.
  ///
  /// In it, this message translates to:
  /// **'{title} era ancora in corso quando l\'app si è chiusa. Vuoi riprenderlo da lì?'**
  String resumeBody(String title);

  /// No description provided for @resumeContinue.
  ///
  /// In it, this message translates to:
  /// **'Riprendi'**
  String get resumeContinue;

  /// No description provided for @resumeSaved.
  ///
  /// In it, this message translates to:
  /// **'Allenamento salvato'**
  String get resumeSaved;

  /// No description provided for @sectionWorkout.
  ///
  /// In it, this message translates to:
  /// **'Allenamento'**
  String get sectionWorkout;

  /// No description provided for @prefSound.
  ///
  /// In it, this message translates to:
  /// **'Suoni'**
  String get prefSound;

  /// No description provided for @prefSoundHint.
  ///
  /// In it, this message translates to:
  /// **'Bip negli ultimi 3 secondi e a fine timer'**
  String get prefSoundHint;

  /// No description provided for @prefVibration.
  ///
  /// In it, this message translates to:
  /// **'Vibrazione'**
  String get prefVibration;

  /// No description provided for @prefVibrationHint.
  ///
  /// In it, this message translates to:
  /// **'Quando inizia una serie o un recupero'**
  String get prefVibrationHint;

  /// No description provided for @prefStartDelay.
  ///
  /// In it, this message translates to:
  /// **'Conto alla rovescia'**
  String get prefStartDelay;

  /// No description provided for @prefStartDelayHint.
  ///
  /// In it, this message translates to:
  /// **'Prima del primo esercizio'**
  String get prefStartDelayHint;

  /// No description provided for @prefStartDelayInfo.
  ///
  /// In it, this message translates to:
  /// **'Il conto alla rovescia dopo che premi «Inizia», prima del primo esercizio. Vale per tutte le routine.'**
  String get prefStartDelayInfo;

  /// No description provided for @prefKeepScreenOn.
  ///
  /// In it, this message translates to:
  /// **'Schermo sempre acceso'**
  String get prefKeepScreenOn;

  /// No description provided for @prefKeepScreenOnHint.
  ///
  /// In it, this message translates to:
  /// **'Durante l\'allenamento'**
  String get prefKeepScreenOnHint;

  /// No description provided for @duplicateRoutine.
  ///
  /// In it, this message translates to:
  /// **'Duplica routine'**
  String get duplicateRoutine;

  /// No description provided for @copyName.
  ///
  /// In it, this message translates to:
  /// **'{name} (copia)'**
  String copyName(String name);

  /// No description provided for @routineDuplicated.
  ///
  /// In it, this message translates to:
  /// **'Routine duplicata'**
  String get routineDuplicated;

  /// No description provided for @healthConnect.
  ///
  /// In it, this message translates to:
  /// **'Health Connect'**
  String get healthConnect;

  /// No description provided for @healthConnectHint.
  ///
  /// In it, this message translates to:
  /// **'Invia ogni allenamento finito alle app di salute'**
  String get healthConnectHint;

  /// No description provided for @healthConnected.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Collegato a Health Connect} =1{Collegato: 1 allenamento inviato} other{Collegato: {count} allenamenti inviati}}'**
  String healthConnected(int count);

  /// No description provided for @healthInstallTitle.
  ///
  /// In it, this message translates to:
  /// **'Serve Health Connect'**
  String get healthInstallTitle;

  /// No description provided for @healthInstallBody.
  ///
  /// In it, this message translates to:
  /// **'Installa o aggiorna Health Connect dal Play Store, poi riprova.'**
  String get healthInstallBody;

  /// No description provided for @healthInstall.
  ///
  /// In it, this message translates to:
  /// **'Apri il Play Store'**
  String get healthInstall;

  /// No description provided for @healthUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Health Connect non è disponibile su questo telefono.'**
  String get healthUnavailable;

  /// No description provided for @healthDenied.
  ///
  /// In it, this message translates to:
  /// **'Senza il permesso non posso inviare gli allenamenti.'**
  String get healthDenied;

  /// No description provided for @sectionInfo.
  ///
  /// In it, this message translates to:
  /// **'Info'**
  String get sectionInfo;

  /// No description provided for @privacyTitle.
  ///
  /// In it, this message translates to:
  /// **'Informativa sulla privacy'**
  String get privacyTitle;

  /// No description provided for @privacyTileHint.
  ///
  /// In it, this message translates to:
  /// **'Cosa fa Stillset con i tuoi dati'**
  String get privacyTileHint;

  /// No description provided for @noticesTitle.
  ///
  /// In it, this message translates to:
  /// **'Avvertenze'**
  String get noticesTitle;

  /// No description provided for @noticesTileHint.
  ///
  /// In it, this message translates to:
  /// **'Allenarsi in sicurezza e responsabilità'**
  String get noticesTileHint;

  /// No description provided for @noticesLine.
  ///
  /// In it, this message translates to:
  /// **'Disegni e testi sono indicazioni generali. Verifica gli esercizi con un personal trainer.'**
  String get noticesLine;

  /// No description provided for @noticesTrainTitle.
  ///
  /// In it, this message translates to:
  /// **'Prima di allenarti'**
  String get noticesTrainTitle;

  /// No description provided for @noticesTrainBody.
  ///
  /// In it, this message translates to:
  /// **'Disegni e testi di Stillset sono indicazioni generali: non sostituiscono un personal trainer o un medico. Verifica sempre con un personal trainer come fare un esercizio. Se hai un infortunio, un problema di salute o sei in gravidanza, chiedi prima al medico. Se senti dolore, fermati.'**
  String get noticesTrainBody;

  /// No description provided for @noticesLiabilityTitle.
  ///
  /// In it, this message translates to:
  /// **'Responsabilità'**
  String get noticesLiabilityTitle;

  /// No description provided for @noticesLiabilityBody.
  ///
  /// In it, this message translates to:
  /// **'Esercizi, pesi e intensità li scegli tu. Nei limiti consentiti dalla legge, l\'autore di Stillset non è responsabile di infortuni o altri danni derivati dall\'aver seguito disegni o testi.'**
  String get noticesLiabilityBody;

  /// No description provided for @creditsTitle.
  ///
  /// In it, this message translates to:
  /// **'Crediti'**
  String get creditsTitle;

  /// No description provided for @creditsTileHint.
  ///
  /// In it, this message translates to:
  /// **'Dati, caratteri e licenze open source'**
  String get creditsTileHint;

  /// No description provided for @privacyUpdated.
  ///
  /// In it, this message translates to:
  /// **'Aggiornata il 26 dicembre 2026'**
  String get privacyUpdated;

  /// No description provided for @privacyShortTitle.
  ///
  /// In it, this message translates to:
  /// **'In breve'**
  String get privacyShortTitle;

  /// No description provided for @privacyShortBody.
  ///
  /// In it, this message translates to:
  /// **'Stillset funziona senza account e senza internet. I tuoi dati restano sul telefono: non li raccogliamo, non li vendiamo e non li condividiamo con nessuno.'**
  String get privacyShortBody;

  /// No description provided for @privacyDeviceTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa resta sul telefono'**
  String get privacyDeviceTitle;

  /// No description provided for @privacyDeviceBody.
  ///
  /// In it, this message translates to:
  /// **'Il profilo (nome, sesso, anno o data di nascita, altezza, peso, unità di misura), le routine, il piano della settimana, gli esercizi creati da te con le loro foto, e lo storico degli allenamenti. Sono salvati nella memoria privata dell\'app e non finiscono nel backup automatico di Android. Se passi a un nuovo telefono con il trasferimento diretto di Android, arrivano lì senza passare da noi.'**
  String get privacyDeviceBody;

  /// No description provided for @privacyHealthTitle.
  ///
  /// In it, this message translates to:
  /// **'Health Connect'**
  String get privacyHealthTitle;

  /// No description provided for @privacyHealthBody.
  ///
  /// In it, this message translates to:
  /// **'Solo se lo attivi in Profilo, Stillset scrive in Health Connect ogni allenamento finito: il tipo (allenamento con i pesi), il nome della routine, l\'ora di inizio e di fine. Stillset non legge nessun dato da Health Connect. I dati non sono usati per pubblicità né condivisi con altri. Puoi spegnere l\'invio in Profilo in qualsiasi momento e togliere il permesso dalle impostazioni di Health Connect.'**
  String get privacyHealthBody;

  /// No description provided for @privacyBackupTitle.
  ///
  /// In it, this message translates to:
  /// **'Copie che esporti'**
  String get privacyBackupTitle;

  /// No description provided for @privacyBackupBody.
  ///
  /// In it, this message translates to:
  /// **'L\'app non fa copie da sola. Quando esporti i dati, il file va dove scegli tu e contiene tutto quello elencato sopra. Non è cifrato: chi può aprirlo può leggerlo.'**
  String get privacyBackupBody;

  /// No description provided for @privacyImportTitle.
  ///
  /// In it, this message translates to:
  /// **'Import da altre app'**
  String get privacyImportTitle;

  /// No description provided for @privacyImportBody.
  ///
  /// In it, this message translates to:
  /// **'Il file che scegli viene letto solo sul telefono e non viene inviato da nessuna parte.'**
  String get privacyImportBody;

  /// No description provided for @privacyNotificationsTitle.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get privacyNotificationsTitle;

  /// No description provided for @privacyNotificationsBody.
  ///
  /// In it, this message translates to:
  /// **'Le notifiche di fine recupero e quella durante l\'allenamento sono create dal telefono stesso e non passano da nessun server.'**
  String get privacyNotificationsBody;

  /// No description provided for @privacyNoTrackingTitle.
  ///
  /// In it, this message translates to:
  /// **'Niente pubblicità né tracciamento'**
  String get privacyNoTrackingTitle;

  /// No description provided for @privacyNoTrackingBody.
  ///
  /// In it, this message translates to:
  /// **'L\'app non contiene pubblicità, strumenti di analisi o tracciamento, e non si collega a internet.'**
  String get privacyNoTrackingBody;

  /// No description provided for @privacyDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Cancellare i dati'**
  String get privacyDeleteTitle;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'Ogni allenamento si può cancellare dallo Storico. Disinstallando l\'app, o cancellandone i dati dalle impostazioni di Android, viene eliminato tutto ciò che è sul telefono. I file che hai esportato restano dove li hai salvati finché non li cancelli tu.'**
  String get privacyDeleteBody;

  /// No description provided for @privacyContactTitle.
  ///
  /// In it, this message translates to:
  /// **'Contatti'**
  String get privacyContactTitle;

  /// No description provided for @privacyContactBody.
  ///
  /// In it, this message translates to:
  /// **'Per qualsiasi domanda scrivi all\'indirizzo indicato nella pagina di Stillset sul Play Store.'**
  String get privacyContactBody;

  /// No description provided for @creditsExercisesTitle.
  ///
  /// In it, this message translates to:
  /// **'Esercizi'**
  String get creditsExercisesTitle;

  /// No description provided for @creditsExercisesBody.
  ///
  /// In it, this message translates to:
  /// **'Nomi, muscoli e attrezzi degli esercizi vengono da free-exercise-db di yuhonas, nel pubblico dominio (Unlicense). I nomi tradotti sono di Stillset.'**
  String get creditsExercisesBody;

  /// No description provided for @creditsFormatTitle.
  ///
  /// In it, this message translates to:
  /// **'Formato dei dati'**
  String get creditsFormatTitle;

  /// No description provided for @creditsFormatBody.
  ///
  /// In it, this message translates to:
  /// **'Il formato degli allenamenti si basa su OpenSet di Diby (licenza MIT).'**
  String get creditsFormatBody;

  /// No description provided for @creditsFontsTitle.
  ///
  /// In it, this message translates to:
  /// **'Caratteri'**
  String get creditsFontsTitle;

  /// No description provided for @creditsFontsBody.
  ///
  /// In it, this message translates to:
  /// **'Inter (The Inter Project Authors) e Space Grotesk (The Space Grotesk Project Authors), con licenza SIL Open Font License 1.1.'**
  String get creditsFontsBody;

  /// No description provided for @creditsAppTitle.
  ///
  /// In it, this message translates to:
  /// **'Stillset'**
  String get creditsAppTitle;

  /// No description provided for @creditsAppBody.
  ///
  /// In it, this message translates to:
  /// **'Stillset è open source, con licenza Apache 2.0.'**
  String get creditsAppBody;

  /// No description provided for @creditsDrawings.
  ///
  /// In it, this message translates to:
  /// **'I disegni degli esercizi sono © Alberto Colella, tutti i diritti riservati.'**
  String get creditsDrawings;

  /// No description provided for @openSourceLicenses.
  ///
  /// In it, this message translates to:
  /// **'Licenze open source'**
  String get openSourceLicenses;

  /// No description provided for @importNoRoutinesGymMane.
  ///
  /// In it, this message translates to:
  /// **'Questo file ha solo lo storico. Per avere anche le routine usa il backup di GymMane: Impostazioni → Esporta backup (ZIP).'**
  String get importNoRoutinesGymMane;

  /// No description provided for @caloriesEstimated.
  ///
  /// In it, this message translates to:
  /// **'Calorie stimate'**
  String get caloriesEstimated;

  /// No description provided for @alertWorkBody.
  ///
  /// In it, this message translates to:
  /// **'Tocca a te'**
  String get alertWorkBody;

  /// No description provided for @alertFinishedTitle.
  ///
  /// In it, this message translates to:
  /// **'Allenamento finito'**
  String get alertFinishedTitle;

  /// No description provided for @alertFinishedBody.
  ///
  /// In it, this message translates to:
  /// **'Apri Stillset per salvarlo'**
  String get alertFinishedBody;

  /// No description provided for @notNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get notNow;

  /// No description provided for @personalBest.
  ///
  /// In it, this message translates to:
  /// **'Record: {value}'**
  String personalBest(String value);

  /// No description provided for @exportTitle.
  ///
  /// In it, this message translates to:
  /// **'Esporta i dati'**
  String get exportTitle;

  /// No description provided for @exportHint.
  ///
  /// In it, this message translates to:
  /// **'Routine, settimana e storico in un file'**
  String get exportHint;

  /// No description provided for @exportDone.
  ///
  /// In it, this message translates to:
  /// **'Dati esportati'**
  String get exportDone;

  /// No description provided for @exportFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a salvare il file'**
  String get exportFailed;

  /// No description provided for @backupReminderTitle.
  ///
  /// In it, this message translates to:
  /// **'Metti al sicuro i tuoi dati'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderBody.
  ///
  /// In it, this message translates to:
  /// **'Il backup di Android non include Stillset. Esporta i dati ogni tanto, così non li perdi se il telefono si rompe.'**
  String get backupReminderBody;

  /// No description provided for @backupReminderPro.
  ///
  /// In it, this message translates to:
  /// **'Con Pro le copie sono automatiche.'**
  String get backupReminderPro;

  /// No description provided for @backupReminderAction.
  ///
  /// In it, this message translates to:
  /// **'Esporta'**
  String get backupReminderAction;

  /// No description provided for @later.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get later;

  /// No description provided for @muscleAbdominals.
  ///
  /// In it, this message translates to:
  /// **'Addominali'**
  String get muscleAbdominals;

  /// No description provided for @muscleAbductors.
  ///
  /// In it, this message translates to:
  /// **'Abduttori'**
  String get muscleAbductors;

  /// No description provided for @muscleAdductors.
  ///
  /// In it, this message translates to:
  /// **'Adduttori'**
  String get muscleAdductors;

  /// No description provided for @muscleBiceps.
  ///
  /// In it, this message translates to:
  /// **'Bicipiti'**
  String get muscleBiceps;

  /// No description provided for @muscleCalves.
  ///
  /// In it, this message translates to:
  /// **'Polpacci'**
  String get muscleCalves;

  /// No description provided for @muscleChest.
  ///
  /// In it, this message translates to:
  /// **'Petto'**
  String get muscleChest;

  /// No description provided for @muscleForearms.
  ///
  /// In it, this message translates to:
  /// **'Avambracci'**
  String get muscleForearms;

  /// No description provided for @muscleGlutes.
  ///
  /// In it, this message translates to:
  /// **'Glutei'**
  String get muscleGlutes;

  /// No description provided for @muscleHamstrings.
  ///
  /// In it, this message translates to:
  /// **'Bicipiti femorali'**
  String get muscleHamstrings;

  /// No description provided for @muscleLats.
  ///
  /// In it, this message translates to:
  /// **'Dorsali'**
  String get muscleLats;

  /// No description provided for @muscleLowerBack.
  ///
  /// In it, this message translates to:
  /// **'Lombari'**
  String get muscleLowerBack;

  /// No description provided for @muscleMiddleBack.
  ///
  /// In it, this message translates to:
  /// **'Schiena media'**
  String get muscleMiddleBack;

  /// No description provided for @muscleNeck.
  ///
  /// In it, this message translates to:
  /// **'Collo'**
  String get muscleNeck;

  /// No description provided for @muscleQuadriceps.
  ///
  /// In it, this message translates to:
  /// **'Quadricipiti'**
  String get muscleQuadriceps;

  /// No description provided for @muscleShoulders.
  ///
  /// In it, this message translates to:
  /// **'Spalle'**
  String get muscleShoulders;

  /// No description provided for @muscleTraps.
  ///
  /// In it, this message translates to:
  /// **'Trapezi'**
  String get muscleTraps;

  /// No description provided for @muscleTriceps.
  ///
  /// In it, this message translates to:
  /// **'Tricipiti'**
  String get muscleTriceps;

  /// No description provided for @muscleUpperChest.
  ///
  /// In it, this message translates to:
  /// **'Petto alto'**
  String get muscleUpperChest;

  /// No description provided for @muscleMiddleChest.
  ///
  /// In it, this message translates to:
  /// **'Petto centrale'**
  String get muscleMiddleChest;

  /// No description provided for @muscleLowerChest.
  ///
  /// In it, this message translates to:
  /// **'Petto basso'**
  String get muscleLowerChest;

  /// No description provided for @muscleFrontDelts.
  ///
  /// In it, this message translates to:
  /// **'Deltoide anteriore'**
  String get muscleFrontDelts;

  /// No description provided for @muscleSideDelts.
  ///
  /// In it, this message translates to:
  /// **'Deltoide laterale'**
  String get muscleSideDelts;

  /// No description provided for @muscleRearDelts.
  ///
  /// In it, this message translates to:
  /// **'Deltoide posteriore'**
  String get muscleRearDelts;

  /// No description provided for @muscleObliques.
  ///
  /// In it, this message translates to:
  /// **'Obliqui'**
  String get muscleObliques;

  /// No description provided for @hintQuadriceps.
  ///
  /// In it, this message translates to:
  /// **'davanti alla coscia'**
  String get hintQuadriceps;

  /// No description provided for @hintHamstrings.
  ///
  /// In it, this message translates to:
  /// **'dietro la coscia'**
  String get hintHamstrings;

  /// No description provided for @hintGlutes.
  ///
  /// In it, this message translates to:
  /// **'sedere'**
  String get hintGlutes;

  /// No description provided for @hintCalves.
  ///
  /// In it, this message translates to:
  /// **'sotto il ginocchio'**
  String get hintCalves;

  /// No description provided for @hintAdductors.
  ///
  /// In it, this message translates to:
  /// **'interno coscia'**
  String get hintAdductors;

  /// No description provided for @hintAbductors.
  ///
  /// In it, this message translates to:
  /// **'esterno anca'**
  String get hintAbductors;

  /// No description provided for @hintLats.
  ///
  /// In it, this message translates to:
  /// **'ai lati della schiena'**
  String get hintLats;

  /// No description provided for @hintMiddleBack.
  ///
  /// In it, this message translates to:
  /// **'fra le scapole'**
  String get hintMiddleBack;

  /// No description provided for @hintTraps.
  ///
  /// In it, this message translates to:
  /// **'fra collo e spalle'**
  String get hintTraps;

  /// No description provided for @hintLowerBack.
  ///
  /// In it, this message translates to:
  /// **'in fondo alla schiena'**
  String get hintLowerBack;

  /// No description provided for @hintUpperChest.
  ///
  /// In it, this message translates to:
  /// **'verso le clavicole'**
  String get hintUpperChest;

  /// No description provided for @hintMiddleChest.
  ///
  /// In it, this message translates to:
  /// **'al centro'**
  String get hintMiddleChest;

  /// No description provided for @hintLowerChest.
  ///
  /// In it, this message translates to:
  /// **'verso le costole'**
  String get hintLowerChest;

  /// No description provided for @hintFrontDelts.
  ///
  /// In it, this message translates to:
  /// **'davanti alla spalla'**
  String get hintFrontDelts;

  /// No description provided for @hintSideDelts.
  ///
  /// In it, this message translates to:
  /// **'di lato'**
  String get hintSideDelts;

  /// No description provided for @hintRearDelts.
  ///
  /// In it, this message translates to:
  /// **'dietro la spalla'**
  String get hintRearDelts;

  /// No description provided for @hintBiceps.
  ///
  /// In it, this message translates to:
  /// **'davanti al braccio'**
  String get hintBiceps;

  /// No description provided for @hintTriceps.
  ///
  /// In it, this message translates to:
  /// **'dietro il braccio'**
  String get hintTriceps;

  /// No description provided for @hintForearms.
  ///
  /// In it, this message translates to:
  /// **'dal gomito al polso'**
  String get hintForearms;

  /// No description provided for @hintAbdominals.
  ///
  /// In it, this message translates to:
  /// **'davanti alla pancia'**
  String get hintAbdominals;

  /// No description provided for @hintObliques.
  ///
  /// In it, this message translates to:
  /// **'ai lati della pancia'**
  String get hintObliques;

  /// No description provided for @muscleGroupWhole.
  ///
  /// In it, this message translates to:
  /// **'{group}: tutto il gruppo. Se vuoi, solo:'**
  String muscleGroupWhole(String group);

  /// No description provided for @muscleGroupOnly.
  ///
  /// In it, this message translates to:
  /// **'{group}: solo'**
  String muscleGroupOnly(String group);

  /// No description provided for @groupLegs.
  ///
  /// In it, this message translates to:
  /// **'Gambe'**
  String get groupLegs;

  /// No description provided for @groupCore.
  ///
  /// In it, this message translates to:
  /// **'Core'**
  String get groupCore;

  /// No description provided for @groupChest.
  ///
  /// In it, this message translates to:
  /// **'Petto'**
  String get groupChest;

  /// No description provided for @groupBack.
  ///
  /// In it, this message translates to:
  /// **'Schiena'**
  String get groupBack;

  /// No description provided for @groupShoulders.
  ///
  /// In it, this message translates to:
  /// **'Spalle'**
  String get groupShoulders;

  /// No description provided for @groupArms.
  ///
  /// In it, this message translates to:
  /// **'Braccia'**
  String get groupArms;

  /// No description provided for @lockScreen.
  ///
  /// In it, this message translates to:
  /// **'Blocca lo schermo'**
  String get lockScreen;

  /// No description provided for @holdToUnlock.
  ///
  /// In it, this message translates to:
  /// **'Tieni premuto per sbloccare'**
  String get holdToUnlock;

  /// No description provided for @proIntro.
  ///
  /// In it, this message translates to:
  /// **'Un acquisto unico, per sempre. Il resto dell\'app resta gratis e completo.'**
  String get proIntro;

  /// No description provided for @proThanks.
  ///
  /// In it, this message translates to:
  /// **'Grazie! Pro è attivo sul tuo account e ti segue su ogni telefono.'**
  String get proThanks;

  /// No description provided for @proAutoBackupTitle.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico'**
  String get proAutoBackupTitle;

  /// No description provided for @proAutoBackupHint.
  ///
  /// In it, this message translates to:
  /// **'Una copia dopo ogni allenamento, in una cartella che scegli tu o sul tuo Google Drive.'**
  String get proAutoBackupHint;

  /// No description provided for @proEncryptedTitle.
  ///
  /// In it, this message translates to:
  /// **'Copie cifrate'**
  String get proEncryptedTitle;

  /// No description provided for @proEncryptedHint.
  ///
  /// In it, this message translates to:
  /// **'Se vuoi, si aprono solo con la tua chiave.'**
  String get proEncryptedHint;

  /// No description provided for @proStatsTitle.
  ///
  /// In it, this message translates to:
  /// **'Statistiche avanzate'**
  String get proStatsTitle;

  /// No description provided for @proStatsHint.
  ///
  /// In it, this message translates to:
  /// **'Grafici dei progressi per esercizio e per settimana.'**
  String get proStatsHint;

  /// No description provided for @proWeightTitle.
  ///
  /// In it, this message translates to:
  /// **'Andamento del peso'**
  String get proWeightTitle;

  /// No description provided for @proWeightHint.
  ///
  /// In it, this message translates to:
  /// **'Registri il peso e vedi come cambia nel tempo.'**
  String get proWeightHint;

  /// No description provided for @proColorsTitle.
  ///
  /// In it, this message translates to:
  /// **'Più colori'**
  String get proColorsTitle;

  /// No description provided for @proColorsHint.
  ///
  /// In it, this message translates to:
  /// **'Altri due colori per l\'app, oltre ad azzurro e rosa.'**
  String get proColorsHint;

  /// No description provided for @proFreeNote.
  ///
  /// In it, this message translates to:
  /// **'Routine, allenamenti, storico, importazione ed esportazione manuale restano gratis.'**
  String get proFreeNote;

  /// No description provided for @proBuy.
  ///
  /// In it, this message translates to:
  /// **'Sblocca Pro · {price}'**
  String proBuy(String price);

  /// No description provided for @proBuyNoPrice.
  ///
  /// In it, this message translates to:
  /// **'Sblocca Pro'**
  String get proBuyNoPrice;

  /// No description provided for @proOnce.
  ///
  /// In it, this message translates to:
  /// **'Pagamento unico, niente abbonamento'**
  String get proOnce;

  /// No description provided for @proRestore.
  ///
  /// In it, this message translates to:
  /// **'Hai già Pro? Controlla di nuovo'**
  String get proRestore;

  /// No description provided for @proActive.
  ///
  /// In it, this message translates to:
  /// **'Pro attivo'**
  String get proActive;

  /// No description provided for @proPrivacyShortBody.
  ///
  /// In it, this message translates to:
  /// **'Stillset funziona senza account e senza internet. I tuoi dati restano sul telefono: non li raccogliamo, non li vendiamo e non li condividiamo con nessuno. Con Stillset Pro puoi scegliere di salvarne copie in una cartella o sul tuo Google Drive.'**
  String get proPrivacyShortBody;

  /// No description provided for @proPrivacyDeviceBody.
  ///
  /// In it, this message translates to:
  /// **'Il profilo (nome, sesso, anno o data di nascita, altezza, peso, unità di misura), le routine, il piano della settimana, gli esercizi creati da te con le loro foto, lo storico degli allenamenti e quello del peso corporeo. Sono salvati nella memoria privata dell\'app e non finiscono nel backup automatico di Android. Se passi a un nuovo telefono con il trasferimento diretto di Android, arrivano lì senza passare da noi.'**
  String get proPrivacyDeviceBody;

  /// No description provided for @proPrivacyBackupTitle.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico'**
  String get proPrivacyBackupTitle;

  /// No description provided for @proPrivacyBackupBody.
  ///
  /// In it, this message translates to:
  /// **'Solo con Stillset Pro e solo se lo attivi, l\'app salva copie dei dati elencati sopra dove scegli tu, e le legge quando chiedi di ripristinarle. Noi non abbiamo accesso alle copie.\n\nIn una cartella: Stillset vede solo quella che scegli. Chi può aprirla può leggere le copie non cifrate, comprese le app che la sincronizzano altrove.\n\nSu Google Drive: le copie passano direttamente dal telefono a Google e stanno in una cartella nascosta, che le altre app non vedono. Google comunica all\'app l\'indirizzo email dell\'account scelto, che resta sul telefono per mostrarti quale stai usando. Stillset non può vedere gli altri file del tuo Drive.\n\nPuoi cifrare le copie con una chiave creata sul telefono, che salvi in un file: senza la chiave nessuno può leggerle, nemmeno Google o noi. Senza cifratura, su Drive le protegge Google come gli altri tuoi file. Se il backup di Android è attivo e cifrato end-to-end, può portare la chiave su un telefono nuovo; i tuoi dati non ci finiscono.\n\nPuoi scollegare la cartella o l\'account quando vuoi.'**
  String get proPrivacyBackupBody;

  /// No description provided for @proPrivacyNoTrackingBody.
  ///
  /// In it, this message translates to:
  /// **'L\'app non contiene pubblicità, strumenti di analisi o tracciamento. Si collega a internet solo per l\'acquisto di Stillset Pro, gestito dal Play Store, e per il backup su Google Drive, se lo colleghi.'**
  String get proPrivacyNoTrackingBody;

  /// No description provided for @proPrivacyDeleteBody.
  ///
  /// In it, this message translates to:
  /// **'Ogni allenamento si può cancellare dallo Storico. Disinstallando l\'app, o cancellandone i dati dalle impostazioni di Android, viene eliminato tutto ciò che è sul telefono. Le copie in una cartella restano lì finché non le cancelli tu. Quelle su Google Drive si cancellano dalla schermata del backup nell\'app o dalle impostazioni di Google Drive.'**
  String get proPrivacyDeleteBody;

  /// No description provided for @proTileHint.
  ///
  /// In it, this message translates to:
  /// **'Backup automatico e statistiche'**
  String get proTileHint;

  /// No description provided for @contactTitle.
  ///
  /// In it, this message translates to:
  /// **'Scrivimi'**
  String get contactTitle;

  /// No description provided for @contactHint.
  ///
  /// In it, this message translates to:
  /// **'Apre la tua app di posta'**
  String get contactHint;

  /// No description provided for @contactProYes.
  ///
  /// In it, this message translates to:
  /// **'Pro: sì, senza numero d\'ordine'**
  String get contactProYes;

  /// No description provided for @contactProNo.
  ///
  /// In it, this message translates to:
  /// **'Pro: no'**
  String get contactProNo;

  /// No description provided for @contactProOrder.
  ///
  /// In it, this message translates to:
  /// **'Pro: ordine {id}'**
  String contactProOrder(String id);

  /// No description provided for @contactNoMailApp.
  ///
  /// In it, this message translates to:
  /// **'Nessuna app di posta trovata. Scrivi a {address}'**
  String contactNoMailApp(String address);

  /// No description provided for @appVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione {version} ({build})'**
  String appVersion(String version, String build);

  /// No description provided for @duplicate.
  ///
  /// In it, this message translates to:
  /// **'Duplica'**
  String get duplicate;

  /// No description provided for @exerciseRemoved.
  ///
  /// In it, this message translates to:
  /// **'Esercizio tolto'**
  String get exerciseRemoved;

  /// No description provided for @undo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get undo;

  /// No description provided for @testProOn.
  ///
  /// In it, this message translates to:
  /// **'Pro di prova attiva (solo build di test)'**
  String get testProOn;

  /// No description provided for @testProOff.
  ///
  /// In it, this message translates to:
  /// **'Pro di prova disattivata'**
  String get testProOff;

  /// No description provided for @reminderRemindAt.
  ///
  /// In it, this message translates to:
  /// **'Ricordamelo alle'**
  String get reminderRemindAt;

  /// No description provided for @reminderHint.
  ///
  /// In it, this message translates to:
  /// **'Solo se non ti sei ancora allenato'**
  String get reminderHint;

  /// No description provided for @reminderTitle.
  ///
  /// In it, this message translates to:
  /// **'È ora di allenarti'**
  String get reminderTitle;

  /// No description provided for @reminderChannel.
  ///
  /// In it, this message translates to:
  /// **'Promemoria allenamento'**
  String get reminderChannel;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In it, this message translates to:
  /// **'Una notifica all\'ora scelta nei giorni con una routine'**
  String get reminderChannelDescription;

  /// No description provided for @reminderChangeTime.
  ///
  /// In it, this message translates to:
  /// **'Cambia orario'**
  String get reminderChangeTime;

  /// No description provided for @supersetOf.
  ///
  /// In it, this message translates to:
  /// **'Superserie · {index} di {total}'**
  String supersetOf(int index, int total);

  /// No description provided for @roundOf.
  ///
  /// In it, this message translates to:
  /// **'Giro {index} di {total}'**
  String roundOf(int index, int total);

  /// No description provided for @roundN.
  ///
  /// In it, this message translates to:
  /// **'Giro {index}'**
  String roundN(int index);

  /// No description provided for @thenNoRest.
  ///
  /// In it, this message translates to:
  /// **'Poi: {name} · senza recupero'**
  String thenNoRest(String name);

  /// No description provided for @rounds.
  ///
  /// In it, this message translates to:
  /// **'Giri'**
  String get rounds;

  /// No description provided for @superset.
  ///
  /// In it, this message translates to:
  /// **'Superserie'**
  String get superset;

  /// No description provided for @supersetHint.
  ///
  /// In it, this message translates to:
  /// **'senza recupero tra gli esercizi'**
  String get supersetHint;

  /// No description provided for @linkToNextHint.
  ///
  /// In it, this message translates to:
  /// **'Si alternano una serie ciascuno, senza recupero'**
  String get linkToNextHint;

  /// No description provided for @updateRoutineTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Aggiornare la routine?} other{Aggiornare le routine?}}'**
  String updateRoutineTitle(int count);

  /// No description provided for @updateRoutineHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca per aggiornare.'**
  String get updateRoutineHint;

  /// No description provided for @updateRoutine.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna la routine'**
  String get updateRoutine;

  /// No description provided for @routineUpdated.
  ///
  /// In it, this message translates to:
  /// **'Routine aggiornata'**
  String get routineUpdated;

  /// No description provided for @routineChangeUndone.
  ///
  /// In it, this message translates to:
  /// **'Modifica annullata'**
  String get routineChangeUndone;

  /// No description provided for @changedSets.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{serie {sets}} other{serie {sets}}}'**
  String changedSets(int count, String sets);

  /// No description provided for @anotherRoundShort.
  ///
  /// In it, this message translates to:
  /// **'Un altro giro'**
  String get anotherRoundShort;

  /// No description provided for @tryIt.
  ///
  /// In it, this message translates to:
  /// **'Prova'**
  String get tryIt;

  /// No description provided for @newRecords.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Nuovo record} other{{count} nuovi record}}'**
  String newRecords(int count);

  /// No description provided for @andMore.
  ///
  /// In it, this message translates to:
  /// **'e altri {count}'**
  String andMore(int count);

  /// No description provided for @setTypeNormal.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get setTypeNormal;

  /// No description provided for @setTypeWarmUp.
  ///
  /// In it, this message translates to:
  /// **'Riscaldamento'**
  String get setTypeWarmUp;

  /// No description provided for @setTypeFailure.
  ///
  /// In it, this message translates to:
  /// **'A cedimento'**
  String get setTypeFailure;

  /// No description provided for @setTypeDrop.
  ///
  /// In it, this message translates to:
  /// **'Drop set'**
  String get setTypeDrop;

  /// No description provided for @setTypeNormalHint.
  ///
  /// In it, this message translates to:
  /// **'Conta nei record e nello storico'**
  String get setTypeNormalHint;

  /// No description provided for @setTypeWarmUpHint.
  ///
  /// In it, this message translates to:
  /// **'Non conta nei record né nelle serie'**
  String get setTypeWarmUpHint;

  /// No description provided for @setTypeFailureHint.
  ///
  /// In it, this message translates to:
  /// **'Finché non riesci a finire un\'altra ripetizione'**
  String get setTypeFailureHint;

  /// No description provided for @setTypeDropHint.
  ///
  /// In it, this message translates to:
  /// **'Subito dopo la precedente, con meno peso, senza recupero'**
  String get setTypeDropHint;

  /// No description provided for @setTypeWarmUpShort.
  ///
  /// In it, this message translates to:
  /// **'R'**
  String get setTypeWarmUpShort;

  /// No description provided for @setTypeFailureShort.
  ///
  /// In it, this message translates to:
  /// **'C'**
  String get setTypeFailureShort;

  /// No description provided for @setTypeDropShort.
  ///
  /// In it, this message translates to:
  /// **'D'**
  String get setTypeDropShort;

  /// No description provided for @tapSetNumberHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca il numero per cambiare tipo di serie'**
  String get tapSetNumberHint;

  /// No description provided for @tapNumbersHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca un numero per scriverlo, quello della serie per cambiarne il tipo'**
  String get tapNumbersHint;

  /// No description provided for @setN.
  ///
  /// In it, this message translates to:
  /// **'Serie {n}'**
  String setN(int n);

  /// No description provided for @setTypeOfSet.
  ///
  /// In it, this message translates to:
  /// **'Tipo della serie {n}'**
  String setTypeOfSet(int n);

  /// No description provided for @ok.
  ///
  /// In it, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @date.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get date;

  /// No description provided for @lastNDays.
  ///
  /// In it, this message translates to:
  /// **'ultimi {n} giorni'**
  String lastNDays(int n);

  /// No description provided for @bodyWeight.
  ///
  /// In it, this message translates to:
  /// **'Peso corporeo'**
  String get bodyWeight;

  /// No description provided for @weightChange.
  ///
  /// In it, this message translates to:
  /// **'{change} in {days} giorni'**
  String weightChange(String change, int days);

  /// No description provided for @logWeight.
  ///
  /// In it, this message translates to:
  /// **'Registra peso'**
  String get logWeight;

  /// No description provided for @updateWeight.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna peso'**
  String get updateWeight;

  /// No description provided for @updateWeightHint.
  ///
  /// In it, this message translates to:
  /// **'Serve a stimare le calorie mentre ti alleni.'**
  String get updateWeightHint;

  /// No description provided for @weightWithPro.
  ///
  /// In it, this message translates to:
  /// **'Con Pro vedi come cambia nel tempo'**
  String get weightWithPro;

  /// No description provided for @logWeightHint.
  ///
  /// In it, this message translates to:
  /// **'Registra il peso per vedere come cambia nel tempo.'**
  String get logWeightHint;

  /// No description provided for @todayDate.
  ///
  /// In it, this message translates to:
  /// **'Oggi, {date}'**
  String todayDate(String date);

  /// No description provided for @lastWeighIn.
  ///
  /// In it, this message translates to:
  /// **'{unit} · ultima volta {weight} il {date}'**
  String lastWeighIn(String unit, String weight, String date);

  /// No description provided for @tapToType.
  ///
  /// In it, this message translates to:
  /// **'{unit} · tocca il numero per scriverlo'**
  String tapToType(String unit);

  /// No description provided for @phoneVibrationOff.
  ///
  /// In it, this message translates to:
  /// **'La vibrazione è spenta nelle impostazioni del telefono: nessuna app può vibrare. Attiva \"Usa vibrazione e feedback aptico\".'**
  String get phoneVibrationOff;

  /// No description provided for @openPhoneSettings.
  ///
  /// In it, this message translates to:
  /// **'Apri impostazioni'**
  String get openPhoneSettings;

  /// No description provided for @minimizeWorkout.
  ///
  /// In it, this message translates to:
  /// **'Torna all\'app, l\'allenamento continua'**
  String get minimizeWorkout;

  /// No description provided for @nextUp.
  ///
  /// In it, this message translates to:
  /// **'Poi: {name}'**
  String nextUp(String name);

  /// No description provided for @swapExercise.
  ///
  /// In it, this message translates to:
  /// **'Cambia con un\'alternativa'**
  String get swapExercise;

  /// No description provided for @onlyToday.
  ///
  /// In it, this message translates to:
  /// **'Solo per oggi'**
  String get onlyToday;

  /// No description provided for @onlyTodayInsteadOf.
  ///
  /// In it, this message translates to:
  /// **'Solo per oggi, al posto di {name}'**
  String onlyTodayInsteadOf(String name);

  /// No description provided for @insteadOf.
  ///
  /// In it, this message translates to:
  /// **'Al posto di'**
  String get insteadOf;

  /// No description provided for @alternativesHint.
  ///
  /// In it, this message translates to:
  /// **'Serie e recupero restano uguali. Il peso va scelto di nuovo.'**
  String get alternativesHint;

  /// No description provided for @noAlternatives.
  ///
  /// In it, this message translates to:
  /// **'Nessuna alternativa simile. Puoi cercare tra tutti gli esercizi.'**
  String get noAlternatives;

  /// No description provided for @searchAllExercises.
  ///
  /// In it, this message translates to:
  /// **'Cerca tra tutti gli esercizi'**
  String get searchAllExercises;

  /// No description provided for @backToRoutineExercise.
  ///
  /// In it, this message translates to:
  /// **'Torna a quello della routine'**
  String get backToRoutineExercise;

  /// No description provided for @alternatives.
  ///
  /// In it, this message translates to:
  /// **'Alternative'**
  String get alternatives;

  /// No description provided for @replaceWithAlternative.
  ///
  /// In it, this message translates to:
  /// **'Sostituisci con un\'alternativa'**
  String get replaceWithAlternative;

  /// No description provided for @chooseExercise.
  ///
  /// In it, this message translates to:
  /// **'Scegli un esercizio'**
  String get chooseExercise;

  /// No description provided for @chooseThisExercise.
  ///
  /// In it, this message translates to:
  /// **'Scegli questo esercizio'**
  String get chooseThisExercise;

  /// No description provided for @legLeft.
  ///
  /// In it, this message translates to:
  /// **'Gamba sinistra'**
  String get legLeft;

  /// No description provided for @legRight.
  ///
  /// In it, this message translates to:
  /// **'Gamba destra'**
  String get legRight;

  /// No description provided for @armLeft.
  ///
  /// In it, this message translates to:
  /// **'Braccio sinistro'**
  String get armLeft;

  /// No description provided for @armRight.
  ///
  /// In it, this message translates to:
  /// **'Braccio destro'**
  String get armRight;

  /// No description provided for @bodyLeft.
  ///
  /// In it, this message translates to:
  /// **'Lato sinistro'**
  String get bodyLeft;

  /// No description provided for @bodyRight.
  ///
  /// In it, this message translates to:
  /// **'Lato destro'**
  String get bodyRight;

  /// No description provided for @legLeftShort.
  ///
  /// In it, this message translates to:
  /// **'Sinistra'**
  String get legLeftShort;

  /// No description provided for @legRightShort.
  ///
  /// In it, this message translates to:
  /// **'Destra'**
  String get legRightShort;

  /// No description provided for @sideLeftShort.
  ///
  /// In it, this message translates to:
  /// **'Sinistro'**
  String get sideLeftShort;

  /// No description provided for @sideRightShort.
  ///
  /// In it, this message translates to:
  /// **'Destro'**
  String get sideRightShort;

  /// No description provided for @nowLeft.
  ///
  /// In it, this message translates to:
  /// **'Ora a sinistra'**
  String get nowLeft;

  /// No description provided for @nowRight.
  ///
  /// In it, this message translates to:
  /// **'Ora a destra'**
  String get nowRight;

  /// No description provided for @thenSide.
  ///
  /// In it, this message translates to:
  /// **'Poi: {side}'**
  String thenSide(String side);

  /// No description provided for @perSide.
  ///
  /// In it, this message translates to:
  /// **'{amount} per lato'**
  String perSide(String amount);

  /// No description provided for @inTotal.
  ///
  /// In it, this message translates to:
  /// **'{amount} in totale'**
  String inTotal(String amount);

  /// No description provided for @startFromLeft.
  ///
  /// In it, this message translates to:
  /// **'Inizia dalla sinistra'**
  String get startFromLeft;

  /// No description provided for @startFromRight.
  ///
  /// In it, this message translates to:
  /// **'Inizia dalla destra'**
  String get startFromRight;

  /// No description provided for @repsPerSide.
  ///
  /// In it, this message translates to:
  /// **'Rip. per lato'**
  String get repsPerSide;

  /// No description provided for @durationPerSide.
  ///
  /// In it, this message translates to:
  /// **'Durata per lato'**
  String get durationPerSide;

  /// No description provided for @prefStartSide.
  ///
  /// In it, this message translates to:
  /// **'Inizia da'**
  String get prefStartSide;

  /// No description provided for @prefStartSideHint.
  ///
  /// In it, this message translates to:
  /// **'Negli esercizi un lato alla volta'**
  String get prefStartSideHint;

  /// No description provided for @prefTrainedSides.
  ///
  /// In it, this message translates to:
  /// **'Lati da allenare'**
  String get prefTrainedSides;

  /// No description provided for @prefTrainedSidesHint.
  ///
  /// In it, this message translates to:
  /// **'Gambe e braccia'**
  String get prefTrainedSidesHint;

  /// No description provided for @allSides.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get allSides;

  /// No description provided for @trainedSidesBody.
  ///
  /// In it, this message translates to:
  /// **'Negli esercizi un lato alla volta l\'app ti guida solo su quelli che scegli.'**
  String get trainedSidesBody;

  /// No description provided for @trainedSidesNote.
  ///
  /// In it, this message translates to:
  /// **'Le tue routine non cambiano: se torni a \"Entrambe\", torna tutto com\'era.'**
  String get trainedSidesNote;

  /// No description provided for @bothLimbs.
  ///
  /// In it, this message translates to:
  /// **'Entrambe'**
  String get bothLimbs;

  /// No description provided for @bothArms.
  ///
  /// In it, this message translates to:
  /// **'Entrambe'**
  String get bothArms;

  /// No description provided for @bothSides.
  ///
  /// In it, this message translates to:
  /// **'Entrambi'**
  String get bothSides;

  /// No description provided for @rightAndLeft.
  ///
  /// In it, this message translates to:
  /// **'Destra e sinistra'**
  String get rightAndLeft;

  /// No description provided for @sideModeOne.
  ///
  /// In it, this message translates to:
  /// **'Un lato alla volta'**
  String get sideModeOne;

  /// No description provided for @sideModeOneHint.
  ///
  /// In it, this message translates to:
  /// **'{amount} da una parte, poi {amount} dall\'altra.'**
  String sideModeOneHint(String amount);

  /// No description provided for @sideModeAlternating.
  ///
  /// In it, this message translates to:
  /// **'Alternati'**
  String get sideModeAlternating;

  /// No description provided for @sideModeAlternatingHint.
  ///
  /// In it, this message translates to:
  /// **'Cambi a ogni ripetizione, {amount} in totale.'**
  String sideModeAlternatingHint(String amount);

  /// No description provided for @sideModeTogether.
  ///
  /// In it, this message translates to:
  /// **'Non dividere'**
  String get sideModeTogether;

  /// No description provided for @sideModeTogetherHint.
  ///
  /// In it, this message translates to:
  /// **'L\'app non distingue i lati: li conti tu.'**
  String get sideModeTogetherHint;

  /// No description provided for @sidesToDo.
  ///
  /// In it, this message translates to:
  /// **'Lati da fare'**
  String get sidesToDo;

  /// No description provided for @asInProfile.
  ///
  /// In it, this message translates to:
  /// **'Come nel Profilo'**
  String get asInProfile;

  /// No description provided for @askSidesTitle.
  ///
  /// In it, this message translates to:
  /// **'{name} si fa un lato alla volta'**
  String askSidesTitle(String name);

  /// No description provided for @askSidesBody.
  ///
  /// In it, this message translates to:
  /// **'Vuoi che l\'app ti guidi prima su un lato e poi sull\'altro? Diventa {sets}.'**
  String askSidesBody(String sets);

  /// No description provided for @askSidesNo.
  ///
  /// In it, this message translates to:
  /// **'Lascia così'**
  String get askSidesNo;

  /// No description provided for @askSidesYes.
  ///
  /// In it, this message translates to:
  /// **'Sì, dividi'**
  String get askSidesYes;

  /// No description provided for @oneSideToday.
  ///
  /// In it, this message translates to:
  /// **'Fai un lato solo'**
  String get oneSideToday;

  /// No description provided for @bothSidesToday.
  ///
  /// In it, this message translates to:
  /// **'Fai entrambi i lati'**
  String get bothSidesToday;

  /// No description provided for @onlySide.
  ///
  /// In it, this message translates to:
  /// **'solo {side}'**
  String onlySide(String side);

  /// No description provided for @verbPush.
  ///
  /// In it, this message translates to:
  /// **'Spingi'**
  String get verbPush;

  /// No description provided for @verbPull.
  ///
  /// In it, this message translates to:
  /// **'Tira'**
  String get verbPull;

  /// No description provided for @verbLift.
  ///
  /// In it, this message translates to:
  /// **'Solleva'**
  String get verbLift;

  /// No description provided for @verbSqueeze.
  ///
  /// In it, this message translates to:
  /// **'Stringi'**
  String get verbSqueeze;

  /// No description provided for @verbTwist.
  ///
  /// In it, this message translates to:
  /// **'Ruota'**
  String get verbTwist;

  /// No description provided for @verbHold.
  ///
  /// In it, this message translates to:
  /// **'Resisti'**
  String get verbHold;

  /// No description provided for @verbJump.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get verbJump;

  /// No description provided for @verbRun.
  ///
  /// In it, this message translates to:
  /// **'Corri'**
  String get verbRun;

  /// No description provided for @verbWalk.
  ///
  /// In it, this message translates to:
  /// **'Cammina'**
  String get verbWalk;

  /// No description provided for @verbPedal.
  ///
  /// In it, this message translates to:
  /// **'Pedala'**
  String get verbPedal;

  /// No description provided for @verbRow.
  ///
  /// In it, this message translates to:
  /// **'Rema'**
  String get verbRow;

  /// No description provided for @verbClimb.
  ///
  /// In it, this message translates to:
  /// **'Sali'**
  String get verbClimb;

  /// No description provided for @verbSwim.
  ///
  /// In it, this message translates to:
  /// **'Nuota'**
  String get verbSwim;

  /// No description provided for @verbToss.
  ///
  /// In it, this message translates to:
  /// **'Lancia'**
  String get verbToss;

  /// No description provided for @verbBreathe.
  ///
  /// In it, this message translates to:
  /// **'Respira'**
  String get verbBreathe;

  /// No description provided for @verbGo.
  ///
  /// In it, this message translates to:
  /// **'Vai'**
  String get verbGo;

  /// No description provided for @pauseStart.
  ///
  /// In it, this message translates to:
  /// **'Metti in pausa gli allenamenti'**
  String get pauseStart;

  /// No description provided for @pauseOtherWay.
  ///
  /// In it, this message translates to:
  /// **'Non riesci a tenere premuto?'**
  String get pauseOtherWay;

  /// No description provided for @pauseConfirm.
  ///
  /// In it, this message translates to:
  /// **'Mettere in pausa?'**
  String get pauseConfirm;

  /// No description provided for @pausedNow.
  ///
  /// In it, this message translates to:
  /// **'In pausa'**
  String get pausedNow;

  /// No description provided for @pausedTag.
  ///
  /// In it, this message translates to:
  /// **'in pausa'**
  String get pausedTag;

  /// No description provided for @pickUp.
  ///
  /// In it, this message translates to:
  /// **'Riprendi {routine} di {day}?'**
  String pickUp(String routine, String day);

  /// No description provided for @pickedUp.
  ///
  /// In it, this message translates to:
  /// **'Oggi fai {routine} di {day}'**
  String pickedUp(String routine, String day);

  /// No description provided for @todayInsteadOf.
  ///
  /// In it, this message translates to:
  /// **'Oggi, al posto di {name}'**
  String todayInsteadOf(String name);

  /// No description provided for @pauseEnd.
  ///
  /// In it, this message translates to:
  /// **'Togli la pausa'**
  String get pauseEnd;

  /// No description provided for @pauseEndConfirm.
  ///
  /// In it, this message translates to:
  /// **'Togliere la pausa?'**
  String get pauseEndConfirm;

  /// No description provided for @pausedNote.
  ///
  /// In it, this message translates to:
  /// **'Nessun promemoria finché non togli la pausa.'**
  String get pausedNote;

  /// No description provided for @holdHint.
  ///
  /// In it, this message translates to:
  /// **'tieni premuto'**
  String get holdHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
