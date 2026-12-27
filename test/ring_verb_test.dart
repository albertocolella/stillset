import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/ring_verb.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExerciseCatalog catalog;
  setUpAll(() async => catalog = await ExerciseCatalog.load(rootBundle));

  test('the exercises listed by name are in the catalog, once', () {
    expect(RingVerb.listed.where((id) => catalog.byId(id) == null), isEmpty);
    expect(RingVerb.listed.toSet().length, RingVerb.listed.length);
  });

  test('the verb goes with the exercise', () {
    for (final (id, verb) in [
      ('Running_Treadmill', RingVerb.run),
      ('Rope_Jumping', RingVerb.jump),
      ('Pushups', RingVerb.push),
      ('Barbell_Squat', RingVerb.push),
      ('Pullups', RingVerb.pull),
      ('Barbell_Deadlift', RingVerb.lift),
      ('Crunches', RingVerb.squeeze),
      ('Russian_Twist', RingVerb.twist),
      ('Plank', RingVerb.hold),
      ('Farmers_Walk', RingVerb.walk),
      ('Overhead_Slam', RingVerb.toss),
      ('Childs_Pose', RingVerb.breathe),
    ]) {
      expect(RingVerb.of(catalog.byId(id)!), verb, reason: id);
    }
  });

  test('"go" is only for the few without a better verb', () {
    expect(catalog.all.where((e) => RingVerb.of(e) == RingVerb.go).length, lessThan(12));
  });

  test("the person's own exercises, and unknown ones", () {
    Exercise own(List<ExerciseType> types) =>
        Exercise(id: 'custom_1', name: 'Mio', primaryMuscles: const [], custom: true, ownTypes: types);
    expect(RingVerb.of(own(const [])), RingVerb.go);
    expect(RingVerb.of(own(const [ExerciseType.stretching])), RingVerb.breathe);
    expect(RingVerb.of(null), RingVerb.go);
  });
}
