// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get close => 'Fermer';

  @override
  String get done => 'Fait';

  @override
  String get start => 'Commencer';

  @override
  String get more => 'Plus';

  @override
  String get less => 'Moins';

  @override
  String get moreOptions => 'Plus d\'options';

  @override
  String get restDay => 'Repos';

  @override
  String get newRoutine => 'Nouvelle routine';

  @override
  String get male => 'Homme';

  @override
  String get female => 'Femme';

  @override
  String get nonBinary => 'Non binaire / je préfère ne pas le dire';

  @override
  String get unitsMetric => 'kg · cm';

  @override
  String get unitsImperial => 'lb · in';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices',
      one: '1 exercice',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return 'environ $minutes min';
  }

  @override
  String setsSummary(String sets, String amount) {
    return '$sets × $amount';
  }

  @override
  String get tabWeek => 'Semaine';

  @override
  String get tabRoutines => 'Routines';

  @override
  String get tabExercises => 'Exercices';

  @override
  String get tabHistory => 'Historique';

  @override
  String get tabProfile => 'Profil';

  @override
  String get alertsIntroTitle => 'Je te préviens quand c\'est à toi';

  @override
  String get alertsIntroBody =>
      'Par une notification, même écran éteint ou dans une autre app.';

  @override
  String get alertsIntroAllow => 'Activer';

  @override
  String get alertsIntroExact =>
      'Pour qu\'elle arrive à l\'heure, Android demande aussi l\'autorisation « Alarmes et rappels ».';

  @override
  String get tutorialIntroTitle => 'Je te montre les premiers pas';

  @override
  String get tutorialIntroTurn =>
      'Fais glisser le point le long du cercle\net fais tout le tour.';

  @override
  String get tutorialIntroStart => 'Montre-moi';

  @override
  String get tutorialLeaveTitle => 'Quitter le tutoriel ?';

  @override
  String get tutorialLeaveStay => 'Continuer';

  @override
  String get tutorialLeaveConfirm => 'Quitter';

  @override
  String get alertsOffNote =>
      'Les notifications sont désactivées : écran éteint ou dans une autre app, tu ne reçois pas les alertes de l\'entraînement.';

  @override
  String get alertsLateNote =>
      'Les alertes de l\'entraînement peuvent arriver en retard. Autorise « Alarmes et rappels ».';

  @override
  String get onboardingBody =>
      'Les données servent à estimer les calories et restent sur ton téléphone.';

  @override
  String get yourGender => 'Ton genre';

  @override
  String get yourUnits => 'Kilos ou livres ?';

  @override
  String get yourUnitsBody => 'Tu pourras changer d\'avis dans Profil.';

  @override
  String get yourHeight => 'Ta taille';

  @override
  String slideToChoose(Object button) {
    return 'Fais glisser le point le long du cercle. Quand tu vois ton choix, touche $button.';
  }

  @override
  String turnToChoose(Object button) {
    return 'Fais glisser le point le long du cercle, puis touche $button.';
  }

  @override
  String get yourWeight => 'Ton poids';

  @override
  String get yourWeightBody =>
      'Fais glisser le point. Avec − et + tu ajustes les décimales.';

  @override
  String get yourBirthYear => 'Ton année de naissance';

  @override
  String get yourBirthYearBody => 'L\'année suffit.';

  @override
  String get turnTheRing => 'Tourne le cercle';

  @override
  String get turnForDays => 'Fais glisser le point pour voir les autres jours';

  @override
  String get firstDaysTitle => 'Choisis ton premier jour d\'entraînement';

  @override
  String get firstDaysBody =>
      'Fais glisser le point sur un jour et lève le doigt. Recommence pour plusieurs jours.';

  @override
  String firstDaysNote(Object week) {
    return 'Pour les autres jours, tu pourras créer d\'autres routines sur l\'écran $week.';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
      zero: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get firstExercisesTitle => 'Choisis les exercices';

  @override
  String firstExercisesBody(Object name) {
    return 'Touche ceux à mettre dans « $name ».';
  }

  @override
  String get firstRoutineTitle => 'Crée ta première routine';

  @override
  String get firstRoutineBody =>
      'Une routine regroupe les exercices d\'un entraînement. Donne-lui un nom, ou garde celui-ci.';

  @override
  String get firstRoutineNote =>
      'Ensuite, tu choisis ses jours et ses exercices.';

  @override
  String get myRoutine => 'Ma routine';

  @override
  String get goOn => 'Suivant';

  @override
  String stepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get name => 'Prénom';

  @override
  String get gender => 'Genre';

  @override
  String get birthYear => 'Année de naissance';

  @override
  String get birthYearHint => 'Choisis l\'année';

  @override
  String get birthDay => 'Jour et mois';

  @override
  String get birthDayHint => 'Facultatif';

  @override
  String get addBirthYear => 'Ajoute ton année de naissance';

  @override
  String get addName => 'Ajoute ton prénom';

  @override
  String get completeYourData => 'Complète tes données';

  @override
  String get addWeight => 'Ajouter mon poids';

  @override
  String get addWeightHint => 'Ajoute ton poids pour estimer les calories.';

  @override
  String get editProfile => 'Tes données';

  @override
  String get editProfileHint =>
      'Le genre, l\'année de naissance et la taille servent, avec le poids, à estimer les calories pendant l\'entraînement.';

  @override
  String get units => 'Unités';

  @override
  String get height => 'Taille';

  @override
  String get weight => 'Poids';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String changeDay(String day) {
    return 'Changer les routines du $day';
  }

  @override
  String addToDay(String day) {
    return 'Ajouter une routine au $day';
  }

  @override
  String whatOnDay(String day) {
    return 'Que fais-tu le $day ?';
  }

  @override
  String get editDayHint => 'Touche + pour ajouter, − pour retirer.';

  @override
  String get finishEditing => 'Terminé';

  @override
  String everyWeekday(String day) {
    return 'Chaque $day';
  }

  @override
  String get backToToday => 'Revenir à aujourd\'hui';

  @override
  String get fromNextWeek => 'Valable dès la semaine prochaine.';

  @override
  String get changesUndone => 'Modifications annulées';

  @override
  String addNamed(String name) {
    return 'Ajouter $name';
  }

  @override
  String removeNamed(String name) {
    return 'Retirer $name';
  }

  @override
  String get routineDays => 'Jours';

  @override
  String get oneWorkout => 'Un seul entraînement';

  @override
  String get separateWorkouts => 'Entraînements séparés';

  @override
  String get minutesWord => 'minutes';

  @override
  String minutesDoneWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes faites',
      one: 'minute faite',
    );
    return '$_temp0';
  }

  @override
  String get nothingPlanned => 'Rien de prévu.';

  @override
  String sessionOf(int index, int total) {
    return '$index sur $total';
  }

  @override
  String thenSession(String names, String exercises) {
    return 'Ensuite : $names · $exercises';
  }

  @override
  String get thisWeekOnlyTag => 'cette semaine seulement';

  @override
  String get linkToNext => 'Superset avec le suivant';

  @override
  String get thisWeekOnly => 'Cette semaine seulement';

  @override
  String get allDays => 'Tous les jours';

  @override
  String get daysKept => 'Inchangé cette semaine';

  @override
  String get noRoutines => 'Crée ta première routine et choisis ses jours.';

  @override
  String get warmUpTag => 'échauffement';

  @override
  String startRoutine(String name) {
    return 'Commencer $name';
  }

  @override
  String get editRoutine => 'Modifier';

  @override
  String get deleteRoutine => 'Supprimer la routine';

  @override
  String get deleteRoutineTitle => 'Supprimer cette routine ?';

  @override
  String deleteRoutineBody(String name) {
    return '« $name » est aussi retirée des jours auxquels elle est attribuée.';
  }

  @override
  String get discardTitle => 'Quitter sans enregistrer ?';

  @override
  String get discardBody =>
      'Tes modifications de cette routine seront perdues.';

  @override
  String get stay => 'Rester';

  @override
  String get leave => 'Quitter';

  @override
  String get routineName => 'Nom de la routine';

  @override
  String get routineNameHint => 'Ex. : Jambes et abdos';

  @override
  String get routineOptions => 'Temps et options';

  @override
  String optionsRests(String sets, String exercises) {
    return 'Repos $sets entre les séries, $exercises entre les exercices';
  }

  @override
  String optionsReady(String time) {
    return 'Préparation $time';
  }

  @override
  String roundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$_temp0';
  }

  @override
  String get optionsWarmUp => 'Échauffement de tous les jours';

  @override
  String get optionsWarmUpGoesOn => 'puis directement l\'entraînement';

  @override
  String whatIsIt(String name) {
    return 'Qu\'est-ce que c\'est : $name';
  }

  @override
  String get restBetweenSetsInfo =>
      'La pause après chaque série, avant la suivante du même exercice. Si un exercice a son propre repos, c\'est celui-là qui compte.';

  @override
  String get restBetweenExercisesInfo =>
      'La pause quand tu finis un exercice, avant de passer au suivant.';

  @override
  String get readyInfo =>
      'Le compte à rebours pour te mettre en position avant chaque exercice.';

  @override
  String get roundsInfo =>
      'Combien de fois tu répètes toute la routine, du premier au dernier exercice.';

  @override
  String get restBetweenExercises => 'Repos entre les exercices';

  @override
  String get readyBeforeEach => 'Préparation';

  @override
  String get readyBeforeEachLong =>
      'Compte à rebours de préparation avant chaque exercice';

  @override
  String get off => 'Non';

  @override
  String get warmUpRoutine =>
      'L\'utiliser comme échauffement de tous les jours';

  @override
  String get prependWarmUpHint =>
      'Démarre toute seule avant le premier entraînement du jour';

  @override
  String get continueAfterWarmUp =>
      'Enchaîner directement avec l\'entraînement';

  @override
  String get continueAfterWarmUpHint =>
      'À la fin de l\'échauffement, sans te demander';

  @override
  String get lastWarmUpSet => 'Dernière série de l\'échauffement';

  @override
  String get skipWarmUp => 'Passer l\'échauffement';

  @override
  String skipRoutineTitle(String name) {
    return 'Passer « $name » ?';
  }

  @override
  String get warmUpDoneTitle => 'Échauffement terminé';

  @override
  String get warmUpDoneQuestion =>
      'Tu veux commencer l\'entraînement du jour ?';

  @override
  String get startWorkout => 'Commencer l\'entraînement';

  @override
  String get endAfterWarmUp => 'Enregistrer l\'échauffement et quitter';

  @override
  String get alertWarmUpDoneBody =>
      'Ouvre Stillset pour commencer l\'entraînement';

  @override
  String exercisesHeader(int count) {
    return 'Exercices · $count';
  }

  @override
  String get dragToReorder => 'glisse pour réordonner';

  @override
  String get swipeToDelete => 'glisse vers la gauche pour supprimer';

  @override
  String get addExercise => 'Ajouter un exercice';

  @override
  String get removeExercise => 'Retirer l\'exercice';

  @override
  String viewExercise(String name) {
    return 'Voir $name';
  }

  @override
  String get kindRepsShort => 'reps';

  @override
  String get kindTimeShort => 'temps';

  @override
  String get addExercises => 'Ajouter des exercices';

  @override
  String get searchExercise => 'Chercher un exercice';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get filterMuscle => 'Muscle';

  @override
  String get filterEquipment => 'Matériel';

  @override
  String get filterClear => 'Effacer';

  @override
  String get filterType => 'Type';

  @override
  String get typeStrength => 'Force';

  @override
  String get typePowerlifting => 'Powerlifting';

  @override
  String get typeOlympicLifting => 'Haltérophilie';

  @override
  String get typeStrongman => 'Strongman';

  @override
  String get typeCalisthenics => 'Callisthénie';

  @override
  String get typeFunctional => 'Fonctionnel';

  @override
  String get typeYoga => 'Yoga';

  @override
  String get typePilates => 'Pilates';

  @override
  String get typeSelfMassage => 'Automassage';

  @override
  String get typeWithPartner => 'À deux';

  @override
  String get typeOptional => 'Type (facultatif)';

  @override
  String get typeStretching => 'Étirements';

  @override
  String get typeCardio => 'Cardio';

  @override
  String get typePlyometrics => 'Pliométrie';

  @override
  String get orderCommon => 'Les plus courants';

  @override
  String get orderName => 'A-Z';

  @override
  String get orderNameReversed => 'Z-A';

  @override
  String get orderTooltip => 'Trier';

  @override
  String exerciseCountOf(int count, int total) {
    return '$count exercices sur $total';
  }

  @override
  String showNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count exercices',
      one: 'Voir 1 exercice',
      zero: 'Aucun exercice',
    );
    return '$_temp0';
  }

  @override
  String get noExercisesFound => 'Aucun exercice avec ces filtres.';

  @override
  String get all => 'Tous';

  @override
  String createNamed(String name) {
    return 'Il n\'y est pas ? Crée « $name »';
  }

  @override
  String get createHint => 'photo, muscle et matériel';

  @override
  String get yours => 'à toi';

  @override
  String addNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count exercices',
      one: 'Ajouter 1 exercice',
    );
    return '$_temp0';
  }

  @override
  String get exerciseNameLabel => 'Nom';

  @override
  String get newExercise => 'Nouvel exercice';

  @override
  String get mainMuscle => 'Muscle principal';

  @override
  String get equipmentOptional => 'Matériel (facultatif)';

  @override
  String get equipmentBodyOnly => 'Poids du corps';

  @override
  String get equipmentDumbbell => 'Haltères';

  @override
  String get equipmentBarbell => 'Barre';

  @override
  String get equipmentKettlebells => 'Kettlebell';

  @override
  String get equipmentBands => 'Élastiques';

  @override
  String get equipmentCable => 'Poulies';

  @override
  String get equipmentMachine => 'Machine';

  @override
  String get equipmentEzBar => 'Barre EZ';

  @override
  String get equipmentMedicineBall => 'Médecine-ball';

  @override
  String get equipmentExerciseBall => 'Ballon d\'exercice';

  @override
  String get equipmentFoamRoll => 'Rouleau de massage';

  @override
  String get equipmentPullUpBar => 'Barre de traction';

  @override
  String get equipmentParallelBars => 'Barres parallèles';

  @override
  String get equipmentPlates => 'Disques';

  @override
  String get equipmentBox => 'Box ou step';

  @override
  String get equipmentSuspension => 'Sangles de suspension';

  @override
  String get equipmentStretchStrap => 'Sangle d\'étirement';

  @override
  String get equipmentSled => 'Traîneau';

  @override
  String get equipmentCones => 'Cônes';

  @override
  String get equipmentAbWheel => 'Roue abdominale';

  @override
  String get equipmentAtlasStone => 'Pierre d\'Atlas';

  @override
  String get equipmentAtlasTrainer => 'Simulateur de pierre d\'Atlas';

  @override
  String get equipmentThickBar => 'Barre épaisse';

  @override
  String get equipmentBackExtensionBench => 'Banc à lombaires';

  @override
  String get equipmentBackpack => 'Sac à dos';

  @override
  String get equipmentBalanceBoard => 'Planche d\'équilibre';

  @override
  String get equipmentBattleRope => 'Corde ondulatoire';

  @override
  String get equipmentBench => 'Banc';

  @override
  String get equipmentBicycle => 'Vélo';

  @override
  String get equipmentChains => 'Chaînes';

  @override
  String get equipmentChair => 'Chaise';

  @override
  String get equipmentCircusBell => 'Haltère de cirque';

  @override
  String get equipmentClimbingRope => 'Corde à grimper';

  @override
  String get equipmentConansWheel => 'Roue de Conan';

  @override
  String get equipmentDeadliftFrame => 'Cadre à poignées';

  @override
  String get equipmentDipBelt => 'Ceinture de lest';

  @override
  String get equipmentFarmersHandles => 'Poignées lestées';

  @override
  String get equipmentFlotationBelt => 'Ceinture de flottaison';

  @override
  String get equipmentHarness => 'Harnais';

  @override
  String get equipmentHeadHarness => 'Harnais de tête';

  @override
  String get equipmentHeavyBag => 'Sac de frappe';

  @override
  String get equipmentHurdles => 'Haies';

  @override
  String get equipmentJumpRope => 'Corde à sauter';

  @override
  String get equipmentKeg => 'Fût';

  @override
  String get equipmentKickboard => 'Planche de natation';

  @override
  String get equipmentLiftingBlock => 'Poids à poignée';

  @override
  String get equipmentLog => 'Tronc';

  @override
  String get equipmentMassageStick => 'Bâton de massage';

  @override
  String get equipmentPole => 'Poteau';

  @override
  String get equipmentPool => 'Piscine';

  @override
  String get equipmentRings => 'Anneaux';

  @override
  String get equipmentRowingBoat => 'Bateau à rames';

  @override
  String get equipmentSandbag => 'Sac de sable';

  @override
  String get equipmentSkates => 'Patins';

  @override
  String get equipmentSledgehammer => 'Masse';

  @override
  String get equipmentSlider => 'Patin de glisse';

  @override
  String get equipmentStick => 'Bâton';

  @override
  String get equipmentTire => 'Pneu';

  @override
  String get equipmentTowel => 'Serviette';

  @override
  String get equipmentTrapBar => 'Trap bar';

  @override
  String get equipmentTrekkingPoles => 'Bâtons de randonnée';

  @override
  String get equipmentWristRoller => 'Rouleau à poignets';

  @override
  String get equipmentYoke => 'Yoke';

  @override
  String get equipmentTagHint => 'Cherche ou saisis le matériel';

  @override
  String removeTag(String name) {
    return 'Retirer $name';
  }

  @override
  String addTag(String name) {
    return 'Ajouter « $name »';
  }

  @override
  String get edit => 'Modifier';

  @override
  String get swipeOwnHint =>
      'Glisse à droite pour modifier, à gauche pour supprimer';

  @override
  String get editExercise => 'Modifier l\'exercice';

  @override
  String get deleteExercise => 'Supprimer l\'exercice';

  @override
  String get deleteExerciseTitle => 'Supprimer l\'exercice ?';

  @override
  String deleteExerciseBody(String name) {
    return '« $name » quitte la liste, avec sa photo. Ton historique reste.';
  }

  @override
  String deleteExerciseInRoutines(String names) {
    return 'Il reste dans les routines qui l\'utilisent : $names. Retire-le là si tu n\'en veux plus.';
  }

  @override
  String get photoOptional => 'Photo (facultatif)';

  @override
  String get photoTake => 'Prendre une photo';

  @override
  String get photoChoose => 'Galerie';

  @override
  String get photoRemove => 'Retirer la photo';

  @override
  String get photoFailed => 'Impossible d\'ouvrir la photo';

  @override
  String photoOf(String name) {
    return 'Photo de $name';
  }

  @override
  String get yourExercises => 'Les tiens';

  @override
  String get createExercise => 'Créer l\'exercice';

  @override
  String get configureExercise => 'Régler l\'exercice';

  @override
  String get reps => 'Répétitions';

  @override
  String get timed => 'Temps';

  @override
  String get duration => 'Durée';

  @override
  String get incline => 'Pente';

  @override
  String repsOfSet(int n) {
    return 'Répétitions, série $n';
  }

  @override
  String durationOfSet(int n) {
    return 'Durée, série $n';
  }

  @override
  String weightOfSet(int n) {
    return 'Poids, série $n';
  }

  @override
  String inclineOfSet(int n) {
    return 'Pente, série $n';
  }

  @override
  String get swipeToRemoveSet =>
      'Glisse une série vers la gauche pour la retirer';

  @override
  String get exerciseMenu => 'Options de l\'exercice';

  @override
  String addSetDetail(int from, int to) {
    return 'De $from à $to, comme la dernière';
  }

  @override
  String get addSet => 'Ajouter une série';

  @override
  String get restBetweenSets => 'Repos entre les séries';

  @override
  String restBetweenSetsShort(String time) {
    return 'repos $time';
  }

  @override
  String get sectionData => 'Données';

  @override
  String get importTitle => 'Importer tes données';

  @override
  String get importTileHint => 'De Stillset ou d\'une autre app';

  @override
  String get importIntro =>
      'Récupère ton historique et tes routines : ce que tu as déjà reste, et ce qui manque s\'ajoute.';

  @override
  String get importFormats =>
      'Utilise un fichier Stillset, un fichier OpenSet de n\'importe quelle app, une sauvegarde GymMane, le fichier exporté par Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts ou Alpha Progression, le CSV d\'openGym, ou n\'importe quel CSV avec date, exercice, répétitions et poids.\n\nSi l\'autre app te permet de partager le fichier, choisis Stillset : il s\'ouvre directement ici.';

  @override
  String get chooseFile => 'Choisir un fichier';

  @override
  String get importReading => 'Lecture du fichier…';

  @override
  String importFrom(String app) {
    return 'Données de $app';
  }

  @override
  String importWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entraînements',
      one: '1 entraînement',
    );
    return '$_temp0';
  }

  @override
  String importRange(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String importNewExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux exercices parmi les tiens',
      one: '1 nouvel exercice parmi les tiens',
    );
    return '$_temp0';
  }

  @override
  String importRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String importWeekdays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de la semaine attribués',
      one: '1 jour de la semaine attribué',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entraînements sont déjà là et seront ignorés',
      one: '1 entraînement est déjà là et sera ignoré',
    );
    return '$_temp0';
  }

  @override
  String get importNothing => 'Rien de nouveau à importer dans ce fichier.';

  @override
  String importWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poids corporels',
      one: '1 poids corporel',
    );
    return '$_temp0';
  }

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count exercices n\'ont pas leur place dans Stillset, je les laisse de côté',
      one: '1 exercice n\'a pas sa place dans Stillset, je le laisse de côté',
    );
    return '$_temp0';
  }

  @override
  String importConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choses sont différentes de ce que tu as ici',
      one: '1 chose est différente de ce que tu as ici',
    );
    return '$_temp0';
  }

  @override
  String get importProposal =>
      'J\'ai déjà marqué un choix : change-le où tu veux.';

  @override
  String get importKeep => 'Garder';

  @override
  String get importTake => 'Du fichier';

  @override
  String get importAll => 'Pour toutes';

  @override
  String importHere(String what) {
    return 'Ici : $what';
  }

  @override
  String importInFile(String what) {
    return 'Dans le fichier : $what';
  }

  @override
  String get importDetails => 'Les détails changent';

  @override
  String get importProfile => 'Tes données et les réglages';

  @override
  String get importButton => 'Importer';

  @override
  String get importDone => 'Importation terminée';

  @override
  String get importError =>
      'Je n\'arrive pas à lire ce fichier. Vérifie qu\'il est dans l\'un des formats ci-dessus.';

  @override
  String get chooseAnother => 'Choisir un autre fichier';

  @override
  String get sameAsRoutine => 'Comme la routine';

  @override
  String useRoutineRest(String time) {
    return 'Utiliser celui de la routine ($time)';
  }

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'Ex. : poids sur les talons, dos droit';

  @override
  String get removeFromRoutine => 'Retirer de la routine';

  @override
  String get imageComing => 'Image bientôt disponible';

  @override
  String get yourNotes => 'Tes notes';

  @override
  String get howTo => 'Comment faire';

  @override
  String get musclesTitle => 'Muscles';

  @override
  String musclesMain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Principaux',
      one: 'Principal',
    );
    return '$_temp0';
  }

  @override
  String musclesSecondary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Secondaires',
      one: 'Secondaire',
    );
    return '$_temp0';
  }

  @override
  String get bodyFront => 'De face';

  @override
  String get bodyBack => 'De dos';

  @override
  String get addNote => 'Ajouter une note';

  @override
  String get endWorkoutTitle => 'Terminer l\'entraînement ?';

  @override
  String endWorkoutBody(String done, int total, String time) {
    return 'Exercices faits : $done sur $total · $time';
  }

  @override
  String get saveAndEnd => 'Enregistrer et terminer';

  @override
  String get continueWorkout => 'Continuer';

  @override
  String get discardSession => 'Quitter sans enregistrer';

  @override
  String exerciseOf(int index, int total) {
    return 'Exercice $index sur $total';
  }

  @override
  String nextOf(int index, int total) {
    return 'Suivant : $index sur $total';
  }

  @override
  String setOf(int index, int total) {
    return 'Série $index / $total';
  }

  @override
  String setOfLong(int index, int total) {
    return 'Série $index sur $total';
  }

  @override
  String get paused => 'En pause';

  @override
  String get ready => 'Prépare-toi';

  @override
  String get work => 'Travail';

  @override
  String get timeLeft => 'temps restant';

  @override
  String get rest => 'Repos';

  @override
  String lastTime(String sets, String amount) {
    return 'Dernière fois : $sets × $amount';
  }

  @override
  String lastTimeWeight(String sets, String amount, String weight) {
    return 'Dernière fois : $sets × $amount à $weight';
  }

  @override
  String get fewerReps => 'Moins de répétitions';

  @override
  String get moreReps => 'Plus de répétitions';

  @override
  String target(String reps) {
    return 'objectif $reps';
  }

  @override
  String ofTime(String time) {
    return 'sur $time';
  }

  @override
  String get lessWeight => 'Moins de poids';

  @override
  String get moreWeight => 'Plus de poids';

  @override
  String get lessIncline => 'Moins de pente';

  @override
  String get moreIncline => 'Plus de pente';

  @override
  String get tapToResume => 'Touche ▶ pour reprendre';

  @override
  String get startsByItself => 'Démarre tout seul';

  @override
  String get notifyWhenRestEnds => 'Tu recevras une notification à la fin';

  @override
  String firstRepSet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fais $n répétitions, puis touche la coche',
      one: 'Fais 1 répétition, puis touche la coche',
    );
    return '$_temp0';
  }

  @override
  String get lastSet => 'Dernière série';

  @override
  String thenSet(int n) {
    return 'Ensuite : série $n';
  }

  @override
  String thenExercise(String name) {
    return 'Ensuite : $name';
  }

  @override
  String automatically(String text) {
    return '$text · automatique';
  }

  @override
  String get endSession => 'Terminer l\'entraînement';

  @override
  String get resume => 'Reprendre';

  @override
  String get pause => 'Pause';

  @override
  String get back => 'Retour';

  @override
  String get skip => 'Passer';

  @override
  String get summaryTitle => 'C\'est fait !';

  @override
  String get statTime => 'temps';

  @override
  String get statExercises => 'exercices';

  @override
  String get statSets => 'séries';

  @override
  String get nothingSaved =>
      'Aucune série terminée : l\'entraînement n\'a pas été enregistré.';

  @override
  String exercisesDone(String done, int total) {
    return 'Exercices faits : $done sur $total';
  }

  @override
  String get restChannel => 'Alertes d\'entraînement';

  @override
  String get restChannelDescription =>
      'Te prévient au début d\'une série ou d\'un repos, même dans une autre app';

  @override
  String get restOverTitle => 'Repos terminé';

  @override
  String restOverBody(String next) {
    return 'À suivre : $next';
  }

  @override
  String nextSetOf(String name, int n) {
    return '$name · série $n';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get exerciseDrawings => 'Dessins des exercices';

  @override
  String get color => 'Couleur';

  @override
  String get colorHint =>
      'Le bord est la couleur de l\'exercice, le centre celle du repos.';

  @override
  String get colorPink => 'Rose';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorViolet => 'Violet';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Celle du téléphone';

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
      other: '$count semaines d\'affilée',
      one: '1 semaine d\'affilée',
    );
    return '$_temp0';
  }

  @override
  String weekOf(String range) {
    return 'Semaine $range';
  }

  @override
  String ofPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sur $count prévues',
      one: 'sur 1 prévue',
    );
    return '$_temp0';
  }

  @override
  String workoutsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'séances',
      one: 'séance',
    );
    return '$_temp0';
  }

  @override
  String get weekRecap => 'Bilan de la semaine';

  @override
  String get allWorkouts => 'Toutes les séances';

  @override
  String get statVolume => 'volume';

  @override
  String sessionLine(String duration, String exercises) {
    return '$duration · $exercises';
  }

  @override
  String get noSessions =>
      'Pas encore d\'entraînement. Le premier apparaîtra ici.';

  @override
  String get recapHeader => 'Lundi · bilan';

  @override
  String recapTitle(String range) {
    return 'Ta semaine,\n$range';
  }

  @override
  String get workoutsDone => 'entraînements faits';

  @override
  String get totalTime => 'temps total';

  @override
  String volumeChange(String change) {
    return 'volume, $change';
  }

  @override
  String get weeksInARow => 'semaines d\'affilée';

  @override
  String improvements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Progrès',
      one: 'Progrès',
    );
    return '$_temp0';
  }

  @override
  String improvementText(String name, String best, String previous) {
    return '$name : $best (avant $previous)';
  }

  @override
  String repCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répétitions',
      one: '1 répétition',
    );
    return '$_temp0';
  }

  @override
  String get progressTitle => 'Progrès';

  @override
  String get progressHint => 'Graphiques par semaine et par exercice';

  @override
  String get seeNewWeek => 'Voir la nouvelle semaine';

  @override
  String get deleteWorkout => 'Supprimer l\'entraînement';

  @override
  String get deleteWorkoutTitle => 'Supprimer cet entraînement ?';

  @override
  String get deleteWorkoutBody =>
      'Il est retiré de l\'historique et des statistiques.';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String get ongoingChannel => 'Entraînement en cours';

  @override
  String get ongoingChannelDescription =>
      'Affiche l\'exercice et le minuteur quand tu utilises une autre app';

  @override
  String ongoingThen(String next) {
    return 'Ensuite : $next';
  }

  @override
  String get resumeTitle => 'Entraînement interrompu';

  @override
  String resumeBody(String title) {
    return '$title était encore en cours quand l\'app s\'est fermée. Reprendre là où tu en étais ?';
  }

  @override
  String get resumeContinue => 'Reprendre';

  @override
  String get resumeSaved => 'Entraînement enregistré';

  @override
  String get sectionWorkout => 'Entraînement';

  @override
  String get prefSound => 'Sons';

  @override
  String get prefSoundHint =>
      'Bips pendant les 3 dernières secondes et à la fin du minuteur';

  @override
  String get prefVibration => 'Vibration';

  @override
  String get prefVibrationHint => 'Au début d\'une série ou d\'un repos';

  @override
  String get prefStartDelay => 'Compte à rebours';

  @override
  String get prefStartDelayHint => 'Avant le premier exercice';

  @override
  String get prefStartDelayInfo =>
      'Le compte à rebours après avoir appuyé sur « Commencer », avant le premier exercice. Il vaut pour toutes les routines.';

  @override
  String get prefKeepScreenOn => 'Garder l\'écran allumé';

  @override
  String get prefKeepScreenOnHint => 'Pendant l\'entraînement';

  @override
  String get duplicateRoutine => 'Dupliquer la routine';

  @override
  String copyName(String name) {
    return '$name (copie)';
  }

  @override
  String get routineDuplicated => 'Routine dupliquée';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String get healthConnectHint =>
      'Envoie chaque entraînement terminé à tes apps de santé';

  @override
  String healthConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connecté : $count entraînements envoyés',
      one: 'Connecté : 1 entraînement envoyé',
      zero: 'Connecté à Health Connect',
    );
    return '$_temp0';
  }

  @override
  String get healthInstallTitle => 'Health Connect est nécessaire';

  @override
  String get healthInstallBody =>
      'Installe ou mets à jour Health Connect depuis le Play Store, puis réessaie.';

  @override
  String get healthInstall => 'Ouvrir le Play Store';

  @override
  String get healthUnavailable =>
      'Health Connect n\'est pas disponible sur ce téléphone.';

  @override
  String get healthDenied =>
      'Sans autorisation, les entraînements ne peuvent pas être envoyés.';

  @override
  String get sectionInfo => 'À propos';

  @override
  String get privacyTitle => 'Politique de confidentialité';

  @override
  String get privacyTileHint => 'Ce que Stillset fait de tes données';

  @override
  String get noticesTitle => 'Avertissements';

  @override
  String get noticesTileHint => 'S\'entraîner en sécurité et responsabilité';

  @override
  String get noticesLine =>
      'Les dessins et les textes sont des indications générales. Vérifie les exercices avec un coach sportif.';

  @override
  String get noticesTrainTitle => 'Avant de t\'entraîner';

  @override
  String get noticesTrainBody =>
      'Les dessins et les textes de Stillset sont des indications générales : ils ne remplacent ni un coach sportif ni un médecin. Vérifie toujours avec un coach sportif comment faire un exercice. En cas de blessure, de problème de santé ou de grossesse, demande d\'abord à ton médecin. Si tu as mal, arrête-toi.';

  @override
  String get noticesLiabilityTitle => 'Responsabilité';

  @override
  String get noticesLiabilityBody =>
      'C\'est toi qui choisis les exercices, les poids et l\'intensité. Dans les limites permises par la loi, l\'auteur de Stillset n\'est pas responsable des blessures ou autres dommages résultant du fait d\'avoir suivi les dessins ou les textes.';

  @override
  String get creditsTitle => 'Crédits';

  @override
  String get creditsTileHint => 'Données, polices et licences open source';

  @override
  String get privacyUpdated => 'Mise à jour le 26 décembre 2026';

  @override
  String get privacyShortTitle => 'En bref';

  @override
  String get privacyShortBody =>
      'Stillset fonctionne sans compte et sans internet. Tes données restent sur ton téléphone : nous ne les collectons pas, ne les vendons pas et ne les partageons avec personne.';

  @override
  String get privacyDeviceTitle => 'Ce qui reste sur ton téléphone';

  @override
  String get privacyDeviceBody =>
      'Ton profil (prénom, sexe, année ou date de naissance, taille, poids, unités), tes routines, ton plan de la semaine, les exercices que tu as créés avec leurs photos et l\'historique de tes entraînements. Ils sont enregistrés dans l\'espace privé de l\'app et ne sont pas inclus dans la sauvegarde automatique d\'Android. Si tu passes à un nouveau téléphone avec le transfert direct d\'Android, ils y arrivent sans passer par nous.';

  @override
  String get privacyHealthTitle => 'Health Connect';

  @override
  String get privacyHealthBody =>
      'Seulement si tu l\'actives dans Profil, Stillset écrit chaque entraînement terminé dans Health Connect : son type (musculation), le nom de la routine et les heures de début et de fin. Stillset ne lit aucune donnée de Health Connect. Les données ne servent pas à la publicité et ne sont partagées avec personne. Tu peux arrêter l\'envoi dans Profil à tout moment et retirer l\'autorisation dans les réglages de Health Connect.';

  @override
  String get privacyBackupTitle => 'Copies que tu exportes';

  @override
  String get privacyBackupBody =>
      'L\'app ne fait pas de copies toute seule. Quand tu exportes tes données, le fichier va où tu le choisis et contient tout ce qui est indiqué ci-dessus. Il n\'est pas chiffré : toute personne qui peut l\'ouvrir peut le lire.';

  @override
  String get privacyImportTitle => 'Importer d\'autres apps';

  @override
  String get privacyImportBody =>
      'Le fichier que tu choisis est lu uniquement sur ton téléphone et n\'est envoyé nulle part.';

  @override
  String get privacyNotificationsTitle => 'Notifications';

  @override
  String get privacyNotificationsBody =>
      'Les notifications de fin de repos et celle affichée pendant l\'entraînement sont créées par le téléphone lui-même et ne passent par aucun serveur.';

  @override
  String get privacyNoTrackingTitle => 'Ni publicité ni suivi';

  @override
  String get privacyNoTrackingBody =>
      'L\'app ne contient ni publicité, ni outil d\'analyse, ni suivi, et ne se connecte pas à internet.';

  @override
  String get privacyDeleteTitle => 'Supprimer tes données';

  @override
  String get privacyDeleteBody =>
      'Chaque entraînement peut être supprimé depuis Historique. Désinstaller l\'app, ou effacer ses données dans les réglages d\'Android, supprime tout ce qui est sur le téléphone. Les fichiers que tu as exportés restent là où tu les as enregistrés jusqu\'à ce que tu les supprimes.';

  @override
  String get privacyContactTitle => 'Contact';

  @override
  String get privacyContactBody =>
      'Pour toute question, écris à l\'adresse indiquée sur la page de Stillset dans le Play Store.';

  @override
  String get creditsExercisesTitle => 'Exercices';

  @override
  String get creditsExercisesBody =>
      'Les noms des exercices, les muscles et le matériel viennent de free-exercise-db, de yuhonas, dans le domaine public (Unlicense). Les noms traduits sont de Stillset.';

  @override
  String get creditsFormatTitle => 'Format des données';

  @override
  String get creditsFormatBody =>
      'Le format des entraînements s\'appuie sur OpenSet, de Diby (licence MIT).';

  @override
  String get creditsFontsTitle => 'Polices';

  @override
  String get creditsFontsBody =>
      'Inter (The Inter Project Authors) et Space Grotesk (The Space Grotesk Project Authors), sous SIL Open Font License 1.1.';

  @override
  String get creditsAppTitle => 'Stillset';

  @override
  String get creditsAppBody =>
      'Stillset est open source, sous licence Apache 2.0.';

  @override
  String get creditsDrawings =>
      'Les dessins des exercices sont © Alberto Colella, tous droits réservés.';

  @override
  String get openSourceLicenses => 'Licences open source';

  @override
  String get importNoRoutinesGymMane =>
      'Ce fichier ne contient que ton historique. Pour récupérer aussi tes routines, utilise la sauvegarde de GymMane : Settings → Export backup (ZIP).';

  @override
  String get caloriesEstimated => 'Calories estimées';

  @override
  String get alertWorkBody => 'À toi';

  @override
  String get alertFinishedTitle => 'Entraînement terminé';

  @override
  String get alertFinishedBody => 'Ouvre Stillset pour l\'enregistrer';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String personalBest(String value) {
    return 'Record : $value';
  }

  @override
  String get exportTitle => 'Exporter tes données';

  @override
  String get exportHint => 'Routines, semaine et historique dans un fichier';

  @override
  String get exportDone => 'Données exportées';

  @override
  String get exportFailed => 'Impossible d\'enregistrer le fichier';

  @override
  String get backupReminderTitle => 'Mets tes données à l\'abri';

  @override
  String get backupReminderBody =>
      'La sauvegarde d\'Android n\'inclut pas Stillset. Exporte tes données de temps en temps pour ne pas les perdre si ton téléphone casse.';

  @override
  String get backupReminderPro => 'Avec Pro, les copies sont automatiques.';

  @override
  String get backupReminderAction => 'Exporter';

  @override
  String get later => 'Plus tard';

  @override
  String get muscleAbdominals => 'Abdominaux';

  @override
  String get muscleAbductors => 'Abducteurs';

  @override
  String get muscleAdductors => 'Adducteurs';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleCalves => 'Mollets';

  @override
  String get muscleChest => 'Pectoraux';

  @override
  String get muscleForearms => 'Avant-bras';

  @override
  String get muscleGlutes => 'Fessiers';

  @override
  String get muscleHamstrings => 'Ischio-jambiers';

  @override
  String get muscleLats => 'Grands dorsaux';

  @override
  String get muscleLowerBack => 'Bas du dos';

  @override
  String get muscleMiddleBack => 'Milieu du dos';

  @override
  String get muscleNeck => 'Cou';

  @override
  String get muscleQuadriceps => 'Quadriceps';

  @override
  String get muscleShoulders => 'Épaules';

  @override
  String get muscleTraps => 'Trapèzes';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleUpperChest => 'Haut des pectoraux';

  @override
  String get muscleMiddleChest => 'Milieu des pectoraux';

  @override
  String get muscleLowerChest => 'Bas des pectoraux';

  @override
  String get muscleFrontDelts => 'Deltoïde antérieur';

  @override
  String get muscleSideDelts => 'Deltoïde latéral';

  @override
  String get muscleRearDelts => 'Deltoïde postérieur';

  @override
  String get muscleObliques => 'Obliques';

  @override
  String get hintQuadriceps => 'devant la cuisse';

  @override
  String get hintHamstrings => 'derrière la cuisse';

  @override
  String get hintGlutes => 'fesses';

  @override
  String get hintCalves => 'sous le genou';

  @override
  String get hintAdductors => 'intérieur de la cuisse';

  @override
  String get hintAbductors => 'extérieur de la hanche';

  @override
  String get hintLats => 'côtés du dos';

  @override
  String get hintMiddleBack => 'entre les omoplates';

  @override
  String get hintTraps => 'entre cou et épaules';

  @override
  String get hintLowerBack => 'en bas du dos';

  @override
  String get hintUpperChest => 'vers les clavicules';

  @override
  String get hintMiddleChest => 'au centre';

  @override
  String get hintLowerChest => 'vers les côtes';

  @override
  String get hintFrontDelts => 'devant l\'épaule';

  @override
  String get hintSideDelts => 'côté de l\'épaule';

  @override
  String get hintRearDelts => 'derrière l\'épaule';

  @override
  String get hintBiceps => 'devant le bras';

  @override
  String get hintTriceps => 'derrière le bras';

  @override
  String get hintForearms => 'du coude au poignet';

  @override
  String get hintAbdominals => 'devant le ventre';

  @override
  String get hintObliques => 'côtés du ventre';

  @override
  String muscleGroupWhole(String group) {
    return '$group : tout le groupe. Si tu veux, seulement :';
  }

  @override
  String muscleGroupOnly(String group) {
    return '$group : seulement';
  }

  @override
  String get groupLegs => 'Jambes';

  @override
  String get groupCore => 'Abdos';

  @override
  String get groupChest => 'Pectoraux';

  @override
  String get groupBack => 'Dos';

  @override
  String get groupShoulders => 'Épaules';

  @override
  String get groupArms => 'Bras';

  @override
  String get lockScreen => 'Verrouiller l\'écran';

  @override
  String get holdToUnlock => 'Maintiens pour déverrouiller';

  @override
  String get proIntro =>
      'Un seul achat, pour toujours. Le reste de l\'app reste gratuit et complet.';

  @override
  String get proThanks =>
      'Merci ! Pro est actif sur ton compte et te suit sur tous tes téléphones.';

  @override
  String get proAutoBackupTitle => 'Sauvegarde automatique';

  @override
  String get proAutoBackupHint =>
      'Une copie après chaque entraînement, dans un dossier de ton choix ou sur ton Google Drive.';

  @override
  String get proEncryptedTitle => 'Copies chiffrées';

  @override
  String get proEncryptedHint =>
      'Si tu veux, elles ne s\'ouvrent qu\'avec ta clé.';

  @override
  String get proStatsTitle => 'Statistiques avancées';

  @override
  String get proStatsHint =>
      'Graphiques de progrès par exercice et par semaine.';

  @override
  String get proWeightTitle => 'Poids au fil du temps';

  @override
  String get proWeightHint =>
      'Note ton poids et vois comment il évolue au fil du temps.';

  @override
  String get proColorsTitle => 'Plus de couleurs';

  @override
  String get proColorsHint =>
      'Deux autres couleurs pour l\'app, en plus du bleu et du rose.';

  @override
  String get proFreeNote =>
      'Routines, entraînements, historique, importation et export manuel restent gratuits.';

  @override
  String proBuy(String price) {
    return 'Débloquer Pro · $price';
  }

  @override
  String get proBuyNoPrice => 'Débloquer Pro';

  @override
  String get proOnce => 'Un seul paiement, sans abonnement';

  @override
  String get proRestore => 'Tu as déjà Pro ? Vérifier à nouveau';

  @override
  String get proActive => 'Pro actif';

  @override
  String get proPrivacyShortBody =>
      'Stillset fonctionne sans compte et sans internet. Tes données restent sur ton téléphone : nous ne les collectons pas, ne les vendons pas et ne les partageons avec personne. Avec Stillset Pro, tu peux choisir d\'enregistrer des copies dans un dossier ou sur ton propre Google Drive.';

  @override
  String get proPrivacyDeviceBody =>
      'Ton profil (prénom, sexe, année ou date de naissance, taille, poids, unités), tes routines, ton plan de la semaine, les exercices que tu as créés avec leurs photos, l\'historique de tes entraînements et celui de ton poids. Ils sont enregistrés dans l\'espace privé de l\'app et ne sont pas inclus dans la sauvegarde automatique d\'Android. Si tu passes à un nouveau téléphone avec le transfert direct d\'Android, ils y arrivent sans passer par nous.';

  @override
  String get proPrivacyBackupTitle => 'Sauvegarde automatique';

  @override
  String get proPrivacyBackupBody =>
      'Seulement avec Stillset Pro, et seulement si tu l\'actives, l\'app enregistre des copies des données indiquées ci-dessus là où tu le choisis, et les lit quand tu demandes à les restaurer. Nous n\'avons pas accès aux copies.\n\nDans un dossier : Stillset ne voit que celui que tu choisis. Toute personne qui peut l\'ouvrir peut lire les copies non chiffrées, y compris les apps qui le synchronisent ailleurs.\n\nSur Google Drive : les copies vont directement de ton téléphone à Google et restent dans un dossier caché que les autres apps ne voient pas. Google donne à l\'app l\'adresse e-mail du compte que tu choisis ; elle reste sur ton téléphone pour t\'indiquer lequel est utilisé. Stillset ne peut pas voir les autres fichiers de ton Drive.\n\nTu peux chiffrer les copies avec une clé créée sur ton téléphone, que tu enregistres dans un fichier : sans la clé, personne ne peut les lire, ni Google ni nous. Sans chiffrement, sur Drive, Google les protège comme tes autres fichiers. Si la sauvegarde d\'Android est activée et chiffrée de bout en bout, elle peut emporter la clé sur un nouveau téléphone ; tes données n\'y vont pas.\n\nTu peux déconnecter le dossier ou le compte à tout moment.';

  @override
  String get proPrivacyNoTrackingBody =>
      'L\'app ne contient ni publicité, ni outil d\'analyse, ni suivi. Elle se connecte à internet uniquement pour l\'achat de Stillset Pro, géré par le Play Store, et pour la sauvegarde sur Google Drive, si tu la connectes.';

  @override
  String get proPrivacyDeleteBody =>
      'Chaque entraînement peut être supprimé depuis Historique. Désinstaller l\'app, ou effacer ses données dans les réglages d\'Android, supprime tout ce qui est sur le téléphone. Les copies dans un dossier y restent jusqu\'à ce que tu les supprimes. Celles sur Google Drive peuvent être supprimées depuis l\'écran de sauvegarde de l\'app ou depuis les réglages de Google Drive.';

  @override
  String get proTileHint => 'Sauvegarde automatique et statistiques';

  @override
  String get contactTitle => 'Écris-moi';

  @override
  String get contactHint => 'Ouvre ton app de messagerie';

  @override
  String get contactProYes => 'Pro : oui, sans numéro de commande';

  @override
  String get contactProNo => 'Pro : non';

  @override
  String contactProOrder(String id) {
    return 'Pro : commande $id';
  }

  @override
  String contactNoMailApp(String address) {
    return 'Aucune app de messagerie trouvée. Écris à $address';
  }

  @override
  String appVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get exerciseRemoved => 'Exercice retiré';

  @override
  String get undo => 'Annuler';

  @override
  String get testProOn => 'Pro de test activé (versions de test uniquement)';

  @override
  String get testProOff => 'Pro de test désactivé';

  @override
  String get reminderRemindAt => 'Me le rappeler à';

  @override
  String get reminderHint =>
      'Seulement si l\'entraînement n\'est pas encore fait';

  @override
  String get reminderTitle => 'C\'est l\'heure de s\'entraîner';

  @override
  String get reminderChannel => 'Rappel d\'entraînement';

  @override
  String get reminderChannelDescription =>
      'Une notification à l\'heure choisie les jours avec une routine';

  @override
  String get reminderChangeTime => 'Changer l\'heure';

  @override
  String supersetOf(int index, int total) {
    return 'Superset · $index sur $total';
  }

  @override
  String roundOf(int index, int total) {
    return 'Tour $index sur $total';
  }

  @override
  String roundN(int index) {
    return 'Tour $index';
  }

  @override
  String thenNoRest(String name) {
    return 'Ensuite : $name · sans repos';
  }

  @override
  String get rounds => 'Tours';

  @override
  String get superset => 'Superset';

  @override
  String get supersetHint => 'sans repos entre les exercices';

  @override
  String get linkToNextHint => 'Ils alternent, une série chacun, sans repos';

  @override
  String updateRoutineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mettre à jour les routines ?',
      one: 'Mettre à jour la routine ?',
    );
    return '$_temp0';
  }

  @override
  String get updateRoutineHint => 'Touche pour mettre à jour.';

  @override
  String get updateRoutine => 'Mettre à jour la routine';

  @override
  String get routineUpdated => 'Routine mise à jour';

  @override
  String get routineChangeUndone => 'Modification annulée';

  @override
  String changedSets(int count, String sets) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'séries $sets',
      one: 'série $sets',
    );
    return '$_temp0';
  }

  @override
  String get anotherRoundShort => 'Encore un tour';

  @override
  String get tryIt => 'Essayer';

  @override
  String newRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux records',
      one: 'Nouveau record',
    );
    return '$_temp0';
  }

  @override
  String andMore(int count) {
    return 'et $count de plus';
  }

  @override
  String get setTypeNormal => 'Normale';

  @override
  String get setTypeWarmUp => 'Échauffement';

  @override
  String get setTypeFailure => 'Jusqu\'à l\'échec';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypeNormalHint => 'Compte dans les records et l\'historique';

  @override
  String get setTypeWarmUpHint =>
      'Ne compte ni dans les records ni dans les séries';

  @override
  String get setTypeFailureHint =>
      'Jusqu\'à ne plus pouvoir finir une autre répétition';

  @override
  String get setTypeDropHint =>
      'Juste après la précédente, plus légère et sans repos';

  @override
  String get setTypeWarmUpShort => 'É';

  @override
  String get setTypeFailureShort => 'X';

  @override
  String get setTypeDropShort => 'D';

  @override
  String get tapSetNumberHint =>
      'Touche le numéro pour changer le type de série';

  @override
  String get tapNumbersHint =>
      'Touche un nombre pour le saisir, ou le numéro de la série pour changer son type';

  @override
  String setN(int n) {
    return 'Série $n';
  }

  @override
  String setTypeOfSet(int n) {
    return 'Type de la série $n';
  }

  @override
  String get ok => 'OK';

  @override
  String get date => 'Date';

  @override
  String lastNDays(int n) {
    return '$n derniers jours';
  }

  @override
  String get bodyWeight => 'Poids du corps';

  @override
  String weightChange(String change, int days) {
    return '$change en $days jours';
  }

  @override
  String get logWeight => 'Noter mon poids';

  @override
  String get updateWeight => 'Mettre à jour mon poids';

  @override
  String get updateWeightHint =>
      'Il sert à estimer les calories pendant l\'entraînement.';

  @override
  String get weightWithPro =>
      'Avec Pro, vois comment il évolue au fil du temps';

  @override
  String get logWeightHint =>
      'Note ton poids pour voir comment il évolue au fil du temps.';

  @override
  String todayDate(String date) {
    return 'Aujourd\'hui, $date';
  }

  @override
  String lastWeighIn(String unit, String weight, String date) {
    return '$unit · dernière fois $weight le $date';
  }

  @override
  String tapToType(String unit) {
    return '$unit · touche le nombre pour le saisir';
  }

  @override
  String get phoneVibrationOff =>
      'La vibration est désactivée dans les réglages du téléphone, donc aucune app ne peut vibrer. Active « Vibreur et retour haptique ».';

  @override
  String get openPhoneSettings => 'Ouvrir les réglages';

  @override
  String get minimizeWorkout => 'Retour à l\'app, l\'entraînement continue';

  @override
  String nextUp(String name) {
    return 'Suivant : $name';
  }

  @override
  String get swapExercise => 'Remplacer par une alternative';

  @override
  String get onlyToday => 'Seulement pour aujourd\'hui';

  @override
  String onlyTodayInsteadOf(String name) {
    return 'Seulement pour aujourd\'hui, à la place de $name';
  }

  @override
  String get insteadOf => 'À la place de';

  @override
  String get alternativesHint =>
      'Les séries et le repos ne changent pas. Le poids est à choisir de nouveau.';

  @override
  String get noAlternatives =>
      'Aucune alternative proche. Tu peux chercher parmi tous les exercices.';

  @override
  String get searchAllExercises => 'Chercher parmi tous les exercices';

  @override
  String get backToRoutineExercise => 'Revenir à celui de la routine';

  @override
  String get alternatives => 'Alternatives';

  @override
  String get replaceWithAlternative => 'Remplacer par une alternative';

  @override
  String get chooseExercise => 'Choisir un exercice';

  @override
  String get chooseThisExercise => 'Choisir cet exercice';

  @override
  String get legLeft => 'Jambe gauche';

  @override
  String get legRight => 'Jambe droite';

  @override
  String get armLeft => 'Bras gauche';

  @override
  String get armRight => 'Bras droit';

  @override
  String get bodyLeft => 'Côté gauche';

  @override
  String get bodyRight => 'Côté droit';

  @override
  String get legLeftShort => 'Gauche';

  @override
  String get legRightShort => 'Droite';

  @override
  String get sideLeftShort => 'Gauche';

  @override
  String get sideRightShort => 'Droit';

  @override
  String get nowLeft => 'Passe à gauche';

  @override
  String get nowRight => 'Passe à droite';

  @override
  String thenSide(String side) {
    return 'Ensuite : $side';
  }

  @override
  String perSide(String amount) {
    return '$amount par côté';
  }

  @override
  String inTotal(String amount) {
    return '$amount au total';
  }

  @override
  String get startFromLeft => 'Commence à gauche';

  @override
  String get startFromRight => 'Commence à droite';

  @override
  String get repsPerSide => 'Rép. par côté';

  @override
  String get durationPerSide => 'Durée par côté';

  @override
  String get prefStartSide => 'Commencer par';

  @override
  String get prefStartSideHint => 'Dans les exercices un côté à la fois';

  @override
  String get prefTrainedSides => 'Côtés à entraîner';

  @override
  String get prefTrainedSidesHint => 'Jambes et bras';

  @override
  String get allSides => 'Tous';

  @override
  String get trainedSidesBody =>
      'Dans les exercices un côté à la fois, l\'app te guide seulement sur ceux que tu choisis.';

  @override
  String get trainedSidesNote =>
      'Tes routines ne changent pas : reviens à « Les deux » et tout redevient comme avant.';

  @override
  String get bothLimbs => 'Les deux';

  @override
  String get bothArms => 'Les deux';

  @override
  String get bothSides => 'Les deux';

  @override
  String get rightAndLeft => 'Droite et gauche';

  @override
  String get sideModeOne => 'Un côté à la fois';

  @override
  String sideModeOneHint(String amount) {
    return '$amount d\'un côté, puis $amount de l\'autre.';
  }

  @override
  String get sideModeAlternating => 'Alternés';

  @override
  String sideModeAlternatingHint(String amount) {
    return 'Tu changes à chaque répétition, $amount au total.';
  }

  @override
  String get sideModeTogether => 'Ne pas diviser';

  @override
  String get sideModeTogetherHint =>
      'L\'app ne distingue pas les côtés : c\'est toi qui les comptes.';

  @override
  String get sidesToDo => 'Côtés à faire';

  @override
  String get asInProfile => 'Comme dans le Profil';

  @override
  String askSidesTitle(String name) {
    return '$name se fait un côté à la fois';
  }

  @override
  String askSidesBody(String sets) {
    return 'Tu veux que l\'app te guide d\'abord d\'un côté, puis de l\'autre ? Ça devient $sets.';
  }

  @override
  String get askSidesNo => 'Laisser ainsi';

  @override
  String get askSidesYes => 'Oui, diviser';

  @override
  String get oneSideToday => 'Faire un seul côté';

  @override
  String get bothSidesToday => 'Faire les deux côtés';

  @override
  String onlySide(String side) {
    return '$side seulement';
  }

  @override
  String get verbPush => 'Pousse';

  @override
  String get verbPull => 'Tire';

  @override
  String get verbLift => 'Soulève';

  @override
  String get verbSqueeze => 'Contracte';

  @override
  String get verbTwist => 'Tourne';

  @override
  String get verbHold => 'Tiens bon';

  @override
  String get verbJump => 'Saute';

  @override
  String get verbRun => 'Cours';

  @override
  String get verbWalk => 'Marche';

  @override
  String get verbPedal => 'Pédale';

  @override
  String get verbRow => 'Rame';

  @override
  String get verbClimb => 'Monte';

  @override
  String get verbSwim => 'Nage';

  @override
  String get verbToss => 'Lance';

  @override
  String get verbBreathe => 'Respire';

  @override
  String get verbGo => 'Vas-y';

  @override
  String get pauseStart => 'Mettre les entraînements en pause';

  @override
  String get pauseOtherWay => 'Tu n\'arrives pas à maintenir ?';

  @override
  String get pauseConfirm => 'Faire une pause ?';

  @override
  String get pausedNow => 'En pause';

  @override
  String get pausedTag => 'en pause';

  @override
  String pickUp(String routine, String day) {
    return 'Reprendre $routine de $day ?';
  }

  @override
  String pickedUp(String routine, String day) {
    return 'Aujourd\'hui, tu fais $routine de $day';
  }

  @override
  String todayInsteadOf(String name) {
    return 'Aujourd\'hui, à la place de $name';
  }

  @override
  String get pauseEnd => 'Arrêter la pause';

  @override
  String get pauseEndConfirm => 'Arrêter la pause ?';

  @override
  String get pausedNote => 'Aucun rappel tant que la pause dure.';

  @override
  String get holdHint => 'maintiens appuyé';
}
