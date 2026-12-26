import '../models/exercise.dart';
import '../models/movements.dart';

/// The movement of [e]; null for the person's own exercises and the few of
/// the catalog without one.
Movement? movementOf(Exercise e) => switch (e.category) {
      _ when e.custom => null,
      'stretching' => Movement.stretching,
      'cardio' => Movement.cardio,
      _ => _movementById[e.id],
    };

final _movementById = {
  for (final MapEntry(:key, :value) in movements.entries)
    for (final id in value.common.followedBy(value.others)) id: key,
};

final _commonIds = {for (final m in movements.values) ...m.common};

/// Exercises that can take the place of [exercise], the best first: the same
/// movement for similar muscles, each time with other equipment as long as
/// there is some, since what is taken is most often the equipment. Common
/// ones come before unusual ones. When they are few, others for the same
/// muscle follow.
///
/// With [equipment], a catalog name, only the ones done with it.
List<Exercise> alternativesTo(
  Exercise exercise,
  Iterable<Exercise> all, {
  String? equipment,
  int limit = 6,
}) {
  final movement = movementOf(exercise);
  final muscle = exercise.primaryMuscles.firstOrNull;
  final kit = _kit(exercise);
  final same = <Exercise>[];
  final sameMuscle = <Exercise>[];
  for (final e in all) {
    // With another person only in place of one that already needs one.
    if (_needsPartner(e) && !_needsPartner(exercise)) continue;
    if (e.id == exercise.id || equipment != null && !e.equipment.contains(equipment)) continue;
    final m = movementOf(e);
    if (m != null && m == movement && _fits(exercise, e, m)) {
      same.add(e);
    } else if (muscle != null &&
        e.primaryMuscles.firstOrNull == muscle &&
        !_explosive.contains(m) &&
        _apart(m) == _apart(movement) &&
        (e.custom || _isCommon(e))) {
      sameMuscle.add(e);
    }
  }
  final score = {for (final e in same.followedBy(sameMuscle)) e: _score(exercise, e)};
  int best(Exercise a, Exercise b) {
    final byScore = score[b]!.compareTo(score[a]!);
    return byScore != 0 ? byScore : a.name.length.compareTo(b.name.length);
  }

  same.sort(best);
  sameMuscle.sort(best);

  final result = <Exercise>{};
  void add(Iterable<Exercise> list) => result.addAll(list.take(limit - result.length));
  // One for each piece of equipment, then the rest.
  void addVaried(List<Exercise> list) {
    final used = {kit, for (final e in result) _kit(e)};
    add([
      for (final e in list)
        if (_gym.contains(_kit(e)) && used.add(_kit(e))) e,
    ]);
    add(list.where((e) => !result.contains(e)).toList());
  }

  addVaried([for (final e in same) if (_isCommon(e)) e]);
  if (result.length < 4) addVaried(sameMuscle);
  add([for (final e in same) if (!result.contains(e)) e]);
  return [...result];
}

/// The equipment, by catalog name, of what can take the place of [exercise],
/// what every gym has first.
Set<String> alternativeEquipment(Exercise exercise, Iterable<Exercise> all) => {
      for (final q in {..._gym, for (final q in Equipment.values) q.catalogName})
        if (Equipment.fromCatalog(q) != null &&
            q != 'other' &&
            alternativesTo(exercise, all.where((e) => e.equipment.contains(q)), limit: 1).isNotEmpty)
          q,
    };

/// All stretches and all cardio are as common: nobody has sorted them.
bool _isCommon(Exercise e) => e.category == 'stretching' || e.category == 'cardio' || _commonIds.contains(e.id);

/// Not something to do in place of another movement.
const _explosive = {Movement.olympic, Movement.jump, Movement.throws, Movement.carry};

/// A stretch does not take the place of a strength exercise, nor cardio.
Movement? _apart(Movement? m) => m == Movement.stretching || m == Movement.cardio ? m : null;

/// Whether the same movement [m] also works similar muscles: a stretch must
/// be for the same one, any cardio will do.
bool _fits(Exercise a, Exercise b, Movement m) {
  if (m == Movement.cardio) return true;
  final x = a.primaryMuscles.firstOrNull, y = b.primaryMuscles.firstOrNull;
  if (x == y) return _isMassage(a) == _isMassage(b);
  return m != Movement.stretching && (a.secondaryMuscles.contains(y) || b.secondaryMuscles.contains(x));
}

bool _needsPartner(Exercise e) => e.types.contains(ExerciseType.withPartner);

bool _isMassage(Exercise e) => e.types.contains(ExerciseType.selfMassage);

double _score(Exercise a, Exercise b) {
  final x = {...a.secondaryMuscles}, y = {...b.secondaryMuscles};
  final union = x.union(y).length;
  final kit = _kit(b);
  return (a.primaryMuscles.firstOrNull == b.primaryMuscles.firstOrNull ? 2 : 0) +
      (union == 0 ? 3 : 3 * x.intersection(y).length / union) -
      _differences(a, b) * .8 -
      (kit == _kit(a) ? .5 : (_gym.contains(kit) ? _gym.indexOf(kit) : _gym.length) * .25);
}

/// What the catalog tells only in the English name: bench angle, grip and the
/// like.
int _differences(Exercise a, Exercise b) => a.custom || b.custom
    ? 0
    : [for (final r in _variants) r.hasMatch(a.name) != r.hasMatch(b.name)].where((d) => d).length;

final _variants = [
  for (final r in [
    r'incline',
    r'decline',
    r'hammer',
    r'reverse',
    r'close.grip|close triceps',
    r'preacher|concentration|spider',
    r'one.arm|single.arm|one.leg|single.leg|alternat',
    r'pushdown',
  ])
    RegExp(r, caseSensitive: false),
];

/// What the exercise needs, as a gym sees it: the Smith machine is not one of
/// the other machines, and a curl bar is as good as a barbell.
String _kit(Exercise e) {
  final kit = e.equipment.firstOrNull ?? 'other';
  if (kit == 'machine' && e.name.contains('Smith')) return 'smith';
  return kit == 'e-z curl bar' ? 'barbell' : kit;
}

/// The ones to propose first, in this order.
const _gym = ['dumbbell', 'machine', 'cable', 'smith', 'barbell', 'body only', 'kettlebells', 'bands'];
