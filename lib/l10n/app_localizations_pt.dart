// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Excluir';

  @override
  String get close => 'Fechar';

  @override
  String get done => 'Feito';

  @override
  String get start => 'Começar';

  @override
  String get more => 'Mais';

  @override
  String get less => 'Menos';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get restDay => 'Descanso';

  @override
  String get newRoutine => 'Nova rotina';

  @override
  String get male => 'Homem';

  @override
  String get female => 'Mulher';

  @override
  String get nonBinary => 'Não binário / prefiro não dizer';

  @override
  String get unitsMetric => 'kg · cm';

  @override
  String get unitsImperial => 'lb · in';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '1 exercício',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return 'cerca de $minutes min';
  }

  @override
  String setsSummary(String sets, String amount) {
    return '$sets × $amount';
  }

  @override
  String get tabWeek => 'Semana';

  @override
  String get tabRoutines => 'Rotinas';

  @override
  String get tabExercises => 'Exercícios';

  @override
  String get tabHistory => 'Histórico';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get alertsIntroTitle => 'Eu aviso quando for sua vez';

  @override
  String get alertsIntroBody =>
      'Com uma notificação, mesmo com a tela apagada ou em outro app.';

  @override
  String get alertsIntroAllow => 'Ativar';

  @override
  String get alertsIntroExact =>
      'Para avisar na hora certa, o Android também pede a permissão “Alarmes e lembretes”.';

  @override
  String get tutorialIntroTitle => 'Vou mostrar os primeiros passos';

  @override
  String get tutorialIntroTurn =>
      'Arraste o ponto pelo círculo\ne dê a volta completa.';

  @override
  String get tutorialIntroStart => 'Mostrar';

  @override
  String get tutorialLeaveTitle => 'Sair do tutorial?';

  @override
  String get tutorialLeaveStay => 'Continuar';

  @override
  String get tutorialLeaveConfirm => 'Sair';

  @override
  String get alertsOffNote =>
      'As notificações estão desativadas: com a tela apagada ou em outro app, você não recebe os avisos do treino.';

  @override
  String get alertsLateNote =>
      'Os avisos do treino podem chegar atrasados. Permita “Alarmes e lembretes”.';

  @override
  String get onboardingBody =>
      'Os dados servem para estimar as calorias e ficam no seu celular.';

  @override
  String get yourGender => 'Seu gênero';

  @override
  String get yourUnits => 'Quilos ou libras?';

  @override
  String get yourUnitsBody => 'Você pode mudar de ideia em Perfil.';

  @override
  String get yourHeight => 'Sua altura';

  @override
  String slideToChoose(Object button) {
    return 'Arraste o ponto pelo círculo. Quando vir a sua opção, toque em $button.';
  }

  @override
  String turnToChoose(Object button) {
    return 'Arraste o ponto pelo círculo e toque em $button.';
  }

  @override
  String get yourWeight => 'Seu peso';

  @override
  String get yourWeightBody =>
      'Arraste o ponto. Com − e + você ajusta os decimais.';

  @override
  String get yourBirthYear => 'Seu ano de nascimento';

  @override
  String get yourBirthYearBody => 'Basta o ano.';

  @override
  String get turnTheRing => 'Gire o círculo';

  @override
  String get turnForDays => 'Arraste o ponto para ver os outros dias';

  @override
  String get firstDaysTitle => 'Escolha seu primeiro dia de treino';

  @override
  String get firstDaysBody =>
      'Arraste o ponto até um dia e levante o dedo. Repita para mais dias.';

  @override
  String firstDaysNote(Object week) {
    return 'Para os outros dias você poderá criar outras rotinas na tela $week.';
  }

  @override
  String daysWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String get firstExercisesTitle => 'Escolha os exercícios';

  @override
  String firstExercisesBody(Object name) {
    return 'Toque nos que quer colocar em “$name”.';
  }

  @override
  String get firstRoutineTitle => 'Crie sua primeira rotina';

  @override
  String get firstRoutineBody =>
      'Uma rotina reúne os exercícios de um treino. Dê um nome a ela, ou deixe este.';

  @override
  String get firstRoutineNote =>
      'Depois você escolhe os dias e os exercícios dela.';

  @override
  String get myRoutine => 'Minha rotina';

  @override
  String get goOn => 'Avançar';

  @override
  String stepOf(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get name => 'Nome';

  @override
  String get gender => 'Gênero';

  @override
  String get birthYear => 'Ano de nascimento';

  @override
  String get birthYearHint => 'Escolha o ano';

  @override
  String get birthDay => 'Dia e mês';

  @override
  String get birthDayHint => 'Opcional';

  @override
  String get addBirthYear => 'Adicione seu ano de nascimento';

  @override
  String get addName => 'Adicione seu nome';

  @override
  String get completeYourData => 'Complete seus dados';

  @override
  String get addWeight => 'Adicionar o peso';

  @override
  String get addWeightHint => 'Adicione seu peso para estimar as calorias.';

  @override
  String get editProfile => 'Seus dados';

  @override
  String get editProfileHint =>
      'Gênero, ano de nascimento e altura servem, junto com o peso, para estimar as calorias enquanto você treina.';

  @override
  String get units => 'Unidades';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get today => 'Hoje';

  @override
  String changeDay(String day) {
    return 'Mudar as rotinas de $day';
  }

  @override
  String addToDay(String day) {
    return 'Adicionar uma rotina: $day';
  }

  @override
  String whatOnDay(String day) {
    return 'Rotinas de $day';
  }

  @override
  String get editDayHint => 'Toque em + para adicionar, − para tirar.';

  @override
  String get finishEditing => 'Pronto';

  @override
  String everyWeekday(String day) {
    return 'Cada $day';
  }

  @override
  String get backToToday => 'Voltar para hoje';

  @override
  String get fromNextWeek => 'Vale a partir da próxima semana.';

  @override
  String get changesUndone => 'Alterações descartadas';

  @override
  String addNamed(String name) {
    return 'Adicionar $name';
  }

  @override
  String removeNamed(String name) {
    return 'Tirar $name';
  }

  @override
  String get routineDays => 'Dias';

  @override
  String get oneWorkout => 'Um só treino';

  @override
  String get separateWorkouts => 'Treinos separados';

  @override
  String get minutesWord => 'minutos';

  @override
  String minutesDoneWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos feitos',
      one: 'minuto feito',
    );
    return '$_temp0';
  }

  @override
  String get nothingPlanned => 'Nada planejado.';

  @override
  String sessionOf(int index, int total) {
    return '$index de $total';
  }

  @override
  String thenSession(String names, String exercises) {
    return 'Depois: $names · $exercises';
  }

  @override
  String get thisWeekOnlyTag => 'só esta semana';

  @override
  String get linkToNext => 'Supersérie com o próximo';

  @override
  String get thisWeekOnly => 'Só esta semana';

  @override
  String get allDays => 'Todos os dias';

  @override
  String get daysKept => 'Nesta semana não muda';

  @override
  String get noRoutines => 'Crie a primeira rotina e escolha os dias dela.';

  @override
  String get warmUpTag => 'aquecimento';

  @override
  String startRoutine(String name) {
    return 'Começar $name';
  }

  @override
  String get editRoutine => 'Editar rotina';

  @override
  String get deleteRoutine => 'Excluir rotina';

  @override
  String get deleteRoutineTitle => 'Excluir esta rotina?';

  @override
  String deleteRoutineBody(String name) {
    return '“$name” também sai dos dias em que está definida.';
  }

  @override
  String get discardTitle => 'Sair sem salvar?';

  @override
  String get discardBody => 'As mudanças nesta rotina serão perdidas.';

  @override
  String get stay => 'Ficar';

  @override
  String get leave => 'Sair';

  @override
  String get routineName => 'Nome da rotina';

  @override
  String get routineNameHint => 'Ex.: Pernas e core';

  @override
  String get routineOptions => 'Tempos e opções';

  @override
  String optionsRests(String sets, String exercises) {
    return 'Descanso $sets entre séries, $exercises entre exercícios';
  }

  @override
  String optionsReady(String time) {
    return 'Preparação $time';
  }

  @override
  String roundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voltas',
      one: '1 volta',
    );
    return '$_temp0';
  }

  @override
  String get optionsWarmUp => 'Aquecimento de todos os dias';

  @override
  String get optionsWarmUpGoesOn => 'depois direto para o treino';

  @override
  String whatIsIt(String name) {
    return 'O que é: $name';
  }

  @override
  String get restBetweenSetsInfo =>
      'A pausa depois de cada série, antes da próxima do mesmo exercício. Se um exercício tem descanso próprio, vale esse.';

  @override
  String get restBetweenExercisesInfo =>
      'A pausa quando você termina um exercício, antes de passar ao próximo.';

  @override
  String get readyInfo =>
      'A contagem para se posicionar antes de cada exercício.';

  @override
  String get roundsInfo =>
      'Quantas vezes você repete a rotina inteira, do primeiro ao último exercício.';

  @override
  String get restBetweenExercises => 'Descanso entre exercícios';

  @override
  String get readyBeforeEach => 'Preparação';

  @override
  String get readyBeforeEachLong =>
      'Contagem de preparação antes de cada exercício';

  @override
  String get off => 'Não';

  @override
  String get warmUpRoutine => 'Usar como aquecimento de todos os dias';

  @override
  String get prependWarmUpHint =>
      'Começa sozinha antes do primeiro treino do dia';

  @override
  String get continueAfterWarmUp => 'Seguir direto para o treino';

  @override
  String get continueAfterWarmUpHint => 'No fim do aquecimento, sem perguntar';

  @override
  String get lastWarmUpSet => 'Última série do aquecimento';

  @override
  String get skipWarmUp => 'Pular o aquecimento';

  @override
  String skipRoutineTitle(String name) {
    return 'Pular “$name”?';
  }

  @override
  String get warmUpDoneTitle => 'Aquecimento concluído';

  @override
  String get warmUpDoneQuestion => 'Quer começar o treino de hoje?';

  @override
  String get startWorkout => 'Começar o treino';

  @override
  String get endAfterWarmUp => 'Salvar o aquecimento e sair';

  @override
  String get alertWarmUpDoneBody => 'Abra o Stillset para começar o treino';

  @override
  String exercisesHeader(int count) {
    return 'Exercícios · $count';
  }

  @override
  String get dragToReorder => 'arraste para reordenar';

  @override
  String get swipeToDelete => 'deslize para a esquerda para excluir';

  @override
  String get addExercise => 'Adicionar exercício';

  @override
  String get removeExercise => 'Remover exercício';

  @override
  String viewExercise(String name) {
    return 'Ver $name';
  }

  @override
  String get kindRepsShort => 'reps';

  @override
  String get kindTimeShort => 'tempo';

  @override
  String get addExercises => 'Adicionar exercícios';

  @override
  String get searchExercise => 'Buscar exercícios';

  @override
  String get clearSearch => 'Limpar a busca';

  @override
  String get filterMuscle => 'Músculo';

  @override
  String get filterEquipment => 'Equipamento';

  @override
  String get filterClear => 'Limpar';

  @override
  String get filterType => 'Tipo';

  @override
  String get typeStrength => 'Força';

  @override
  String get typePowerlifting => 'Powerlifting';

  @override
  String get typeOlympicLifting => 'LPO';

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
  String get typeSelfMassage => 'Automassagem';

  @override
  String get typeWithPartner => 'Em dupla';

  @override
  String get typeOptional => 'Tipo (opcional)';

  @override
  String get typeStretching => 'Alongamento';

  @override
  String get typeCardio => 'Cardio';

  @override
  String get typePlyometrics => 'Pliometria';

  @override
  String get orderCommon => 'Mais comuns';

  @override
  String get orderName => 'A-Z';

  @override
  String get orderNameReversed => 'Z-A';

  @override
  String get orderTooltip => 'Ordenar';

  @override
  String exerciseCountOf(int count, int total) {
    return '$count de $total exercícios';
  }

  @override
  String showNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count exercícios',
      one: 'Ver 1 exercício',
      zero: 'Nenhum exercício',
    );
    return '$_temp0';
  }

  @override
  String get noExercisesFound => 'Nenhum exercício com estes filtros.';

  @override
  String get all => 'Todos';

  @override
  String createNamed(String name) {
    return 'Não está aqui? Crie “$name”';
  }

  @override
  String get createHint => 'foto, músculo e equipamento';

  @override
  String get yours => 'seu';

  @override
  String addNExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count exercícios',
      one: 'Adicionar 1 exercício',
    );
    return '$_temp0';
  }

  @override
  String get exerciseNameLabel => 'Nome';

  @override
  String get newExercise => 'Novo exercício';

  @override
  String get mainMuscle => 'Músculo principal';

  @override
  String get equipmentOptional => 'Equipamento (opcional)';

  @override
  String get equipmentBodyOnly => 'Peso do corpo';

  @override
  String get equipmentDumbbell => 'Halteres';

  @override
  String get equipmentBarbell => 'Barra';

  @override
  String get equipmentKettlebells => 'Kettlebell';

  @override
  String get equipmentBands => 'Elásticos';

  @override
  String get equipmentCable => 'Cabos';

  @override
  String get equipmentMachine => 'Máquina';

  @override
  String get equipmentEzBar => 'Barra W';

  @override
  String get equipmentMedicineBall => 'Medicine ball';

  @override
  String get equipmentExerciseBall => 'Bola de exercício';

  @override
  String get equipmentFoamRoll => 'Rolo de espuma';

  @override
  String get equipmentPullUpBar => 'Barra fixa';

  @override
  String get equipmentParallelBars => 'Barras paralelas';

  @override
  String get equipmentPlates => 'Anilhas';

  @override
  String get equipmentBox => 'Caixa ou step';

  @override
  String get equipmentSuspension => 'Fitas de suspensão';

  @override
  String get equipmentStretchStrap => 'Faixa de alongamento';

  @override
  String get equipmentSled => 'Trenó';

  @override
  String get equipmentCones => 'Cones';

  @override
  String get equipmentAbWheel => 'Roda abdominal';

  @override
  String get equipmentAtlasStone => 'Pedra de Atlas';

  @override
  String get equipmentAtlasTrainer => 'Simulador de pedra de Atlas';

  @override
  String get equipmentThickBar => 'Barra grossa';

  @override
  String get equipmentBackExtensionBench => 'Banco de hiperextensão';

  @override
  String get equipmentBackpack => 'Mochila';

  @override
  String get equipmentBalanceBoard => 'Prancha de equilíbrio';

  @override
  String get equipmentBattleRope => 'Corda naval';

  @override
  String get equipmentBench => 'Banco';

  @override
  String get equipmentBicycle => 'Bicicleta';

  @override
  String get equipmentChains => 'Correntes';

  @override
  String get equipmentChair => 'Cadeira';

  @override
  String get equipmentCircusBell => 'Halter de circo';

  @override
  String get equipmentClimbingRope => 'Corda de escalada';

  @override
  String get equipmentConansWheel => 'Roda de Conan';

  @override
  String get equipmentDeadliftFrame => 'Estrutura com alças';

  @override
  String get equipmentDipBelt => 'Cinto de lastro';

  @override
  String get equipmentFarmersHandles => 'Alças com peso';

  @override
  String get equipmentFlotationBelt => 'Cinto flutuador';

  @override
  String get equipmentHarness => 'Arnês';

  @override
  String get equipmentHeadHarness => 'Arnês para a cabeça';

  @override
  String get equipmentHeavyBag => 'Saco de pancada';

  @override
  String get equipmentHurdles => 'Barreiras';

  @override
  String get equipmentJumpRope => 'Corda de pular';

  @override
  String get equipmentKeg => 'Barril';

  @override
  String get equipmentKickboard => 'Prancha de natação';

  @override
  String get equipmentLiftingBlock => 'Peso com alça';

  @override
  String get equipmentLog => 'Tora';

  @override
  String get equipmentMassageStick => 'Bastão de massagem';

  @override
  String get equipmentPole => 'Poste';

  @override
  String get equipmentPool => 'Piscina';

  @override
  String get equipmentRings => 'Argolas';

  @override
  String get equipmentRowingBoat => 'Barco a remo';

  @override
  String get equipmentSandbag => 'Saco de areia';

  @override
  String get equipmentSkates => 'Patins';

  @override
  String get equipmentSledgehammer => 'Marreta';

  @override
  String get equipmentSlider => 'Deslizador';

  @override
  String get equipmentStick => 'Bastão';

  @override
  String get equipmentTire => 'Pneu';

  @override
  String get equipmentTowel => 'Toalha';

  @override
  String get equipmentTrapBar => 'Barra hexagonal';

  @override
  String get equipmentTrekkingPoles => 'Bastões de caminhada';

  @override
  String get equipmentWristRoller => 'Rolo de punho';

  @override
  String get equipmentYoke => 'Yoke';

  @override
  String get equipmentTagHint => 'Busque ou digite o equipamento';

  @override
  String removeTag(String name) {
    return 'Remover $name';
  }

  @override
  String addTag(String name) {
    return 'Adicionar “$name”';
  }

  @override
  String get edit => 'Editar';

  @override
  String get swipeOwnHint =>
      'Deslize para a direita para editar, para a esquerda para excluir';

  @override
  String get editExercise => 'Editar exercício';

  @override
  String get deleteExercise => 'Excluir exercício';

  @override
  String get deleteExerciseTitle => 'Excluir o exercício?';

  @override
  String deleteExerciseBody(String name) {
    return '“$name” sai da lista, com a foto. Seu histórico fica.';
  }

  @override
  String deleteExerciseInRoutines(String names) {
    return 'Ele fica nas rotinas que o usam: $names. Remova por lá se não quiser mais.';
  }

  @override
  String get photoOptional => 'Foto (opcional)';

  @override
  String get photoTake => 'Tirar foto';

  @override
  String get photoChoose => 'Galeria';

  @override
  String get photoRemove => 'Remover foto';

  @override
  String get photoFailed => 'Não foi possível abrir a foto';

  @override
  String photoOf(String name) {
    return 'Foto de $name';
  }

  @override
  String get yourExercises => 'Seus';

  @override
  String get createExercise => 'Criar exercício';

  @override
  String get configureExercise => 'Configurar exercício';

  @override
  String get reps => 'Repetições';

  @override
  String get timed => 'Tempo';

  @override
  String get duration => 'Duração';

  @override
  String get incline => 'Inclinação';

  @override
  String repsOfSet(int n) {
    return 'Repetições, série $n';
  }

  @override
  String durationOfSet(int n) {
    return 'Duração, série $n';
  }

  @override
  String weightOfSet(int n) {
    return 'Peso, série $n';
  }

  @override
  String inclineOfSet(int n) {
    return 'Inclinação, série $n';
  }

  @override
  String get swipeToRemoveSet =>
      'Deslize uma série para a esquerda para remover';

  @override
  String get exerciseMenu => 'Opções do exercício';

  @override
  String addSetDetail(int from, int to) {
    return 'De $from para $to, igual à última';
  }

  @override
  String get addSet => 'Adicionar série';

  @override
  String get restBetweenSets => 'Descanso entre séries';

  @override
  String restBetweenSetsShort(String time) {
    return 'descanso $time';
  }

  @override
  String get sectionData => 'Dados';

  @override
  String get importTitle => 'Importar seus dados';

  @override
  String get importTileHint => 'Do Stillset ou de outro app';

  @override
  String get importIntro =>
      'Traga seu histórico e suas rotinas: o que você já tem fica, e o que falta é adicionado.';

  @override
  String get importFormats =>
      'Vale um arquivo do Stillset, um arquivo OpenSet de qualquer app, um backup do GymMane, o arquivo exportado por Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts ou Alpha Progression, o CSV do openGym, ou qualquer CSV com data, exercício, repetições e peso.\n\nSe o outro app deixa compartilhar o arquivo, escolha o Stillset: ele abre direto aqui.';

  @override
  String get chooseFile => 'Escolher arquivo';

  @override
  String get importReading => 'Lendo o arquivo…';

  @override
  String importFrom(String app) {
    return 'Dados do $app';
  }

  @override
  String importWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '1 treino',
    );
    return '$_temp0';
  }

  @override
  String importRange(String from, String to) {
    return 'de $from a $to';
  }

  @override
  String importNewExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios novos entre os seus',
      one: '1 exercício novo entre os seus',
    );
    return '$_temp0';
  }

  @override
  String importRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '1 rotina',
    );
    return '$_temp0';
  }

  @override
  String importWeekdays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias da semana definidos',
      one: '1 dia da semana definido',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos já estão aqui e serão ignorados',
      one: '1 treino já está aqui e será ignorado',
    );
    return '$_temp0';
  }

  @override
  String get importNothing => 'Nada novo para importar neste arquivo.';

  @override
  String importWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesos corporais',
      one: '1 peso corporal',
    );
    return '$_temp0';
  }

  @override
  String importUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios não têm lugar no Stillset e vou pular',
      one: '1 exercício não tem lugar no Stillset e vou pular',
    );
    return '$_temp0';
  }

  @override
  String importConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coisas são diferentes das que você tem aqui',
      one: '1 coisa é diferente da que você tem aqui',
    );
    return '$_temp0';
  }

  @override
  String get importProposal => 'Já marquei uma opção: mude onde quiser.';

  @override
  String get importKeep => 'Deixar como está';

  @override
  String get importTake => 'Do arquivo';

  @override
  String get importAll => 'Para todas';

  @override
  String importHere(String what) {
    return 'Aqui: $what';
  }

  @override
  String importInFile(String what) {
    return 'No arquivo: $what';
  }

  @override
  String get importDetails => 'Mudam os detalhes';

  @override
  String get importProfile => 'Seus dados e as configurações';

  @override
  String get importButton => 'Importar';

  @override
  String get importDone => 'Importação concluída';

  @override
  String get importError =>
      'Não consigo ler este arquivo. Veja se ele está em um dos formatos acima.';

  @override
  String get chooseAnother => 'Escolher outro arquivo';

  @override
  String get sameAsRoutine => 'Igual à rotina';

  @override
  String useRoutineRest(String time) {
    return 'Usar o da rotina ($time)';
  }

  @override
  String get notes => 'Notas';

  @override
  String get notesHint => 'Ex.: peso nos calcanhares, costas retas';

  @override
  String get removeFromRoutine => 'Remover da rotina';

  @override
  String get imageComing => 'Imagem em breve';

  @override
  String get yourNotes => 'Suas notas';

  @override
  String get howTo => 'Como fazer';

  @override
  String get musclesTitle => 'Músculos';

  @override
  String musclesMain(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Principais',
      one: 'Principal',
    );
    return '$_temp0';
  }

  @override
  String musclesSecondary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Secundários',
      one: 'Secundário',
    );
    return '$_temp0';
  }

  @override
  String get bodyFront => 'Frente';

  @override
  String get bodyBack => 'Costas';

  @override
  String get addNote => 'Adicionar uma nota';

  @override
  String get endWorkoutTitle => 'Terminar o treino?';

  @override
  String endWorkoutBody(String done, int total, String time) {
    return '$done de $total exercícios feitos · $time';
  }

  @override
  String get saveAndEnd => 'Salvar e terminar';

  @override
  String get continueWorkout => 'Continuar';

  @override
  String get discardSession => 'Sair sem salvar';

  @override
  String exerciseOf(int index, int total) {
    return 'Exercício $index de $total';
  }

  @override
  String nextOf(int index, int total) {
    return 'Próximo: $index de $total';
  }

  @override
  String setOf(int index, int total) {
    return 'Série $index / $total';
  }

  @override
  String setOfLong(int index, int total) {
    return 'Série $index de $total';
  }

  @override
  String get paused => 'Em pausa';

  @override
  String get ready => 'Prepare-se';

  @override
  String get work => 'Trabalho';

  @override
  String get timeLeft => 'tempo que falta';

  @override
  String get rest => 'Descanso';

  @override
  String lastTime(String sets, String amount) {
    return 'Última vez: $sets × $amount';
  }

  @override
  String lastTimeWeight(String sets, String amount, String weight) {
    return 'Última vez: $sets × $amount com $weight';
  }

  @override
  String get fewerReps => 'Menos repetições';

  @override
  String get moreReps => 'Mais repetições';

  @override
  String target(String reps) {
    return 'meta $reps';
  }

  @override
  String ofTime(String time) {
    return 'de $time';
  }

  @override
  String get lessWeight => 'Menos peso';

  @override
  String get moreWeight => 'Mais peso';

  @override
  String get lessIncline => 'Menos inclinação';

  @override
  String get moreIncline => 'Mais inclinação';

  @override
  String get tapToResume => 'Toque em ▶ para continuar';

  @override
  String get startsByItself => 'Começa sozinho';

  @override
  String get notifyWhenRestEnds =>
      'Você recebe uma notificação quando terminar';

  @override
  String firstRepSet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faça $n repetições e toque no sinal de visto',
      one: 'Faça 1 repetição e toque no sinal de visto',
    );
    return '$_temp0';
  }

  @override
  String get lastSet => 'Última série';

  @override
  String thenSet(int n) {
    return 'Depois: série $n';
  }

  @override
  String thenExercise(String name) {
    return 'Depois: $name';
  }

  @override
  String automatically(String text) {
    return '$text · automático';
  }

  @override
  String get endSession => 'Terminar treino';

  @override
  String get resume => 'Continuar';

  @override
  String get pause => 'Pausar';

  @override
  String get back => 'Voltar';

  @override
  String get skip => 'Pular';

  @override
  String get summaryTitle => 'Feito!';

  @override
  String get statTime => 'tempo';

  @override
  String get statExercises => 'exercícios';

  @override
  String get statSets => 'séries';

  @override
  String get nothingSaved => 'Nenhuma série concluída: o treino não foi salvo.';

  @override
  String exercisesDone(String done, int total) {
    return 'Exercícios feitos: $done de $total';
  }

  @override
  String get restChannel => 'Avisos do treino';

  @override
  String get restChannelDescription =>
      'Avisa quando começa uma série ou um descanso, mesmo em outro app';

  @override
  String get restOverTitle => 'Fim do descanso';

  @override
  String restOverBody(String next) {
    return 'Agora: $next';
  }

  @override
  String nextSetOf(String name, int n) {
    return '$name · série $n';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get exerciseDrawings => 'Desenhos dos exercícios';

  @override
  String get color => 'Cor';

  @override
  String get colorHint =>
      'A borda é a cor do exercício, o centro é a do descanso.';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorOrange => 'Laranja';

  @override
  String get colorViolet => 'Roxo';

  @override
  String get colorBlue => 'Azul';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'O mesmo do celular';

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
      other: 'treinos',
      one: 'treino',
    );
    return '$_temp0';
  }

  @override
  String get weekRecap => 'Resumo da semana';

  @override
  String get allWorkouts => 'Todos os treinos';

  @override
  String get statVolume => 'volume';

  @override
  String sessionLine(String duration, String exercises) {
    return '$duration · $exercises';
  }

  @override
  String get noSessions => 'Nenhum treino ainda. O primeiro vai aparecer aqui.';

  @override
  String get recapHeader => 'Segunda · resumo';

  @override
  String recapTitle(String range) {
    return 'Sua semana,\n$range';
  }

  @override
  String get workoutsDone => 'treinos feitos';

  @override
  String get totalTime => 'tempo total';

  @override
  String volumeChange(String change) {
    return 'volume, $change';
  }

  @override
  String get weeksInARow => 'semanas seguidas';

  @override
  String improvements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Melhoras',
      one: 'Melhora',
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
      other: '$count repetições',
      one: '1 repetição',
    );
    return '$_temp0';
  }

  @override
  String get progressTitle => 'Progresso';

  @override
  String get progressHint => 'Gráficos por semana e por exercício';

  @override
  String get seeNewWeek => 'Ver a nova semana';

  @override
  String get deleteWorkout => 'Excluir treino';

  @override
  String get deleteWorkoutTitle => 'Excluir este treino?';

  @override
  String get deleteWorkoutBody => 'Ele sai do histórico e das estatísticas.';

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
  String get ongoingChannel => 'Treino em andamento';

  @override
  String get ongoingChannelDescription =>
      'Mostra o exercício e o tempo enquanto você usa outro app';

  @override
  String ongoingThen(String next) {
    return 'Depois: $next';
  }

  @override
  String get resumeTitle => 'Treino interrompido';

  @override
  String resumeBody(String title) {
    return '$title ainda estava em andamento quando o app fechou. Continuar de onde parou?';
  }

  @override
  String get resumeContinue => 'Continuar';

  @override
  String get resumeSaved => 'Treino salvo';

  @override
  String get sectionWorkout => 'Treino';

  @override
  String get prefSound => 'Sons';

  @override
  String get prefSoundHint => 'Bipes nos últimos 3 segundos e no fim do tempo';

  @override
  String get prefVibration => 'Vibração';

  @override
  String get prefVibrationHint => 'Quando começa uma série ou um descanso';

  @override
  String get prefStartDelay => 'Contagem regressiva';

  @override
  String get prefStartDelayHint => 'Antes do primeiro exercício';

  @override
  String get prefStartDelayInfo =>
      'A contagem depois que você toca em \"Começar\", antes do primeiro exercício. Vale para todas as rotinas.';

  @override
  String get prefKeepScreenOn => 'Manter a tela ligada';

  @override
  String get prefKeepScreenOnHint => 'Durante o treino';

  @override
  String get duplicateRoutine => 'Duplicar rotina';

  @override
  String copyName(String name) {
    return '$name (cópia)';
  }

  @override
  String get routineDuplicated => 'Rotina duplicada';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String get healthConnectHint =>
      'Envia cada treino concluído para seus apps de saúde';

  @override
  String healthConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conectado: $count treinos enviados',
      one: 'Conectado: 1 treino enviado',
      zero: 'Conectado ao Health Connect',
    );
    return '$_temp0';
  }

  @override
  String get healthInstallTitle => 'É preciso ter o Health Connect';

  @override
  String get healthInstallBody =>
      'Instale ou atualize o Health Connect na Play Store e tente de novo.';

  @override
  String get healthInstall => 'Abrir a Play Store';

  @override
  String get healthUnavailable =>
      'O Health Connect não está disponível neste celular.';

  @override
  String get healthDenied => 'Sem permissão, não dá para enviar os treinos.';

  @override
  String get sectionInfo => 'Sobre';

  @override
  String get privacyTitle => 'Política de privacidade';

  @override
  String get privacyTileHint => 'O que o Stillset faz com seus dados';

  @override
  String get noticesTitle => 'Avisos';

  @override
  String get noticesTileHint => 'Treinar com segurança e responsabilidade';

  @override
  String get noticesLine =>
      'Desenhos e textos são orientações gerais. Confira os exercícios com um personal trainer.';

  @override
  String get noticesTrainTitle => 'Antes de treinar';

  @override
  String get noticesTrainBody =>
      'Os desenhos e textos do Stillset são orientações gerais: não substituem um personal trainer nem um médico. Confira sempre com um personal trainer como fazer um exercício. Em caso de lesão, problema de saúde ou gravidez, fale antes com seu médico. Se sentir dor, pare.';

  @override
  String get noticesLiabilityTitle => 'Responsabilidade';

  @override
  String get noticesLiabilityBody =>
      'É você quem escolhe os exercícios, os pesos e a intensidade. Nos limites permitidos pela lei, o autor do Stillset não é responsável por lesões ou outros danos decorrentes de seguir os desenhos ou textos.';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsTileHint => 'Dados, fontes e licenças de código aberto';

  @override
  String get privacyUpdated => 'Atualizada em 26 de dezembro de 2026';

  @override
  String get privacyShortTitle => 'Em resumo';

  @override
  String get privacyShortBody =>
      'O Stillset funciona sem conta e sem internet. Seus dados ficam no seu celular: não coletamos, não vendemos e não compartilhamos com ninguém.';

  @override
  String get privacyDeviceTitle => 'O que fica no seu celular';

  @override
  String get privacyDeviceBody =>
      'Seu perfil (nome, sexo, ano ou data de nascimento, altura, peso, unidades), as rotinas, o plano semanal, os exercícios que você criou com as fotos deles e o histórico de treinos. Eles ficam no espaço privado do app e não entram no backup automático do Android. Se você passar para um celular novo com a transferência direta do Android, eles chegam lá sem passar por nós.';

  @override
  String get privacyHealthTitle => 'Health Connect';

  @override
  String get privacyHealthBody =>
      'Só se você ativar no Perfil, o Stillset grava cada treino concluído no Health Connect: o tipo (treino de força), o nome da rotina e a hora de início e de fim. O Stillset não lê nenhum dado do Health Connect. Os dados não são usados para publicidade nem compartilhados com ninguém. Você pode parar o envio no Perfil quando quiser e remover a permissão nos ajustes do Health Connect.';

  @override
  String get privacyBackupTitle => 'Cópias que você exporta';

  @override
  String get privacyBackupBody =>
      'O app não faz cópias sozinho. Quando você exporta seus dados, o arquivo vai para onde você escolher e contém tudo o que está listado acima. Ele não é criptografado: quem puder abri-lo pode ler.';

  @override
  String get privacyImportTitle => 'Importar de outros apps';

  @override
  String get privacyImportBody =>
      'O arquivo que você escolher é lido só no seu celular e não é enviado a lugar nenhum.';

  @override
  String get privacyNotificationsTitle => 'Notificações';

  @override
  String get privacyNotificationsBody =>
      'As notificações de fim de descanso e a que aparece durante o treino são criadas pelo próprio celular e não passam por nenhum servidor.';

  @override
  String get privacyNoTrackingTitle => 'Sem anúncios nem rastreamento';

  @override
  String get privacyNoTrackingBody =>
      'O app não tem anúncios, análises nem rastreamento, e não se conecta à internet.';

  @override
  String get privacyDeleteTitle => 'Apagar seus dados';

  @override
  String get privacyDeleteBody =>
      'Qualquer treino pode ser excluído no Histórico. Desinstalar o app, ou limpar os dados dele nos ajustes do Android, apaga tudo o que está no celular. Os arquivos que você exportou ficam onde você os salvou até você apagá-los.';

  @override
  String get privacyContactTitle => 'Contato';

  @override
  String get privacyContactBody =>
      'Para qualquer dúvida, escreva para o endereço que aparece na página do Stillset na Play Store.';

  @override
  String get creditsExercisesTitle => 'Exercícios';

  @override
  String get creditsExercisesBody =>
      'Os nomes dos exercícios, os músculos e o equipamento vêm do free-exercise-db, de yuhonas, em domínio público (Unlicense). Os nomes traduzidos são do Stillset.';

  @override
  String get creditsFormatTitle => 'Formato dos dados';

  @override
  String get creditsFormatBody =>
      'O formato dos treinos se baseia no OpenSet, da Diby (licença MIT).';

  @override
  String get creditsFontsTitle => 'Fontes';

  @override
  String get creditsFontsBody =>
      'Inter (The Inter Project Authors) e Space Grotesk (The Space Grotesk Project Authors), sob a SIL Open Font License 1.1.';

  @override
  String get creditsAppTitle => 'Stillset';

  @override
  String get creditsAppBody =>
      'O Stillset é de código aberto, sob a licença Apache 2.0.';

  @override
  String get creditsDrawings =>
      'Os desenhos dos exercícios são © Alberto Colella, todos os direitos reservados.';

  @override
  String get openSourceLicenses => 'Licenças de código aberto';

  @override
  String get importNoRoutinesGymMane =>
      'Este arquivo tem só o histórico. Para trazer também as rotinas, use o backup do GymMane: Settings → Export backup (ZIP).';

  @override
  String get caloriesEstimated => 'Calorias estimadas';

  @override
  String get alertWorkBody => 'É a sua vez';

  @override
  String get alertFinishedTitle => 'Treino concluído';

  @override
  String get alertFinishedBody => 'Abra o Stillset para salvar';

  @override
  String get notNow => 'Agora não';

  @override
  String personalBest(String value) {
    return 'Recorde: $value';
  }

  @override
  String get exportTitle => 'Exportar seus dados';

  @override
  String get exportHint => 'Rotinas, semana e histórico em um arquivo';

  @override
  String get exportDone => 'Dados exportados';

  @override
  String get exportFailed => 'Não foi possível salvar o arquivo';

  @override
  String get backupReminderTitle => 'Guarde bem seus dados';

  @override
  String get backupReminderBody =>
      'O backup do Android não inclui o Stillset. Exporte seus dados de vez em quando, para não perdê-los se o celular quebrar.';

  @override
  String get backupReminderPro => 'Com o Pro, as cópias são automáticas.';

  @override
  String get backupReminderAction => 'Exportar';

  @override
  String get later => 'Mais tarde';

  @override
  String get muscleAbdominals => 'Abdômen';

  @override
  String get muscleAbductors => 'Abdutores';

  @override
  String get muscleAdductors => 'Adutores';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleCalves => 'Panturrilhas';

  @override
  String get muscleChest => 'Peito';

  @override
  String get muscleForearms => 'Antebraços';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleHamstrings => 'Posteriores da coxa';

  @override
  String get muscleLats => 'Dorsais';

  @override
  String get muscleLowerBack => 'Lombar';

  @override
  String get muscleMiddleBack => 'Meio das costas';

  @override
  String get muscleNeck => 'Pescoço';

  @override
  String get muscleQuadriceps => 'Quadríceps';

  @override
  String get muscleShoulders => 'Ombros';

  @override
  String get muscleTraps => 'Trapézio';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleUpperChest => 'Peito superior';

  @override
  String get muscleMiddleChest => 'Peito médio';

  @override
  String get muscleLowerChest => 'Peito inferior';

  @override
  String get muscleFrontDelts => 'Deltoide anterior';

  @override
  String get muscleSideDelts => 'Deltoide lateral';

  @override
  String get muscleRearDelts => 'Deltoide posterior';

  @override
  String get muscleObliques => 'Oblíquos';

  @override
  String get hintQuadriceps => 'frente da coxa';

  @override
  String get hintHamstrings => 'parte de trás da coxa';

  @override
  String get hintGlutes => 'bumbum';

  @override
  String get hintCalves => 'abaixo do joelho';

  @override
  String get hintAdductors => 'interior da coxa';

  @override
  String get hintAbductors => 'exterior do quadril';

  @override
  String get hintLats => 'dos lados das costas';

  @override
  String get hintMiddleBack => 'entre as escápulas';

  @override
  String get hintTraps => 'entre pescoço e ombros';

  @override
  String get hintLowerBack => 'parte baixa das costas';

  @override
  String get hintUpperChest => 'perto das clavículas';

  @override
  String get hintMiddleChest => 'no centro';

  @override
  String get hintLowerChest => 'perto das costelas';

  @override
  String get hintFrontDelts => 'frente do ombro';

  @override
  String get hintSideDelts => 'lado do ombro';

  @override
  String get hintRearDelts => 'parte de trás do ombro';

  @override
  String get hintBiceps => 'frente do braço';

  @override
  String get hintTriceps => 'parte de trás do braço';

  @override
  String get hintForearms => 'do cotovelo ao punho';

  @override
  String get hintAbdominals => 'frente da barriga';

  @override
  String get hintObliques => 'lados da barriga';

  @override
  String muscleGroupWhole(String group) {
    return '$group: o grupo todo. Se quiser, só:';
  }

  @override
  String muscleGroupOnly(String group) {
    return '$group: só';
  }

  @override
  String get groupLegs => 'Pernas';

  @override
  String get groupCore => 'Core';

  @override
  String get groupChest => 'Peito';

  @override
  String get groupBack => 'Costas';

  @override
  String get groupShoulders => 'Ombros';

  @override
  String get groupArms => 'Braços';

  @override
  String get lockScreen => 'Bloquear a tela';

  @override
  String get holdToUnlock => 'Segure para desbloquear';

  @override
  String get proIntro =>
      'Uma única compra, para sempre. O resto do app continua grátis e completo.';

  @override
  String get proThanks =>
      'Obrigado! O Pro está ativo na sua conta e vai com você para qualquer celular.';

  @override
  String get proAutoBackupTitle => 'Backup automático';

  @override
  String get proAutoBackupHint =>
      'Uma cópia depois de cada treino, na pasta que você escolher ou no seu Google Drive.';

  @override
  String get proEncryptedTitle => 'Cópias criptografadas';

  @override
  String get proEncryptedHint => 'Se você quiser, só abrem com a sua chave.';

  @override
  String get proStatsTitle => 'Estatísticas avançadas';

  @override
  String get proStatsHint =>
      'Gráficos de progresso por exercício e por semana.';

  @override
  String get proWeightTitle => 'Peso ao longo do tempo';

  @override
  String get proWeightHint =>
      'Registre seu peso e veja como ele muda com o tempo.';

  @override
  String get proColorsTitle => 'Mais cores';

  @override
  String get proColorsHint =>
      'Outras duas cores para o app, além de azul e rosa.';

  @override
  String get proFreeNote =>
      'Rotinas, treinos, histórico, importação e exportação manual continuam grátis.';

  @override
  String proBuy(String price) {
    return 'Desbloquear o Pro · $price';
  }

  @override
  String get proBuyNoPrice => 'Desbloquear o Pro';

  @override
  String get proOnce => 'Pagamento único, sem assinatura';

  @override
  String get proRestore => 'Já tem o Pro? Verificar de novo';

  @override
  String get proActive => 'Pro ativo';

  @override
  String get proPrivacyShortBody =>
      'O Stillset funciona sem conta e sem internet. Seus dados ficam no seu celular: não coletamos, não vendemos e não compartilhamos com ninguém. Com o Stillset Pro você pode escolher salvar cópias em uma pasta ou no seu Google Drive.';

  @override
  String get proPrivacyDeviceBody =>
      'Seu perfil (nome, sexo, ano ou data de nascimento, altura, peso, unidades), as rotinas, o plano semanal, os exercícios que você criou com as fotos deles, o histórico de treinos e o do seu peso. Eles ficam no espaço privado do app e não entram no backup automático do Android. Se você passar para um celular novo com a transferência direta do Android, eles chegam lá sem passar por nós.';

  @override
  String get proPrivacyBackupTitle => 'Backup automático';

  @override
  String get proPrivacyBackupBody =>
      'Só com o Stillset Pro, e só se você ativar, o app salva cópias dos dados listados acima onde você escolher, e as lê quando você pede para restaurar. Nós não temos acesso às cópias.\n\nEm uma pasta: o Stillset vê só a que você escolher. Quem puder abri-la pode ler as cópias que não estão criptografadas, inclusive apps que a sincronizam em outro lugar.\n\nNo Google Drive: as cópias vão direto do seu celular para o Google e ficam em uma pasta oculta que os outros apps não veem. O Google informa ao app o e-mail da conta que você escolher, que fica no seu celular para mostrar qual está em uso. O Stillset não vê os outros arquivos do seu Drive.\n\nVocê pode criptografar as cópias com uma chave criada no seu celular, que você salva como arquivo: sem a chave ninguém consegue lê-las, nem o Google nem nós. Sem criptografia, no Drive o Google as protege como seus outros arquivos. Se o backup do Android estiver ativado e criptografado de ponta a ponta, ele pode levar a chave para um celular novo; seus dados não vão para lá.\n\nVocê pode desconectar a pasta ou a conta quando quiser.';

  @override
  String get proPrivacyNoTrackingBody =>
      'O app não tem anúncios, análises nem rastreamento. Ele se conecta à internet só para a compra do Stillset Pro, feita pela Play Store, e para o backup no Google Drive, se você o conectar.';

  @override
  String get proPrivacyDeleteBody =>
      'Qualquer treino pode ser excluído no Histórico. Desinstalar o app, ou limpar os dados dele nos ajustes do Android, apaga tudo o que está no celular. As cópias em uma pasta ficam lá até você apagá-las. As do Google Drive podem ser apagadas na tela de backup do app ou nos ajustes do Google Drive.';

  @override
  String get proTileHint => 'Backup automático e estatísticas';

  @override
  String get contactTitle => 'Fale comigo';

  @override
  String get contactHint => 'Abre seu app de e-mail';

  @override
  String get contactProYes => 'Pro: sim, sem número do pedido';

  @override
  String get contactProNo => 'Pro: não';

  @override
  String contactProOrder(String id) {
    return 'Pro: pedido $id';
  }

  @override
  String contactNoMailApp(String address) {
    return 'Nenhum app de e-mail encontrado. Escreva para $address';
  }

  @override
  String appVersion(String version, String build) {
    return 'Versão $version ($build)';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String get exerciseRemoved => 'Exercício removido';

  @override
  String get undo => 'Desfazer';

  @override
  String get testProOn => 'Pro de teste ativado (só versões de teste)';

  @override
  String get testProOff => 'Pro de teste desativado';

  @override
  String get reminderRemindAt => 'Lembrar às';

  @override
  String get reminderHint => 'Só se você ainda não treinou';

  @override
  String get reminderTitle => 'Hora de treinar';

  @override
  String get reminderChannel => 'Lembrete de treino';

  @override
  String get reminderChannelDescription =>
      'Uma notificação na hora escolhida nos dias com rotina';

  @override
  String get reminderChangeTime => 'Mudar horário';

  @override
  String supersetOf(int index, int total) {
    return 'Supersérie · $index de $total';
  }

  @override
  String roundOf(int index, int total) {
    return 'Volta $index de $total';
  }

  @override
  String roundN(int index) {
    return 'Volta $index';
  }

  @override
  String thenNoRest(String name) {
    return 'Depois: $name · sem descanso';
  }

  @override
  String get rounds => 'Voltas';

  @override
  String get superset => 'Supersérie';

  @override
  String get supersetHint => 'sem descanso entre os exercícios';

  @override
  String get linkToNextHint =>
      'Eles se alternam, uma série cada um, sem descanso';

  @override
  String updateRoutineTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Atualizar as rotinas?',
      one: 'Atualizar a rotina?',
    );
    return '$_temp0';
  }

  @override
  String get updateRoutineHint => 'Toque para atualizar.';

  @override
  String get updateRoutine => 'Atualizar a rotina';

  @override
  String get routineUpdated => 'Rotina atualizada';

  @override
  String get routineChangeUndone => 'Alteração desfeita';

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
  String get anotherRoundShort => 'Mais uma volta';

  @override
  String get tryIt => 'Testar';

  @override
  String newRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novos recordes',
      one: 'Novo recorde',
    );
    return '$_temp0';
  }

  @override
  String andMore(int count) {
    return 'e mais $count';
  }

  @override
  String get setTypeNormal => 'Normal';

  @override
  String get setTypeWarmUp => 'Aquecimento';

  @override
  String get setTypeFailure => 'Até a falha';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypeNormalHint => 'Conta nos recordes e no histórico';

  @override
  String get setTypeWarmUpHint => 'Não conta nos recordes nem nas séries';

  @override
  String get setTypeFailureHint =>
      'Até você não conseguir completar outra repetição';

  @override
  String get setTypeDropHint =>
      'Logo depois da anterior, com menos peso e sem descanso';

  @override
  String get setTypeWarmUpShort => 'A';

  @override
  String get setTypeFailureShort => 'F';

  @override
  String get setTypeDropShort => 'D';

  @override
  String get tapSetNumberHint => 'Toque no número para mudar o tipo de série';

  @override
  String get tapNumbersHint =>
      'Toque em um número para digitar, ou no da série para mudar o tipo';

  @override
  String setN(int n) {
    return 'Série $n';
  }

  @override
  String setTypeOfSet(int n) {
    return 'Tipo da série $n';
  }

  @override
  String get ok => 'OK';

  @override
  String get date => 'Data';

  @override
  String lastNDays(int n) {
    return 'últimos $n dias';
  }

  @override
  String get bodyWeight => 'Peso corporal';

  @override
  String weightChange(String change, int days) {
    return '$change em $days dias';
  }

  @override
  String get logWeight => 'Registrar peso';

  @override
  String get updateWeight => 'Atualizar peso';

  @override
  String get updateWeightHint =>
      'Serve para estimar as calorias enquanto você treina.';

  @override
  String get weightWithPro => 'Com o Pro, veja como ele muda com o tempo';

  @override
  String get logWeightHint =>
      'Registre seu peso para ver como ele muda com o tempo.';

  @override
  String todayDate(String date) {
    return 'Hoje, $date';
  }

  @override
  String lastWeighIn(String unit, String weight, String date) {
    return '$unit · última vez $weight em $date';
  }

  @override
  String tapToType(String unit) {
    return '$unit · toque no número para digitar';
  }

  @override
  String get phoneVibrationOff =>
      'A vibração está desativada nos ajustes do celular, então nenhum app pode vibrar. Ative “Usar vibração e retorno tátil”.';

  @override
  String get openPhoneSettings => 'Abrir ajustes';

  @override
  String get minimizeWorkout => 'Voltar ao app, o treino continua';

  @override
  String nextUp(String name) {
    return 'Próximo: $name';
  }

  @override
  String get swapExercise => 'Trocar por uma alternativa';

  @override
  String get onlyToday => 'Só por hoje';

  @override
  String onlyTodayInsteadOf(String name) {
    return 'Só por hoje, no lugar de $name';
  }

  @override
  String get insteadOf => 'No lugar de';

  @override
  String get alternativesHint =>
      'As séries e o descanso não mudam. O peso precisa ser escolhido de novo.';

  @override
  String get noAlternatives =>
      'Nenhuma alternativa parecida. Você pode buscar entre todos os exercícios.';

  @override
  String get searchAllExercises => 'Buscar entre todos os exercícios';

  @override
  String get backToRoutineExercise => 'Voltar ao da rotina';

  @override
  String get alternatives => 'Alternativas';

  @override
  String get replaceWithAlternative => 'Substituir por uma alternativa';

  @override
  String get chooseExercise => 'Escolha um exercício';

  @override
  String get chooseThisExercise => 'Escolher este exercício';

  @override
  String get legLeft => 'Perna esquerda';

  @override
  String get legRight => 'Perna direita';

  @override
  String get armLeft => 'Braço esquerdo';

  @override
  String get armRight => 'Braço direito';

  @override
  String get bodyLeft => 'Lado esquerdo';

  @override
  String get bodyRight => 'Lado direito';

  @override
  String get legLeftShort => 'Esquerda';

  @override
  String get legRightShort => 'Direita';

  @override
  String get sideLeftShort => 'Esquerdo';

  @override
  String get sideRightShort => 'Direito';

  @override
  String get nowLeft => 'Agora esquerda';

  @override
  String get nowRight => 'Agora direita';

  @override
  String thenSide(String side) {
    return 'Depois: $side';
  }

  @override
  String perSide(String amount) {
    return '$amount por lado';
  }

  @override
  String inTotal(String amount) {
    return '$amount no total';
  }

  @override
  String get startFromLeft => 'Comece pela esquerda';

  @override
  String get startFromRight => 'Comece pela direita';

  @override
  String get repsPerSide => 'Rep. por lado';

  @override
  String get durationPerSide => 'Tempo por lado';

  @override
  String get prefStartSide => 'Começar por';

  @override
  String get prefStartSideHint => 'Nos exercícios de um lado de cada vez';

  @override
  String get prefTrainedSides => 'Lados a treinar';

  @override
  String get prefTrainedSidesHint => 'Pernas e braços';

  @override
  String get allSides => 'Todos';

  @override
  String get trainedSidesBody =>
      'Nos exercícios de um lado de cada vez, o app guia você só nos que escolher.';

  @override
  String get trainedSidesNote =>
      'Suas rotinas não mudam: se voltar a \"Ambas\", tudo fica como antes.';

  @override
  String get bothLimbs => 'Ambas';

  @override
  String get bothArms => 'Ambos';

  @override
  String get bothSides => 'Ambos';

  @override
  String get rightAndLeft => 'Direita e esquerda';

  @override
  String get sideModeOne => 'Um lado de cada vez';

  @override
  String sideModeOneHint(String amount) {
    return '$amount de um lado, depois $amount do outro.';
  }

  @override
  String get sideModeAlternating => 'Alternados';

  @override
  String sideModeAlternatingHint(String amount) {
    return 'Troca a cada repetição, $amount no total.';
  }

  @override
  String get sideModeTogether => 'Não dividir';

  @override
  String get sideModeTogetherHint => 'O app não separa os lados: você conta.';

  @override
  String get sidesToDo => 'Lados a fazer';

  @override
  String get asInProfile => 'Como no Perfil';

  @override
  String askSidesTitle(String name) {
    return '$name se faz um lado de cada vez';
  }

  @override
  String askSidesBody(String sets) {
    return 'Quer que o app guie você primeiro em um lado e depois no outro? Fica $sets.';
  }

  @override
  String get askSidesNo => 'Deixar assim';

  @override
  String get askSidesYes => 'Sim, dividir';

  @override
  String get oneSideToday => 'Fazer um lado só';

  @override
  String get bothSidesToday => 'Fazer os dois lados';

  @override
  String onlySide(String side) {
    return 'só $side';
  }

  @override
  String get verbPush => 'Empurre';

  @override
  String get verbPull => 'Puxe';

  @override
  String get verbLift => 'Levante';

  @override
  String get verbSqueeze => 'Contraia';

  @override
  String get verbTwist => 'Gire';

  @override
  String get verbHold => 'Aguente';

  @override
  String get verbJump => 'Salte';

  @override
  String get verbRun => 'Corra';

  @override
  String get verbWalk => 'Caminhe';

  @override
  String get verbPedal => 'Pedale';

  @override
  String get verbRow => 'Reme';

  @override
  String get verbClimb => 'Suba';

  @override
  String get verbSwim => 'Nade';

  @override
  String get verbToss => 'Arremesse';

  @override
  String get verbBreathe => 'Respire';

  @override
  String get verbGo => 'Vamos';

  @override
  String get pauseStart => 'Pausar os treinos';

  @override
  String get pauseOtherWay => 'Não consegue segurar?';

  @override
  String get pauseConfirm => 'Fazer uma pausa?';

  @override
  String get pausedNow => 'Em pausa';

  @override
  String get pausedTag => 'em pausa';

  @override
  String pickUp(String routine, String day) {
    return 'Retomar $routine de $day?';
  }

  @override
  String pickedUp(String routine, String day) {
    return 'Hoje você faz $routine de $day';
  }

  @override
  String todayInsteadOf(String name) {
    return 'Hoje, no lugar de $name';
  }

  @override
  String get pauseEnd => 'Encerrar a pausa';

  @override
  String get pauseEndConfirm => 'Encerrar a pausa?';

  @override
  String get pausedNote => 'Sem lembretes até você encerrar a pausa.';

  @override
  String get holdHint => 'segure';
}
