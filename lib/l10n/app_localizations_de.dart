// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get done => 'Fertig';

  @override
  String get start => 'Starten';

  @override
  String get more => 'Mehr';

  @override
  String get less => 'Weniger';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get restDay => 'Ruhetag';

  @override
  String get newRoutine => 'Neue Routine';

  @override
  String get male => 'Mann';

  @override
  String get female => 'Frau';

  @override
  String get nonBinary => 'Nichtbinär / keine Angabe';

  @override
  String get unitsMetric => 'kg · cm';

  @override
  String get unitsImperial => 'lb · in';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen',
      one: '1 Übung',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return 'etwa $minutes min';
  }

  @override
  String setsSummary(String sets, String amount) {
    return '$sets × $amount';
  }

  @override
  String get tabWeek => 'Woche';

  @override
  String get tabRoutines => 'Routinen';

  @override
  String get tabExercises => 'Übungen';

  @override
  String get tabHistory => 'Verlauf';

  @override
  String get tabProfile => 'Profil';

  @override
  String get alertsIntroTitle => 'Ich sag dir, wann du dran bist';

  @override
  String get alertsIntroBody =>
      'Mit einer Benachrichtigung, auch bei ausgeschaltetem Display oder in einer anderen App.';

  @override
  String get alertsIntroAllow => 'Einschalten';

  @override
  String get alertsIntroExact =>
      'Damit sie pünktlich kommt, fragt Android auch nach der Berechtigung „Wecker und Erinnerungen“.';

  @override
  String get tutorialIntroTitle => 'Ich zeig dir die ersten Schritte';

  @override
  String get tutorialIntroTurn =>
      'Zieh den Punkt am Kreis entlang,\neinmal ganz herum.';

  @override
  String get tutorialIntroStart => 'Zeig mir, wie';

  @override
  String get tutorialLeaveTitle => 'Tutorial beenden?';

  @override
  String get tutorialLeaveStay => 'Weitermachen';

  @override
  String get tutorialLeaveConfirm => 'Beenden';

  @override
  String get alertsOffNote =>
      'Benachrichtigungen sind aus: Bei ausgeschaltetem Display oder in einer anderen App bekommst du keine Trainingshinweise.';

  @override
  String get alertsLateNote =>
      'Die Trainingshinweise können verspätet kommen. Erlaube „Wecker und Erinnerungen“.';

  @override
  String get onboardingBody =>
      'Mit den Daten werden die Kalorien geschätzt. Sie bleiben auf deinem Handy.';

  @override
  String get yourGender => 'Dein Geschlecht';

  @override
  String get yourUnits => 'Kilo oder Pfund?';

  @override
  String get yourUnitsBody => 'Du kannst es im Profil ändern.';

  @override
  String get yourHeight => 'Deine Größe';

  @override
  String slideToChoose(Object button) {
    return 'Zieh den Punkt am Kreis entlang. Wenn du deine Antwort siehst, tippe auf $button.';
  }

  @override
  String turnToChoose(Object button) {
    return 'Zieh den Punkt am Kreis entlang und tippe auf $button.';
  }

  @override
  String get yourWeight => 'Dein Gewicht';

  @override
  String get yourWeightBody =>
      'Zieh den Punkt. Mit − und + stellst du die Dezimalen ein.';

  @override
  String get yourBirthYear => 'Dein Geburtsjahr';

  @override
  String get yourBirthYearBody => 'Das Jahr reicht.';

  @override
  String get turnTheRing => 'Dreh den Kreis';

  @override
  String get turnForDays => 'Zieh den Punkt, um andere Tage zu sehen';

  @override
  String get firstDaysTitle => 'Wähle deinen ersten Trainingstag';

  @override
  String get firstDaysBody =>
      'Zieh den Punkt auf einen Tag und heb den Finger. Wiederhole das für weitere Tage.';

  @override
  String firstDaysNote(Object week) {
    return 'Für die anderen Tage kannst du auf dem Bildschirm „$week“ andere Routinen erstellen.';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get firstExercisesTitle => 'Wähle die Übungen';

  @override
  String firstExercisesBody(Object name) {
    return 'Tippe auf die Übungen für „$name“.';
  }

  @override
  String get firstRoutineTitle => 'Erstelle deine erste Routine';

  @override
  String get firstRoutineBody =>
      'Eine Routine enthält die Übungen eines Trainings. Gib ihr einen Namen oder lass diesen.';

  @override
  String get firstRoutineNote => 'Danach wählst du ihre Tage und ihre Übungen.';

  @override
  String get myRoutine => 'Meine Routine';

  @override
  String get goOn => 'Weiter';

  @override
  String stepOf(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get name => 'Name';

  @override
  String get gender => 'Geschlecht';

  @override
  String get birthYear => 'Geburtsjahr';

  @override
  String get birthYearHint => 'Jahr auswählen';

  @override
  String get birthDay => 'Tag und Monat';

  @override
  String get birthDayHint => 'Optional';

  @override
  String get addBirthYear => 'Geburtsjahr hinzufügen';

  @override
  String get addName => 'Namen hinzufügen';

  @override
  String get completeYourData => 'Daten vervollständigen';

  @override
  String get addWeight => 'Gewicht hinzufügen';

  @override
  String get addWeightHint =>
      'Füge dein Gewicht hinzu, um die Kalorien zu schätzen.';

  @override
  String get editProfile => 'Deine Daten';

  @override
  String get editProfileHint =>
      'Mit Geschlecht, Geburtsjahr und Größe werden zusammen mit dem Gewicht beim Training die Kalorien geschätzt.';

  @override
  String get units => 'Maßeinheiten';

  @override
  String get height => 'Größe';

  @override
  String get weight => 'Gewicht';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get today => 'Heute';

  @override
  String changeDay(String day) {
    return 'Routinen für $day ändern';
  }

  @override
  String addToDay(String day) {
    return 'Routine für $day hinzufügen';
  }

  @override
  String whatOnDay(String day) {
    return 'Was machst du am $day?';
  }

  @override
  String get editDayHint => 'Tippe auf + zum Hinzufügen, auf − zum Entfernen.';

  @override
  String get finishEditing => 'Fertig';

  @override
  String everyWeekday(String day) {
    return 'Jeden $day';
  }

  @override
  String get backToToday => 'Zurück zu heute';

  @override
  String get fromNextWeek => 'Gilt ab nächster Woche.';

  @override
  String get changesUndone => 'Änderungen verworfen';

  @override
  String addNamed(String name) {
    return '$name hinzufügen';
  }

  @override
  String removeNamed(String name) {
    return '$name entfernen';
  }

  @override
  String get routineDays => 'Tage';

  @override
  String get oneWorkout => 'Ein einziges Training';

  @override
  String get separateWorkouts => 'Getrennte Trainings';

  @override
  String get minutesWord => 'Minuten';

  @override
  String minutesDoneWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Minuten trainiert',
      one: 'Minute trainiert',
    );
    return '$_temp0';
  }

  @override
  String get nothingPlanned => 'Nichts geplant.';

  @override
  String sessionOf(int index, int total) {
    return '$index von $total';
  }

  @override
  String thenSession(String names, String exercises) {
    return 'Danach: $names · $exercises';
  }

  @override
  String get thisWeekOnlyTag => 'nur diese Woche';

  @override
  String get linkToNext => 'Supersatz mit der nächsten Übung';

  @override
  String get thisWeekOnly => 'Nur diese Woche';

  @override
  String get allDays => 'Jeden Tag';

  @override
  String get daysKept => 'Diese Woche unverändert';

  @override
  String get noRoutines => 'Erstelle deine erste Routine und wähle ihre Tage.';

  @override
  String get warmUpTag => 'Aufwärmen';

  @override
  String startRoutine(String name) {
    return '$name starten';
  }

  @override
  String get editRoutine => 'Routine ändern';

  @override
  String get deleteRoutine => 'Routine löschen';

  @override
  String get deleteRoutineTitle => 'Diese Routine löschen?';

  @override
  String deleteRoutineBody(String name) {
    return '„$name“ wird auch von den Tagen entfernt, denen sie zugewiesen ist.';
  }

  @override
  String get discardTitle => 'Ohne Speichern verlassen?';

  @override
  String get discardBody =>
      'Deine Änderungen an dieser Routine gehen verloren.';

  @override
  String get stay => 'Bleiben';

  @override
  String get leave => 'Verlassen';

  @override
  String get routineName => 'Name der Routine';

  @override
  String get routineNameHint => 'z. B. Beine und Core';

  @override
  String get routineOptions => 'Zeiten und Optionen';

  @override
  String optionsRests(String sets, String exercises) {
    return 'Pause $sets zwischen Sätzen, $exercises zwischen Übungen';
  }

  @override
  String optionsReady(String time) {
    return 'Vorbereitung $time';
  }

  @override
  String roundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden',
      one: '1 Runde',
    );
    return '$_temp0';
  }

  @override
  String get optionsWarmUp => 'Aufwärmen für jeden Tag';

  @override
  String get optionsWarmUpGoesOn => 'dann direkt zum Training';

  @override
  String whatIsIt(String name) {
    return 'Was ist das: $name';
  }

  @override
  String get restBetweenSetsInfo =>
      'Die Pause nach jedem Satz, vor dem nächsten derselben Übung. Hat eine Übung eine eigene Pause, gilt diese.';

  @override
  String get restBetweenExercisesInfo =>
      'Die Pause nach einer Übung, bevor es mit der nächsten weitergeht.';

  @override
  String get readyInfo =>
      'Der Countdown, um vor jeder Übung in Position zu gehen.';

  @override
  String get roundsInfo =>
      'Wie oft du die ganze Routine wiederholst, von der ersten bis zur letzten Übung.';

  @override
  String get restBetweenExercises => 'Pause zwischen Übungen';

  @override
  String get readyBeforeEach => 'Vorbereitung';

  @override
  String get readyBeforeEachLong => 'Vorbereitungs-Countdown vor jeder Übung';

  @override
  String get off => 'Aus';

  @override
  String get warmUpRoutine => 'Jeden Tag zum Aufwärmen verwenden';

  @override
  String get prependWarmUpHint =>
      'Startet von selbst vor dem ersten Training des Tages';

  @override
  String get continueAfterWarmUp => 'Direkt mit dem Training weitermachen';

  @override
  String get continueAfterWarmUpHint => 'Nach dem Aufwärmen, ohne nachzufragen';

  @override
  String get lastWarmUpSet => 'Letzter Satz des Aufwärmens';

  @override
  String get skipWarmUp => 'Aufwärmen überspringen';

  @override
  String skipRoutineTitle(String name) {
    return '„$name“ überspringen?';
  }

  @override
  String get warmUpDoneTitle => 'Aufwärmen geschafft';

  @override
  String get warmUpDoneQuestion => 'Möchtest du das heutige Training starten?';

  @override
  String get startWorkout => 'Training starten';

  @override
  String get endAfterWarmUp => 'Aufwärmen speichern und beenden';

  @override
  String get alertWarmUpDoneBody =>
      'Öffne Stillset, um das Training zu starten';

  @override
  String exercisesHeader(int count) {
    return 'Übungen · $count';
  }

  @override
  String get dragToReorder => 'zum Sortieren ziehen';

  @override
  String get swipeToDelete => 'zum Löschen nach links wischen';

  @override
  String get addExercise => 'Übung hinzufügen';

  @override
  String get removeExercise => 'Übung entfernen';

  @override
  String viewExercise(String name) {
    return '$name ansehen';
  }

  @override
  String get kindRepsShort => 'Wdh.';

  @override
  String get kindTimeShort => 'Zeit';

  @override
  String get addExercises => 'Übungen hinzufügen';

  @override
  String get searchExercise => 'Übungen suchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get filterMuscle => 'Muskel';

  @override
  String get filterEquipment => 'Gerät';

  @override
  String get filterClear => 'Zurücksetzen';

  @override
  String get filterType => 'Art';

  @override
  String get typeStrength => 'Kraft';

  @override
  String get typePowerlifting => 'Powerlifting';

  @override
  String get typeOlympicLifting => 'Gewichtheben';

  @override
  String get typeStrongman => 'Strongman';

  @override
  String get typeCalisthenics => 'Calisthenics';

  @override
  String get typeFunctional => 'Funktionell';

  @override
  String get typeYoga => 'Yoga';

  @override
  String get typePilates => 'Pilates';

  @override
  String get typeSelfMassage => 'Selbstmassage';

  @override
  String get typeWithPartner => 'Zu zweit';

  @override
  String get typeOptional => 'Art (optional)';

  @override
  String get typeStretching => 'Dehnen';

  @override
  String get typeCardio => 'Cardio';

  @override
  String get typePlyometrics => 'Plyometrie';

  @override
  String get orderCommon => 'Häufigste';

  @override
  String get orderName => 'A-Z';

  @override
  String get orderNameReversed => 'Z-A';

  @override
  String get orderTooltip => 'Sortieren';

  @override
  String exerciseCountOf(int count, int total) {
    return '$count von $total Übungen';
  }

  @override
  String showNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen anzeigen',
      one: '1 Übung anzeigen',
      zero: 'Keine Übungen',
    );
    return '$_temp0';
  }

  @override
  String get noExercisesFound => 'Keine Übungen mit diesen Filtern.';

  @override
  String get all => 'Alle';

  @override
  String createNamed(String name) {
    return 'Nicht dabei? „$name“ erstellen';
  }

  @override
  String get createHint => 'Foto, Muskel und Gerät';

  @override
  String get yours => 'deine';

  @override
  String addNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen hinzufügen',
      one: '1 Übung hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get exerciseNameLabel => 'Name';

  @override
  String get newExercise => 'Neue Übung';

  @override
  String get mainMuscle => 'Hauptmuskel';

  @override
  String get equipmentOptional => 'Gerät (optional)';

  @override
  String get equipmentBodyOnly => 'Körpergewicht';

  @override
  String get equipmentDumbbell => 'Kurzhanteln';

  @override
  String get equipmentBarbell => 'Langhantel';

  @override
  String get equipmentKettlebells => 'Kettlebell';

  @override
  String get equipmentBands => 'Bänder';

  @override
  String get equipmentCable => 'Kabelzug';

  @override
  String get equipmentMachine => 'Maschine';

  @override
  String get equipmentEzBar => 'SZ-Stange';

  @override
  String get equipmentMedicineBall => 'Medizinball';

  @override
  String get equipmentExerciseBall => 'Gymnastikball';

  @override
  String get equipmentFoamRoll => 'Faszienrolle';

  @override
  String get equipmentPullUpBar => 'Klimmzugstange';

  @override
  String get equipmentParallelBars => 'Dipbarren';

  @override
  String get equipmentPlates => 'Hantelscheiben';

  @override
  String get equipmentBox => 'Box oder Step';

  @override
  String get equipmentSuspension => 'Schlingentrainer';

  @override
  String get equipmentStretchStrap => 'Dehngurt';

  @override
  String get equipmentSled => 'Schlitten';

  @override
  String get equipmentCones => 'Hütchen';

  @override
  String get equipmentAbWheel => 'Bauchroller';

  @override
  String get equipmentAtlasStone => 'Atlasstein';

  @override
  String get equipmentAtlasTrainer => 'Atlasstein-Trainer';

  @override
  String get equipmentThickBar => 'Dicke Stange';

  @override
  String get equipmentBackExtensionBench => 'Hyperextensionsbank';

  @override
  String get equipmentBackpack => 'Rucksack';

  @override
  String get equipmentBalanceBoard => 'Balanceboard';

  @override
  String get equipmentBattleRope => 'Battle Rope';

  @override
  String get equipmentBench => 'Bank';

  @override
  String get equipmentBicycle => 'Fahrrad';

  @override
  String get equipmentChains => 'Ketten';

  @override
  String get equipmentChair => 'Stuhl';

  @override
  String get equipmentCircusBell => 'Circus-Hantel';

  @override
  String get equipmentClimbingRope => 'Kletterseil';

  @override
  String get equipmentConansWheel => 'Conan\'s Wheel';

  @override
  String get equipmentDeadliftFrame => 'Rahmen mit Griffen';

  @override
  String get equipmentDipBelt => 'Dipgürtel';

  @override
  String get equipmentFarmersHandles => 'Farmer\'s-Walk-Griffe';

  @override
  String get equipmentFlotationBelt => 'Auftriebsgürtel';

  @override
  String get equipmentHarness => 'Geschirr';

  @override
  String get equipmentHeadHarness => 'Kopfgeschirr';

  @override
  String get equipmentHeavyBag => 'Boxsack';

  @override
  String get equipmentHurdles => 'Hürden';

  @override
  String get equipmentJumpRope => 'Springseil';

  @override
  String get equipmentKeg => 'Fass';

  @override
  String get equipmentKickboard => 'Schwimmbrett';

  @override
  String get equipmentLiftingBlock => 'Gewicht mit Griff';

  @override
  String get equipmentLog => 'Baumstamm';

  @override
  String get equipmentMassageStick => 'Massagestab';

  @override
  String get equipmentPole => 'Stange';

  @override
  String get equipmentPool => 'Schwimmbecken';

  @override
  String get equipmentRings => 'Ringe';

  @override
  String get equipmentRowingBoat => 'Ruderboot';

  @override
  String get equipmentSandbag => 'Sandsack';

  @override
  String get equipmentSkates => 'Rollschuhe';

  @override
  String get equipmentSledgehammer => 'Vorschlaghammer';

  @override
  String get equipmentSlider => 'Gleiter';

  @override
  String get equipmentStick => 'Stab';

  @override
  String get equipmentTire => 'Reifen';

  @override
  String get equipmentTowel => 'Handtuch';

  @override
  String get equipmentTrapBar => 'Trap-Bar';

  @override
  String get equipmentTrekkingPoles => 'Wanderstöcke';

  @override
  String get equipmentWristRoller => 'Handgelenkroller';

  @override
  String get equipmentYoke => 'Yoke-Rahmen';

  @override
  String get equipmentTagHint => 'Gerät suchen oder eintippen';

  @override
  String removeTag(String name) {
    return '$name entfernen';
  }

  @override
  String addTag(String name) {
    return '„$name“ hinzufügen';
  }

  @override
  String get edit => 'Bearbeiten';

  @override
  String get swipeOwnHint =>
      'Nach rechts wischen zum Bearbeiten, nach links zum Löschen';

  @override
  String get editExercise => 'Übung bearbeiten';

  @override
  String get deleteExercise => 'Übung löschen';

  @override
  String get deleteExerciseTitle => 'Übung löschen?';

  @override
  String deleteExerciseBody(String name) {
    return '„$name“ verschwindet mit dem Foto aus der Liste. Dein Verlauf bleibt.';
  }

  @override
  String deleteExerciseInRoutines(String names) {
    return 'In diesen Routinen bleibt sie: $names. Entferne sie dort, wenn du sie nicht mehr willst.';
  }

  @override
  String get photoOptional => 'Foto (optional)';

  @override
  String get photoTake => 'Foto aufnehmen';

  @override
  String get photoChoose => 'Galerie';

  @override
  String get photoRemove => 'Foto entfernen';

  @override
  String get photoFailed => 'Foto konnte nicht geöffnet werden';

  @override
  String photoOf(String name) {
    return 'Foto von $name';
  }

  @override
  String get yourExercises => 'Deine';

  @override
  String get createExercise => 'Übung erstellen';

  @override
  String get configureExercise => 'Übung einstellen';

  @override
  String get reps => 'Wiederholungen';

  @override
  String get timed => 'Auf Zeit';

  @override
  String get duration => 'Dauer';

  @override
  String get incline => 'Steigung';

  @override
  String repsOfSet(int n) {
    return 'Wiederholungen, Satz $n';
  }

  @override
  String durationOfSet(int n) {
    return 'Dauer, Satz $n';
  }

  @override
  String weightOfSet(int n) {
    return 'Gewicht, Satz $n';
  }

  @override
  String inclineOfSet(int n) {
    return 'Steigung, Satz $n';
  }

  @override
  String get swipeToRemoveSet =>
      'Wische einen Satz nach links, um ihn zu entfernen';

  @override
  String get exerciseMenu => 'Optionen der Übung';

  @override
  String addSetDetail(int from, int to) {
    return 'Von $from auf $to, wie der letzte';
  }

  @override
  String get addSet => 'Satz hinzufügen';

  @override
  String get restBetweenSets => 'Pause zwischen Sätzen';

  @override
  String restBetweenSetsShort(String time) {
    return 'Pause $time';
  }

  @override
  String get sectionData => 'Daten';

  @override
  String get importTitle => 'Daten importieren';

  @override
  String get importTileHint => 'Aus Stillset oder einer anderen App';

  @override
  String get importIntro =>
      'Hol dir deinen Verlauf und deine Routinen: Was du schon hast, bleibt, und was fehlt, kommt dazu.';

  @override
  String get importFormats =>
      'Möglich sind eine Stillset-Datei, eine OpenSet-Datei aus jeder App, ein GymMane-Backup, die exportierte Datei von Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts oder Alpha Progression, die CSV-Datei von openGym oder jede CSV-Datei mit Datum, Übung, Wiederholungen und Gewicht.\n\nWenn du die Datei in der anderen App teilen kannst, wähle Stillset: Sie öffnet sich direkt hier.';

  @override
  String get chooseFile => 'Datei auswählen';

  @override
  String get importReading => 'Datei wird gelesen…';

  @override
  String importFrom(String app) {
    return 'Daten aus $app';
  }

  @override
  String importWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainings',
      one: '1 Training',
    );
    return '$_temp0';
  }

  @override
  String importRange(String from, String to) {
    return 'von $from bis $to';
  }

  @override
  String importNewExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Übungen unter deinen',
      one: '1 neue Übung unter deinen',
    );
    return '$_temp0';
  }

  @override
  String importRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '1 Routine',
    );
    return '$_temp0';
  }

  @override
  String importWeekdays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochentage zugewiesen',
      one: '1 Wochentag zugewiesen',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainings sind schon da und werden übersprungen',
      one: '1 Training ist schon da und wird übersprungen',
    );
    return '$_temp0';
  }

  @override
  String get importNothing =>
      'In dieser Datei gibt es nichts Neues zu importieren.';

  @override
  String importWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Körpergewichte',
      one: '1 Körpergewicht',
    );
    return '$_temp0';
  }

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Übungen haben in Stillset keinen Platz und werden ausgelassen',
      one: '1 Übung hat in Stillset keinen Platz und wird ausgelassen',
    );
    return '$_temp0';
  }

  @override
  String importConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sachen sind anders als hier',
      one: '1 Sache ist anders als hier',
    );
    return '$_temp0';
  }

  @override
  String get importProposal =>
      'Eine Auswahl ist schon markiert: Ändere sie, wo du willst.';

  @override
  String get importKeep => 'Bleibt so';

  @override
  String get importTake => 'Aus der Datei';

  @override
  String get importAll => 'Für alle';

  @override
  String importHere(String what) {
    return 'Hier: $what';
  }

  @override
  String importInFile(String what) {
    return 'In der Datei: $what';
  }

  @override
  String get importDetails => 'Die Details sind anders';

  @override
  String get importProfile => 'Deine Daten und Einstellungen';

  @override
  String get importButton => 'Importieren';

  @override
  String get importDone => 'Import abgeschlossen';

  @override
  String get importError =>
      'Diese Datei kann ich nicht lesen. Prüfe, ob sie eines der oben genannten Formate hat.';

  @override
  String get chooseAnother => 'Andere Datei auswählen';

  @override
  String get sameAsRoutine => 'Wie in der Routine';

  @override
  String useRoutineRest(String time) {
    return 'Wert der Routine verwenden ($time)';
  }

  @override
  String get notes => 'Notizen';

  @override
  String get notesHint => 'z. B. Gewicht auf den Fersen, Rücken gerade';

  @override
  String get removeFromRoutine => 'Aus der Routine entfernen';

  @override
  String get imageComing => 'Bild kommt bald';

  @override
  String get yourNotes => 'Deine Notizen';

  @override
  String get howTo => 'So geht’s';

  @override
  String get musclesTitle => 'Muskeln';

  @override
  String musclesMain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hauptmuskeln',
      one: 'Hauptmuskel',
    );
    return '$_temp0';
  }

  @override
  String musclesSecondary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unterstützend',
      one: 'Unterstützend',
    );
    return '$_temp0';
  }

  @override
  String get bodyFront => 'Vorne';

  @override
  String get bodyBack => 'Hinten';

  @override
  String get addNote => 'Notiz hinzufügen';

  @override
  String get endWorkoutTitle => 'Training beenden?';

  @override
  String endWorkoutBody(String done, int total, String time) {
    return '$done von $total Übungen erledigt · $time';
  }

  @override
  String get saveAndEnd => 'Speichern und beenden';

  @override
  String get continueWorkout => 'Weiter';

  @override
  String get discardSession => 'Ohne Speichern beenden';

  @override
  String exerciseOf(int index, int total) {
    return 'Übung $index von $total';
  }

  @override
  String nextOf(int index, int total) {
    return 'Als Nächstes: $index von $total';
  }

  @override
  String setOf(int index, int total) {
    return 'Satz $index / $total';
  }

  @override
  String setOfLong(int index, int total) {
    return 'Satz $index von $total';
  }

  @override
  String get paused => 'Pausiert';

  @override
  String get ready => 'Bereit machen';

  @override
  String get work => 'Training';

  @override
  String get timeLeft => 'verbleibende Zeit';

  @override
  String get rest => 'Pause';

  @override
  String lastTime(String sets, String amount) {
    return 'Letztes Mal: $sets × $amount';
  }

  @override
  String lastTimeWeight(String sets, String amount, String weight) {
    return 'Letztes Mal: $sets × $amount mit $weight';
  }

  @override
  String get fewerReps => 'Weniger Wiederholungen';

  @override
  String get moreReps => 'Mehr Wiederholungen';

  @override
  String target(String reps) {
    return 'Ziel $reps';
  }

  @override
  String ofTime(String time) {
    return 'von $time';
  }

  @override
  String get lessWeight => 'Weniger Gewicht';

  @override
  String get moreWeight => 'Mehr Gewicht';

  @override
  String get lessIncline => 'Weniger Steigung';

  @override
  String get moreIncline => 'Mehr Steigung';

  @override
  String get tapToResume => 'Tippe auf ▶, um weiterzumachen';

  @override
  String get startsByItself => 'Startet von selbst';

  @override
  String get notifyWhenRestEnds =>
      'Du bekommst eine Benachrichtigung, wenn sie endet';

  @override
  String firstRepSet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mach $n Wiederholungen, dann tippe auf das Häkchen',
      one: 'Mach 1 Wiederholung, dann tippe auf das Häkchen',
    );
    return '$_temp0';
  }

  @override
  String get lastSet => 'Letzter Satz';

  @override
  String thenSet(int n) {
    return 'Danach: Satz $n';
  }

  @override
  String thenExercise(String name) {
    return 'Danach: $name';
  }

  @override
  String automatically(String text) {
    return '$text · automatisch';
  }

  @override
  String get endSession => 'Training beenden';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get pause => 'Pausieren';

  @override
  String get back => 'Zurück';

  @override
  String get skip => 'Überspringen';

  @override
  String get summaryTitle => 'Geschafft!';

  @override
  String get statTime => 'Zeit';

  @override
  String get statExercises => 'Übungen';

  @override
  String get statSets => 'Sätze';

  @override
  String get nothingSaved =>
      'Kein Satz abgeschlossen: Das Training wurde nicht gespeichert.';

  @override
  String exercisesDone(String done, int total) {
    return 'Übungen erledigt: $done von $total';
  }

  @override
  String get restChannel => 'Trainingshinweise';

  @override
  String get restChannelDescription =>
      'Sagt dir, wann ein Satz oder eine Pause beginnt, auch in einer anderen App';

  @override
  String get restOverTitle => 'Pause vorbei';

  @override
  String restOverBody(String next) {
    return 'Jetzt: $next';
  }

  @override
  String nextSetOf(String name, int n) {
    return '$name · Satz $n';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get exerciseDrawings => 'Übungszeichnungen';

  @override
  String get color => 'Farbe';

  @override
  String get colorHint =>
      'Der Rand ist die Farbe der Übung, die Mitte die der Pause.';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorViolet => 'Violett';

  @override
  String get colorBlue => 'Blau';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Wie auf dem Handy';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageFrench => 'Français';

  @override
  String streakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen in Folge',
      one: '1 Woche in Folge',
    );
    return '$_temp0';
  }

  @override
  String weekOf(String range) {
    return 'Woche $range';
  }

  @override
  String ofPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'von $count geplanten',
      one: 'von 1 geplanten',
    );
    return '$_temp0';
  }

  @override
  String workoutsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trainings',
      one: 'Training',
    );
    return '$_temp0';
  }

  @override
  String get weekRecap => 'Wochenrückblick';

  @override
  String get allWorkouts => 'Alle Trainings';

  @override
  String get statVolume => 'Volumen';

  @override
  String sessionLine(String duration, String exercises) {
    return '$duration · $exercises';
  }

  @override
  String get noSessions => 'Noch keine Trainings. Dein erstes erscheint hier.';

  @override
  String get recapHeader => 'Montag · Rückblick';

  @override
  String recapTitle(String range) {
    return 'Deine Woche,\n$range';
  }

  @override
  String get workoutsDone => 'Trainings gemacht';

  @override
  String get totalTime => 'Gesamtzeit';

  @override
  String volumeChange(String change) {
    return 'Volumen, $change';
  }

  @override
  String get weeksInARow => 'Wochen in Folge';

  @override
  String improvements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verbesserungen',
      one: 'Verbesserung',
    );
    return '$_temp0';
  }

  @override
  String improvementText(String name, String best, String previous) {
    return '$name: $best (vorher $previous)';
  }

  @override
  String repCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wdh.',
      one: '1 Wdh.',
    );
    return '$_temp0';
  }

  @override
  String get progressTitle => 'Fortschritt';

  @override
  String get progressHint => 'Diagramme pro Woche und pro Übung';

  @override
  String get seeNewWeek => 'Neue Woche ansehen';

  @override
  String get deleteWorkout => 'Training löschen';

  @override
  String get deleteWorkoutTitle => 'Dieses Training löschen?';

  @override
  String get deleteWorkoutBody => 'Es wird aus Verlauf und Statistik entfernt.';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String get ongoingChannel => 'Laufendes Training';

  @override
  String get ongoingChannelDescription =>
      'Zeigt Übung und Timer, während du eine andere App nutzt';

  @override
  String ongoingThen(String next) {
    return 'Danach: $next';
  }

  @override
  String get resumeTitle => 'Training unterbrochen';

  @override
  String resumeBody(String title) {
    return '$title lief noch, als die App geschlossen wurde. Dort weitermachen, wo du aufgehört hast?';
  }

  @override
  String get resumeContinue => 'Fortsetzen';

  @override
  String get resumeSaved => 'Training gespeichert';

  @override
  String get sectionWorkout => 'Training';

  @override
  String get prefSound => 'Töne';

  @override
  String get prefSoundHint =>
      'Pieptöne in den letzten 3 Sekunden und wenn ein Timer endet';

  @override
  String get prefVibration => 'Vibration';

  @override
  String get prefVibrationHint => 'Wenn ein Satz oder eine Pause beginnt';

  @override
  String get prefStartDelay => 'Countdown';

  @override
  String get prefStartDelayHint => 'Vor der ersten Übung';

  @override
  String get prefStartDelayInfo =>
      'Der Countdown, nachdem du auf „Starten“ tippst, vor der ersten Übung. Er gilt für alle Routinen.';

  @override
  String get prefKeepScreenOn => 'Bildschirm anlassen';

  @override
  String get prefKeepScreenOnHint => 'Während des Trainings';

  @override
  String get duplicateRoutine => 'Routine duplizieren';

  @override
  String copyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String get routineDuplicated => 'Routine dupliziert';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String get healthConnectHint =>
      'Sendet jedes beendete Training an deine Gesundheits-Apps';

  @override
  String healthConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verbunden: $count Trainings gesendet',
      one: 'Verbunden: 1 Training gesendet',
      zero: 'Mit Health Connect verbunden',
    );
    return '$_temp0';
  }

  @override
  String get healthInstallTitle => 'Health Connect wird benötigt';

  @override
  String get healthInstallBody =>
      'Installiere oder aktualisiere Health Connect im Play Store und versuche es dann noch einmal.';

  @override
  String get healthInstall => 'Play Store öffnen';

  @override
  String get healthUnavailable =>
      'Health Connect ist auf diesem Handy nicht verfügbar.';

  @override
  String get healthDenied =>
      'Ohne Berechtigung können Trainings nicht gesendet werden.';

  @override
  String get sectionInfo => 'Info';

  @override
  String get privacyTitle => 'Datenschutzerklärung';

  @override
  String get privacyTileHint => 'Was Stillset mit deinen Daten macht';

  @override
  String get noticesTitle => 'Sicherheitshinweise';

  @override
  String get noticesTileHint => 'Sicher trainieren und Haftung';

  @override
  String get noticesLine =>
      'Zeichnungen und Texte sind allgemeine Hinweise. Besprich die Übungen mit einem Personal Trainer.';

  @override
  String get noticesTrainTitle => 'Bevor du trainierst';

  @override
  String get noticesTrainBody =>
      'Die Zeichnungen und Texte von Stillset sind allgemeine Hinweise: Sie ersetzen weder Personal Trainer noch Arzt. Kläre immer mit einem Personal Trainer, wie eine Übung ausgeführt wird. Bei einer Verletzung, einem gesundheitlichen Problem oder in der Schwangerschaft frag vorher ärztlich nach. Wenn du Schmerzen spürst, hör auf.';

  @override
  String get noticesLiabilityTitle => 'Haftung';

  @override
  String get noticesLiabilityBody =>
      'Übungen, Gewichte und Intensität wählst du selbst. Soweit gesetzlich zulässig, haftet der Autor von Stillset nicht für Verletzungen oder andere Schäden, die daraus entstehen, dass Zeichnungen oder Texte befolgt wurden.';

  @override
  String get creditsTitle => 'Quellen';

  @override
  String get creditsTileHint => 'Daten, Schriften und Open-Source-Lizenzen';

  @override
  String get privacyUpdated => 'Aktualisiert am 26. Dezember 2026';

  @override
  String get privacyShortTitle => 'Kurz gesagt';

  @override
  String get privacyShortBody =>
      'Stillset funktioniert ohne Konto und ohne Internet. Deine Daten bleiben auf deinem Handy: Wir erheben, verkaufen und teilen sie mit niemandem.';

  @override
  String get privacyDeviceTitle => 'Was auf deinem Handy bleibt';

  @override
  String get privacyDeviceBody =>
      'Dein Profil (Name, Geschlecht, Geburtsjahr oder Geburtsdatum, Größe, Gewicht, Einheiten), Routinen, Wochenplan, die von dir erstellten Übungen mit ihren Fotos und dein Trainingsverlauf. Sie liegen im privaten Speicher der App und sind nicht im automatischen Android-Backup enthalten. Wenn du mit der direkten Übertragung von Android auf ein neues Handy wechselst, kommen sie dort an, ohne über uns zu laufen.';

  @override
  String get privacyHealthTitle => 'Health Connect';

  @override
  String get privacyHealthBody =>
      'Nur wenn du es im Profil einschaltest, schreibt Stillset jedes beendete Training in Health Connect: die Art (Krafttraining), den Namen der Routine sowie Beginn und Ende. Stillset liest keine Daten aus Health Connect. Die Daten werden weder für Werbung verwendet noch mit jemandem geteilt. Du kannst das Senden jederzeit im Profil beenden und die Berechtigung in den Einstellungen von Health Connect entfernen.';

  @override
  String get privacyBackupTitle => 'Kopien, die du exportierst';

  @override
  String get privacyBackupBody =>
      'Die App macht von sich aus keine Kopien. Wenn du deine Daten exportierst, landet die Datei dort, wo du es möchtest, und enthält alles oben Genannte. Sie ist nicht verschlüsselt: Wer sie öffnen kann, kann sie lesen.';

  @override
  String get privacyImportTitle => 'Import aus anderen Apps';

  @override
  String get privacyImportBody =>
      'Die Datei, die du auswählst, wird nur auf deinem Handy gelesen und nirgendwohin gesendet.';

  @override
  String get privacyNotificationsTitle => 'Benachrichtigungen';

  @override
  String get privacyNotificationsBody =>
      'Die Benachrichtigungen am Ende einer Pause und die während des Trainings erstellt das Handy selbst. Sie laufen über keinen Server.';

  @override
  String get privacyNoTrackingTitle => 'Keine Werbung, kein Tracking';

  @override
  String get privacyNoTrackingBody =>
      'Die App enthält keine Werbung, keine Analysedienste und kein Tracking und verbindet sich nicht mit dem Internet.';

  @override
  String get privacyDeleteTitle => 'Deine Daten löschen';

  @override
  String get privacyDeleteBody =>
      'Jedes Training lässt sich im Verlauf löschen. Wenn du die App deinstallierst oder ihre Daten in den Android-Einstellungen löschst, wird alles auf dem Handy gelöscht. Dateien, die du exportiert hast, bleiben dort, wo du sie gespeichert hast, bis du sie löschst.';

  @override
  String get privacyContactTitle => 'Kontakt';

  @override
  String get privacyContactBody =>
      'Bei Fragen schreibe an die Adresse, die auf der Play-Store-Seite von Stillset steht.';

  @override
  String get creditsExercisesTitle => 'Übungen';

  @override
  String get creditsExercisesBody =>
      'Übungsnamen, Muskeln und Geräte stammen aus der free-exercise-db von yuhonas, gemeinfrei (Unlicense). Die übersetzten Namen sind von Stillset.';

  @override
  String get creditsFormatTitle => 'Datenformat';

  @override
  String get creditsFormatBody =>
      'Das Trainingsformat basiert auf OpenSet von Diby (MIT-Lizenz).';

  @override
  String get creditsFontsTitle => 'Schriften';

  @override
  String get creditsFontsBody =>
      'Inter (The Inter Project Authors) und Space Grotesk (The Space Grotesk Project Authors), unter der SIL Open Font License 1.1.';

  @override
  String get creditsAppTitle => 'Stillset';

  @override
  String get creditsAppBody =>
      'Stillset ist Open Source, unter der Apache-2.0-Lizenz.';

  @override
  String get creditsDrawings =>
      'Die Übungszeichnungen sind © Alberto Colella, alle Rechte vorbehalten.';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get importNoRoutinesGymMane =>
      'Diese Datei enthält nur deinen Verlauf. Um auch die Routinen mitzunehmen, nutze das Backup von GymMane: Settings → Export backup (ZIP).';

  @override
  String get caloriesEstimated => 'Geschätzte Kalorien';

  @override
  String get alertWorkBody => 'Du bist dran';

  @override
  String get alertFinishedTitle => 'Training beendet';

  @override
  String get alertFinishedBody => 'Öffne Stillset, um es zu speichern';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String personalBest(String value) {
    return 'Rekord: $value';
  }

  @override
  String get exportTitle => 'Deine Daten exportieren';

  @override
  String get exportHint => 'Routinen, Woche und Verlauf in einer Datei';

  @override
  String get exportDone => 'Daten exportiert';

  @override
  String get exportFailed => 'Datei konnte nicht gespeichert werden';

  @override
  String get backupReminderTitle => 'Bring deine Daten in Sicherheit';

  @override
  String get backupReminderBody =>
      'Das Android-Backup enthält Stillset nicht. Exportiere deine Daten ab und zu, damit du sie nicht verlierst, wenn dein Handy kaputtgeht.';

  @override
  String get backupReminderPro => 'Mit Pro laufen die Kopien automatisch.';

  @override
  String get backupReminderAction => 'Exportieren';

  @override
  String get later => 'Später';

  @override
  String get muscleAbdominals => 'Bauch';

  @override
  String get muscleAbductors => 'Abduktoren';

  @override
  String get muscleAdductors => 'Adduktoren';

  @override
  String get muscleBiceps => 'Bizeps';

  @override
  String get muscleCalves => 'Waden';

  @override
  String get muscleChest => 'Brust';

  @override
  String get muscleForearms => 'Unterarme';

  @override
  String get muscleGlutes => 'Gesäß';

  @override
  String get muscleHamstrings => 'Beinrückseite';

  @override
  String get muscleLats => 'Latissimus';

  @override
  String get muscleLowerBack => 'Unterer Rücken';

  @override
  String get muscleMiddleBack => 'Mittlerer Rücken';

  @override
  String get muscleNeck => 'Nacken';

  @override
  String get muscleQuadriceps => 'Quadrizeps';

  @override
  String get muscleShoulders => 'Schultern';

  @override
  String get muscleTraps => 'Trapezmuskel';

  @override
  String get muscleTriceps => 'Trizeps';

  @override
  String get muscleUpperChest => 'Obere Brust';

  @override
  String get muscleMiddleChest => 'Mittlere Brust';

  @override
  String get muscleLowerChest => 'Untere Brust';

  @override
  String get muscleFrontDelts => 'Vordere Schulter';

  @override
  String get muscleSideDelts => 'Seitliche Schulter';

  @override
  String get muscleRearDelts => 'Hintere Schulter';

  @override
  String get muscleObliques => 'Schräge Bauchmuskeln';

  @override
  String get hintQuadriceps => 'vorne am Oberschenkel';

  @override
  String get hintHamstrings => 'hinten am Oberschenkel';

  @override
  String get hintGlutes => 'Po';

  @override
  String get hintCalves => 'unter dem Knie';

  @override
  String get hintAdductors => 'innen am Oberschenkel';

  @override
  String get hintAbductors => 'außen an der Hüfte';

  @override
  String get hintLats => 'seitlich am Rücken';

  @override
  String get hintMiddleBack => 'an den Schulterblättern';

  @override
  String get hintTraps => 'vom Hals zur Schulter';

  @override
  String get hintLowerBack => 'unten am Rücken';

  @override
  String get hintUpperChest => 'zum Schlüsselbein hin';

  @override
  String get hintMiddleChest => 'in der Mitte';

  @override
  String get hintLowerChest => 'zu den Rippen hin';

  @override
  String get hintFrontDelts => 'vorne an der Schulter';

  @override
  String get hintSideDelts => 'seitlich an der Schulter';

  @override
  String get hintRearDelts => 'hinten an der Schulter';

  @override
  String get hintBiceps => 'vorne am Oberarm';

  @override
  String get hintTriceps => 'hinten am Oberarm';

  @override
  String get hintForearms => 'vom Ellbogen zur Hand';

  @override
  String get hintAbdominals => 'vorne am Bauch';

  @override
  String get hintObliques => 'seitlich am Bauch';

  @override
  String muscleGroupWhole(String group) {
    return '$group: ganze Gruppe. Oder nur:';
  }

  @override
  String muscleGroupOnly(String group) {
    return '$group: nur';
  }

  @override
  String get groupLegs => 'Beine';

  @override
  String get groupCore => 'Core';

  @override
  String get groupChest => 'Brust';

  @override
  String get groupBack => 'Rücken';

  @override
  String get groupShoulders => 'Schultern';

  @override
  String get groupArms => 'Arme';

  @override
  String get lockScreen => 'Bildschirm sperren';

  @override
  String get holdToUnlock => 'Zum Entsperren halten';

  @override
  String get proIntro =>
      'Ein Kauf, für immer. Der Rest der App bleibt kostenlos und vollständig.';

  @override
  String get proThanks =>
      'Danke! Pro ist in deinem Konto aktiv und begleitet dich auf jedes Handy.';

  @override
  String get proAutoBackupTitle => 'Automatisches Backup';

  @override
  String get proAutoBackupHint =>
      'Eine Kopie nach jedem Training, in einem Ordner deiner Wahl oder in deinem Google Drive.';

  @override
  String get proEncryptedTitle => 'Verschlüsselte Kopien';

  @override
  String get proEncryptedHint =>
      'Wenn du willst, lassen sie sich nur mit deinem Schlüssel öffnen.';

  @override
  String get proStatsTitle => 'Erweiterte Statistik';

  @override
  String get proStatsHint => 'Fortschrittsdiagramme pro Übung und pro Woche.';

  @override
  String get proWeightTitle => 'Gewicht im Zeitverlauf';

  @override
  String get proWeightHint =>
      'Trage dein Gewicht ein und sieh, wie es sich mit der Zeit verändert.';

  @override
  String get proColorsTitle => 'Mehr Farben';

  @override
  String get proColorsHint =>
      'Zwei weitere Farben für die App, neben Blau und Rosa.';

  @override
  String get proFreeNote =>
      'Routinen, Trainings, Verlauf, Import und manueller Export bleiben kostenlos.';

  @override
  String proBuy(String price) {
    return 'Pro freischalten · $price';
  }

  @override
  String get proBuyNoPrice => 'Pro freischalten';

  @override
  String get proOnce => 'Einmal zahlen, kein Abo';

  @override
  String get proRestore => 'Schon Pro? Erneut prüfen';

  @override
  String get proActive => 'Pro aktiv';

  @override
  String get proPrivacyShortBody =>
      'Stillset funktioniert ohne Konto und ohne Internet. Deine Daten bleiben auf deinem Handy: Wir erheben, verkaufen und teilen sie mit niemandem. Mit Stillset Pro kannst du Kopien in einem Ordner oder in deinem eigenen Google Drive speichern, wenn du das möchtest.';

  @override
  String get proPrivacyDeviceBody =>
      'Dein Profil (Name, Geschlecht, Geburtsjahr oder Geburtsdatum, Größe, Gewicht, Einheiten), Routinen, Wochenplan, die von dir erstellten Übungen mit ihren Fotos, dein Trainingsverlauf und dein Gewichtsverlauf. Sie liegen im privaten Speicher der App und sind nicht im automatischen Android-Backup enthalten. Wenn du mit der direkten Übertragung von Android auf ein neues Handy wechselst, kommen sie dort an, ohne über uns zu laufen.';

  @override
  String get proPrivacyBackupTitle => 'Automatisches Backup';

  @override
  String get proPrivacyBackupBody =>
      'Nur mit Stillset Pro und nur wenn du es einschaltest, speichert die App Kopien der oben genannten Daten dort, wo du es möchtest, und liest sie, wenn du sie wiederherstellen willst. Wir haben keinen Zugriff auf die Kopien.\n\nIn einem Ordner: Stillset sieht nur den, den du auswählst. Wer ihn öffnen kann, kann die nicht verschlüsselten Kopien lesen, auch Apps, die ihn anderswohin synchronisieren.\n\nIn Google Drive: Die Kopien gehen direkt von deinem Handy zu Google und bleiben in einem versteckten Ordner, den andere Apps nicht sehen. Google gibt der App die E-Mail-Adresse des Kontos, das du auswählst. Sie bleibt auf deinem Handy, damit du siehst, welches Konto verwendet wird. Stillset kann die anderen Dateien in deinem Drive nicht sehen.\n\nDu kannst die Kopien mit einem Schlüssel verschlüsseln, der auf deinem Handy erstellt wird und den du als Datei speicherst: Ohne den Schlüssel kann sie niemand lesen, auch nicht Google oder wir. Ohne Verschlüsselung schützt Google sie in Drive wie deine anderen Dateien. Ist das Android-Backup eingeschaltet und Ende-zu-Ende-verschlüsselt, kann es den Schlüssel auf ein neues Handy mitnehmen; deine Daten gehen nicht dorthin.\n\nDu kannst den Ordner oder das Konto jederzeit trennen.';

  @override
  String get proPrivacyNoTrackingBody =>
      'Die App enthält keine Werbung, keine Analysedienste und kein Tracking. Sie verbindet sich nur für den Kauf von Stillset Pro, den der Play Store abwickelt, und für das Google-Drive-Backup mit dem Internet, falls du es verbindest.';

  @override
  String get proPrivacyDeleteBody =>
      'Jedes Training lässt sich im Verlauf löschen. Wenn du die App deinstallierst oder ihre Daten in den Android-Einstellungen löschst, wird alles auf dem Handy gelöscht. Kopien in einem Ordner bleiben dort, bis du sie löschst. Die in Google Drive kannst du auf dem Backup-Bildschirm der App oder in den Einstellungen von Google Drive löschen.';

  @override
  String get proTileHint => 'Automatisches Backup und Statistik';

  @override
  String get contactTitle => 'Schreib mir';

  @override
  String get contactHint => 'Öffnet deine E-Mail-App';

  @override
  String get contactProYes => 'Pro: ja, keine Bestellnummer';

  @override
  String get contactProNo => 'Pro: nein';

  @override
  String contactProOrder(String id) {
    return 'Pro: Bestellung $id';
  }

  @override
  String contactNoMailApp(String address) {
    return 'Keine E-Mail-App gefunden. Schreib an $address';
  }

  @override
  String appVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get exerciseRemoved => 'Übung entfernt';

  @override
  String get undo => 'Rückgängig';

  @override
  String get testProOn => 'Test-Pro an (nur in Testversionen)';

  @override
  String get testProOff => 'Test-Pro aus';

  @override
  String get reminderRemindAt => 'Erinnere mich um';

  @override
  String get reminderHint => 'Nur wenn du noch nicht trainiert hast';

  @override
  String get reminderTitle => 'Zeit fürs Training';

  @override
  String get reminderChannel => 'Trainingserinnerung';

  @override
  String get reminderChannelDescription =>
      'Eine Benachrichtigung zur gewählten Zeit an Tagen mit einer Routine';

  @override
  String get reminderChangeTime => 'Uhrzeit ändern';

  @override
  String supersetOf(int index, int total) {
    return 'Supersatz · $index von $total';
  }

  @override
  String roundOf(int index, int total) {
    return 'Runde $index von $total';
  }

  @override
  String roundN(int index) {
    return 'Runde $index';
  }

  @override
  String thenNoRest(String name) {
    return 'Danach: $name · keine Pause';
  }

  @override
  String get rounds => 'Runden';

  @override
  String get superset => 'Supersatz';

  @override
  String get supersetHint => 'keine Pause zwischen den Übungen';

  @override
  String get linkToNextHint => 'Sie wechseln sich ab, je ein Satz, ohne Pause';

  @override
  String updateRoutineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Routinen anpassen?',
      one: 'Routine anpassen?',
    );
    return '$_temp0';
  }

  @override
  String get updateRoutineHint => 'Zum Anpassen antippen.';

  @override
  String get updateRoutine => 'Routine anpassen';

  @override
  String get routineUpdated => 'Routine angepasst';

  @override
  String get routineChangeUndone => 'Änderung zurückgenommen';

  @override
  String changedSets(int count, String sets) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sätze $sets',
      one: 'Satz $sets',
    );
    return '$_temp0';
  }

  @override
  String get anotherRoundShort => 'Noch eine Runde';

  @override
  String get tryIt => 'Testen';

  @override
  String newRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Rekorde',
      one: 'Neuer Rekord',
    );
    return '$_temp0';
  }

  @override
  String andMore(int count) {
    return 'und $count weitere';
  }

  @override
  String get setTypeNormal => 'Normal';

  @override
  String get setTypeWarmUp => 'Aufwärmen';

  @override
  String get setTypeFailure => 'Bis zum Versagen';

  @override
  String get setTypeDrop => 'Dropsatz';

  @override
  String get setTypeNormalHint => 'Zählt für Rekorde und Verlauf';

  @override
  String get setTypeWarmUpHint => 'Zählt weder für Rekorde noch als Satz';

  @override
  String get setTypeFailureHint => 'Bis du keine weitere Wiederholung schaffst';

  @override
  String get setTypeDropHint =>
      'Direkt nach dem vorherigen, leichter und ohne Pause';

  @override
  String get setTypeWarmUpShort => 'A';

  @override
  String get setTypeFailureShort => 'V';

  @override
  String get setTypeDropShort => 'D';

  @override
  String get tapSetNumberHint =>
      'Tippe auf die Nummer, um die Satzart zu ändern';

  @override
  String get tapNumbersHint =>
      'Tippe auf eine Zahl, um sie einzugeben, oder auf die Satznummer, um die Satzart zu ändern';

  @override
  String setN(int n) {
    return 'Satz $n';
  }

  @override
  String setTypeOfSet(int n) {
    return 'Art von Satz $n';
  }

  @override
  String get ok => 'OK';

  @override
  String get date => 'Datum';

  @override
  String lastNDays(int n) {
    return 'letzte $n Tage';
  }

  @override
  String get bodyWeight => 'Körpergewicht';

  @override
  String weightChange(String change, int days) {
    return '$change in $days Tagen';
  }

  @override
  String get logWeight => 'Gewicht eintragen';

  @override
  String get updateWeight => 'Gewicht aktualisieren';

  @override
  String get updateWeightHint =>
      'Damit werden beim Training die Kalorien geschätzt.';

  @override
  String get weightWithPro =>
      'Mit Pro siehst du, wie es sich mit der Zeit verändert';

  @override
  String get logWeightHint =>
      'Trage dein Gewicht ein, um zu sehen, wie es sich mit der Zeit verändert.';

  @override
  String todayDate(String date) {
    return 'Heute, $date';
  }

  @override
  String lastWeighIn(String unit, String weight, String date) {
    return '$unit · zuletzt $weight am $date';
  }

  @override
  String tapToType(String unit) {
    return '$unit · zum Eintippen auf die Zahl tippen';
  }

  @override
  String get phoneVibrationOff =>
      'Die Vibration ist in den Einstellungen des Handys aus, deshalb kann keine App vibrieren. Schalte „Vibration und haptisches Feedback“ ein.';

  @override
  String get openPhoneSettings => 'Einstellungen öffnen';

  @override
  String get minimizeWorkout => 'Zurück zur App, das Training läuft weiter';

  @override
  String nextUp(String name) {
    return 'Als Nächstes: $name';
  }

  @override
  String get swapExercise => 'Gegen eine Alternative tauschen';

  @override
  String get onlyToday => 'Nur für heute';

  @override
  String onlyTodayInsteadOf(String name) {
    return 'Nur für heute, statt $name';
  }

  @override
  String get insteadOf => 'Statt';

  @override
  String get alternativesHint =>
      'Sätze und Pause bleiben gleich. Das Gewicht musst du neu wählen.';

  @override
  String get noAlternatives =>
      'Keine ähnliche Alternative. Du kannst alle Übungen durchsuchen.';

  @override
  String get searchAllExercises => 'Alle Übungen durchsuchen';

  @override
  String get backToRoutineExercise => 'Zurück zu dem aus der Routine';

  @override
  String get alternatives => 'Alternativen';

  @override
  String get replaceWithAlternative => 'Durch eine Alternative ersetzen';

  @override
  String get chooseExercise => 'Übung wählen';

  @override
  String get chooseThisExercise => 'Diese Übung wählen';

  @override
  String get legLeft => 'Linkes Bein';

  @override
  String get legRight => 'Rechtes Bein';

  @override
  String get armLeft => 'Linker Arm';

  @override
  String get armRight => 'Rechter Arm';

  @override
  String get bodyLeft => 'Linke Seite';

  @override
  String get bodyRight => 'Rechte Seite';

  @override
  String get legLeftShort => 'Links';

  @override
  String get legRightShort => 'Rechts';

  @override
  String get sideLeftShort => 'Links';

  @override
  String get sideRightShort => 'Rechts';

  @override
  String get nowLeft => 'Jetzt links';

  @override
  String get nowRight => 'Jetzt rechts';

  @override
  String thenSide(String side) {
    return 'Danach: $side';
  }

  @override
  String perSide(String amount) {
    return '$amount pro Seite';
  }

  @override
  String inTotal(String amount) {
    return '$amount insgesamt';
  }

  @override
  String get startFromLeft => 'Beginne links';

  @override
  String get startFromRight => 'Beginne rechts';

  @override
  String get repsPerSide => 'Wdh. pro Seite';

  @override
  String get durationPerSide => 'Dauer pro Seite';

  @override
  String get prefStartSide => 'Beginnen mit';

  @override
  String get prefStartSideHint =>
      'Bei Übungen mit einer Seite nach der anderen';

  @override
  String get prefTrainedSides => 'Trainierte Seiten';

  @override
  String get prefTrainedSidesHint => 'Beine und Arme';

  @override
  String get allSides => 'Alle';

  @override
  String get trainedSidesBody =>
      'Bei Übungen mit einer Seite nach der anderen führt dich die App nur durch die gewählten.';

  @override
  String get trainedSidesNote =>
      'Deine Routinen ändern sich nicht: Mit „Beide“ ist alles wieder wie vorher.';

  @override
  String get bothLimbs => 'Beide';

  @override
  String get bothArms => 'Beide';

  @override
  String get bothSides => 'Beide';

  @override
  String get rightAndLeft => 'Rechts und links';

  @override
  String get sideModeOne => 'Eine Seite nach der anderen';

  @override
  String sideModeOneHint(String amount) {
    return '$amount auf einer Seite, dann $amount auf der anderen.';
  }

  @override
  String get sideModeAlternating => 'Abwechselnd';

  @override
  String sideModeAlternatingHint(String amount) {
    return 'Seitenwechsel bei jeder Wiederholung, $amount insgesamt.';
  }

  @override
  String get sideModeTogether => 'Nicht aufteilen';

  @override
  String get sideModeTogetherHint =>
      'Die App unterscheidet die Seiten nicht: Du zählst sie selbst.';

  @override
  String get sidesToDo => 'Seiten';

  @override
  String get asInProfile => 'Wie im Profil';

  @override
  String askSidesTitle(String name) {
    return '$name macht man eine Seite nach der anderen';
  }

  @override
  String askSidesBody(String sets) {
    return 'Soll dich die App erst durch die eine und dann durch die andere Seite führen? Daraus wird $sets.';
  }

  @override
  String get askSidesNo => 'So lassen';

  @override
  String get askSidesYes => 'Ja, aufteilen';

  @override
  String get oneSideToday => 'Nur eine Seite machen';

  @override
  String get bothSidesToday => 'Beide Seiten machen';

  @override
  String onlySide(String side) {
    return 'nur $side';
  }

  @override
  String get verbPush => 'Drück';

  @override
  String get verbPull => 'Zieh';

  @override
  String get verbLift => 'Heb an';

  @override
  String get verbSqueeze => 'Spann an';

  @override
  String get verbTwist => 'Dreh';

  @override
  String get verbHold => 'Halt durch';

  @override
  String get verbJump => 'Spring';

  @override
  String get verbRun => 'Lauf';

  @override
  String get verbWalk => 'Geh';

  @override
  String get verbPedal => 'Tritt rein';

  @override
  String get verbRow => 'Rudere';

  @override
  String get verbClimb => 'Steig';

  @override
  String get verbSwim => 'Schwimm';

  @override
  String get verbToss => 'Wirf';

  @override
  String get verbBreathe => 'Atme';

  @override
  String get verbGo => 'Los';

  @override
  String get pauseStart => 'Trainings pausieren';

  @override
  String get pauseOtherWay => 'Gedrückt halten klappt nicht?';

  @override
  String get pauseConfirm => 'Pause einlegen?';

  @override
  String get pausedNow => 'In Pause';

  @override
  String get pausedTag => 'in Pause';

  @override
  String pickUp(String routine, String day) {
    return '$routine von $day nachholen?';
  }

  @override
  String pickedUp(String routine, String day) {
    return 'Heute machst du $routine von $day';
  }

  @override
  String todayInsteadOf(String name) {
    return 'Heute statt $name';
  }

  @override
  String get pauseEnd => 'Pause beenden';

  @override
  String get pauseEndConfirm => 'Pause beenden?';

  @override
  String get pausedNote => 'Keine Erinnerungen, bis du die Pause beendest.';

  @override
  String get holdHint => 'gedrückt halten';
}
