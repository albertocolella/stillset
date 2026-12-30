// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get done => 'Hecho';

  @override
  String get start => 'Empezar';

  @override
  String get more => 'Más';

  @override
  String get less => 'Menos';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get restDay => 'Descanso';

  @override
  String get newRoutine => 'Nueva rutina';

  @override
  String get male => 'Hombre';

  @override
  String get female => 'Mujer';

  @override
  String get nonBinary => 'No binario / prefiero no decirlo';

  @override
  String get unitsMetric => 'kg · cm';

  @override
  String get unitsImperial => 'lb · in';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return 'unos $minutes min';
  }

  @override
  String setsSummary(String sets, String amount) {
    return '$sets × $amount';
  }

  @override
  String get tabWeek => 'Semana';

  @override
  String get tabRoutines => 'Rutinas';

  @override
  String get tabExercises => 'Ejercicios';

  @override
  String get tabHistory => 'Historial';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get alertsIntroTitle => 'Te aviso cuando te toque';

  @override
  String get alertsIntroBody =>
      'Con una notificación, incluso con la pantalla apagada o en otra app.';

  @override
  String get alertsIntroAllow => 'Activar';

  @override
  String get alertsIntroExact =>
      'Para avisarte a tiempo, Android pide también el permiso «Alarmas y recordatorios».';

  @override
  String get tutorialIntroTitle => 'Te muestro los primeros pasos';

  @override
  String get tutorialIntroTurn =>
      'Arrastra el punto por el círculo\ny da toda la vuelta.';

  @override
  String get tutorialIntroStart => 'Muéstrame';

  @override
  String get tutorialLeaveTitle => '¿Salir del tutorial?';

  @override
  String get tutorialLeaveStay => 'Continuar';

  @override
  String get tutorialLeaveConfirm => 'Salir';

  @override
  String get alertsOffNote =>
      'Las notificaciones están desactivadas: con la pantalla apagada o en otra app no recibes los avisos del entrenamiento.';

  @override
  String get alertsLateNote =>
      'Los avisos del entrenamiento pueden llegar tarde. Permite «Alarmas y recordatorios».';

  @override
  String get onboardingBody =>
      'Los datos sirven para estimar las calorías y se quedan en tu teléfono.';

  @override
  String get yourGender => 'Tu género';

  @override
  String get yourUnits => '¿Kilos o libras?';

  @override
  String get yourUnitsBody => 'Puedes cambiar de idea en Perfil.';

  @override
  String get yourHeight => 'Tu altura';

  @override
  String slideToChoose(Object button) {
    return 'Arrastra el punto por el círculo. Cuando veas tu opción, pulsa $button.';
  }

  @override
  String turnToChoose(Object button) {
    return 'Arrastra el punto por el círculo y pulsa $button.';
  }

  @override
  String get yourWeight => 'Tu peso';

  @override
  String get yourWeightBody =>
      'Arrastra el punto. Con − y + ajustas los decimales.';

  @override
  String get yourBirthYear => 'Tu año de nacimiento';

  @override
  String get yourBirthYearBody => 'Basta con el año.';

  @override
  String get turnTheRing => 'Gira el círculo';

  @override
  String get turnForDays => 'Arrastra el punto para ver los demás días';

  @override
  String get firstDaysTitle => 'Elige tu primer día de entrenamiento';

  @override
  String get firstDaysBody =>
      'Arrastra el punto a un día y levanta el dedo. Repite si haces esta rutina más días.';

  @override
  String firstDaysNote(Object week) {
    return 'Para los demás días podrás crear otras rutinas en la pantalla $week.';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get firstExercisesTitle => 'Elige los ejercicios';

  @override
  String firstExercisesBody(Object name) {
    return 'Toca los que quieras poner en “$name”.';
  }

  @override
  String get firstRoutineTitle => 'Crea tu primera rutina';

  @override
  String get firstRoutineBody =>
      'Una rutina reúne los ejercicios de un entrenamiento. Ponle un nombre, o deja este.';

  @override
  String get firstRoutineNote => 'Después eliges sus días y sus ejercicios.';

  @override
  String get myRoutine => 'Mi rutina';

  @override
  String get goOn => 'Siguiente';

  @override
  String stepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get name => 'Nombre';

  @override
  String get gender => 'Género';

  @override
  String get birthYear => 'Año de nacimiento';

  @override
  String get birthYearHint => 'Elige el año';

  @override
  String get birthDay => 'Día y mes';

  @override
  String get birthDayHint => 'Opcional';

  @override
  String get addBirthYear => 'Añade tu año de nacimiento';

  @override
  String get addName => 'Añade tu nombre';

  @override
  String get completeYourData => 'Completa tus datos';

  @override
  String get addWeight => 'Añadir el peso';

  @override
  String get addWeightHint => 'Añade tu peso para estimar las calorías.';

  @override
  String get editProfile => 'Tus datos';

  @override
  String get editProfileHint =>
      'El género, el año de nacimiento y la altura sirven, junto con el peso, para estimar las calorías mientras entrenas.';

  @override
  String get units => 'Unidades';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get today => 'Hoy';

  @override
  String changeDay(String day) {
    return 'Cambiar las rutinas del $day';
  }

  @override
  String addToDay(String day) {
    return 'Añadir una rutina al $day';
  }

  @override
  String whatOnDay(String day) {
    return '¿Qué haces el $day?';
  }

  @override
  String get editDayHint => 'Toca + para añadir, − para quitar.';

  @override
  String get finishEditing => 'Listo';

  @override
  String everyWeekday(String day) {
    return 'Cada $day';
  }

  @override
  String get backToToday => 'Volver a hoy';

  @override
  String get fromNextWeek => 'Vale desde la próxima semana.';

  @override
  String get changesUndone => 'Cambios descartados';

  @override
  String addNamed(String name) {
    return 'Añadir $name';
  }

  @override
  String removeNamed(String name) {
    return 'Quitar $name';
  }

  @override
  String get routineDays => 'Días';

  @override
  String get oneWorkout => 'Un solo entrenamiento';

  @override
  String get separateWorkouts => 'Entrenamientos separados';

  @override
  String get minutesWord => 'minutos';

  @override
  String minutesDoneWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos hechos',
      one: 'minuto hecho',
    );
    return '$_temp0';
  }

  @override
  String get nothingPlanned => 'Nada previsto.';

  @override
  String sessionOf(int index, int total) {
    return '$index de $total';
  }

  @override
  String thenSession(String names, String exercises) {
    return 'Después: $names · $exercises';
  }

  @override
  String get thisWeekOnlyTag => 'solo esta semana';

  @override
  String get linkToNext => 'Superserie con el siguiente';

  @override
  String get thisWeekOnly => 'Solo esta semana';

  @override
  String get allDays => 'Todos los días';

  @override
  String get daysKept => 'Esta semana no cambia';

  @override
  String get noRoutines => 'Crea tu primera rutina y elige sus días.';

  @override
  String get warmUpTag => 'calentamiento';

  @override
  String startRoutine(String name) {
    return 'Empezar $name';
  }

  @override
  String get editRoutine => 'Editar rutina';

  @override
  String get deleteRoutine => 'Eliminar rutina';

  @override
  String get deleteRoutineTitle => '¿Eliminar esta rutina?';

  @override
  String deleteRoutineBody(String name) {
    return '«$name» también se quita de los días a los que está asignada.';
  }

  @override
  String get discardTitle => '¿Salir sin guardar?';

  @override
  String get discardBody => 'Perderás los cambios de esta rutina.';

  @override
  String get stay => 'Quedarme';

  @override
  String get leave => 'Salir';

  @override
  String get routineName => 'Nombre de la rutina';

  @override
  String get routineNameHint => 'P. ej. Piernas y core';

  @override
  String get routineOptions => 'Tiempos y opciones';

  @override
  String optionsRests(String sets, String exercises) {
    return 'Descanso $sets entre series, $exercises entre ejercicios';
  }

  @override
  String optionsReady(String time) {
    return 'Preparación $time';
  }

  @override
  String roundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vueltas',
      one: '1 vuelta',
    );
    return '$_temp0';
  }

  @override
  String get optionsWarmUp => 'Calentamiento de todos los días';

  @override
  String get optionsWarmUpGoesOn => 'luego directo al entrenamiento';

  @override
  String whatIsIt(String name) {
    return 'Qué es: $name';
  }

  @override
  String get restBetweenSetsInfo =>
      'La pausa después de cada serie, antes de la siguiente del mismo ejercicio. Si un ejercicio tiene su propio descanso, vale ese.';

  @override
  String get restBetweenExercisesInfo =>
      'La pausa cuando terminas un ejercicio, antes de pasar al siguiente.';

  @override
  String get readyInfo =>
      'La cuenta atrás para colocarte antes de cada ejercicio.';

  @override
  String get roundsInfo =>
      'Cuántas veces repites toda la rutina, del primer ejercicio al último.';

  @override
  String get restBetweenExercises => 'Descanso entre ejercicios';

  @override
  String get readyBeforeEach => 'Preparación';

  @override
  String get readyBeforeEachLong =>
      'Cuenta atrás de preparación antes de cada ejercicio';

  @override
  String get off => 'No';

  @override
  String get warmUpRoutine => 'Usarla como calentamiento de todos los días';

  @override
  String get prependWarmUpHint =>
      'Empieza sola antes del primer entrenamiento del día';

  @override
  String get continueAfterWarmUp => 'Seguir directamente con el entrenamiento';

  @override
  String get continueAfterWarmUpHint =>
      'Al final del calentamiento, sin preguntarte';

  @override
  String get lastWarmUpSet => 'Última serie del calentamiento';

  @override
  String get skipWarmUp => 'Saltar el calentamiento';

  @override
  String skipRoutineTitle(String name) {
    return '¿Saltar «$name»?';
  }

  @override
  String get warmUpDoneTitle => 'Calentamiento terminado';

  @override
  String get warmUpDoneQuestion => '¿Quieres empezar el entrenamiento de hoy?';

  @override
  String get startWorkout => 'Empezar el entrenamiento';

  @override
  String get endAfterWarmUp => 'Guardar el calentamiento y salir';

  @override
  String get alertWarmUpDoneBody =>
      'Abre Stillset para empezar el entrenamiento';

  @override
  String exercisesHeader(int count) {
    return 'Ejercicios · $count';
  }

  @override
  String get dragToReorder => 'arrastra para ordenar';

  @override
  String get swipeToDelete => 'desliza a la izquierda para eliminar';

  @override
  String get addExercise => 'Añadir ejercicio';

  @override
  String get removeExercise => 'Quitar ejercicio';

  @override
  String viewExercise(String name) {
    return 'Ver $name';
  }

  @override
  String get kindRepsShort => 'reps';

  @override
  String get kindTimeShort => 'tiempo';

  @override
  String get addExercises => 'Añadir ejercicios';

  @override
  String get searchExercise => 'Buscar ejercicios';

  @override
  String get clearSearch => 'Borrar la búsqueda';

  @override
  String get filterMuscle => 'Músculo';

  @override
  String get filterEquipment => 'Equipo';

  @override
  String get filterClear => 'Borrar';

  @override
  String get filterType => 'Tipo';

  @override
  String get typeStrength => 'Fuerza';

  @override
  String get typePowerlifting => 'Powerlifting';

  @override
  String get typeOlympicLifting => 'Halterofilia';

  @override
  String get typeStrongman => 'Strongman';

  @override
  String get typeCalisthenics => 'Calistenia';

  @override
  String get typeFunctional => 'Funcional';

  @override
  String get typeYoga => 'Yoga';

  @override
  String get typePilates => 'Pilates';

  @override
  String get typeSelfMassage => 'Automasaje';

  @override
  String get typeWithPartner => 'En pareja';

  @override
  String get typeOptional => 'Tipo (opcional)';

  @override
  String get typeStretching => 'Estiramientos';

  @override
  String get typeCardio => 'Cardio';

  @override
  String get typePlyometrics => 'Pliometría';

  @override
  String get orderCommon => 'Más comunes';

  @override
  String get orderName => 'A-Z';

  @override
  String get orderNameReversed => 'Z-A';

  @override
  String get orderTooltip => 'Ordenar';

  @override
  String exerciseCountOf(int count, int total) {
    return '$count de $total ejercicios';
  }

  @override
  String showNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count ejercicios',
      one: 'Ver 1 ejercicio',
      zero: 'Ningún ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get noExercisesFound => 'Ningún ejercicio con estos filtros.';

  @override
  String get all => 'Todos';

  @override
  String createNamed(String name) {
    return '¿No está? Crea «$name»';
  }

  @override
  String get createHint => 'foto, músculo y equipo';

  @override
  String get yours => 'tuyo';

  @override
  String addNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count ejercicios',
      one: 'Añadir 1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get exerciseNameLabel => 'Nombre';

  @override
  String get newExercise => 'Nuevo ejercicio';

  @override
  String get mainMuscle => 'Músculo principal';

  @override
  String get equipmentOptional => 'Equipo (opcional)';

  @override
  String get equipmentBodyOnly => 'Peso corporal';

  @override
  String get equipmentDumbbell => 'Mancuernas';

  @override
  String get equipmentBarbell => 'Barra';

  @override
  String get equipmentKettlebells => 'Kettlebell';

  @override
  String get equipmentBands => 'Bandas';

  @override
  String get equipmentCable => 'Poleas';

  @override
  String get equipmentMachine => 'Máquina';

  @override
  String get equipmentEzBar => 'Barra EZ';

  @override
  String get equipmentMedicineBall => 'Balón medicinal';

  @override
  String get equipmentExerciseBall => 'Pelota de ejercicio';

  @override
  String get equipmentFoamRoll => 'Foam roller';

  @override
  String get equipmentPullUpBar => 'Barra de dominadas';

  @override
  String get equipmentParallelBars => 'Barras paralelas';

  @override
  String get equipmentPlates => 'Discos';

  @override
  String get equipmentBox => 'Cajón o step';

  @override
  String get equipmentSuspension => 'Correas de suspensión';

  @override
  String get equipmentStretchStrap => 'Correa para estirar';

  @override
  String get equipmentSled => 'Trineo';

  @override
  String get equipmentCones => 'Conos';

  @override
  String get equipmentAbWheel => 'Rueda abdominal';

  @override
  String get equipmentAtlasStone => 'Piedra de Atlas';

  @override
  String get equipmentAtlasTrainer => 'Simulador de piedra de Atlas';

  @override
  String get equipmentThickBar => 'Barra gruesa';

  @override
  String get equipmentBackExtensionBench => 'Banco de hiperextensiones';

  @override
  String get equipmentBackpack => 'Mochila';

  @override
  String get equipmentBalanceBoard => 'Tabla de equilibrio';

  @override
  String get equipmentBattleRope => 'Cuerda de batalla';

  @override
  String get equipmentBench => 'Banco';

  @override
  String get equipmentBicycle => 'Bicicleta';

  @override
  String get equipmentChains => 'Cadenas';

  @override
  String get equipmentChair => 'Silla';

  @override
  String get equipmentCircusBell => 'Mancuerna de circo';

  @override
  String get equipmentClimbingRope => 'Cuerda de trepar';

  @override
  String get equipmentConansWheel => 'Rueda de Conan';

  @override
  String get equipmentDeadliftFrame => 'Marco con asas';

  @override
  String get equipmentDipBelt => 'Cinturón de lastre';

  @override
  String get equipmentFarmersHandles => 'Asas con peso';

  @override
  String get equipmentFlotationBelt => 'Cinturón de flotación';

  @override
  String get equipmentHarness => 'Arnés';

  @override
  String get equipmentHeadHarness => 'Arnés para la cabeza';

  @override
  String get equipmentHeavyBag => 'Saco de boxeo';

  @override
  String get equipmentHurdles => 'Vallas';

  @override
  String get equipmentJumpRope => 'Cuerda de saltar';

  @override
  String get equipmentKeg => 'Barril';

  @override
  String get equipmentKickboard => 'Tabla de natación';

  @override
  String get equipmentLiftingBlock => 'Peso con asa';

  @override
  String get equipmentLog => 'Tronco';

  @override
  String get equipmentMassageStick => 'Palo de masaje';

  @override
  String get equipmentPole => 'Poste';

  @override
  String get equipmentPool => 'Piscina';

  @override
  String get equipmentRings => 'Anillas';

  @override
  String get equipmentRowingBoat => 'Bote de remos';

  @override
  String get equipmentSandbag => 'Saco de arena';

  @override
  String get equipmentSkates => 'Patines';

  @override
  String get equipmentSledgehammer => 'Maza';

  @override
  String get equipmentSlider => 'Deslizador';

  @override
  String get equipmentStick => 'Palo';

  @override
  String get equipmentTire => 'Neumático';

  @override
  String get equipmentTowel => 'Toalla';

  @override
  String get equipmentTrapBar => 'Barra hexagonal';

  @override
  String get equipmentTrekkingPoles => 'Bastones de senderismo';

  @override
  String get equipmentWristRoller => 'Rodillo de muñeca';

  @override
  String get equipmentYoke => 'Yugo';

  @override
  String get equipmentTagHint => 'Busca o escribe el equipo';

  @override
  String removeTag(String name) {
    return 'Quitar $name';
  }

  @override
  String addTag(String name) {
    return 'Añadir «$name»';
  }

  @override
  String get edit => 'Editar';

  @override
  String get swipeOwnHint =>
      'Desliza a la derecha para editar, a la izquierda para eliminar';

  @override
  String get editExercise => 'Editar ejercicio';

  @override
  String get deleteExercise => 'Eliminar ejercicio';

  @override
  String get deleteExerciseTitle => '¿Eliminar el ejercicio?';

  @override
  String deleteExerciseBody(String name) {
    return '«$name» sale de la lista, con su foto. Tu historial se queda.';
  }

  @override
  String deleteExerciseInRoutines(String names) {
    return 'Se queda en las rutinas que lo usan: $names. Quítalo ahí si ya no lo quieres.';
  }

  @override
  String get photoOptional => 'Foto (opcional)';

  @override
  String get photoTake => 'Hacer foto';

  @override
  String get photoChoose => 'Galería';

  @override
  String get photoRemove => 'Quitar foto';

  @override
  String get photoFailed => 'No se ha podido abrir la foto';

  @override
  String photoOf(String name) {
    return 'Foto de $name';
  }

  @override
  String get yourExercises => 'Tuyos';

  @override
  String get createExercise => 'Crear ejercicio';

  @override
  String get configureExercise => 'Configurar ejercicio';

  @override
  String get reps => 'Repeticiones';

  @override
  String get timed => 'Tiempo';

  @override
  String get duration => 'Duración';

  @override
  String get incline => 'Inclinación';

  @override
  String repsOfSet(int n) {
    return 'Repeticiones, serie $n';
  }

  @override
  String durationOfSet(int n) {
    return 'Duración, serie $n';
  }

  @override
  String weightOfSet(int n) {
    return 'Peso, serie $n';
  }

  @override
  String inclineOfSet(int n) {
    return 'Inclinación, serie $n';
  }

  @override
  String get swipeToRemoveSet =>
      'Desliza una serie a la izquierda para quitarla';

  @override
  String get exerciseMenu => 'Opciones del ejercicio';

  @override
  String addSetDetail(int from, int to) {
    return 'De $from a $to, igual que la última';
  }

  @override
  String get addSet => 'Añadir serie';

  @override
  String get restBetweenSets => 'Descanso entre series';

  @override
  String restBetweenSetsShort(String time) {
    return 'descanso $time';
  }

  @override
  String get sectionData => 'Datos';

  @override
  String get importTitle => 'Importar tus datos';

  @override
  String get importTileHint => 'De Stillset o de otra app';

  @override
  String get importIntro =>
      'Trae aquí tu historial y tus rutinas: lo que ya tienes se queda y se añade lo que falta.';

  @override
  String get importFormats =>
      'Vale un archivo de Stillset, un archivo OpenSet de cualquier app, una copia de GymMane, el archivo exportado por Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts o Alpha Progression, el CSV de openGym, o cualquier CSV con fecha, ejercicio, repeticiones y peso.\n\nSi la otra app te deja compartir el archivo, elige Stillset: se abre directamente aquí.';

  @override
  String get chooseFile => 'Elegir archivo';

  @override
  String get importReading => 'Leyendo el archivo…';

  @override
  String importFrom(String app) {
    return 'Datos de $app';
  }

  @override
  String importWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos',
      one: '1 entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String importRange(String from, String to) {
    return 'del $from al $to';
  }

  @override
  String importNewExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios nuevos entre los tuyos',
      one: '1 ejercicio nuevo entre los tuyos',
    );
    return '$_temp0';
  }

  @override
  String importRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String importWeekdays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de la semana asignados',
      one: '1 día de la semana asignado',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos ya están aquí y se omitirán',
      one: '1 entrenamiento ya está aquí y se omitirá',
    );
    return '$_temp0';
  }

  @override
  String get importNothing => 'No hay nada nuevo que importar en este archivo.';

  @override
  String importWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesos corporales',
      one: '1 peso corporal',
    );
    return '$_temp0';
  }

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios no tienen sitio en Stillset y los salto',
      one: '1 ejercicio no tiene sitio en Stillset y lo salto',
    );
    return '$_temp0';
  }

  @override
  String importConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cosas son distintas de las que tienes aquí',
      one: '1 cosa es distinta de la que tienes aquí',
    );
    return '$_temp0';
  }

  @override
  String get importProposal =>
      'Ya he marcado una opción: cámbiala donde quieras.';

  @override
  String get importKeep => 'Dejar igual';

  @override
  String get importTake => 'Del archivo';

  @override
  String get importAll => 'Para todas';

  @override
  String importHere(String what) {
    return 'Aquí: $what';
  }

  @override
  String importInFile(String what) {
    return 'En el archivo: $what';
  }

  @override
  String get importDetails => 'Cambian los detalles';

  @override
  String get importProfile => 'Tus datos y los ajustes';

  @override
  String get importButton => 'Importar';

  @override
  String get importDone => 'Importación terminada';

  @override
  String get importError =>
      'No puedo leer este archivo. Comprueba que sea de uno de los formatos de arriba.';

  @override
  String get chooseAnother => 'Elegir otro archivo';

  @override
  String get sameAsRoutine => 'Como la rutina';

  @override
  String useRoutineRest(String time) {
    return 'Usar el de la rutina ($time)';
  }

  @override
  String get notes => 'Notas';

  @override
  String get notesHint => 'P. ej. peso en los talones, espalda recta';

  @override
  String get removeFromRoutine => 'Quitar de la rutina';

  @override
  String get imageComing => 'Imagen disponible pronto';

  @override
  String get yourNotes => 'Tus notas';

  @override
  String get howTo => 'Cómo se hace';

  @override
  String get musclesTitle => 'Músculos';

  @override
  String musclesMain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Principales',
      one: 'Principal',
    );
    return '$_temp0';
  }

  @override
  String musclesSecondary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Secundarios',
      one: 'Secundario',
    );
    return '$_temp0';
  }

  @override
  String get bodyFront => 'Delante';

  @override
  String get bodyBack => 'Detrás';

  @override
  String get addNote => 'Añadir una nota';

  @override
  String get endWorkoutTitle => '¿Terminar el entrenamiento?';

  @override
  String endWorkoutBody(String done, int total, String time) {
    return '$done de $total ejercicios hechos · $time';
  }

  @override
  String get saveAndEnd => 'Guardar y terminar';

  @override
  String get continueWorkout => 'Continuar';

  @override
  String get discardSession => 'Salir sin guardar';

  @override
  String exerciseOf(int index, int total) {
    return 'Ejercicio $index de $total';
  }

  @override
  String nextOf(int index, int total) {
    return 'Siguiente: $index de $total';
  }

  @override
  String setOf(int index, int total) {
    return 'Serie $index / $total';
  }

  @override
  String setOfLong(int index, int total) {
    return 'Serie $index de $total';
  }

  @override
  String get paused => 'En pausa';

  @override
  String get ready => 'Prepárate';

  @override
  String get work => 'Trabajo';

  @override
  String get timeLeft => 'tiempo que queda';

  @override
  String get rest => 'Descanso';

  @override
  String lastTime(String sets, String amount) {
    return 'Última vez: $sets × $amount';
  }

  @override
  String lastTimeWeight(String sets, String amount, String weight) {
    return 'Última vez: $sets × $amount con $weight';
  }

  @override
  String get fewerReps => 'Menos repeticiones';

  @override
  String get moreReps => 'Más repeticiones';

  @override
  String target(String reps) {
    return 'objetivo $reps';
  }

  @override
  String ofTime(String time) {
    return 'de $time';
  }

  @override
  String get lessWeight => 'Menos peso';

  @override
  String get moreWeight => 'Más peso';

  @override
  String get lessIncline => 'Menos inclinación';

  @override
  String get moreIncline => 'Más inclinación';

  @override
  String get tapToResume => 'Toca ▶ para seguir';

  @override
  String get startsByItself => 'Empieza solo';

  @override
  String get notifyWhenRestEnds =>
      'Te avisaremos con una notificación cuando termine';

  @override
  String firstRepSet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Haz $n repeticiones y toca la marca de verificación',
      one: 'Haz 1 repetición y toca la marca de verificación',
    );
    return '$_temp0';
  }

  @override
  String get lastSet => 'Última serie';

  @override
  String thenSet(int n) {
    return 'Después: serie $n';
  }

  @override
  String thenExercise(String name) {
    return 'Después: $name';
  }

  @override
  String automatically(String text) {
    return '$text · automático';
  }

  @override
  String get endSession => 'Terminar entrenamiento';

  @override
  String get resume => 'Seguir';

  @override
  String get pause => 'Pausa';

  @override
  String get back => 'Atrás';

  @override
  String get skip => 'Saltar';

  @override
  String get summaryTitle => '¡Hecho!';

  @override
  String get statTime => 'tiempo';

  @override
  String get statExercises => 'ejercicios';

  @override
  String get statSets => 'series';

  @override
  String get nothingSaved =>
      'Ninguna serie completada: el entrenamiento no se ha guardado.';

  @override
  String exercisesDone(String done, int total) {
    return 'Ejercicios hechos: $done de $total';
  }

  @override
  String get restChannel => 'Avisos del entrenamiento';

  @override
  String get restChannelDescription =>
      'Te avisa cuando empieza una serie o un descanso, también en otra app';

  @override
  String get restOverTitle => 'Fin del descanso';

  @override
  String restOverBody(String next) {
    return 'Ahora: $next';
  }

  @override
  String nextSetOf(String name, int n) {
    return '$name · serie $n';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get exerciseDrawings => 'Dibujos de los ejercicios';

  @override
  String get color => 'Color';

  @override
  String get colorHint =>
      'El borde es el color del ejercicio, el centro el del descanso.';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorViolet => 'Violeta';

  @override
  String get colorBlue => 'Azul';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'El del teléfono';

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
      other: '$count semanas seguidas',
      one: '1 semana seguida',
    );
    return '$_temp0';
  }

  @override
  String weekOf(String range) {
    return 'Semana $range';
  }

  @override
  String ofPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'de $count previstos',
      one: 'de 1 previsto',
    );
    return '$_temp0';
  }

  @override
  String workoutsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'entrenos',
      one: 'entreno',
    );
    return '$_temp0';
  }

  @override
  String get weekRecap => 'Resumen de la semana';

  @override
  String get allWorkouts => 'Todos los entrenos';

  @override
  String get statVolume => 'volumen';

  @override
  String sessionLine(String duration, String exercises) {
    return '$duration · $exercises';
  }

  @override
  String get noSessions =>
      'Aún no hay entrenamientos. El primero aparecerá aquí.';

  @override
  String get recapHeader => 'Lunes · resumen';

  @override
  String recapTitle(String range) {
    return 'Tu semana,\n$range';
  }

  @override
  String get workoutsDone => 'entrenamientos hechos';

  @override
  String get totalTime => 'tiempo total';

  @override
  String volumeChange(String change) {
    return 'volumen, $change';
  }

  @override
  String get weeksInARow => 'semanas seguidas';

  @override
  String improvements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mejoras',
      one: 'Mejora',
    );
    return '$_temp0';
  }

  @override
  String improvementText(String name, String best, String previous) {
    return '$name: $best (antes $previous)';
  }

  @override
  String repCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeticiones',
      one: '1 repetición',
    );
    return '$_temp0';
  }

  @override
  String get progressTitle => 'Progreso';

  @override
  String get progressHint => 'Gráficos por semana y por ejercicio';

  @override
  String get seeNewWeek => 'Ver la nueva semana';

  @override
  String get deleteWorkout => 'Eliminar entrenamiento';

  @override
  String get deleteWorkoutTitle => '¿Eliminar este entrenamiento?';

  @override
  String get deleteWorkoutBody =>
      'Se borra del historial y de las estadísticas.';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String get ongoingChannel => 'Entrenamiento en curso';

  @override
  String get ongoingChannelDescription =>
      'Muestra el ejercicio y el tiempo mientras usas otra app';

  @override
  String ongoingThen(String next) {
    return 'Después: $next';
  }

  @override
  String get resumeTitle => 'Entrenamiento interrumpido';

  @override
  String resumeBody(String title) {
    return '$title seguía en marcha cuando se cerró la app. ¿Sigues donde lo dejaste?';
  }

  @override
  String get resumeContinue => 'Seguir';

  @override
  String get resumeSaved => 'Entrenamiento guardado';

  @override
  String get sectionWorkout => 'Entrenamiento';

  @override
  String get prefSound => 'Sonidos';

  @override
  String get prefSoundHint =>
      'Pitidos en los últimos 3 segundos y al acabar el tiempo';

  @override
  String get prefVibration => 'Vibración';

  @override
  String get prefVibrationHint => 'Cuando empieza una serie o un descanso';

  @override
  String get prefStartDelay => 'Cuenta atrás';

  @override
  String get prefStartDelayHint => 'Antes del primer ejercicio';

  @override
  String get prefStartDelayInfo =>
      'La cuenta atrás después de pulsar «Empezar», antes del primer ejercicio. Vale para todas las rutinas.';

  @override
  String get prefKeepScreenOn => 'Pantalla siempre encendida';

  @override
  String get prefKeepScreenOnHint => 'Durante el entrenamiento';

  @override
  String get duplicateRoutine => 'Duplicar rutina';

  @override
  String copyName(String name) {
    return '$name (copia)';
  }

  @override
  String get routineDuplicated => 'Rutina duplicada';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String get healthConnectHint =>
      'Envía cada entrenamiento terminado a tus apps de salud';

  @override
  String healthConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conectado: $count entrenamientos enviados',
      one: 'Conectado: 1 entrenamiento enviado',
      zero: 'Conectado a Health Connect',
    );
    return '$_temp0';
  }

  @override
  String get healthInstallTitle => 'Hace falta Health Connect';

  @override
  String get healthInstallBody =>
      'Instala o actualiza Health Connect desde Play Store y vuelve a intentarlo.';

  @override
  String get healthInstall => 'Abrir Play Store';

  @override
  String get healthUnavailable =>
      'Health Connect no está disponible en este teléfono.';

  @override
  String get healthDenied =>
      'Sin permiso no se pueden enviar los entrenamientos.';

  @override
  String get sectionInfo => 'Información';

  @override
  String get privacyTitle => 'Política de privacidad';

  @override
  String get privacyTileHint => 'Qué hace Stillset con tus datos';

  @override
  String get noticesTitle => 'Advertencias';

  @override
  String get noticesTileHint => 'Entrenar con seguridad y responsabilidad';

  @override
  String get noticesLine =>
      'Los dibujos y los textos son indicaciones generales. Consulta los ejercicios con un entrenador personal.';

  @override
  String get noticesTrainTitle => 'Antes de entrenar';

  @override
  String get noticesTrainBody =>
      'Los dibujos y los textos de Stillset son indicaciones generales: no sustituyen a un entrenador personal ni a un médico. Consulta siempre con un entrenador personal cómo hacer un ejercicio. En caso de lesión, problema de salud o embarazo, pregunta antes a tu médico. Si sientes dolor, para.';

  @override
  String get noticesLiabilityTitle => 'Responsabilidad';

  @override
  String get noticesLiabilityBody =>
      'Los ejercicios, los pesos y la intensidad los eliges tú. En la medida en que lo permita la ley, el autor de Stillset no es responsable de lesiones u otros daños derivados de haber seguido los dibujos o los textos.';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsTileHint => 'Datos, fuentes y licencias de código abierto';

  @override
  String get privacyUpdated => 'Actualizada el 26 de diciembre de 2026';

  @override
  String get privacyShortTitle => 'En resumen';

  @override
  String get privacyShortBody =>
      'Stillset funciona sin cuenta y sin internet. Tus datos se quedan en tu teléfono: no los recogemos, no los vendemos y no los compartimos con nadie.';

  @override
  String get privacyDeviceTitle => 'Lo que se queda en tu teléfono';

  @override
  String get privacyDeviceBody =>
      'Tu perfil (nombre, sexo, año o fecha de nacimiento, altura, peso, unidades), las rutinas, el plan semanal, los ejercicios que has creado con sus fotos y el historial de entrenamientos. Se guardan en el espacio privado de la app y no se incluyen en la copia de seguridad automática de Android. Si pasas a un teléfono nuevo con la transferencia directa de Android, llegan allí sin pasar por nosotros.';

  @override
  String get privacyHealthTitle => 'Health Connect';

  @override
  String get privacyHealthBody =>
      'Solo si lo activas en Perfil, Stillset escribe en Health Connect cada entrenamiento terminado: el tipo (entrenamiento de fuerza), el nombre de la rutina y la hora de inicio y de fin. Stillset no lee ningún dato de Health Connect. Los datos no se usan para publicidad ni se comparten con nadie. Puedes dejar de enviarlos en Perfil cuando quieras y quitar el permiso en los ajustes de Health Connect.';

  @override
  String get privacyBackupTitle => 'Copias que exportas';

  @override
  String get privacyBackupBody =>
      'La app no hace copias por sí sola. Cuando exportas tus datos, el archivo va donde tú elijas y contiene todo lo indicado arriba. No está cifrado: quien pueda abrirlo puede leerlo.';

  @override
  String get privacyImportTitle => 'Importar de otras apps';

  @override
  String get privacyImportBody =>
      'El archivo que elijas se lee solo en tu teléfono y no se envía a ningún sitio.';

  @override
  String get privacyNotificationsTitle => 'Notificaciones';

  @override
  String get privacyNotificationsBody =>
      'Las notificaciones de fin de descanso y la que se muestra durante el entrenamiento las crea el propio teléfono y no pasan por ningún servidor.';

  @override
  String get privacyNoTrackingTitle => 'Sin publicidad ni rastreo';

  @override
  String get privacyNoTrackingBody =>
      'La app no contiene publicidad, analíticas ni rastreo, y no se conecta a internet.';

  @override
  String get privacyDeleteTitle => 'Borrar tus datos';

  @override
  String get privacyDeleteBody =>
      'Puedes eliminar cualquier entrenamiento desde Historial. Si desinstalas la app, o borras sus datos en los ajustes de Android, se borra todo lo que hay en el teléfono. Los archivos que has exportado se quedan donde los guardaste hasta que los borres.';

  @override
  String get privacyContactTitle => 'Contacto';

  @override
  String get privacyContactBody =>
      'Para cualquier pregunta, escribe a la dirección que aparece en la página de Stillset en Play Store.';

  @override
  String get creditsExercisesTitle => 'Ejercicios';

  @override
  String get creditsExercisesBody =>
      'Los nombres de los ejercicios, los músculos y el equipo vienen de free-exercise-db, de yuhonas, en dominio público (Unlicense). Los nombres traducidos son de Stillset.';

  @override
  String get creditsFormatTitle => 'Formato de datos';

  @override
  String get creditsFormatBody =>
      'El formato de los entrenamientos se basa en OpenSet, de Diby (licencia MIT).';

  @override
  String get creditsFontsTitle => 'Fuentes';

  @override
  String get creditsFontsBody =>
      'Inter (The Inter Project Authors) y Space Grotesk (The Space Grotesk Project Authors), con la SIL Open Font License 1.1.';

  @override
  String get creditsAppTitle => 'Stillset';

  @override
  String get creditsAppBody =>
      'Stillset es de código abierto, con licencia Apache 2.0.';

  @override
  String get creditsDrawings =>
      'Los dibujos de los ejercicios son © Alberto Colella, todos los derechos reservados.';

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get importNoRoutinesGymMane =>
      'Este archivo solo contiene el historial. Para traer también las rutinas, usa la copia de GymMane: Settings → Export backup (ZIP).';

  @override
  String get caloriesEstimated => 'Calorías estimadas';

  @override
  String get alertWorkBody => 'Te toca';

  @override
  String get alertFinishedTitle => 'Entrenamiento terminado';

  @override
  String get alertFinishedBody => 'Abre Stillset para guardarlo';

  @override
  String get notNow => 'Ahora no';

  @override
  String personalBest(String value) {
    return 'Récord: $value';
  }

  @override
  String get exportTitle => 'Exportar tus datos';

  @override
  String get exportHint => 'Rutinas, semana e historial en un archivo';

  @override
  String get exportDone => 'Datos exportados';

  @override
  String get exportFailed => 'No se ha podido guardar el archivo';

  @override
  String get backupReminderTitle => 'Pon tus datos a salvo';

  @override
  String get backupReminderBody =>
      'La copia de seguridad de Android no incluye Stillset. Exporta tus datos de vez en cuando para no perderlos si se te rompe el teléfono.';

  @override
  String get backupReminderPro => 'Con Pro, las copias son automáticas.';

  @override
  String get backupReminderAction => 'Exportar';

  @override
  String get later => 'Más tarde';

  @override
  String get muscleAbdominals => 'Abdominales';

  @override
  String get muscleAbductors => 'Abductores';

  @override
  String get muscleAdductors => 'Aductores';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleCalves => 'Gemelos';

  @override
  String get muscleChest => 'Pecho';

  @override
  String get muscleForearms => 'Antebrazos';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleHamstrings => 'Isquiotibiales';

  @override
  String get muscleLats => 'Dorsales';

  @override
  String get muscleLowerBack => 'Lumbares';

  @override
  String get muscleMiddleBack => 'Espalda media';

  @override
  String get muscleNeck => 'Cuello';

  @override
  String get muscleQuadriceps => 'Cuádriceps';

  @override
  String get muscleShoulders => 'Hombros';

  @override
  String get muscleTraps => 'Trapecios';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleUpperChest => 'Pecho superior';

  @override
  String get muscleMiddleChest => 'Pecho medio';

  @override
  String get muscleLowerChest => 'Pecho inferior';

  @override
  String get muscleFrontDelts => 'Deltoides anterior';

  @override
  String get muscleSideDelts => 'Deltoides lateral';

  @override
  String get muscleRearDelts => 'Deltoides posterior';

  @override
  String get muscleObliques => 'Oblicuos';

  @override
  String get hintQuadriceps => 'delante del muslo';

  @override
  String get hintHamstrings => 'detrás del muslo';

  @override
  String get hintGlutes => 'nalgas';

  @override
  String get hintCalves => 'debajo de la rodilla';

  @override
  String get hintAdductors => 'interior del muslo';

  @override
  String get hintAbductors => 'exterior de la cadera';

  @override
  String get hintLats => 'lados de la espalda';

  @override
  String get hintMiddleBack => 'entre los omóplatos';

  @override
  String get hintTraps => 'entre cuello y hombros';

  @override
  String get hintLowerBack => 'abajo en la espalda';

  @override
  String get hintUpperChest => 'hacia las clavículas';

  @override
  String get hintMiddleChest => 'en el centro';

  @override
  String get hintLowerChest => 'hacia las costillas';

  @override
  String get hintFrontDelts => 'delante del hombro';

  @override
  String get hintSideDelts => 'a un lado del hombro';

  @override
  String get hintRearDelts => 'detrás del hombro';

  @override
  String get hintBiceps => 'delante del brazo';

  @override
  String get hintTriceps => 'detrás del brazo';

  @override
  String get hintForearms => 'del codo a la muñeca';

  @override
  String get hintAbdominals => 'delante del vientre';

  @override
  String get hintObliques => 'lados del vientre';

  @override
  String muscleGroupWhole(String group) {
    return '$group: todo el grupo. Si quieres, solo:';
  }

  @override
  String muscleGroupOnly(String group) {
    return '$group: solo';
  }

  @override
  String get groupLegs => 'Piernas';

  @override
  String get groupCore => 'Core';

  @override
  String get groupChest => 'Pecho';

  @override
  String get groupBack => 'Espalda';

  @override
  String get groupShoulders => 'Hombros';

  @override
  String get groupArms => 'Brazos';

  @override
  String get lockScreen => 'Bloquear la pantalla';

  @override
  String get holdToUnlock => 'Mantén pulsado para desbloquear';

  @override
  String get proIntro =>
      'Una sola compra, para siempre. El resto de la app sigue siendo gratis y completo.';

  @override
  String get proThanks =>
      '¡Gracias! Pro está activo en tu cuenta y te acompaña en todos tus teléfonos.';

  @override
  String get proAutoBackupTitle => 'Copia automática';

  @override
  String get proAutoBackupHint =>
      'Una copia después de cada entrenamiento, en la carpeta que elijas o en tu Google Drive.';

  @override
  String get proEncryptedTitle => 'Copias cifradas';

  @override
  String get proEncryptedHint => 'Si quieres, solo se abren con tu clave.';

  @override
  String get proStatsTitle => 'Estadísticas avanzadas';

  @override
  String get proStatsHint => 'Gráficos de progreso por ejercicio y por semana.';

  @override
  String get proWeightTitle => 'Peso en el tiempo';

  @override
  String get proWeightHint =>
      'Registra tu peso y mira cómo cambia con el tiempo.';

  @override
  String get proColorsTitle => 'Más colores';

  @override
  String get proColorsHint =>
      'Otros dos colores para la app, además de azul y rosa.';

  @override
  String get proFreeNote =>
      'Rutinas, entrenamientos, historial, importación y exportación manual siguen siendo gratis.';

  @override
  String proBuy(String price) {
    return 'Desbloquear Pro · $price';
  }

  @override
  String get proBuyNoPrice => 'Desbloquear Pro';

  @override
  String get proOnce => 'Un solo pago, sin suscripción';

  @override
  String get proRestore => '¿Ya tienes Pro? Comprobar de nuevo';

  @override
  String get proActive => 'Pro activo';

  @override
  String get proPrivacyShortBody =>
      'Stillset funciona sin cuenta y sin internet. Tus datos se quedan en tu teléfono: no los recogemos, no los vendemos y no los compartimos con nadie. Con Stillset Pro puedes elegir guardar copias en una carpeta o en tu Google Drive.';

  @override
  String get proPrivacyDeviceBody =>
      'Tu perfil (nombre, sexo, año o fecha de nacimiento, altura, peso, unidades), las rutinas, el plan semanal, los ejercicios que has creado con sus fotos, el historial de entrenamientos y el de tu peso. Se guardan en el espacio privado de la app y no se incluyen en la copia de seguridad automática de Android. Si pasas a un teléfono nuevo con la transferencia directa de Android, llegan allí sin pasar por nosotros.';

  @override
  String get proPrivacyBackupTitle => 'Copia de seguridad automática';

  @override
  String get proPrivacyBackupBody =>
      'Solo con Stillset Pro, y solo si la activas, la app guarda copias de los datos indicados arriba donde tú elijas, y las lee cuando pides restaurarlas. Nosotros no tenemos acceso a las copias.\n\nEn una carpeta: Stillset solo ve la que elijas. Quien pueda abrirla puede leer las copias que no estén cifradas, incluidas las apps que la sincronizan en otro sitio.\n\nEn Google Drive: las copias van directamente de tu teléfono a Google y se quedan en una carpeta oculta que las demás apps no ven. Google da a la app la dirección de correo de la cuenta que elijas, que se queda en tu teléfono para mostrarte cuál se está usando. Stillset no puede ver los demás archivos de tu Drive.\n\nPuedes cifrar las copias con una clave creada en tu teléfono, que guardas como archivo: sin la clave nadie puede leerlas, ni Google ni nosotros. Sin cifrado, en Drive Google las protege como el resto de tus archivos. Si la copia de seguridad de Android está activada y cifrada de extremo a extremo, puede llevar la clave a un teléfono nuevo; tus datos no pasan por ahí.\n\nPuedes desconectar la carpeta o la cuenta cuando quieras.';

  @override
  String get proPrivacyNoTrackingBody =>
      'La app no contiene publicidad, analíticas ni rastreo. Se conecta a internet solo para la compra de Stillset Pro, gestionada por Play Store, y para la copia en Google Drive, si la conectas.';

  @override
  String get proPrivacyDeleteBody =>
      'Puedes eliminar cualquier entrenamiento desde Historial. Si desinstalas la app, o borras sus datos en los ajustes de Android, se borra todo lo que hay en el teléfono. Las copias en una carpeta se quedan ahí hasta que las borres. Las de Google Drive se pueden borrar desde la pantalla de copias de la app o desde los ajustes de Google Drive.';

  @override
  String get proTileHint => 'Copia automática y estadísticas';

  @override
  String get contactTitle => 'Escríbeme';

  @override
  String get contactHint => 'Abre tu app de correo';

  @override
  String get contactProYes => 'Pro: sí, sin número de pedido';

  @override
  String get contactProNo => 'Pro: no';

  @override
  String contactProOrder(String id) {
    return 'Pro: pedido $id';
  }

  @override
  String contactNoMailApp(String address) {
    return 'No hay ninguna app de correo. Escribe a $address';
  }

  @override
  String appVersion(String version, String build) {
    return 'Versión $version ($build)';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String get exerciseRemoved => 'Ejercicio quitado';

  @override
  String get undo => 'Deshacer';

  @override
  String get testProOn => 'Pro de prueba activado (solo versiones de prueba)';

  @override
  String get testProOff => 'Pro de prueba desactivado';

  @override
  String get reminderRemindAt => 'Recordármelo a las';

  @override
  String get reminderHint => 'Solo si aún no has entrenado';

  @override
  String get reminderTitle => 'Hora de entrenar';

  @override
  String get reminderChannel => 'Recordatorio de entrenamiento';

  @override
  String get reminderChannelDescription =>
      'Una notificación a la hora elegida los días con rutina';

  @override
  String get reminderChangeTime => 'Cambiar hora';

  @override
  String supersetOf(int index, int total) {
    return 'Superserie · $index de $total';
  }

  @override
  String roundOf(int index, int total) {
    return 'Vuelta $index de $total';
  }

  @override
  String roundN(int index) {
    return 'Vuelta $index';
  }

  @override
  String thenNoRest(String name) {
    return 'Después: $name · sin descanso';
  }

  @override
  String get rounds => 'Vueltas';

  @override
  String get superset => 'Superserie';

  @override
  String get supersetHint => 'sin descanso entre los ejercicios';

  @override
  String get linkToNextHint => 'Se alternan, una serie cada uno, sin descanso';

  @override
  String updateRoutineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Actualizar las rutinas?',
      one: '¿Actualizar la rutina?',
    );
    return '$_temp0';
  }

  @override
  String get updateRoutineHint => 'Toca para actualizar.';

  @override
  String get updateRoutine => 'Actualizar la rutina';

  @override
  String get routineUpdated => 'Rutina actualizada';

  @override
  String get routineChangeUndone => 'Cambio deshecho';

  @override
  String changedSets(int count, String sets) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'series $sets',
      one: 'serie $sets',
    );
    return '$_temp0';
  }

  @override
  String get anotherRoundShort => 'Otra vuelta';

  @override
  String get tryIt => 'Probar';

  @override
  String newRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos récords',
      one: 'Nuevo récord',
    );
    return '$_temp0';
  }

  @override
  String andMore(int count) {
    return 'y $count más';
  }

  @override
  String get setTypeNormal => 'Normal';

  @override
  String get setTypeWarmUp => 'Calentamiento';

  @override
  String get setTypeFailure => 'Al fallo';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypeNormalHint => 'Cuenta en los récords y en el historial';

  @override
  String get setTypeWarmUpHint => 'No cuenta en los récords ni en las series';

  @override
  String get setTypeFailureHint =>
      'Hasta que no puedas completar otra repetición';

  @override
  String get setTypeDropHint =>
      'Justo después de la anterior, con menos peso y sin descanso';

  @override
  String get setTypeWarmUpShort => 'C';

  @override
  String get setTypeFailureShort => 'F';

  @override
  String get setTypeDropShort => 'D';

  @override
  String get tapSetNumberHint => 'Toca el número para cambiar el tipo de serie';

  @override
  String get tapNumbersHint =>
      'Toca un número para escribirlo, o el de la serie para cambiar su tipo';

  @override
  String setN(int n) {
    return 'Serie $n';
  }

  @override
  String setTypeOfSet(int n) {
    return 'Tipo de la serie $n';
  }

  @override
  String get ok => 'OK';

  @override
  String get date => 'Fecha';

  @override
  String lastNDays(int n) {
    return 'últimos $n días';
  }

  @override
  String get bodyWeight => 'Peso corporal';

  @override
  String weightChange(String change, int days) {
    return '$change en $days días';
  }

  @override
  String get logWeight => 'Registrar peso';

  @override
  String get updateWeight => 'Actualizar peso';

  @override
  String get updateWeightHint =>
      'Sirve para estimar las calorías mientras entrenas.';

  @override
  String get weightWithPro => 'Con Pro ves cómo cambia con el tiempo';

  @override
  String get logWeightHint =>
      'Registra tu peso para ver cómo cambia con el tiempo.';

  @override
  String todayDate(String date) {
    return 'Hoy, $date';
  }

  @override
  String lastWeighIn(String unit, String weight, String date) {
    return '$unit · última vez $weight el $date';
  }

  @override
  String tapToType(String unit) {
    return '$unit · toca el número para escribirlo';
  }

  @override
  String get phoneVibrationOff =>
      'La vibración está desactivada en los ajustes del teléfono, así que ninguna app puede vibrar. Activa «Usar vibración y respuesta táctil».';

  @override
  String get openPhoneSettings => 'Abrir ajustes';

  @override
  String get minimizeWorkout => 'Volver a la app, el entrenamiento sigue';

  @override
  String nextUp(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get swapExercise => 'Cambiar por una alternativa';

  @override
  String get onlyToday => 'Solo por hoy';

  @override
  String onlyTodayInsteadOf(String name) {
    return 'Solo por hoy, en lugar de $name';
  }

  @override
  String get insteadOf => 'En lugar de';

  @override
  String get alternativesHint =>
      'Las series y el descanso no cambian. El peso hay que elegirlo de nuevo.';

  @override
  String get noAlternatives =>
      'No hay alternativas parecidas. Puedes buscar entre todos los ejercicios.';

  @override
  String get searchAllExercises => 'Buscar entre todos los ejercicios';

  @override
  String get backToRoutineExercise => 'Volver al de la rutina';

  @override
  String get alternatives => 'Alternativas';

  @override
  String get replaceWithAlternative => 'Sustituir por una alternativa';

  @override
  String get chooseExercise => 'Elige un ejercicio';

  @override
  String get chooseThisExercise => 'Elegir este ejercicio';

  @override
  String get legLeft => 'Pierna izquierda';

  @override
  String get legRight => 'Pierna derecha';

  @override
  String get armLeft => 'Brazo izquierdo';

  @override
  String get armRight => 'Brazo derecho';

  @override
  String get bodyLeft => 'Lado izquierdo';

  @override
  String get bodyRight => 'Lado derecho';

  @override
  String get legLeftShort => 'Izquierda';

  @override
  String get legRightShort => 'Derecha';

  @override
  String get sideLeftShort => 'Izquierdo';

  @override
  String get sideRightShort => 'Derecho';

  @override
  String get nowLeft => 'Ahora izquierda';

  @override
  String get nowRight => 'Ahora derecha';

  @override
  String thenSide(String side) {
    return 'Después: $side';
  }

  @override
  String perSide(String amount) {
    return '$amount por lado';
  }

  @override
  String inTotal(String amount) {
    return '$amount en total';
  }

  @override
  String get startFromLeft => 'Empieza por la izquierda';

  @override
  String get startFromRight => 'Empieza por la derecha';

  @override
  String get repsPerSide => 'Rep. por lado';

  @override
  String get durationPerSide => 'Tiempo por lado';

  @override
  String get prefStartSide => 'Empezar por';

  @override
  String get prefStartSideHint => 'En los ejercicios de un lado cada vez';

  @override
  String get prefTrainedSides => 'Lados que entrenar';

  @override
  String get prefTrainedSidesHint => 'Piernas y brazos';

  @override
  String get allSides => 'Todos';

  @override
  String get trainedSidesBody =>
      'En los ejercicios de un lado cada vez, la app te guía solo en los que elijas.';

  @override
  String get trainedSidesNote =>
      'Tus rutinas no cambian: si vuelves a \"Ambas\", todo queda como estaba.';

  @override
  String get bothLimbs => 'Ambas';

  @override
  String get bothArms => 'Ambos';

  @override
  String get bothSides => 'Ambos';

  @override
  String get rightAndLeft => 'Derecha e izquierda';

  @override
  String get sideModeOne => 'Un lado cada vez';

  @override
  String sideModeOneHint(String amount) {
    return '$amount de un lado y luego $amount del otro.';
  }

  @override
  String get sideModeAlternating => 'Alternados';

  @override
  String sideModeAlternatingHint(String amount) {
    return 'Cambias en cada repetición, $amount en total.';
  }

  @override
  String get sideModeTogether => 'No dividir';

  @override
  String get sideModeTogetherHint =>
      'La app no distingue los lados: los cuentas tú.';

  @override
  String get sidesToDo => 'Lados que hacer';

  @override
  String get asInProfile => 'Como en el Perfil';

  @override
  String askSidesTitle(String name) {
    return '$name se hace un lado cada vez';
  }

  @override
  String askSidesBody(String sets) {
    return '¿Quieres que la app te guíe primero en un lado y luego en el otro? Pasa a ser $sets.';
  }

  @override
  String get askSidesNo => 'Dejar así';

  @override
  String get askSidesYes => 'Sí, dividir';

  @override
  String get oneSideToday => 'Hacer un solo lado';

  @override
  String get bothSidesToday => 'Hacer los dos lados';

  @override
  String onlySide(String side) {
    return 'solo $side';
  }

  @override
  String get verbPush => 'Empuja';

  @override
  String get verbPull => 'Tira';

  @override
  String get verbLift => 'Levanta';

  @override
  String get verbSqueeze => 'Aprieta';

  @override
  String get verbTwist => 'Gira';

  @override
  String get verbHold => 'Aguanta';

  @override
  String get verbJump => 'Salta';

  @override
  String get verbRun => 'Corre';

  @override
  String get verbWalk => 'Camina';

  @override
  String get verbPedal => 'Pedalea';

  @override
  String get verbRow => 'Rema';

  @override
  String get verbClimb => 'Sube';

  @override
  String get verbSwim => 'A nadar';

  @override
  String get verbToss => 'Lanza';

  @override
  String get verbBreathe => 'Respira';

  @override
  String get verbGo => 'Vamos';

  @override
  String get pauseStart => 'Pausar los entrenamientos';

  @override
  String get pauseOtherWay => '¿No puedes mantener pulsado?';

  @override
  String get pauseConfirm => '¿Hacer una pausa?';

  @override
  String get pausedNow => 'En pausa';

  @override
  String get pausedTag => 'en pausa';

  @override
  String pickUp(String routine, String day) {
    return '¿Retomas $routine del $day?';
  }

  @override
  String pickedUp(String routine, String day) {
    return 'Hoy haces $routine del $day';
  }

  @override
  String todayInsteadOf(String name) {
    return 'Hoy, en lugar de $name';
  }

  @override
  String get pauseEnd => 'Quitar la pausa';

  @override
  String get pauseEndConfirm => '¿Quitar la pausa?';

  @override
  String get pausedNote => 'Sin recordatorios hasta que quites la pausa.';

  @override
  String get holdHint => 'mantén pulsado';
}
