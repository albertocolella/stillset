import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/exercise_tempo.dart';

void main() {
  final json = jsonDecode(File('assets/data/exercises.json').readAsStringSync()) as List;
  final catalog = {for (final e in json) (e as Map)['id'] as String: Exercise.fromCatalogJson(e.cast<String, Object?>())};
  ExerciseTempo tempo(String id) => ExerciseTempo.of(catalog[id]!);

  test('most exercises are slow, the explosive ones are not', () {
    for (final id in ['Barbell_Squat', 'Goblet_Squat', 'Pushups', 'Clean_Deadlift', 'Childs_Pose']) {
      expect(tempo(id), ExerciseTempo.steady, reason: id);
    }
    for (final id in ['Kettlebell_Swing', 'Power_Clean', 'Front_Box_Jump', 'Overhead_Slam', 'Rope_Jumping', 'Farmers_Walk']) {
      expect(tempo(id), ExerciseTempo.quick, reason: id);
    }
    for (final id in ['Dead_Bug', 'Alternate_Hammer_Curl', 'Kettlebell_Turkish_Get-Up_Lunge_style']) {
      expect(tempo(id), ExerciseTempo.twofold, reason: id);
    }
    for (final id in ['Isometric_Neck_Exercise_-_Front_And_Back', 'Isometric_Neck_Exercise_-_Sides']) {
      expect(tempo(id), ExerciseTempo.held, reason: id);
    }
    expect(tempo('Clock_Push-Up'), ExerciseTempo.long);
    expect(catalog.values.where((e) => ExerciseTempo.of(e) == ExerciseTempo.steady).length, greaterThan(700));
  });

  test('the exercises listed by name are in the catalog', () {
    expect(ExerciseTempo.listed.where((id) => !catalog.containsKey(id)), isEmpty);
  });
}
