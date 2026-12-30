// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get start => 'Start';

  @override
  String get more => 'More';

  @override
  String get less => 'Less';

  @override
  String get moreOptions => 'More options';

  @override
  String get restDay => 'Rest';

  @override
  String get newRoutine => 'New routine';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get nonBinary => 'Non-binary / prefer not to say';

  @override
  String get unitsMetric => 'kg · cm';

  @override
  String get unitsImperial => 'lb · in';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return 'about $minutes min';
  }

  @override
  String setsSummary(String sets, String amount) {
    return '$sets × $amount';
  }

  @override
  String get tabWeek => 'Week';

  @override
  String get tabRoutines => 'Routines';

  @override
  String get tabExercises => 'Exercises';

  @override
  String get tabHistory => 'History';

  @override
  String get tabProfile => 'Profile';

  @override
  String get alertsIntroTitle => 'I\'ll tell you when it\'s your turn';

  @override
  String get alertsIntroBody =>
      'With a notification, even with the screen off or in another app.';

  @override
  String get alertsIntroAllow => 'Turn on';

  @override
  String get alertsIntroExact =>
      'To be on time, Android also asks for the “Alarms & reminders” permission.';

  @override
  String get tutorialIntroTitle => 'Let me show you the first steps';

  @override
  String get tutorialIntroTurn =>
      'Drag the dot along the ring,\nall the way around.';

  @override
  String get tutorialIntroStart => 'Show me';

  @override
  String get tutorialLeaveTitle => 'Leave the tutorial?';

  @override
  String get tutorialLeaveStay => 'Keep going';

  @override
  String get tutorialLeaveConfirm => 'Leave';

  @override
  String get alertsOffNote =>
      'Notifications are off: with the screen off or in another app, you don\'t get the workout alerts.';

  @override
  String get alertsLateNote =>
      'Workout alerts may come late. Allow “Alarms & reminders”.';

  @override
  String get onboardingBody =>
      'Your data is used to estimate calories and stays on your phone.';

  @override
  String get yourGender => 'Your gender';

  @override
  String get yourUnits => 'Kilos or pounds?';

  @override
  String get yourUnitsBody => 'You can change your mind in Profile.';

  @override
  String get yourHeight => 'Your height';

  @override
  String slideToChoose(Object button) {
    return 'Drag the dot along the ring. When you see your choice, tap $button.';
  }

  @override
  String turnToChoose(Object button) {
    return 'Drag the dot along the ring, then tap $button.';
  }

  @override
  String get yourWeight => 'Your weight';

  @override
  String get yourWeightBody => 'Drag the dot. − and + adjust the decimals.';

  @override
  String get yourBirthYear => 'Your year of birth';

  @override
  String get yourBirthYearBody => 'Just the year.';

  @override
  String get turnTheRing => 'Turn the ring';

  @override
  String get turnForDays => 'Drag the dot to see the other days';

  @override
  String get firstDaysTitle => 'Choose your first training day';

  @override
  String get firstDaysBody =>
      'Drag the dot to a day and lift your finger. Repeat if you do this routine on more days.';

  @override
  String firstDaysNote(Object week) {
    return 'For the other days you can make other routines on the $week screen.';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get firstExercisesTitle => 'Choose the exercises';

  @override
  String firstExercisesBody(Object name) {
    return 'Tap the ones to put in “$name”.';
  }

  @override
  String get firstRoutineTitle => 'Create your first routine';

  @override
  String get firstRoutineBody =>
      'A routine holds the exercises of one workout. Give it a name, or keep this one.';

  @override
  String get firstRoutineNote => 'Then you choose its days and its exercises.';

  @override
  String get myRoutine => 'My routine';

  @override
  String get goOn => 'Next';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get name => 'Name';

  @override
  String get gender => 'Gender';

  @override
  String get birthYear => 'Year of birth';

  @override
  String get birthYearHint => 'Choose the year';

  @override
  String get birthDay => 'Day and month';

  @override
  String get birthDayHint => 'Optional';

  @override
  String get addBirthYear => 'Add your year of birth';

  @override
  String get addName => 'Add your name';

  @override
  String get completeYourData => 'Complete your details';

  @override
  String get addWeight => 'Add your weight';

  @override
  String get addWeightHint => 'Add your weight to estimate calories.';

  @override
  String get editProfile => 'Your details';

  @override
  String get editProfileHint =>
      'Together with your weight, your gender, year of birth and height are used to estimate calories while you train.';

  @override
  String get units => 'Units';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get thisWeek => 'This week';

  @override
  String get today => 'Today';

  @override
  String changeDay(String day) {
    return 'Change $day\'s routines';
  }

  @override
  String addToDay(String day) {
    return 'Add a routine to $day';
  }

  @override
  String whatOnDay(String day) {
    return 'What do you do on $day?';
  }

  @override
  String get editDayHint => 'Tap + to add, − to remove.';

  @override
  String get finishEditing => 'Done';

  @override
  String everyWeekday(String day) {
    return 'Every $day';
  }

  @override
  String get backToToday => 'Back to today';

  @override
  String get fromNextWeek => 'Applies from next week.';

  @override
  String get changesUndone => 'Changes undone';

  @override
  String addNamed(String name) {
    return 'Add $name';
  }

  @override
  String removeNamed(String name) {
    return 'Remove $name';
  }

  @override
  String get routineDays => 'Days';

  @override
  String get oneWorkout => 'One single workout';

  @override
  String get separateWorkouts => 'Separate workouts';

  @override
  String get minutesWord => 'minutes';

  @override
  String minutesDoneWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes done',
      one: 'minute done',
    );
    return '$_temp0';
  }

  @override
  String get nothingPlanned => 'Nothing planned.';

  @override
  String sessionOf(int index, int total) {
    return '$index of $total';
  }

  @override
  String thenSession(String names, String exercises) {
    return 'Then: $names · $exercises';
  }

  @override
  String get thisWeekOnlyTag => 'this week only';

  @override
  String get linkToNext => 'Superset with the next one';

  @override
  String get thisWeekOnly => 'This week only';

  @override
  String get allDays => 'Every day';

  @override
  String get daysKept => 'Unchanged this week';

  @override
  String get noRoutines => 'Create your first routine and choose its days.';

  @override
  String get warmUpTag => 'warm-up';

  @override
  String startRoutine(String name) {
    return 'Start $name';
  }

  @override
  String get editRoutine => 'Edit routine';

  @override
  String get deleteRoutine => 'Delete routine';

  @override
  String get deleteRoutineTitle => 'Delete this routine?';

  @override
  String deleteRoutineBody(String name) {
    return '“$name” is also removed from the days it\'s assigned to.';
  }

  @override
  String get discardTitle => 'Leave without saving?';

  @override
  String get discardBody => 'Your changes to this routine will be lost.';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get routineName => 'Routine name';

  @override
  String get routineNameHint => 'E.g. Legs and core';

  @override
  String get routineOptions => 'Times and options';

  @override
  String optionsRests(String sets, String exercises) {
    return 'Rest $sets between sets, $exercises between exercises';
  }

  @override
  String optionsReady(String time) {
    return 'Get ready $time';
  }

  @override
  String roundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get optionsWarmUp => 'Warm-up for every day';

  @override
  String get optionsWarmUpGoesOn => 'then straight on to the workout';

  @override
  String whatIsIt(String name) {
    return 'What it is: $name';
  }

  @override
  String get restBetweenSetsInfo =>
      'The pause after each set, before the next one of the same exercise. If an exercise has its own rest, that one is used.';

  @override
  String get restBetweenExercisesInfo =>
      'The pause when you finish an exercise, before moving on to the next.';

  @override
  String get readyInfo =>
      'The countdown to get into position before each exercise.';

  @override
  String get roundsInfo =>
      'How many times you repeat the whole routine, from the first exercise to the last.';

  @override
  String get restBetweenExercises => 'Rest between exercises';

  @override
  String get readyBeforeEach => 'Get ready';

  @override
  String get readyBeforeEachLong => 'Get-ready countdown before each exercise';

  @override
  String get off => 'Off';

  @override
  String get warmUpRoutine => 'Use it as the warm-up for every day';

  @override
  String get prependWarmUpHint =>
      'Starts by itself before the first workout of the day';

  @override
  String get continueAfterWarmUp => 'Go straight on to the workout';

  @override
  String get continueAfterWarmUpHint =>
      'At the end of the warm-up, without asking you';

  @override
  String get lastWarmUpSet => 'Last set of the warm-up';

  @override
  String get skipWarmUp => 'Skip the warm-up';

  @override
  String skipRoutineTitle(String name) {
    return 'Skip “$name”?';
  }

  @override
  String get warmUpDoneTitle => 'Warm-up done';

  @override
  String get warmUpDoneQuestion => 'Do you want to start today\'s workout?';

  @override
  String get startWorkout => 'Start the workout';

  @override
  String get endAfterWarmUp => 'Save the warm-up and leave';

  @override
  String get alertWarmUpDoneBody => 'Open Stillset to start the workout';

  @override
  String exercisesHeader(int count) {
    return 'Exercises · $count';
  }

  @override
  String get dragToReorder => 'drag to reorder';

  @override
  String get swipeToDelete => 'swipe left to delete';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get removeExercise => 'Remove exercise';

  @override
  String viewExercise(String name) {
    return 'View $name';
  }

  @override
  String get kindRepsShort => 'reps';

  @override
  String get kindTimeShort => 'timed';

  @override
  String get addExercises => 'Add exercises';

  @override
  String get searchExercise => 'Search exercises';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterMuscle => 'Muscle';

  @override
  String get filterEquipment => 'Equipment';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterType => 'Type';

  @override
  String get typeStrength => 'Strength';

  @override
  String get typePowerlifting => 'Powerlifting';

  @override
  String get typeOlympicLifting => 'Weightlifting';

  @override
  String get typeStrongman => 'Strongman';

  @override
  String get typeCalisthenics => 'Calisthenics';

  @override
  String get typeFunctional => 'Functional';

  @override
  String get typeYoga => 'Yoga';

  @override
  String get typePilates => 'Pilates';

  @override
  String get typeSelfMassage => 'Self-massage';

  @override
  String get typeWithPartner => 'With a partner';

  @override
  String get typeOptional => 'Type (optional)';

  @override
  String get typeStretching => 'Stretching';

  @override
  String get typeCardio => 'Cardio';

  @override
  String get typePlyometrics => 'Plyometrics';

  @override
  String get orderCommon => 'Most common';

  @override
  String get orderName => 'A-Z';

  @override
  String get orderNameReversed => 'Z-A';

  @override
  String get orderTooltip => 'Sort';

  @override
  String exerciseCountOf(int count, int total) {
    return '$count of $total exercises';
  }

  @override
  String showNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count exercises',
      one: 'Show 1 exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }

  @override
  String get noExercisesFound => 'No exercises match these filters.';

  @override
  String get all => 'All';

  @override
  String createNamed(String name) {
    return 'Not there? Create “$name”';
  }

  @override
  String get createHint => 'photo, muscle and equipment';

  @override
  String get yours => 'yours';

  @override
  String addNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count exercises',
      one: 'Add 1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get exerciseNameLabel => 'Name';

  @override
  String get newExercise => 'New exercise';

  @override
  String get mainMuscle => 'Main muscle';

  @override
  String get equipmentOptional => 'Equipment (optional)';

  @override
  String get equipmentBodyOnly => 'Bodyweight';

  @override
  String get equipmentDumbbell => 'Dumbbells';

  @override
  String get equipmentBarbell => 'Barbell';

  @override
  String get equipmentKettlebells => 'Kettlebell';

  @override
  String get equipmentBands => 'Bands';

  @override
  String get equipmentCable => 'Cables';

  @override
  String get equipmentMachine => 'Machine';

  @override
  String get equipmentEzBar => 'EZ bar';

  @override
  String get equipmentMedicineBall => 'Medicine ball';

  @override
  String get equipmentExerciseBall => 'Exercise ball';

  @override
  String get equipmentFoamRoll => 'Foam roller';

  @override
  String get equipmentPullUpBar => 'Pull-up bar';

  @override
  String get equipmentParallelBars => 'Parallel bars';

  @override
  String get equipmentPlates => 'Weight plates';

  @override
  String get equipmentBox => 'Box or step';

  @override
  String get equipmentSuspension => 'Suspension straps';

  @override
  String get equipmentStretchStrap => 'Stretching strap';

  @override
  String get equipmentSled => 'Sled';

  @override
  String get equipmentCones => 'Cones';

  @override
  String get equipmentAbWheel => 'Ab wheel';

  @override
  String get equipmentAtlasStone => 'Atlas stone';

  @override
  String get equipmentAtlasTrainer => 'Atlas stone trainer';

  @override
  String get equipmentThickBar => 'Thick bar';

  @override
  String get equipmentBackExtensionBench => 'Back extension bench';

  @override
  String get equipmentBackpack => 'Backpack';

  @override
  String get equipmentBalanceBoard => 'Balance board';

  @override
  String get equipmentBattleRope => 'Battle rope';

  @override
  String get equipmentBench => 'Bench';

  @override
  String get equipmentBicycle => 'Bicycle';

  @override
  String get equipmentChains => 'Chains';

  @override
  String get equipmentChair => 'Chair';

  @override
  String get equipmentCircusBell => 'Circus dumbbell';

  @override
  String get equipmentClimbingRope => 'Climbing rope';

  @override
  String get equipmentConansWheel => 'Conan\'s wheel';

  @override
  String get equipmentDeadliftFrame => 'Frame with handles';

  @override
  String get equipmentDipBelt => 'Dip belt';

  @override
  String get equipmentFarmersHandles => 'Farmer\'s walk handles';

  @override
  String get equipmentFlotationBelt => 'Flotation belt';

  @override
  String get equipmentHarness => 'Harness';

  @override
  String get equipmentHeadHarness => 'Head harness';

  @override
  String get equipmentHeavyBag => 'Heavy bag';

  @override
  String get equipmentHurdles => 'Hurdles';

  @override
  String get equipmentJumpRope => 'Jump rope';

  @override
  String get equipmentKeg => 'Keg';

  @override
  String get equipmentKickboard => 'Kickboard';

  @override
  String get equipmentLiftingBlock => 'Weight with a handle';

  @override
  String get equipmentLog => 'Log';

  @override
  String get equipmentMassageStick => 'Massage stick';

  @override
  String get equipmentPole => 'Pole';

  @override
  String get equipmentPool => 'Pool';

  @override
  String get equipmentRings => 'Rings';

  @override
  String get equipmentRowingBoat => 'Rowing boat';

  @override
  String get equipmentSandbag => 'Sandbag';

  @override
  String get equipmentSkates => 'Skates';

  @override
  String get equipmentSledgehammer => 'Sledgehammer';

  @override
  String get equipmentSlider => 'Slider';

  @override
  String get equipmentStick => 'Stick';

  @override
  String get equipmentTire => 'Tire';

  @override
  String get equipmentTowel => 'Towel';

  @override
  String get equipmentTrapBar => 'Trap bar';

  @override
  String get equipmentTrekkingPoles => 'Trekking poles';

  @override
  String get equipmentWristRoller => 'Wrist roller';

  @override
  String get equipmentYoke => 'Yoke';

  @override
  String get equipmentTagHint => 'Search or type equipment';

  @override
  String removeTag(String name) {
    return 'Remove $name';
  }

  @override
  String addTag(String name) {
    return 'Add “$name”';
  }

  @override
  String get edit => 'Edit';

  @override
  String get swipeOwnHint => 'Swipe right to edit, left to delete';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get deleteExercise => 'Delete exercise';

  @override
  String get deleteExerciseTitle => 'Delete the exercise?';

  @override
  String deleteExerciseBody(String name) {
    return '“$name” leaves the list, with its photo. Your history stays.';
  }

  @override
  String deleteExerciseInRoutines(String names) {
    return 'It stays in the routines that use it: $names. Remove it there if you no longer want it.';
  }

  @override
  String get photoOptional => 'Photo (optional)';

  @override
  String get photoTake => 'Take photo';

  @override
  String get photoChoose => 'Gallery';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoFailed => 'Couldn\'t open the photo';

  @override
  String photoOf(String name) {
    return 'Photo of $name';
  }

  @override
  String get yourExercises => 'Yours';

  @override
  String get createExercise => 'Create exercise';

  @override
  String get configureExercise => 'Set up exercise';

  @override
  String get reps => 'Reps';

  @override
  String get timed => 'Timed';

  @override
  String get duration => 'Duration';

  @override
  String get incline => 'Incline';

  @override
  String repsOfSet(int n) {
    return 'Reps, set $n';
  }

  @override
  String durationOfSet(int n) {
    return 'Duration, set $n';
  }

  @override
  String weightOfSet(int n) {
    return 'Weight, set $n';
  }

  @override
  String inclineOfSet(int n) {
    return 'Incline, set $n';
  }

  @override
  String get swipeToRemoveSet => 'Swipe a set left to remove it';

  @override
  String get exerciseMenu => 'Exercise options';

  @override
  String addSetDetail(int from, int to) {
    return 'From $from to $to, like the last one';
  }

  @override
  String get addSet => 'Add set';

  @override
  String get restBetweenSets => 'Rest between sets';

  @override
  String restBetweenSetsShort(String time) {
    return 'rest $time';
  }

  @override
  String get sectionData => 'Data';

  @override
  String get importTitle => 'Import your data';

  @override
  String get importTileHint => 'From Stillset or another app';

  @override
  String get importIntro =>
      'Bring your history and routines here: what you already have stays, and what is missing is added.';

  @override
  String get importFormats =>
      'Use a Stillset file, an OpenSet file from any app, a GymMane backup, the file exported by Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts or Alpha Progression, the CSV of openGym, or any CSV with date, exercise, reps and weight.\n\nIf the other app lets you share the file, choose Stillset: it opens right here.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get importReading => 'Reading the file…';

  @override
  String importFrom(String app) {
    return 'Data from $app';
  }

  @override
  String importWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String importRange(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String importNewExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new exercises in yours',
      one: '1 new exercise in yours',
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
      other: '$count weekdays assigned',
      one: '1 weekday assigned',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts are already here and will be skipped',
      one: '1 workout is already here and will be skipped',
    );
    return '$_temp0';
  }

  @override
  String get importNothing => 'Nothing new to import in this file.';

  @override
  String importWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count body weights',
      one: '1 body weight',
    );
    return '$_temp0';
  }

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises have no place in Stillset, so I skip them',
      one: '1 exercise has no place in Stillset, so I skip it',
    );
    return '$_temp0';
  }

  @override
  String importConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things differ from what you have here',
      one: '1 thing differs from what you have here',
    );
    return '$_temp0';
  }

  @override
  String get importProposal =>
      'I\'ve already marked a choice: change it where you like.';

  @override
  String get importKeep => 'Keep it';

  @override
  String get importTake => 'From the file';

  @override
  String get importAll => 'For all';

  @override
  String importHere(String what) {
    return 'Here: $what';
  }

  @override
  String importInFile(String what) {
    return 'In the file: $what';
  }

  @override
  String get importDetails => 'The details differ';

  @override
  String get importProfile => 'Your details and settings';

  @override
  String get importButton => 'Import';

  @override
  String get importDone => 'Import done';

  @override
  String get importError =>
      'This file isn\'t one I can read. Check that it\'s one of the formats above.';

  @override
  String get chooseAnother => 'Choose another file';

  @override
  String get sameAsRoutine => 'Same as the routine';

  @override
  String useRoutineRest(String time) {
    return 'Use the routine\'s ($time)';
  }

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'E.g. weight on heels, straight back';

  @override
  String get removeFromRoutine => 'Remove from routine';

  @override
  String get imageComing => 'Image coming soon';

  @override
  String get yourNotes => 'Your notes';

  @override
  String get howTo => 'How to do it';

  @override
  String get musclesTitle => 'Muscles';

  @override
  String musclesMain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Main',
      one: 'Main',
    );
    return '$_temp0';
  }

  @override
  String musclesSecondary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Secondary',
      one: 'Secondary',
    );
    return '$_temp0';
  }

  @override
  String get bodyFront => 'Front';

  @override
  String get bodyBack => 'Back';

  @override
  String get addNote => 'Add a note';

  @override
  String get endWorkoutTitle => 'End the workout?';

  @override
  String endWorkoutBody(String done, int total, String time) {
    return '$done of $total exercises done · $time';
  }

  @override
  String get saveAndEnd => 'Save and finish';

  @override
  String get continueWorkout => 'Continue';

  @override
  String get discardSession => 'Leave without saving';

  @override
  String exerciseOf(int index, int total) {
    return 'Exercise $index of $total';
  }

  @override
  String nextOf(int index, int total) {
    return 'Next: $index of $total';
  }

  @override
  String setOf(int index, int total) {
    return 'Set $index / $total';
  }

  @override
  String setOfLong(int index, int total) {
    return 'Set $index of $total';
  }

  @override
  String get paused => 'Paused';

  @override
  String get ready => 'Get ready';

  @override
  String get work => 'Work';

  @override
  String get timeLeft => 'time left';

  @override
  String get rest => 'Rest';

  @override
  String lastTime(String sets, String amount) {
    return 'Last time: $sets × $amount';
  }

  @override
  String lastTimeWeight(String sets, String amount, String weight) {
    return 'Last time: $sets × $amount at $weight';
  }

  @override
  String get fewerReps => 'Fewer reps';

  @override
  String get moreReps => 'More reps';

  @override
  String target(String reps) {
    return 'target $reps';
  }

  @override
  String ofTime(String time) {
    return 'of $time';
  }

  @override
  String get lessWeight => 'Less weight';

  @override
  String get moreWeight => 'More weight';

  @override
  String get lessIncline => 'Less incline';

  @override
  String get moreIncline => 'More incline';

  @override
  String get tapToResume => 'Tap ▶ to resume';

  @override
  String get startsByItself => 'Starts automatically';

  @override
  String get notifyWhenRestEnds => 'You\'ll get a notification when it ends';

  @override
  String firstRepSet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Do $n reps, then tap the check mark',
      one: 'Do 1 rep, then tap the check mark',
    );
    return '$_temp0';
  }

  @override
  String get lastSet => 'Last set';

  @override
  String thenSet(int n) {
    return 'Then: set $n';
  }

  @override
  String thenExercise(String name) {
    return 'Then: $name';
  }

  @override
  String automatically(String text) {
    return '$text · automatically';
  }

  @override
  String get endSession => 'End workout';

  @override
  String get resume => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get summaryTitle => 'Done!';

  @override
  String get statTime => 'time';

  @override
  String get statExercises => 'exercises';

  @override
  String get statSets => 'sets';

  @override
  String get nothingSaved => 'No sets completed: the workout was not saved.';

  @override
  String exercisesDone(String done, int total) {
    return 'Exercises done: $done of $total';
  }

  @override
  String get restChannel => 'Workout alerts';

  @override
  String get restChannelDescription =>
      'Tells you when a set or a rest starts, even in another app';

  @override
  String get restOverTitle => 'Rest over';

  @override
  String restOverBody(String next) {
    return 'Up next: $next';
  }

  @override
  String nextSetOf(String name, int n) {
    return '$name · set $n';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get exerciseDrawings => 'Exercise drawings';

  @override
  String get color => 'Color';

  @override
  String get colorHint =>
      'The edge is the colour of the exercise, the middle that of the rest.';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorViolet => 'Purple';

  @override
  String get colorBlue => 'Blue';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as phone';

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
      other: '$count weeks in a row',
      one: '1 week in a row',
    );
    return '$_temp0';
  }

  @override
  String weekOf(String range) {
    return 'Week $range';
  }

  @override
  String ofPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'of $count planned',
    );
    return '$_temp0';
  }

  @override
  String workoutsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'workouts',
      one: 'workout',
    );
    return '$_temp0';
  }

  @override
  String get weekRecap => 'Week recap';

  @override
  String get allWorkouts => 'All workouts';

  @override
  String get statVolume => 'volume';

  @override
  String sessionLine(String duration, String exercises) {
    return '$duration · $exercises';
  }

  @override
  String get noSessions => 'No workouts yet. Your first one will show up here.';

  @override
  String get recapHeader => 'Monday · recap';

  @override
  String recapTitle(String range) {
    return 'Your week,\n$range';
  }

  @override
  String get workoutsDone => 'workouts done';

  @override
  String get totalTime => 'total time';

  @override
  String volumeChange(String change) {
    return 'volume, $change';
  }

  @override
  String get weeksInARow => 'weeks in a row';

  @override
  String improvements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Improvements',
      one: 'Improvement',
    );
    return '$_temp0';
  }

  @override
  String improvementText(String name, String best, String previous) {
    return '$name: $best (before $previous)';
  }

  @override
  String repCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressHint => 'Charts by week and by exercise';

  @override
  String get seeNewWeek => 'See the week ahead';

  @override
  String get deleteWorkout => 'Delete workout';

  @override
  String get deleteWorkoutTitle => 'Delete this workout?';

  @override
  String get deleteWorkoutBody => 'It\'s removed from your history and stats.';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get ongoingChannel => 'Workout in progress';

  @override
  String get ongoingChannelDescription =>
      'Shows the exercise and timer while you use another app';

  @override
  String ongoingThen(String next) {
    return 'Next: $next';
  }

  @override
  String get resumeTitle => 'Workout interrupted';

  @override
  String resumeBody(String title) {
    return '$title was still running when the app closed. Pick up where you left off?';
  }

  @override
  String get resumeContinue => 'Resume';

  @override
  String get resumeSaved => 'Workout saved';

  @override
  String get sectionWorkout => 'Workout';

  @override
  String get prefSound => 'Sounds';

  @override
  String get prefSoundHint =>
      'Beeps in the last 3 seconds and when a timer ends';

  @override
  String get prefVibration => 'Vibration';

  @override
  String get prefVibrationHint => 'When a set or a rest starts';

  @override
  String get prefStartDelay => 'Countdown';

  @override
  String get prefStartDelayHint => 'Before the first exercise';

  @override
  String get prefStartDelayInfo =>
      'The countdown after you tap \"Start\", before the first exercise. It is the same for every routine.';

  @override
  String get prefKeepScreenOn => 'Keep screen on';

  @override
  String get prefKeepScreenOnHint => 'During a workout';

  @override
  String get duplicateRoutine => 'Duplicate routine';

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String get routineDuplicated => 'Routine duplicated';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String get healthConnectHint =>
      'Send every finished workout to your health apps';

  @override
  String healthConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connected: $count workouts sent',
      one: 'Connected: 1 workout sent',
      zero: 'Connected to Health Connect',
    );
    return '$_temp0';
  }

  @override
  String get healthInstallTitle => 'Health Connect needed';

  @override
  String get healthInstallBody =>
      'Install or update Health Connect from the Play Store, then try again.';

  @override
  String get healthInstall => 'Open the Play Store';

  @override
  String get healthUnavailable =>
      'Health Connect isn\'t available on this phone.';

  @override
  String get healthDenied => 'Without permission, workouts can\'t be sent.';

  @override
  String get sectionInfo => 'About';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get privacyTileHint => 'What Stillset does with your data';

  @override
  String get noticesTitle => 'Safety notice';

  @override
  String get noticesTileHint => 'Training safely, and liability';

  @override
  String get noticesLine =>
      'Drawings and texts are general guidance. Check the exercises with a personal trainer.';

  @override
  String get noticesTrainTitle => 'Before you train';

  @override
  String get noticesTrainBody =>
      'Stillset\'s drawings and texts are general guidance: they do not replace a personal trainer or a doctor. Always check with a personal trainer how to do an exercise. If you have an injury or a health problem, or if you are pregnant, ask your doctor first. If you feel pain, stop.';

  @override
  String get noticesLiabilityTitle => 'Liability';

  @override
  String get noticesLiabilityBody =>
      'You choose the exercises, the weights and the intensity. To the extent permitted by law, the author of Stillset is not liable for injuries or other damage resulting from following the drawings or texts.';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsTileHint => 'Data, fonts and open source licences';

  @override
  String get privacyUpdated => 'Updated on 26 December 2026';

  @override
  String get privacyShortTitle => 'In short';

  @override
  String get privacyShortBody =>
      'Stillset works without an account and without internet. Your data stays on your phone: we don\'t collect it, sell it or share it with anyone.';

  @override
  String get privacyDeviceTitle => 'What stays on your phone';

  @override
  String get privacyDeviceBody =>
      'Your profile (name, sex, year or date of birth, height, weight, units), routines, weekly plan, the exercises you created with their photos, and your workout history. They are saved in the app\'s private storage and are not included in Android\'s automatic backup. If you move to a new phone with Android\'s direct transfer, they arrive there without going through us.';

  @override
  String get privacyHealthTitle => 'Health Connect';

  @override
  String get privacyHealthBody =>
      'Only if you turn it on in Profile, Stillset writes each finished workout to Health Connect: its type (strength training), the routine name, and its start and end time. Stillset reads no data from Health Connect. The data is not used for advertising or shared with anyone. You can stop sending in Profile at any time and remove the permission in Health Connect\'s settings.';

  @override
  String get privacyBackupTitle => 'Copies you export';

  @override
  String get privacyBackupBody =>
      'The app makes no copies by itself. When you export your data, the file goes where you choose and holds everything listed above. It is not encrypted: whoever can open it can read it.';

  @override
  String get privacyImportTitle => 'Import from other apps';

  @override
  String get privacyImportBody =>
      'The file you choose is read on your phone only and is not sent anywhere.';

  @override
  String get privacyNotificationsTitle => 'Notifications';

  @override
  String get privacyNotificationsBody =>
      'Rest-end notifications and the one shown during a workout are created by the phone itself and go through no server.';

  @override
  String get privacyNoTrackingTitle => 'No ads or tracking';

  @override
  String get privacyNoTrackingBody =>
      'The app contains no ads, analytics or tracking, and it does not connect to the internet.';

  @override
  String get privacyDeleteTitle => 'Deleting your data';

  @override
  String get privacyDeleteBody =>
      'Any workout can be deleted from History. Uninstalling the app, or clearing its data in Android\'s settings, deletes everything on the phone. Files you exported stay where you saved them until you delete them.';

  @override
  String get privacyContactTitle => 'Contact';

  @override
  String get privacyContactBody =>
      'For any question, write to the address shown on Stillset\'s Play Store page.';

  @override
  String get creditsExercisesTitle => 'Exercises';

  @override
  String get creditsExercisesBody =>
      'Exercise names, muscles and equipment come from yuhonas\'s free-exercise-db, in the public domain (Unlicense). The translated names are Stillset\'s own.';

  @override
  String get creditsFormatTitle => 'Data format';

  @override
  String get creditsFormatBody =>
      'The workout format is based on Diby\'s OpenSet (MIT licence).';

  @override
  String get creditsFontsTitle => 'Fonts';

  @override
  String get creditsFontsBody =>
      'Inter (The Inter Project Authors) and Space Grotesk (The Space Grotesk Project Authors), under the SIL Open Font License 1.1.';

  @override
  String get creditsAppTitle => 'Stillset';

  @override
  String get creditsAppBody =>
      'Stillset is open source, under the Apache 2.0 licence.';

  @override
  String get creditsDrawings =>
      'The exercise drawings are © Alberto Colella, all rights reserved.';

  @override
  String get openSourceLicenses => 'Open source licences';

  @override
  String get importNoRoutinesGymMane =>
      'This file holds only your history. To bring your routines too, use GymMane\'s backup: Settings → Export backup (ZIP).';

  @override
  String get caloriesEstimated => 'Estimated calories';

  @override
  String get alertWorkBody => 'Your turn';

  @override
  String get alertFinishedTitle => 'Workout finished';

  @override
  String get alertFinishedBody => 'Open Stillset to save it';

  @override
  String get notNow => 'Not now';

  @override
  String personalBest(String value) {
    return 'Best: $value';
  }

  @override
  String get exportTitle => 'Export your data';

  @override
  String get exportHint => 'Routines, week and history in one file';

  @override
  String get exportDone => 'Data exported';

  @override
  String get exportFailed => 'Couldn\'t save the file';

  @override
  String get backupReminderTitle => 'Keep your data safe';

  @override
  String get backupReminderBody =>
      'Android\'s backup does not include Stillset. Export your data now and then, so you don\'t lose it if your phone breaks.';

  @override
  String get backupReminderPro => 'With Pro, copies are automatic.';

  @override
  String get backupReminderAction => 'Export';

  @override
  String get later => 'Later';

  @override
  String get muscleAbdominals => 'Abs';

  @override
  String get muscleAbductors => 'Abductors';

  @override
  String get muscleAdductors => 'Adductors';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleLats => 'Lats';

  @override
  String get muscleLowerBack => 'Lower back';

  @override
  String get muscleMiddleBack => 'Middle back';

  @override
  String get muscleNeck => 'Neck';

  @override
  String get muscleQuadriceps => 'Quads';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleTraps => 'Traps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleUpperChest => 'Upper chest';

  @override
  String get muscleMiddleChest => 'Middle chest';

  @override
  String get muscleLowerChest => 'Lower chest';

  @override
  String get muscleFrontDelts => 'Front delts';

  @override
  String get muscleSideDelts => 'Side delts';

  @override
  String get muscleRearDelts => 'Rear delts';

  @override
  String get muscleObliques => 'Obliques';

  @override
  String get hintQuadriceps => 'front of the thigh';

  @override
  String get hintHamstrings => 'back of the thigh';

  @override
  String get hintGlutes => 'buttocks';

  @override
  String get hintCalves => 'below the knee';

  @override
  String get hintAdductors => 'inner thigh';

  @override
  String get hintAbductors => 'outer hip';

  @override
  String get hintLats => 'sides of the back';

  @override
  String get hintMiddleBack => 'between shoulder blades';

  @override
  String get hintTraps => 'from neck to shoulders';

  @override
  String get hintLowerBack => 'bottom of the back';

  @override
  String get hintUpperChest => 'near the collarbones';

  @override
  String get hintMiddleChest => 'in the middle';

  @override
  String get hintLowerChest => 'near the ribs';

  @override
  String get hintFrontDelts => 'front of the shoulder';

  @override
  String get hintSideDelts => 'side of the shoulder';

  @override
  String get hintRearDelts => 'back of the shoulder';

  @override
  String get hintBiceps => 'front of the arm';

  @override
  String get hintTriceps => 'back of the arm';

  @override
  String get hintForearms => 'from elbow to wrist';

  @override
  String get hintAbdominals => 'front of the belly';

  @override
  String get hintObliques => 'sides of the belly';

  @override
  String muscleGroupWhole(String group) {
    return '$group: the whole group. If you like, only:';
  }

  @override
  String muscleGroupOnly(String group) {
    return '$group: only';
  }

  @override
  String get groupLegs => 'Legs';

  @override
  String get groupCore => 'Core';

  @override
  String get groupChest => 'Chest';

  @override
  String get groupBack => 'Back';

  @override
  String get groupShoulders => 'Shoulders';

  @override
  String get groupArms => 'Arms';

  @override
  String get lockScreen => 'Lock the screen';

  @override
  String get holdToUnlock => 'Hold to unlock';

  @override
  String get proIntro =>
      'One purchase, forever. The rest of the app stays free and complete.';

  @override
  String get proThanks =>
      'Thank you! Pro is active on your account and follows you to every phone.';

  @override
  String get proAutoBackupTitle => 'Automatic backup';

  @override
  String get proAutoBackupHint =>
      'A copy after every workout, in a folder you choose or on your Google Drive.';

  @override
  String get proEncryptedTitle => 'Encrypted copies';

  @override
  String get proEncryptedHint => 'If you want, they open only with your key.';

  @override
  String get proStatsTitle => 'Advanced statistics';

  @override
  String get proStatsHint => 'Progress charts per exercise and per week.';

  @override
  String get proWeightTitle => 'Weight over time';

  @override
  String get proWeightHint =>
      'Log your weight and see how it changes over time.';

  @override
  String get proColorsTitle => 'More colors';

  @override
  String get proColorsHint =>
      'Two more colors for the app, besides blue and pink.';

  @override
  String get proFreeNote =>
      'Routines, workouts, history, import and manual export stay free.';

  @override
  String proBuy(String price) {
    return 'Unlock Pro · $price';
  }

  @override
  String get proBuyNoPrice => 'Unlock Pro';

  @override
  String get proOnce => 'One-time payment, no subscription';

  @override
  String get proRestore => 'Already have Pro? Check again';

  @override
  String get proActive => 'Pro active';

  @override
  String get proPrivacyShortBody =>
      'Stillset works without an account and without internet. Your data stays on your phone: we don\'t collect it, sell it or share it with anyone. With Stillset Pro you can choose to save copies in a folder or on your own Google Drive.';

  @override
  String get proPrivacyDeviceBody =>
      'Your profile (name, sex, year or date of birth, height, weight, units), routines, weekly plan, the exercises you created with their photos, your workout history and your body weight history. They are saved in the app\'s private storage and are not included in Android\'s automatic backup. If you move to a new phone with Android\'s direct transfer, they arrive there without going through us.';

  @override
  String get proPrivacyBackupTitle => 'Automatic backup';

  @override
  String get proPrivacyBackupBody =>
      'Only with Stillset Pro, and only if you turn it on, the app saves copies of the data listed above where you choose, and reads them when you ask to restore them. We have no access to the copies.\n\nIn a folder: Stillset sees only the one you choose. Whoever can open it can read the copies that are not encrypted, including apps that sync it elsewhere.\n\nOn Google Drive: the copies go directly from your phone to Google and stay in a hidden folder that other apps can\'t see. Google gives the app the email address of the account you choose, which stays on your phone to show you which one is in use. Stillset cannot see the other files in your Drive.\n\nYou can encrypt the copies with a key made on your phone, which you save as a file: without the key nobody can read them, not even Google or us. Without encryption, on Drive Google protects them like your other files. If Android\'s backup is on and end-to-end encrypted, it can carry the key to a new phone; your data does not go there.\n\nYou can disconnect the folder or the account at any time.';

  @override
  String get proPrivacyNoTrackingBody =>
      'The app contains no ads, analytics or tracking. It connects to the internet only for the purchase of Stillset Pro, handled by the Play Store, and for the Google Drive backup, if you connect it.';

  @override
  String get proPrivacyDeleteBody =>
      'Any workout can be deleted from History. Uninstalling the app, or clearing its data in Android\'s settings, deletes everything on the phone. Copies in a folder stay there until you delete them. Those on Google Drive can be deleted from the backup screen in the app or from Google Drive\'s settings.';

  @override
  String get proTileHint => 'Automatic backup and statistics';

  @override
  String get contactTitle => 'Write to me';

  @override
  String get contactHint => 'Opens your mail app';

  @override
  String get contactProYes => 'Pro: yes, no order number';

  @override
  String get contactProNo => 'Pro: no';

  @override
  String contactProOrder(String id) {
    return 'Pro: order $id';
  }

  @override
  String contactNoMailApp(String address) {
    return 'No mail app found. Write to $address';
  }

  @override
  String appVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get duplicate => 'Duplicate';

  @override
  String get exerciseRemoved => 'Exercise removed';

  @override
  String get undo => 'Undo';

  @override
  String get testProOn => 'Test Pro on (test builds only)';

  @override
  String get testProOff => 'Test Pro off';

  @override
  String get reminderRemindAt => 'Remind me at';

  @override
  String get reminderHint => 'Only if you haven\'t trained yet';

  @override
  String get reminderTitle => 'Time to train';

  @override
  String get reminderChannel => 'Workout reminder';

  @override
  String get reminderChannelDescription =>
      'A notification at the chosen time on days with a routine';

  @override
  String get reminderChangeTime => 'Change time';

  @override
  String supersetOf(int index, int total) {
    return 'Superset · $index of $total';
  }

  @override
  String roundOf(int index, int total) {
    return 'Round $index of $total';
  }

  @override
  String roundN(int index) {
    return 'Round $index';
  }

  @override
  String thenNoRest(String name) {
    return 'Then: $name · no rest';
  }

  @override
  String get rounds => 'Rounds';

  @override
  String get superset => 'Superset';

  @override
  String get supersetHint => 'no rest between the exercises';

  @override
  String get linkToNextHint => 'They alternate, one set each, with no rest';

  @override
  String updateRoutineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Update the routines?',
      one: 'Update the routine?',
    );
    return '$_temp0';
  }

  @override
  String get updateRoutineHint => 'Tap to update.';

  @override
  String get updateRoutine => 'Update the routine';

  @override
  String get routineUpdated => 'Routine updated';

  @override
  String get routineChangeUndone => 'Change undone';

  @override
  String changedSets(int count, String sets) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sets $sets',
      one: 'set $sets',
    );
    return '$_temp0';
  }

  @override
  String get anotherRoundShort => 'One more round';

  @override
  String get tryIt => 'Try';

  @override
  String newRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new records',
      one: 'New record',
    );
    return '$_temp0';
  }

  @override
  String andMore(int count) {
    return 'and $count more';
  }

  @override
  String get setTypeNormal => 'Normal';

  @override
  String get setTypeWarmUp => 'Warm-up';

  @override
  String get setTypeFailure => 'To failure';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypeNormalHint => 'Counts in records and history';

  @override
  String get setTypeWarmUpHint => 'Counts neither in records nor in sets';

  @override
  String get setTypeFailureHint => 'Until you can\'t finish another rep';

  @override
  String get setTypeDropHint =>
      'Right after the previous one, lighter, with no rest';

  @override
  String get setTypeWarmUpShort => 'W';

  @override
  String get setTypeFailureShort => 'F';

  @override
  String get setTypeDropShort => 'D';

  @override
  String get tapSetNumberHint => 'Tap the number to change the set type';

  @override
  String get tapNumbersHint =>
      'Tap a number to type it, or the set\'s number to change its type';

  @override
  String setN(int n) {
    return 'Set $n';
  }

  @override
  String setTypeOfSet(int n) {
    return 'Type of set $n';
  }

  @override
  String get ok => 'OK';

  @override
  String get date => 'Date';

  @override
  String lastNDays(int n) {
    return 'last $n days';
  }

  @override
  String get bodyWeight => 'Body weight';

  @override
  String weightChange(String change, int days) {
    return '$change in $days days';
  }

  @override
  String get logWeight => 'Log weight';

  @override
  String get updateWeight => 'Update weight';

  @override
  String get updateWeightHint =>
      'It\'s used to estimate calories while you train.';

  @override
  String get weightWithPro => 'With Pro, see how it changes over time';

  @override
  String get logWeightHint =>
      'Log your weight to see how it changes over time.';

  @override
  String todayDate(String date) {
    return 'Today, $date';
  }

  @override
  String lastWeighIn(String unit, String weight, String date) {
    return '$unit · last time $weight on $date';
  }

  @override
  String tapToType(String unit) {
    return '$unit · tap the number to type it';
  }

  @override
  String get phoneVibrationOff =>
      'Vibration is off in the phone\'s settings, so no app can vibrate. Turn on \"Use vibration & haptics\".';

  @override
  String get openPhoneSettings => 'Open settings';

  @override
  String get minimizeWorkout => 'Back to the app, the workout goes on';

  @override
  String nextUp(String name) {
    return 'Next: $name';
  }

  @override
  String get swapExercise => 'Swap for an alternative';

  @override
  String get onlyToday => 'Just for today';

  @override
  String onlyTodayInsteadOf(String name) {
    return 'Just for today, instead of $name';
  }

  @override
  String get insteadOf => 'Instead of';

  @override
  String get alternativesHint =>
      'Sets and rest stay the same. The weight has to be set again.';

  @override
  String get noAlternatives =>
      'No similar alternative. You can search all exercises.';

  @override
  String get searchAllExercises => 'Search all exercises';

  @override
  String get backToRoutineExercise => 'Back to the routine\'s own';

  @override
  String get alternatives => 'Alternatives';

  @override
  String get replaceWithAlternative => 'Replace with an alternative';

  @override
  String get chooseExercise => 'Choose an exercise';

  @override
  String get chooseThisExercise => 'Choose this exercise';

  @override
  String get legLeft => 'Left leg';

  @override
  String get legRight => 'Right leg';

  @override
  String get armLeft => 'Left arm';

  @override
  String get armRight => 'Right arm';

  @override
  String get bodyLeft => 'Left side';

  @override
  String get bodyRight => 'Right side';

  @override
  String get legLeftShort => 'Left';

  @override
  String get legRightShort => 'Right';

  @override
  String get sideLeftShort => 'Left';

  @override
  String get sideRightShort => 'Right';

  @override
  String get nowLeft => 'Now the left';

  @override
  String get nowRight => 'Now the right';

  @override
  String thenSide(String side) {
    return 'Then: $side';
  }

  @override
  String perSide(String amount) {
    return '$amount per side';
  }

  @override
  String inTotal(String amount) {
    return '$amount in total';
  }

  @override
  String get startFromLeft => 'Start with the left';

  @override
  String get startFromRight => 'Start with the right';

  @override
  String get repsPerSide => 'Reps per side';

  @override
  String get durationPerSide => 'Time per side';

  @override
  String get prefStartSide => 'Start with';

  @override
  String get prefStartSideHint => 'In exercises done one side at a time';

  @override
  String get prefTrainedSides => 'Sides to train';

  @override
  String get prefTrainedSidesHint => 'Legs and arms';

  @override
  String get allSides => 'All';

  @override
  String get trainedSidesBody =>
      'In exercises done one side at a time, the app guides you only through the ones you choose.';

  @override
  String get trainedSidesNote =>
      'Your routines don\'t change: go back to \"Both\" and everything is as it was.';

  @override
  String get bothLimbs => 'Both';

  @override
  String get bothArms => 'Both';

  @override
  String get bothSides => 'Both';

  @override
  String get rightAndLeft => 'Right and left';

  @override
  String get sideModeOne => 'One side at a time';

  @override
  String sideModeOneHint(String amount) {
    return '$amount on one side, then $amount on the other.';
  }

  @override
  String get sideModeAlternating => 'Alternating';

  @override
  String sideModeAlternatingHint(String amount) {
    return 'Switch at every rep, $amount in total.';
  }

  @override
  String get sideModeTogether => 'Don\'t split';

  @override
  String get sideModeTogetherHint =>
      'The app doesn\'t tell the sides apart: you count them.';

  @override
  String get sidesToDo => 'Sides to do';

  @override
  String get asInProfile => 'As in your Profile';

  @override
  String askSidesTitle(String name) {
    return '$name is done one side at a time';
  }

  @override
  String askSidesBody(String sets) {
    return 'Do you want the app to guide you through one side, then the other? It becomes $sets.';
  }

  @override
  String get askSidesNo => 'Leave it';

  @override
  String get askSidesYes => 'Yes, split it';

  @override
  String get oneSideToday => 'Do one side only';

  @override
  String get bothSidesToday => 'Do both sides';

  @override
  String onlySide(String side) {
    return '$side only';
  }

  @override
  String get verbPush => 'Push';

  @override
  String get verbPull => 'Pull';

  @override
  String get verbLift => 'Lift';

  @override
  String get verbSqueeze => 'Squeeze';

  @override
  String get verbTwist => 'Twist';

  @override
  String get verbHold => 'Hold';

  @override
  String get verbJump => 'Jump';

  @override
  String get verbRun => 'Run';

  @override
  String get verbWalk => 'Walk';

  @override
  String get verbPedal => 'Pedal';

  @override
  String get verbRow => 'Row';

  @override
  String get verbClimb => 'Climb';

  @override
  String get verbSwim => 'Swim';

  @override
  String get verbToss => 'Throw';

  @override
  String get verbBreathe => 'Breathe';

  @override
  String get verbGo => 'Go';

  @override
  String get pauseStart => 'Pause your workouts';

  @override
  String get pauseOtherWay => 'Can\'t hold it down?';

  @override
  String get pauseConfirm => 'Take a break?';

  @override
  String get pausedNow => 'On a break';

  @override
  String get pausedTag => 'on a break';

  @override
  String pickUp(String routine, String day) {
    return 'Pick up $routine from $day?';
  }

  @override
  String pickedUp(String routine, String day) {
    return 'Today it\'s $routine from $day';
  }

  @override
  String todayInsteadOf(String name) {
    return 'Today, instead of $name';
  }

  @override
  String get pauseEnd => 'End the break';

  @override
  String get pauseEndConfirm => 'End the break?';

  @override
  String get pausedNote => 'No reminders until you end the break.';

  @override
  String get holdHint => 'hold';
}
