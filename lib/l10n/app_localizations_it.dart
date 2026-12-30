// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get close => 'Chiudi';

  @override
  String get done => 'Fatto';

  @override
  String get start => 'Inizia';

  @override
  String get more => 'Più';

  @override
  String get less => 'Meno';

  @override
  String get moreOptions => 'Altro';

  @override
  String get restDay => 'Riposo';

  @override
  String get newRoutine => 'Nuova routine';

  @override
  String get male => 'Uomo';

  @override
  String get female => 'Donna';

  @override
  String get nonBinary => 'Non binario / preferisco non dirlo';

  @override
  String get unitsMetric => 'kg · cm';

  @override
  String get unitsImperial => 'lb · in';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi',
      one: '1 esercizio',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return 'circa $minutes min';
  }

  @override
  String setsSummary(String sets, String amount) {
    return '$sets × $amount';
  }

  @override
  String get tabWeek => 'Settimana';

  @override
  String get tabRoutines => 'Routine';

  @override
  String get tabExercises => 'Esercizi';

  @override
  String get tabHistory => 'Storico';

  @override
  String get tabProfile => 'Profilo';

  @override
  String get alertsIntroTitle => 'Ti avviso quando tocca a te';

  @override
  String get alertsIntroBody =>
      'Con una notifica, anche a schermo spento o in un\'altra app.';

  @override
  String get alertsIntroAllow => 'Attiva';

  @override
  String get alertsIntroExact =>
      'Per avvisarti in orario, Android chiede anche il permesso «Sveglie e promemoria».';

  @override
  String get tutorialIntroTitle => 'Ti mostro i primi passi';

  @override
  String get tutorialIntroTurn =>
      'Trascina il punto lungo il cerchio\ne fai tutto il giro.';

  @override
  String get tutorialIntroStart => 'Mostrami';

  @override
  String get tutorialLeaveTitle => 'Uscire dal tutorial?';

  @override
  String get tutorialLeaveStay => 'Continua';

  @override
  String get tutorialLeaveConfirm => 'Esci';

  @override
  String get alertsOffNote =>
      'Le notifiche sono spente: a schermo spento o in un\'altra app non ricevi gli avvisi dell\'allenamento.';

  @override
  String get alertsLateNote =>
      'Gli avvisi dell\'allenamento possono arrivare in ritardo. Consenti «Sveglie e promemoria».';

  @override
  String get onboardingBody =>
      'I dati servono a stimare le calorie e restano sul tuo telefono.';

  @override
  String get yourGender => 'Il tuo genere';

  @override
  String get yourUnits => 'Chilogrammi o libbre?';

  @override
  String get yourUnitsBody => 'Potrai cambiare idea in Profilo.';

  @override
  String get yourHeight => 'La tua altezza';

  @override
  String slideToChoose(Object button) {
    return 'Trascina il punto lungo il cerchio. Quando vedi la tua scelta, premi $button.';
  }

  @override
  String turnToChoose(Object button) {
    return 'Trascina il punto lungo il cerchio, poi premi $button.';
  }

  @override
  String get yourWeight => 'Il tuo peso';

  @override
  String get yourWeightBody =>
      'Trascina il punto. Con − e + aggiusti i decimali.';

  @override
  String get yourBirthYear => 'Il tuo anno di nascita';

  @override
  String get yourBirthYearBody => 'Basta l\'anno.';

  @override
  String get turnTheRing => 'Gira il cerchio';

  @override
  String get turnForDays => 'Trascina il punto per vedere gli altri giorni';

  @override
  String get firstDaysTitle => 'Scegli il primo giorno di allenamento';

  @override
  String get firstDaysBody =>
      'Trascina il punto su un giorno e alza il dito. Ripeti se fai questa routine in più giorni.';

  @override
  String firstDaysNote(Object week) {
    return 'Per gli altri giorni potrai creare altre routine nella schermata $week.';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$_temp0';
  }

  @override
  String get firstExercisesTitle => 'Scegli gli esercizi';

  @override
  String firstExercisesBody(Object name) {
    return 'Tocca quelli da mettere in “$name”.';
  }

  @override
  String get firstRoutineTitle => 'Crea la tua prima routine';

  @override
  String get firstRoutineBody =>
      'Una routine raccoglie gli esercizi di un allenamento. Dalle un nome, o lascia questo.';

  @override
  String get firstRoutineNote => 'Poi scegli i suoi giorni e i suoi esercizi.';

  @override
  String get myRoutine => 'La mia routine';

  @override
  String get goOn => 'Avanti';

  @override
  String stepOf(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get name => 'Nome';

  @override
  String get gender => 'Genere';

  @override
  String get birthYear => 'Anno di nascita';

  @override
  String get birthYearHint => 'Scegli l\'anno';

  @override
  String get birthDay => 'Giorno e mese';

  @override
  String get birthDayHint => 'Facoltativi';

  @override
  String get addBirthYear => 'Aggiungi l\'anno di nascita';

  @override
  String get addName => 'Aggiungi il tuo nome';

  @override
  String get completeYourData => 'Completa i tuoi dati';

  @override
  String get addWeight => 'Aggiungi il peso';

  @override
  String get addWeightHint => 'Aggiungi il peso per stimare le calorie.';

  @override
  String get editProfile => 'I tuoi dati';

  @override
  String get editProfileHint =>
      'Genere, anno di nascita e altezza servono, insieme al peso, a stimare le calorie mentre ti alleni.';

  @override
  String get units => 'Unità di misura';

  @override
  String get height => 'Altezza';

  @override
  String get weight => 'Peso';

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String get today => 'Oggi';

  @override
  String changeDay(String day) {
    return 'Cambia le routine di $day';
  }

  @override
  String addToDay(String day) {
    return 'Aggiungi una routine a $day';
  }

  @override
  String whatOnDay(String day) {
    return 'Cosa fai di $day?';
  }

  @override
  String get editDayHint => 'Tocca + per aggiungere, − per togliere.';

  @override
  String get finishEditing => 'Fine';

  @override
  String everyWeekday(String day) {
    return 'Ogni $day';
  }

  @override
  String get backToToday => 'Torna a oggi';

  @override
  String get fromNextWeek => 'Vale dalla prossima settimana.';

  @override
  String get changesUndone => 'Modifiche annullate';

  @override
  String addNamed(String name) {
    return 'Aggiungi $name';
  }

  @override
  String removeNamed(String name) {
    return 'Togli $name';
  }

  @override
  String get routineDays => 'Giorni';

  @override
  String get oneWorkout => 'Un solo allenamento';

  @override
  String get separateWorkouts => 'Allenamenti separati';

  @override
  String get minutesWord => 'minuti';

  @override
  String minutesDoneWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuti fatti',
      one: 'minuto fatto',
    );
    return '$_temp0';
  }

  @override
  String get nothingPlanned => 'Niente in programma.';

  @override
  String sessionOf(int index, int total) {
    return '$index di $total';
  }

  @override
  String thenSession(String names, String exercises) {
    return 'Poi: $names · $exercises';
  }

  @override
  String get thisWeekOnlyTag => 'solo questa settimana';

  @override
  String get linkToNext => 'Superserie con il successivo';

  @override
  String get thisWeekOnly => 'Solo questa settimana';

  @override
  String get allDays => 'Tutti i giorni';

  @override
  String get daysKept => 'Questa settimana non cambia';

  @override
  String get noRoutines =>
      'Crea la prima routine e scegli i giorni in cui farla.';

  @override
  String get warmUpTag => 'riscaldamento';

  @override
  String startRoutine(String name) {
    return 'Inizia $name';
  }

  @override
  String get editRoutine => 'Modifica routine';

  @override
  String get deleteRoutine => 'Elimina routine';

  @override
  String get deleteRoutineTitle => 'Eliminare la routine?';

  @override
  String deleteRoutineBody(String name) {
    return '«$name» sparisce anche dai giorni a cui è assegnata.';
  }

  @override
  String get discardTitle => 'Uscire senza salvare?';

  @override
  String get discardBody => 'Le modifiche a questa routine andranno perse.';

  @override
  String get stay => 'Resta';

  @override
  String get leave => 'Esci';

  @override
  String get routineName => 'Nome routine';

  @override
  String get routineNameHint => 'Es. Gambe e core';

  @override
  String get routineOptions => 'Tempi e opzioni';

  @override
  String optionsRests(String sets, String exercises) {
    return 'Recupero $sets tra le serie, $exercises tra gli esercizi';
  }

  @override
  String optionsReady(String time) {
    return 'Preparazione $time';
  }

  @override
  String roundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giri',
      one: '1 giro',
    );
    return '$_temp0';
  }

  @override
  String get optionsWarmUp => 'Riscaldamento di tutti i giorni';

  @override
  String get optionsWarmUpGoesOn => 'poi subito l\'allenamento';

  @override
  String whatIsIt(String name) {
    return 'Che cos\'è: $name';
  }

  @override
  String get restBetweenSetsInfo =>
      'La pausa dopo ogni serie, prima della successiva dello stesso esercizio. Se un esercizio ha un recupero suo, vale quello.';

  @override
  String get restBetweenExercisesInfo =>
      'La pausa quando finisci un esercizio, prima di passare al prossimo.';

  @override
  String get readyInfo =>
      'Il conto alla rovescia per metterti in posizione prima di ogni esercizio.';

  @override
  String get roundsInfo =>
      'Quante volte ripeti tutta la routine, dal primo all\'ultimo esercizio.';

  @override
  String get restBetweenExercises => 'Recupero tra esercizi';

  @override
  String get readyBeforeEach => 'Preparazione';

  @override
  String get readyBeforeEachLong => 'Preparazione prima di ogni esercizio';

  @override
  String get off => 'No';

  @override
  String get warmUpRoutine => 'Usala come riscaldamento di tutti i giorni';

  @override
  String get prependWarmUpHint =>
      'Parte da sola prima del primo allenamento del giorno';

  @override
  String get continueAfterWarmUp => 'Parti subito con l\'allenamento';

  @override
  String get continueAfterWarmUpHint =>
      'Alla fine del riscaldamento, senza chiederti conferma';

  @override
  String get lastWarmUpSet => 'Ultima serie del riscaldamento';

  @override
  String get skipWarmUp => 'Salta il riscaldamento';

  @override
  String skipRoutineTitle(String name) {
    return 'Saltare «$name»?';
  }

  @override
  String get warmUpDoneTitle => 'Riscaldamento terminato';

  @override
  String get warmUpDoneQuestion => 'Vuoi iniziare l\'allenamento di oggi?';

  @override
  String get startWorkout => 'Inizia l\'allenamento';

  @override
  String get endAfterWarmUp => 'Salva il riscaldamento ed esci';

  @override
  String get alertWarmUpDoneBody => 'Apri Stillset per iniziare l\'allenamento';

  @override
  String exercisesHeader(int count) {
    return 'Esercizi · $count';
  }

  @override
  String get dragToReorder => 'trascina per riordinare';

  @override
  String get swipeToDelete => 'scorri a sinistra per eliminare';

  @override
  String get addExercise => 'Aggiungi esercizio';

  @override
  String get removeExercise => 'Togli esercizio';

  @override
  String viewExercise(String name) {
    return 'Vedi $name';
  }

  @override
  String get kindRepsShort => 'rip.';

  @override
  String get kindTimeShort => 'tempo';

  @override
  String get addExercises => 'Aggiungi esercizi';

  @override
  String get searchExercise => 'Cerca un esercizio';

  @override
  String get clearSearch => 'Cancella la ricerca';

  @override
  String get filterMuscle => 'Muscolo';

  @override
  String get filterEquipment => 'Attrezzo';

  @override
  String get filterClear => 'Azzera';

  @override
  String get filterType => 'Tipo';

  @override
  String get typeStrength => 'Forza';

  @override
  String get typePowerlifting => 'Powerlifting';

  @override
  String get typeOlympicLifting => 'Pesistica';

  @override
  String get typeStrongman => 'Strongman';

  @override
  String get typeCalisthenics => 'Calisthenics';

  @override
  String get typeFunctional => 'Funzionale';

  @override
  String get typeYoga => 'Yoga';

  @override
  String get typePilates => 'Pilates';

  @override
  String get typeSelfMassage => 'Automassaggio';

  @override
  String get typeWithPartner => 'In coppia';

  @override
  String get typeOptional => 'Tipo (facoltativo)';

  @override
  String get typeStretching => 'Stretching';

  @override
  String get typeCardio => 'Cardio';

  @override
  String get typePlyometrics => 'Pliometria';

  @override
  String get orderCommon => 'Più comuni';

  @override
  String get orderName => 'A-Z';

  @override
  String get orderNameReversed => 'Z-A';

  @override
  String get orderTooltip => 'Ordina';

  @override
  String exerciseCountOf(int count, int total) {
    return '$count di $total esercizi';
  }

  @override
  String showNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count esercizi',
      one: 'Mostra 1 esercizio',
      zero: 'Nessun esercizio',
    );
    return '$_temp0';
  }

  @override
  String get noExercisesFound => 'Nessun esercizio con questi filtri.';

  @override
  String get all => 'Tutti';

  @override
  String createNamed(String name) {
    return 'Non c\'è? Crea «$name»';
  }

  @override
  String get createHint => 'foto, muscolo e attrezzi';

  @override
  String get yours => 'tuo';

  @override
  String addNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count esercizi',
      one: 'Aggiungi 1 esercizio',
    );
    return '$_temp0';
  }

  @override
  String get exerciseNameLabel => 'Nome';

  @override
  String get newExercise => 'Nuovo esercizio';

  @override
  String get mainMuscle => 'Muscolo principale';

  @override
  String get equipmentOptional => 'Attrezzi (facoltativi)';

  @override
  String get equipmentBodyOnly => 'Corpo libero';

  @override
  String get equipmentDumbbell => 'Manubri';

  @override
  String get equipmentBarbell => 'Bilanciere';

  @override
  String get equipmentKettlebells => 'Kettlebell';

  @override
  String get equipmentBands => 'Elastici';

  @override
  String get equipmentCable => 'Cavi';

  @override
  String get equipmentMachine => 'Macchina';

  @override
  String get equipmentEzBar => 'Bilanciere EZ';

  @override
  String get equipmentMedicineBall => 'Palla medica';

  @override
  String get equipmentExerciseBall => 'Fitball';

  @override
  String get equipmentFoamRoll => 'Foam roller';

  @override
  String get equipmentPullUpBar => 'Sbarra';

  @override
  String get equipmentParallelBars => 'Parallele';

  @override
  String get equipmentPlates => 'Dischi';

  @override
  String get equipmentBox => 'Box o step';

  @override
  String get equipmentSuspension => 'Cinghie da sospensione';

  @override
  String get equipmentStretchStrap => 'Cinghia da stretching';

  @override
  String get equipmentSled => 'Slitta';

  @override
  String get equipmentCones => 'Coni';

  @override
  String get equipmentAbWheel => 'Ruota per addominali';

  @override
  String get equipmentAtlasStone => 'Pietra di Atlante';

  @override
  String get equipmentAtlasTrainer => 'Attrezzo per pietra di Atlante';

  @override
  String get equipmentThickBar => 'Bilanciere spesso';

  @override
  String get equipmentBackExtensionBench => 'Panca per iperestensioni';

  @override
  String get equipmentBackpack => 'Zaino';

  @override
  String get equipmentBalanceBoard => 'Tavoletta propriocettiva';

  @override
  String get equipmentBattleRope => 'Battle rope';

  @override
  String get equipmentBench => 'Panca';

  @override
  String get equipmentBicycle => 'Bicicletta';

  @override
  String get equipmentChains => 'Catene';

  @override
  String get equipmentChair => 'Sedia';

  @override
  String get equipmentCircusBell => 'Manubrio da circo';

  @override
  String get equipmentClimbingRope => 'Fune per arrampicata';

  @override
  String get equipmentConansWheel => 'Ruota di Conan';

  @override
  String get equipmentDeadliftFrame => 'Telaio con maniglie';

  @override
  String get equipmentDipBelt => 'Cintura per zavorra';

  @override
  String get equipmentFarmersHandles => 'Maniglie con pesi';

  @override
  String get equipmentFlotationBelt => 'Cintura galleggiante';

  @override
  String get equipmentHarness => 'Imbracatura';

  @override
  String get equipmentHeadHarness => 'Imbracatura per la testa';

  @override
  String get equipmentHeavyBag => 'Sacco da boxe';

  @override
  String get equipmentHurdles => 'Ostacoli';

  @override
  String get equipmentJumpRope => 'Corda per saltare';

  @override
  String get equipmentKeg => 'Barile';

  @override
  String get equipmentKickboard => 'Tavoletta da nuoto';

  @override
  String get equipmentLiftingBlock => 'Peso con maniglia';

  @override
  String get equipmentLog => 'Tronco';

  @override
  String get equipmentMassageStick => 'Bastone per massaggio';

  @override
  String get equipmentPole => 'Palo';

  @override
  String get equipmentPool => 'Piscina';

  @override
  String get equipmentRings => 'Anelli';

  @override
  String get equipmentRowingBoat => 'Barca a remi';

  @override
  String get equipmentSandbag => 'Sacco di sabbia';

  @override
  String get equipmentSkates => 'Pattini';

  @override
  String get equipmentSledgehammer => 'Mazza';

  @override
  String get equipmentSlider => 'Pattino scorrevole';

  @override
  String get equipmentStick => 'Bastone';

  @override
  String get equipmentTire => 'Pneumatico';

  @override
  String get equipmentTowel => 'Asciugamano';

  @override
  String get equipmentTrapBar => 'Trap bar';

  @override
  String get equipmentTrekkingPoles => 'Bastoncini da trekking';

  @override
  String get equipmentWristRoller => 'Rullo per polsi';

  @override
  String get equipmentYoke => 'Giogo';

  @override
  String get equipmentTagHint => 'Cerca o scrivi un attrezzo';

  @override
  String removeTag(String name) {
    return 'Togli $name';
  }

  @override
  String addTag(String name) {
    return 'Aggiungi «$name»';
  }

  @override
  String get edit => 'Modifica';

  @override
  String get swipeOwnHint =>
      'Scorri a destra per modificare, a sinistra per eliminare';

  @override
  String get editExercise => 'Modifica esercizio';

  @override
  String get deleteExercise => 'Elimina esercizio';

  @override
  String get deleteExerciseTitle => 'Eliminare l\'esercizio?';

  @override
  String deleteExerciseBody(String name) {
    return '«$name» sparisce dall\'elenco, con la sua foto. Lo storico resta.';
  }

  @override
  String deleteExerciseInRoutines(String names) {
    return 'Resta nelle routine che lo usano: $names. Se non lo vuoi più, toglilo da lì.';
  }

  @override
  String get photoOptional => 'Foto (facoltativa)';

  @override
  String get photoTake => 'Scatta';

  @override
  String get photoChoose => 'Galleria';

  @override
  String get photoRemove => 'Togli foto';

  @override
  String get photoFailed => 'Non riesco ad aprire la foto';

  @override
  String photoOf(String name) {
    return 'Foto di $name';
  }

  @override
  String get yourExercises => 'Tuoi';

  @override
  String get createExercise => 'Crea esercizio';

  @override
  String get configureExercise => 'Configura esercizio';

  @override
  String get reps => 'Ripetizioni';

  @override
  String get timed => 'A tempo';

  @override
  String get duration => 'Durata';

  @override
  String get incline => 'Pendenza';

  @override
  String repsOfSet(int n) {
    return 'Ripetizioni serie $n';
  }

  @override
  String durationOfSet(int n) {
    return 'Durata serie $n';
  }

  @override
  String weightOfSet(int n) {
    return 'Peso serie $n';
  }

  @override
  String inclineOfSet(int n) {
    return 'Pendenza serie $n';
  }

  @override
  String get swipeToRemoveSet =>
      'Scorri una serie verso sinistra per toglierla';

  @override
  String get exerciseMenu => 'Opzioni dell\'esercizio';

  @override
  String addSetDetail(int from, int to) {
    return 'Da $from a $to, uguale all\'ultima';
  }

  @override
  String get addSet => 'Aggiungi serie';

  @override
  String get restBetweenSets => 'Recupero tra le serie';

  @override
  String restBetweenSetsShort(String time) {
    return 'recupero $time';
  }

  @override
  String get sectionData => 'Dati';

  @override
  String get importTitle => 'Importa i dati';

  @override
  String get importTileHint => 'Da Stillset o da un\'altra app';

  @override
  String get importIntro =>
      'Porta qui storico e routine: quello che hai già resta, e si aggiunge quello che manca.';

  @override
  String get importFormats =>
      'Vanno bene il file di Stillset, un file OpenSet di qualsiasi app, il backup di GymMane, il file esportato da Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts o Alpha Progression, il CSV di openGym, oppure un CSV con data, esercizio, ripetizioni e peso.\n\nSe l\'altra app ti fa condividere il file, scegli Stillset: si apre direttamente qui.';

  @override
  String get chooseFile => 'Scegli il file';

  @override
  String get importReading => 'Leggo il file…';

  @override
  String importFrom(String app) {
    return 'Dati di $app';
  }

  @override
  String importWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti',
      one: '1 allenamento',
    );
    return '$_temp0';
  }

  @override
  String importRange(String from, String to) {
    return 'dal $from al $to';
  }

  @override
  String importNewExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi nuovi tra i tuoi',
      one: '1 esercizio nuovo tra i tuoi',
    );
    return '$_temp0';
  }

  @override
  String importRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String importWeekdays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni della settimana assegnati',
      one: '1 giorno della settimana assegnato',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti ci sono già e li salto',
      one: '1 allenamento c\'è già e lo salto',
    );
    return '$_temp0';
  }

  @override
  String get importNothing => 'Niente di nuovo da importare in questo file.';

  @override
  String importWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesi corporei',
      one: '1 peso corporeo',
    );
    return '$_temp0';
  }

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi non hanno un posto in Stillset e li salto',
      one: '1 esercizio non ha un posto in Stillset e lo salto',
    );
    return '$_temp0';
  }

  @override
  String importConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cose sono diverse da quelle che hai qui',
      one: '1 cosa è diversa da quella che hai qui',
    );
    return '$_temp0';
  }

  @override
  String get importProposal => 'Ho già segnato una scelta: cambiala dove vuoi.';

  @override
  String get importKeep => 'Resta com\'è';

  @override
  String get importTake => 'Dal file';

  @override
  String get importAll => 'Per tutte';

  @override
  String importHere(String what) {
    return 'Qui: $what';
  }

  @override
  String importInFile(String what) {
    return 'Nel file: $what';
  }

  @override
  String get importDetails => 'Cambiano i dettagli';

  @override
  String get importProfile => 'I tuoi dati e le impostazioni';

  @override
  String get importButton => 'Importa';

  @override
  String get importDone => 'Importazione fatta';

  @override
  String get importError =>
      'Non riconosco questo file. Controlla che sia uno dei formati qui sopra.';

  @override
  String get chooseAnother => 'Scegli un altro file';

  @override
  String get sameAsRoutine => 'Come la routine';

  @override
  String useRoutineRest(String time) {
    return 'Usa quello della routine ($time)';
  }

  @override
  String get notes => 'Note';

  @override
  String get notesHint => 'Es. peso sui talloni, schiena dritta';

  @override
  String get removeFromRoutine => 'Togli dalla routine';

  @override
  String get imageComing => 'Immagine in arrivo';

  @override
  String get yourNotes => 'Le tue note';

  @override
  String get howTo => 'Come si fa';

  @override
  String get musclesTitle => 'Muscoli';

  @override
  String musclesMain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Principali',
      one: 'Principale',
    );
    return '$_temp0';
  }

  @override
  String musclesSecondary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Secondari',
      one: 'Secondario',
    );
    return '$_temp0';
  }

  @override
  String get bodyFront => 'Davanti';

  @override
  String get bodyBack => 'Dietro';

  @override
  String get addNote => 'Aggiungi una nota';

  @override
  String get endWorkoutTitle => 'Terminare l\'allenamento?';

  @override
  String endWorkoutBody(String done, int total, String time) {
    return '$done esercizi su $total completati · $time';
  }

  @override
  String get saveAndEnd => 'Salva e termina';

  @override
  String get continueWorkout => 'Continua';

  @override
  String get discardSession => 'Esci senza salvare';

  @override
  String exerciseOf(int index, int total) {
    return 'Esercizio $index di $total';
  }

  @override
  String nextOf(int index, int total) {
    return 'Prossimo: $index di $total';
  }

  @override
  String setOf(int index, int total) {
    return 'Serie $index / $total';
  }

  @override
  String setOfLong(int index, int total) {
    return 'Serie $index di $total';
  }

  @override
  String get paused => 'In pausa';

  @override
  String get ready => 'Pronto';

  @override
  String get work => 'Lavoro';

  @override
  String get timeLeft => 'tempo che manca';

  @override
  String get rest => 'Recupero';

  @override
  String lastTime(String sets, String amount) {
    return 'Ultima volta: $sets × $amount';
  }

  @override
  String lastTimeWeight(String sets, String amount, String weight) {
    return 'Ultima volta: $sets × $amount a $weight';
  }

  @override
  String get fewerReps => 'Meno ripetizioni';

  @override
  String get moreReps => 'Più ripetizioni';

  @override
  String target(String reps) {
    return 'obiettivo $reps';
  }

  @override
  String ofTime(String time) {
    return 'di $time';
  }

  @override
  String get lessWeight => 'Meno peso';

  @override
  String get moreWeight => 'Più peso';

  @override
  String get lessIncline => 'Meno pendenza';

  @override
  String get moreIncline => 'Più pendenza';

  @override
  String get tapToResume => 'Tocca ▶ per riprendere';

  @override
  String get startsByItself => 'Parte in automatico';

  @override
  String get notifyWhenRestEnds => 'Ti avviso con una notifica quando finisce';

  @override
  String firstRepSet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fai $n ripetizioni, poi tocca la spunta',
      one: 'Fai 1 ripetizione, poi tocca la spunta',
    );
    return '$_temp0';
  }

  @override
  String get lastSet => 'Ultima serie';

  @override
  String thenSet(int n) {
    return 'Poi: serie $n';
  }

  @override
  String thenExercise(String name) {
    return 'Poi: $name';
  }

  @override
  String automatically(String text) {
    return '$text · in automatico';
  }

  @override
  String get endSession => 'Termina allenamento';

  @override
  String get resume => 'Riprendi';

  @override
  String get pause => 'Pausa';

  @override
  String get back => 'Indietro';

  @override
  String get skip => 'Salta';

  @override
  String get summaryTitle => 'Fatto!';

  @override
  String get statTime => 'tempo';

  @override
  String get statExercises => 'esercizi';

  @override
  String get statSets => 'serie';

  @override
  String get nothingSaved =>
      'Nessuna serie completata: l\'allenamento non è stato salvato.';

  @override
  String exercisesDone(String done, int total) {
    return 'Esercizi completati: $done di $total';
  }

  @override
  String get restChannel => 'Avvisi dell\'allenamento';

  @override
  String get restChannelDescription =>
      'Avvisa quando inizia una serie o un recupero, anche in un\'altra app';

  @override
  String get restOverTitle => 'Recupero finito';

  @override
  String restOverBody(String next) {
    return 'Ora: $next';
  }

  @override
  String nextSetOf(String name, int n) {
    return '$name · serie $n';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get exerciseDrawings => 'Disegni degli esercizi';

  @override
  String get color => 'Colore';

  @override
  String get colorHint =>
      'Il bordo è il colore dell\'esercizio, il centro quello del recupero.';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorOrange => 'Arancio';

  @override
  String get colorViolet => 'Viola';

  @override
  String get colorBlue => 'Azzurro';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Come il telefono';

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
      other: '$count settimane di fila',
      one: '1 settimana di fila',
    );
    return '$_temp0';
  }

  @override
  String weekOf(String range) {
    return 'Settimana $range';
  }

  @override
  String ofPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'di $count previsti',
      one: 'di 1 previsto',
    );
    return '$_temp0';
  }

  @override
  String workoutsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'allenamenti',
      one: 'allenamento',
    );
    return '$_temp0';
  }

  @override
  String get weekRecap => 'Riepilogo della settimana';

  @override
  String get allWorkouts => 'Tutti gli allenamenti';

  @override
  String get statVolume => 'volume';

  @override
  String sessionLine(String duration, String exercises) {
    return '$duration · $exercises';
  }

  @override
  String get noSessions => 'Ancora nessun allenamento. Il primo apparirà qui.';

  @override
  String get recapHeader => 'Lunedì · riepilogo';

  @override
  String recapTitle(String range) {
    return 'La tua settimana,\n$range';
  }

  @override
  String get workoutsDone => 'allenamenti fatti';

  @override
  String get totalTime => 'tempo totale';

  @override
  String volumeChange(String change) {
    return 'volume, $change';
  }

  @override
  String get weeksInARow => 'settimane di fila';

  @override
  String improvements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miglioramenti',
      one: 'Miglioramento',
    );
    return '$_temp0';
  }

  @override
  String improvementText(String name, String best, String previous) {
    return '$name: $best (prima $previous)';
  }

  @override
  String repCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripetizioni',
      one: '1 ripetizione',
    );
    return '$_temp0';
  }

  @override
  String get progressTitle => 'Progressi';

  @override
  String get progressHint => 'Grafici per settimana e per esercizio';

  @override
  String get seeNewWeek => 'Vedi la settimana che inizia';

  @override
  String get deleteWorkout => 'Elimina allenamento';

  @override
  String get deleteWorkoutTitle => 'Eliminare questo allenamento?';

  @override
  String get deleteWorkoutBody => 'Sparisce dallo storico e dalle statistiche.';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String get ongoingChannel => 'Allenamento in corso';

  @override
  String get ongoingChannelDescription =>
      'Mostra esercizio e timer mentre usi un\'altra app';

  @override
  String ongoingThen(String next) {
    return 'Poi: $next';
  }

  @override
  String get resumeTitle => 'Allenamento interrotto';

  @override
  String resumeBody(String title) {
    return '$title era ancora in corso quando l\'app si è chiusa. Vuoi riprenderlo da lì?';
  }

  @override
  String get resumeContinue => 'Riprendi';

  @override
  String get resumeSaved => 'Allenamento salvato';

  @override
  String get sectionWorkout => 'Allenamento';

  @override
  String get prefSound => 'Suoni';

  @override
  String get prefSoundHint => 'Bip negli ultimi 3 secondi e a fine timer';

  @override
  String get prefVibration => 'Vibrazione';

  @override
  String get prefVibrationHint => 'Quando inizia una serie o un recupero';

  @override
  String get prefStartDelay => 'Conto alla rovescia';

  @override
  String get prefStartDelayHint => 'Prima del primo esercizio';

  @override
  String get prefStartDelayInfo =>
      'Il conto alla rovescia dopo che premi «Inizia», prima del primo esercizio. Vale per tutte le routine.';

  @override
  String get prefKeepScreenOn => 'Schermo sempre acceso';

  @override
  String get prefKeepScreenOnHint => 'Durante l\'allenamento';

  @override
  String get duplicateRoutine => 'Duplica routine';

  @override
  String copyName(String name) {
    return '$name (copia)';
  }

  @override
  String get routineDuplicated => 'Routine duplicata';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String get healthConnectHint =>
      'Invia ogni allenamento finito alle app di salute';

  @override
  String healthConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collegato: $count allenamenti inviati',
      one: 'Collegato: 1 allenamento inviato',
      zero: 'Collegato a Health Connect',
    );
    return '$_temp0';
  }

  @override
  String get healthInstallTitle => 'Serve Health Connect';

  @override
  String get healthInstallBody =>
      'Installa o aggiorna Health Connect dal Play Store, poi riprova.';

  @override
  String get healthInstall => 'Apri il Play Store';

  @override
  String get healthUnavailable =>
      'Health Connect non è disponibile su questo telefono.';

  @override
  String get healthDenied =>
      'Senza il permesso non posso inviare gli allenamenti.';

  @override
  String get sectionInfo => 'Info';

  @override
  String get privacyTitle => 'Informativa sulla privacy';

  @override
  String get privacyTileHint => 'Cosa fa Stillset con i tuoi dati';

  @override
  String get noticesTitle => 'Avvertenze';

  @override
  String get noticesTileHint => 'Allenarsi in sicurezza e responsabilità';

  @override
  String get noticesLine =>
      'Disegni e testi sono indicazioni generali. Verifica gli esercizi con un personal trainer.';

  @override
  String get noticesTrainTitle => 'Prima di allenarti';

  @override
  String get noticesTrainBody =>
      'Disegni e testi di Stillset sono indicazioni generali: non sostituiscono un personal trainer o un medico. Verifica sempre con un personal trainer come fare un esercizio. Se hai un infortunio, un problema di salute o sei in gravidanza, chiedi prima al medico. Se senti dolore, fermati.';

  @override
  String get noticesLiabilityTitle => 'Responsabilità';

  @override
  String get noticesLiabilityBody =>
      'Esercizi, pesi e intensità li scegli tu. Nei limiti consentiti dalla legge, l\'autore di Stillset non è responsabile di infortuni o altri danni derivati dall\'aver seguito disegni o testi.';

  @override
  String get creditsTitle => 'Crediti';

  @override
  String get creditsTileHint => 'Dati, caratteri e licenze open source';

  @override
  String get privacyUpdated => 'Aggiornata il 26 dicembre 2026';

  @override
  String get privacyShortTitle => 'In breve';

  @override
  String get privacyShortBody =>
      'Stillset funziona senza account e senza internet. I tuoi dati restano sul telefono: non li raccogliamo, non li vendiamo e non li condividiamo con nessuno.';

  @override
  String get privacyDeviceTitle => 'Cosa resta sul telefono';

  @override
  String get privacyDeviceBody =>
      'Il profilo (nome, sesso, anno o data di nascita, altezza, peso, unità di misura), le routine, il piano della settimana, gli esercizi creati da te con le loro foto, e lo storico degli allenamenti. Sono salvati nella memoria privata dell\'app e non finiscono nel backup automatico di Android. Se passi a un nuovo telefono con il trasferimento diretto di Android, arrivano lì senza passare da noi.';

  @override
  String get privacyHealthTitle => 'Health Connect';

  @override
  String get privacyHealthBody =>
      'Solo se lo attivi in Profilo, Stillset scrive in Health Connect ogni allenamento finito: il tipo (allenamento con i pesi), il nome della routine, l\'ora di inizio e di fine. Stillset non legge nessun dato da Health Connect. I dati non sono usati per pubblicità né condivisi con altri. Puoi spegnere l\'invio in Profilo in qualsiasi momento e togliere il permesso dalle impostazioni di Health Connect.';

  @override
  String get privacyBackupTitle => 'Copie che esporti';

  @override
  String get privacyBackupBody =>
      'L\'app non fa copie da sola. Quando esporti i dati, il file va dove scegli tu e contiene tutto quello elencato sopra. Non è cifrato: chi può aprirlo può leggerlo.';

  @override
  String get privacyImportTitle => 'Import da altre app';

  @override
  String get privacyImportBody =>
      'Il file che scegli viene letto solo sul telefono e non viene inviato da nessuna parte.';

  @override
  String get privacyNotificationsTitle => 'Notifiche';

  @override
  String get privacyNotificationsBody =>
      'Le notifiche di fine recupero e quella durante l\'allenamento sono create dal telefono stesso e non passano da nessun server.';

  @override
  String get privacyNoTrackingTitle => 'Niente pubblicità né tracciamento';

  @override
  String get privacyNoTrackingBody =>
      'L\'app non contiene pubblicità, strumenti di analisi o tracciamento, e non si collega a internet.';

  @override
  String get privacyDeleteTitle => 'Cancellare i dati';

  @override
  String get privacyDeleteBody =>
      'Ogni allenamento si può cancellare dallo Storico. Disinstallando l\'app, o cancellandone i dati dalle impostazioni di Android, viene eliminato tutto ciò che è sul telefono. I file che hai esportato restano dove li hai salvati finché non li cancelli tu.';

  @override
  String get privacyContactTitle => 'Contatti';

  @override
  String get privacyContactBody =>
      'Per qualsiasi domanda scrivi all\'indirizzo indicato nella pagina di Stillset sul Play Store.';

  @override
  String get creditsExercisesTitle => 'Esercizi';

  @override
  String get creditsExercisesBody =>
      'Nomi, muscoli e attrezzi degli esercizi vengono da free-exercise-db di yuhonas, nel pubblico dominio (Unlicense). I nomi tradotti sono di Stillset.';

  @override
  String get creditsFormatTitle => 'Formato dei dati';

  @override
  String get creditsFormatBody =>
      'Il formato degli allenamenti si basa su OpenSet di Diby (licenza MIT).';

  @override
  String get creditsFontsTitle => 'Caratteri';

  @override
  String get creditsFontsBody =>
      'Inter (The Inter Project Authors) e Space Grotesk (The Space Grotesk Project Authors), con licenza SIL Open Font License 1.1.';

  @override
  String get creditsAppTitle => 'Stillset';

  @override
  String get creditsAppBody =>
      'Stillset è open source, con licenza Apache 2.0.';

  @override
  String get creditsDrawings =>
      'I disegni degli esercizi sono © Alberto Colella, tutti i diritti riservati.';

  @override
  String get openSourceLicenses => 'Licenze open source';

  @override
  String get importNoRoutinesGymMane =>
      'Questo file ha solo lo storico. Per avere anche le routine usa il backup di GymMane: Impostazioni → Esporta backup (ZIP).';

  @override
  String get caloriesEstimated => 'Calorie stimate';

  @override
  String get alertWorkBody => 'Tocca a te';

  @override
  String get alertFinishedTitle => 'Allenamento finito';

  @override
  String get alertFinishedBody => 'Apri Stillset per salvarlo';

  @override
  String get notNow => 'Non ora';

  @override
  String personalBest(String value) {
    return 'Record: $value';
  }

  @override
  String get exportTitle => 'Esporta i dati';

  @override
  String get exportHint => 'Routine, settimana e storico in un file';

  @override
  String get exportDone => 'Dati esportati';

  @override
  String get exportFailed => 'Non sono riuscito a salvare il file';

  @override
  String get backupReminderTitle => 'Metti al sicuro i tuoi dati';

  @override
  String get backupReminderBody =>
      'Il backup di Android non include Stillset. Esporta i dati ogni tanto, così non li perdi se il telefono si rompe.';

  @override
  String get backupReminderPro => 'Con Pro le copie sono automatiche.';

  @override
  String get backupReminderAction => 'Esporta';

  @override
  String get later => 'Più tardi';

  @override
  String get muscleAbdominals => 'Addominali';

  @override
  String get muscleAbductors => 'Abduttori';

  @override
  String get muscleAdductors => 'Adduttori';

  @override
  String get muscleBiceps => 'Bicipiti';

  @override
  String get muscleCalves => 'Polpacci';

  @override
  String get muscleChest => 'Petto';

  @override
  String get muscleForearms => 'Avambracci';

  @override
  String get muscleGlutes => 'Glutei';

  @override
  String get muscleHamstrings => 'Bicipiti femorali';

  @override
  String get muscleLats => 'Dorsali';

  @override
  String get muscleLowerBack => 'Lombari';

  @override
  String get muscleMiddleBack => 'Schiena media';

  @override
  String get muscleNeck => 'Collo';

  @override
  String get muscleQuadriceps => 'Quadricipiti';

  @override
  String get muscleShoulders => 'Spalle';

  @override
  String get muscleTraps => 'Trapezi';

  @override
  String get muscleTriceps => 'Tricipiti';

  @override
  String get muscleUpperChest => 'Petto alto';

  @override
  String get muscleMiddleChest => 'Petto centrale';

  @override
  String get muscleLowerChest => 'Petto basso';

  @override
  String get muscleFrontDelts => 'Deltoide anteriore';

  @override
  String get muscleSideDelts => 'Deltoide laterale';

  @override
  String get muscleRearDelts => 'Deltoide posteriore';

  @override
  String get muscleObliques => 'Obliqui';

  @override
  String get hintQuadriceps => 'davanti alla coscia';

  @override
  String get hintHamstrings => 'dietro la coscia';

  @override
  String get hintGlutes => 'sedere';

  @override
  String get hintCalves => 'sotto il ginocchio';

  @override
  String get hintAdductors => 'interno coscia';

  @override
  String get hintAbductors => 'esterno anca';

  @override
  String get hintLats => 'ai lati della schiena';

  @override
  String get hintMiddleBack => 'fra le scapole';

  @override
  String get hintTraps => 'fra collo e spalle';

  @override
  String get hintLowerBack => 'in fondo alla schiena';

  @override
  String get hintUpperChest => 'verso le clavicole';

  @override
  String get hintMiddleChest => 'al centro';

  @override
  String get hintLowerChest => 'verso le costole';

  @override
  String get hintFrontDelts => 'davanti alla spalla';

  @override
  String get hintSideDelts => 'di lato';

  @override
  String get hintRearDelts => 'dietro la spalla';

  @override
  String get hintBiceps => 'davanti al braccio';

  @override
  String get hintTriceps => 'dietro il braccio';

  @override
  String get hintForearms => 'dal gomito al polso';

  @override
  String get hintAbdominals => 'davanti alla pancia';

  @override
  String get hintObliques => 'ai lati della pancia';

  @override
  String muscleGroupWhole(String group) {
    return '$group: tutto il gruppo. Se vuoi, solo:';
  }

  @override
  String muscleGroupOnly(String group) {
    return '$group: solo';
  }

  @override
  String get groupLegs => 'Gambe';

  @override
  String get groupCore => 'Core';

  @override
  String get groupChest => 'Petto';

  @override
  String get groupBack => 'Schiena';

  @override
  String get groupShoulders => 'Spalle';

  @override
  String get groupArms => 'Braccia';

  @override
  String get lockScreen => 'Blocca lo schermo';

  @override
  String get holdToUnlock => 'Tieni premuto per sbloccare';

  @override
  String get proIntro =>
      'Un acquisto unico, per sempre. Il resto dell\'app resta gratis e completo.';

  @override
  String get proThanks =>
      'Grazie! Pro è attivo sul tuo account e ti segue su ogni telefono.';

  @override
  String get proAutoBackupTitle => 'Backup automatico';

  @override
  String get proAutoBackupHint =>
      'Una copia dopo ogni allenamento, in una cartella che scegli tu o sul tuo Google Drive.';

  @override
  String get proEncryptedTitle => 'Copie cifrate';

  @override
  String get proEncryptedHint => 'Se vuoi, si aprono solo con la tua chiave.';

  @override
  String get proStatsTitle => 'Statistiche avanzate';

  @override
  String get proStatsHint =>
      'Grafici dei progressi per esercizio e per settimana.';

  @override
  String get proWeightTitle => 'Andamento del peso';

  @override
  String get proWeightHint => 'Registri il peso e vedi come cambia nel tempo.';

  @override
  String get proColorsTitle => 'Più colori';

  @override
  String get proColorsHint =>
      'Altri due colori per l\'app, oltre ad azzurro e rosa.';

  @override
  String get proFreeNote =>
      'Routine, allenamenti, storico, importazione ed esportazione manuale restano gratis.';

  @override
  String proBuy(String price) {
    return 'Sblocca Pro · $price';
  }

  @override
  String get proBuyNoPrice => 'Sblocca Pro';

  @override
  String get proOnce => 'Pagamento unico, niente abbonamento';

  @override
  String get proRestore => 'Hai già Pro? Controlla di nuovo';

  @override
  String get proActive => 'Pro attivo';

  @override
  String get proPrivacyShortBody =>
      'Stillset funziona senza account e senza internet. I tuoi dati restano sul telefono: non li raccogliamo, non li vendiamo e non li condividiamo con nessuno. Con Stillset Pro puoi scegliere di salvarne copie in una cartella o sul tuo Google Drive.';

  @override
  String get proPrivacyDeviceBody =>
      'Il profilo (nome, sesso, anno o data di nascita, altezza, peso, unità di misura), le routine, il piano della settimana, gli esercizi creati da te con le loro foto, lo storico degli allenamenti e quello del peso corporeo. Sono salvati nella memoria privata dell\'app e non finiscono nel backup automatico di Android. Se passi a un nuovo telefono con il trasferimento diretto di Android, arrivano lì senza passare da noi.';

  @override
  String get proPrivacyBackupTitle => 'Backup automatico';

  @override
  String get proPrivacyBackupBody =>
      'Solo con Stillset Pro e solo se lo attivi, l\'app salva copie dei dati elencati sopra dove scegli tu, e le legge quando chiedi di ripristinarle. Noi non abbiamo accesso alle copie.\n\nIn una cartella: Stillset vede solo quella che scegli. Chi può aprirla può leggere le copie non cifrate, comprese le app che la sincronizzano altrove.\n\nSu Google Drive: le copie passano direttamente dal telefono a Google e stanno in una cartella nascosta, che le altre app non vedono. Google comunica all\'app l\'indirizzo email dell\'account scelto, che resta sul telefono per mostrarti quale stai usando. Stillset non può vedere gli altri file del tuo Drive.\n\nPuoi cifrare le copie con una chiave creata sul telefono, che salvi in un file: senza la chiave nessuno può leggerle, nemmeno Google o noi. Senza cifratura, su Drive le protegge Google come gli altri tuoi file. Se il backup di Android è attivo e cifrato end-to-end, può portare la chiave su un telefono nuovo; i tuoi dati non ci finiscono.\n\nPuoi scollegare la cartella o l\'account quando vuoi.';

  @override
  String get proPrivacyNoTrackingBody =>
      'L\'app non contiene pubblicità, strumenti di analisi o tracciamento. Si collega a internet solo per l\'acquisto di Stillset Pro, gestito dal Play Store, e per il backup su Google Drive, se lo colleghi.';

  @override
  String get proPrivacyDeleteBody =>
      'Ogni allenamento si può cancellare dallo Storico. Disinstallando l\'app, o cancellandone i dati dalle impostazioni di Android, viene eliminato tutto ciò che è sul telefono. Le copie in una cartella restano lì finché non le cancelli tu. Quelle su Google Drive si cancellano dalla schermata del backup nell\'app o dalle impostazioni di Google Drive.';

  @override
  String get proTileHint => 'Backup automatico e statistiche';

  @override
  String get contactTitle => 'Scrivimi';

  @override
  String get contactHint => 'Apre la tua app di posta';

  @override
  String get contactProYes => 'Pro: sì, senza numero d\'ordine';

  @override
  String get contactProNo => 'Pro: no';

  @override
  String contactProOrder(String id) {
    return 'Pro: ordine $id';
  }

  @override
  String contactNoMailApp(String address) {
    return 'Nessuna app di posta trovata. Scrivi a $address';
  }

  @override
  String appVersion(String version, String build) {
    return 'Versione $version ($build)';
  }

  @override
  String get duplicate => 'Duplica';

  @override
  String get exerciseRemoved => 'Esercizio tolto';

  @override
  String get undo => 'Annulla';

  @override
  String get testProOn => 'Pro di prova attiva (solo build di test)';

  @override
  String get testProOff => 'Pro di prova disattivata';

  @override
  String get reminderRemindAt => 'Ricordamelo alle';

  @override
  String get reminderHint => 'Solo se non ti sei ancora allenato';

  @override
  String get reminderTitle => 'È ora di allenarti';

  @override
  String get reminderChannel => 'Promemoria allenamento';

  @override
  String get reminderChannelDescription =>
      'Una notifica all\'ora scelta nei giorni con una routine';

  @override
  String get reminderChangeTime => 'Cambia orario';

  @override
  String supersetOf(int index, int total) {
    return 'Superserie · $index di $total';
  }

  @override
  String roundOf(int index, int total) {
    return 'Giro $index di $total';
  }

  @override
  String roundN(int index) {
    return 'Giro $index';
  }

  @override
  String thenNoRest(String name) {
    return 'Poi: $name · senza recupero';
  }

  @override
  String get rounds => 'Giri';

  @override
  String get superset => 'Superserie';

  @override
  String get supersetHint => 'senza recupero tra gli esercizi';

  @override
  String get linkToNextHint =>
      'Si alternano una serie ciascuno, senza recupero';

  @override
  String updateRoutineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiornare le routine?',
      one: 'Aggiornare la routine?',
    );
    return '$_temp0';
  }

  @override
  String get updateRoutineHint => 'Tocca per aggiornare.';

  @override
  String get updateRoutine => 'Aggiorna la routine';

  @override
  String get routineUpdated => 'Routine aggiornata';

  @override
  String get routineChangeUndone => 'Modifica annullata';

  @override
  String changedSets(int count, String sets) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'serie $sets',
      one: 'serie $sets',
    );
    return '$_temp0';
  }

  @override
  String get anotherRoundShort => 'Un altro giro';

  @override
  String get tryIt => 'Prova';

  @override
  String newRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi record',
      one: 'Nuovo record',
    );
    return '$_temp0';
  }

  @override
  String andMore(int count) {
    return 'e altri $count';
  }

  @override
  String get setTypeNormal => 'Normale';

  @override
  String get setTypeWarmUp => 'Riscaldamento';

  @override
  String get setTypeFailure => 'A cedimento';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypeNormalHint => 'Conta nei record e nello storico';

  @override
  String get setTypeWarmUpHint => 'Non conta nei record né nelle serie';

  @override
  String get setTypeFailureHint =>
      'Finché non riesci a finire un\'altra ripetizione';

  @override
  String get setTypeDropHint =>
      'Subito dopo la precedente, con meno peso, senza recupero';

  @override
  String get setTypeWarmUpShort => 'R';

  @override
  String get setTypeFailureShort => 'C';

  @override
  String get setTypeDropShort => 'D';

  @override
  String get tapSetNumberHint => 'Tocca il numero per cambiare tipo di serie';

  @override
  String get tapNumbersHint =>
      'Tocca un numero per scriverlo, quello della serie per cambiarne il tipo';

  @override
  String setN(int n) {
    return 'Serie $n';
  }

  @override
  String setTypeOfSet(int n) {
    return 'Tipo della serie $n';
  }

  @override
  String get ok => 'OK';

  @override
  String get date => 'Data';

  @override
  String lastNDays(int n) {
    return 'ultimi $n giorni';
  }

  @override
  String get bodyWeight => 'Peso corporeo';

  @override
  String weightChange(String change, int days) {
    return '$change in $days giorni';
  }

  @override
  String get logWeight => 'Registra peso';

  @override
  String get updateWeight => 'Aggiorna peso';

  @override
  String get updateWeightHint => 'Serve a stimare le calorie mentre ti alleni.';

  @override
  String get weightWithPro => 'Con Pro vedi come cambia nel tempo';

  @override
  String get logWeightHint =>
      'Registra il peso per vedere come cambia nel tempo.';

  @override
  String todayDate(String date) {
    return 'Oggi, $date';
  }

  @override
  String lastWeighIn(String unit, String weight, String date) {
    return '$unit · ultima volta $weight il $date';
  }

  @override
  String tapToType(String unit) {
    return '$unit · tocca il numero per scriverlo';
  }

  @override
  String get phoneVibrationOff =>
      'La vibrazione è spenta nelle impostazioni del telefono: nessuna app può vibrare. Attiva \"Usa vibrazione e feedback aptico\".';

  @override
  String get openPhoneSettings => 'Apri impostazioni';

  @override
  String get minimizeWorkout => 'Torna all\'app, l\'allenamento continua';

  @override
  String nextUp(String name) {
    return 'Poi: $name';
  }

  @override
  String get swapExercise => 'Cambia con un\'alternativa';

  @override
  String get onlyToday => 'Solo per oggi';

  @override
  String onlyTodayInsteadOf(String name) {
    return 'Solo per oggi, al posto di $name';
  }

  @override
  String get insteadOf => 'Al posto di';

  @override
  String get alternativesHint =>
      'Serie e recupero restano uguali. Il peso va scelto di nuovo.';

  @override
  String get noAlternatives =>
      'Nessuna alternativa simile. Puoi cercare tra tutti gli esercizi.';

  @override
  String get searchAllExercises => 'Cerca tra tutti gli esercizi';

  @override
  String get backToRoutineExercise => 'Torna a quello della routine';

  @override
  String get alternatives => 'Alternative';

  @override
  String get replaceWithAlternative => 'Sostituisci con un\'alternativa';

  @override
  String get chooseExercise => 'Scegli un esercizio';

  @override
  String get chooseThisExercise => 'Scegli questo esercizio';

  @override
  String get legLeft => 'Gamba sinistra';

  @override
  String get legRight => 'Gamba destra';

  @override
  String get armLeft => 'Braccio sinistro';

  @override
  String get armRight => 'Braccio destro';

  @override
  String get bodyLeft => 'Lato sinistro';

  @override
  String get bodyRight => 'Lato destro';

  @override
  String get legLeftShort => 'Sinistra';

  @override
  String get legRightShort => 'Destra';

  @override
  String get sideLeftShort => 'Sinistro';

  @override
  String get sideRightShort => 'Destro';

  @override
  String get nowLeft => 'Ora a sinistra';

  @override
  String get nowRight => 'Ora a destra';

  @override
  String thenSide(String side) {
    return 'Poi: $side';
  }

  @override
  String perSide(String amount) {
    return '$amount per lato';
  }

  @override
  String inTotal(String amount) {
    return '$amount in totale';
  }

  @override
  String get startFromLeft => 'Inizia dalla sinistra';

  @override
  String get startFromRight => 'Inizia dalla destra';

  @override
  String get repsPerSide => 'Rip. per lato';

  @override
  String get durationPerSide => 'Durata per lato';

  @override
  String get prefStartSide => 'Inizia da';

  @override
  String get prefStartSideHint => 'Negli esercizi un lato alla volta';

  @override
  String get prefTrainedSides => 'Lati da allenare';

  @override
  String get prefTrainedSidesHint => 'Gambe e braccia';

  @override
  String get allSides => 'Tutti';

  @override
  String get trainedSidesBody =>
      'Negli esercizi un lato alla volta l\'app ti guida solo su quelli che scegli.';

  @override
  String get trainedSidesNote =>
      'Le tue routine non cambiano: se torni a \"Entrambe\", torna tutto com\'era.';

  @override
  String get bothLimbs => 'Entrambe';

  @override
  String get bothArms => 'Entrambe';

  @override
  String get bothSides => 'Entrambi';

  @override
  String get rightAndLeft => 'Destra e sinistra';

  @override
  String get sideModeOne => 'Un lato alla volta';

  @override
  String sideModeOneHint(String amount) {
    return '$amount da una parte, poi $amount dall\'altra.';
  }

  @override
  String get sideModeAlternating => 'Alternati';

  @override
  String sideModeAlternatingHint(String amount) {
    return 'Cambi a ogni ripetizione, $amount in totale.';
  }

  @override
  String get sideModeTogether => 'Non dividere';

  @override
  String get sideModeTogetherHint =>
      'L\'app non distingue i lati: li conti tu.';

  @override
  String get sidesToDo => 'Lati da fare';

  @override
  String get asInProfile => 'Come nel Profilo';

  @override
  String askSidesTitle(String name) {
    return '$name si fa un lato alla volta';
  }

  @override
  String askSidesBody(String sets) {
    return 'Vuoi che l\'app ti guidi prima su un lato e poi sull\'altro? Diventa $sets.';
  }

  @override
  String get askSidesNo => 'Lascia così';

  @override
  String get askSidesYes => 'Sì, dividi';

  @override
  String get oneSideToday => 'Fai un lato solo';

  @override
  String get bothSidesToday => 'Fai entrambi i lati';

  @override
  String onlySide(String side) {
    return 'solo $side';
  }

  @override
  String get verbPush => 'Spingi';

  @override
  String get verbPull => 'Tira';

  @override
  String get verbLift => 'Solleva';

  @override
  String get verbSqueeze => 'Stringi';

  @override
  String get verbTwist => 'Ruota';

  @override
  String get verbHold => 'Resisti';

  @override
  String get verbJump => 'Salta';

  @override
  String get verbRun => 'Corri';

  @override
  String get verbWalk => 'Cammina';

  @override
  String get verbPedal => 'Pedala';

  @override
  String get verbRow => 'Rema';

  @override
  String get verbClimb => 'Sali';

  @override
  String get verbSwim => 'Nuota';

  @override
  String get verbToss => 'Lancia';

  @override
  String get verbBreathe => 'Respira';

  @override
  String get verbGo => 'Vai';

  @override
  String get pauseStart => 'Metti in pausa gli allenamenti';

  @override
  String get pauseOtherWay => 'Non riesci a tenere premuto?';

  @override
  String get pauseConfirm => 'Mettere in pausa?';

  @override
  String get pausedNow => 'In pausa';

  @override
  String get pausedTag => 'in pausa';

  @override
  String pickUp(String routine, String day) {
    return 'Riprendi $routine di $day?';
  }

  @override
  String pickedUp(String routine, String day) {
    return 'Oggi fai $routine di $day';
  }

  @override
  String todayInsteadOf(String name) {
    return 'Oggi, al posto di $name';
  }

  @override
  String get pauseEnd => 'Togli la pausa';

  @override
  String get pauseEndConfirm => 'Togliere la pausa?';

  @override
  String get pausedNote => 'Nessun promemoria finché non togli la pausa.';

  @override
  String get holdHint => 'tieni premuto';
}
