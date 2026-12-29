
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/stored_data.dart';
import 'package:stillset/data/exercise_matcher.dart';
import 'package:stillset/import/common_names.dart';
import 'package:stillset/import/import_plan.dart';
import 'package:stillset/import/other_apps.dart';
import 'package:stillset/models/profile.dart';

import 'import_test.dart' show bytes;

ImportedData read(String s, {UnitSystem units = UnitSystem.metric}) => parseOtherAppExport(bytes(s), units: units);

/// Reps or seconds, and the weight.
List<(int?, int?, double?)> sets(ImportedWorkout w) => [for (final s in w.sets) (s.reps, s.seconds, s.weightKg)];

const lyfta = '''
 Title,Date,Duration,Exercise,"Superset id",Weight,Reps,Distance,Time,"Set Type"
Torso,2026-12-08 18:25:15,01:00:00,"Bench Press (Barbell)",,20,10,,,WARMUP_SET
Torso,2026-12-08 18:25:15,01:00:00,"Bench Press (Barbell)",,60,8,,,NORMAL_SET
Torso,2026-12-08 18:25:15,01:00:00,Plank,,,,,1:30,NORMAL_SET
Gambe,2026-12-09 18:00:00,00:30:00,Squat,,80,5,,,FAILURE_SET
''';

const jefit = '''
### SETTING ##########################
row_id,USERID,mass,length
1,7," lb"," in"
######################################

### WORKOUT SESSIONS #################
_id, day_id, starttime, endtime, total_time
11,3,1796839200,1796842800,3600
######################################

### EXERCISE LOGS ####################
belongsession, eid, belongSys, ename, mydate, logs
11,2,1,"Barbell Bench Press",2026-12-09,"100x8,"
11,2,1,"Barbell Bench Press",2026-12-09,"100x8,100x6,"
11,9,1,"Treadmill Running",2026-12-09,"0x0.0,0x10"
0,5,1,"Pull Up",2026-12-11,"0x12,0x10"
######################################

### EXERCISE SET LOGS ################
_id,exercise_log_id,set_index,weight_lbs,reps
''';

const fitbod = '''
Date,Exercise,Reps,Weight(kg),Duration(s),Distance(m),Incline,Resistance,isWarmup,Note,multiplier
2026-12-04 18:02:11 +0000,Barbell Bench Press,10,40.0,0.0,0.0,0.0,0.0,true,,1.0
2026-12-04 18:02:11 +0000,Barbell Bench Press,8,62.5,0.0,0.0,0.0,0.0,false,,1.0
2026-12-04 18:02:11 +0000,Plank,0,0.0,60.0,0.0,0.0,0.0,false,,1.0
2026-12-06 18:10:00 +0000,Barbell Squat,5,100.0,0.0,0.0,0.0,0.0,false,,1.0
''';

const strongLifts = '''
Date (yyyy/mm/dd),Workout,Workout Name,Program Name,Body Weight (LB),Exercise,Start Time (h:mm),End Time (h:mm),Notes,Set 1 (Reps),Set 1 (LB),Set 2 (Reps),Set 2 (LB)
2026/12/02,1,"Workout A","Stronglifts 5×5",184,"Squat",10:56 PM,12:06 AM,"",5,135,0,135
2026/12/02,1,"Workout A","Stronglifts 5×5",184,"Barbell Row",10:56 PM,12:06 AM,"",5,95,5,95
2026/12/04,2,"Workout B","Stronglifts 5×5",184,"Deadlift",6:00 PM,6:40 PM,"",5,200,,
''';

const alpha = '''
"Day 1 · Week 1 · Plan";"2026-12-07 12:58 pm";"1:05 hr"
"1. Leg Extensions · Machine · 10 reps";"WU1 · 20 kg · 10 reps"
#;KG;REPS;RIR
1;42,5;10;1
2;42,5;9;0

"2. Treadmill · 20 min"
#;KM;MIN.
1;3,2;20

"Tag 2";"2026-12-08 18:30 Uhr";"45 Min."
"1. Bankdrücken · Langhantel · 8 Wdh"
#;KG;WDH
1;60;8
''';

void main() {
  test('Lyfta: names, length, timed sets, warm-ups out', () {
    final data = read(lyfta);
    expect(data.source, ImportSource.lyfta);
    expect([for (final w in data.workouts) w.title], ['Torso', 'Gambe']);
    final w = data.workouts.first;
    expect((w.start, w.end), (DateTime(2026, 12, 8, 18, 25, 15), DateTime(2026, 12, 8, 19, 25, 15)));
    expect(sets(w), [(8, null, 60.0), (null, 90, null)]);
    expect(read(lyfta, units: UnitSystem.imperial).workouts.first.sets.first.weightKg, 27.22);
  });

  test('JEFIT: its sections, its unit, sets logged again and again only once', () {
    final data = read(jefit);
    expect(data.source, ImportSource.jefit);
    final [bench, pullUps] = data.workouts;
    expect(bench.start, DateTime.fromMillisecondsSinceEpoch(1796839200000));
    expect(bench.end!.difference(bench.start), const Duration(hours: 1));
    expect(sets(bench), [(8, null, 45.36), (6, null, 45.36)]);
    // No session of its own: the day is what is known.
    expect(pullUps.start, DateTime(2026, 12, 11));
    expect(sets(pullUps), [(12, null, null), (10, null, null)]);
    // Lines that end the Windows way.
    expect(sets(read(jefit.replaceAll('\n', '\r\n')).workouts.first), sets(bench));
  });

  test('Fitbod: always kilos, a workout for each date, warm-ups out', () {
    final data = read(fitbod, units: UnitSystem.imperial);
    expect(data.source, ImportSource.fitbod);
    expect(data.workouts, hasLength(2));
    expect(data.workouts.first.start.toUtc(), DateTime.utc(2026, 12, 4, 18, 2, 11));
    expect(sets(data.workouts.first), [(8, null, 62.5), (null, 60, null)]);
  });

  test('StrongLifts: sets side by side, failed ones out, an end after midnight', () {
    final data = read(strongLifts);
    expect(data.source, ImportSource.stronglifts);
    final [a, b] = data.workouts;
    expect((a.title, a.start, a.end), ('Workout A', DateTime(2026, 12, 2, 22, 56), DateTime(2026, 12, 3, 0, 6)));
    expect(sets(a), [(5, null, 61.23), (5, null, 43.09), (5, null, 43.09)]);
    expect(sets(b), [(5, null, 90.72)]);
  });

  test('Alpha Progression: English and German, cardio by distance left out', () {
    final data = read(alpha);
    expect(data.source, ImportSource.alphaProgression);
    final [first, second] = data.workouts;
    expect((first.start, first.end), (DateTime(2026, 12, 7, 12, 58), DateTime(2026, 12, 7, 14, 3)));
    expect(first.sets.first.exercise, 'Leg Extensions (Machine)');
    expect(sets(first), [(10, null, 42.5), (9, null, 42.5)]);
    expect((second.start, second.end), (DateTime(2026, 12, 8, 18, 30), DateTime(2026, 12, 8, 19, 15)));
    expect(sets(second), [(8, null, 60.0)]);
  });

  test('any other CSV keeps the workout names, its unit, and leaves warm-ups out', () {
    final data = read('date,workout,exercise,set_type,weight,unit,reps\n'
        '2026-12-01,Push,Bench Press,warmup,45,lb,10\n'
        '2026-12-01,Push,Bench Press,normal,100,lb,8\n'
        '2026-12-01,Core,Crunch,normal,,,20\n');
    expect(data.source, ImportSource.generic);
    expect([for (final w in data.workouts) w.title], ['Push', 'Core']);
    expect(sets(data.workouts.first), [(8, null, 45.36)]);
  });

  test('openGym: names, times, incline, warm-ups out', () {
    final data = read('\u{feff}date,start_time,end_time,workout,workout_note,exercise,exercise_id,body_part,superset_id,set,'
        'set_type,side,weight,unit,reps,rpe,rir,distance_km,seconds,incline,resistance_level,note,set_note,tempo,bands,'
        'set_color\r\n'
        '2026-11-05,2026-11-05 14:22,2026-11-05 15:59,Upper,,Barbell Bench Press,0025,chest,,1,warmup,,40,kg,8,,,,,,,,,,,\r\n'
        '2026-11-05,2026-11-05 14:22,2026-11-05 15:59,Upper,,Barbell Bench Press,0025,chest,,2,failure,,62.5,kg,6,,,,,,,,,,,\r\n'
        '2026-11-05,2026-11-05 14:22,2026-11-05 15:59,Upper,,"Run, slow",3666,cardio,,1,normal,,,kg,,,,3.2,1350,4,,,,,,\r\n');
    final w = data.workouts.single;
    expect((w.title, w.start, w.end), ('Upper', DateTime(2026, 11, 5, 14, 22), DateTime(2026, 11, 5, 15, 59)));
    expect(sets(w), [(6, null, 62.5), (null, 1350, null)]);
    expect(w.sets.last.incline, 4);
  });

  testWidgets('their exercises find their place in the list', (tester) async {
    final catalog = (await tester.runAsync(() => ExerciseCatalog.load(rootBundle)))!;
    final matcher = ExerciseMatcher(catalog.all);
    expect([for (final n in commonNames.values) if (matcher.find(n)?.name != n) n], isEmpty);
    // The ones the catalog finds by itself would be of no use.
    expect([for (final n in commonNames.keys) if (matcher.find(n) != null) n], isEmpty);
    for (final file in [lyfta, jefit, fitbod, strongLifts]) {
      final plan = ImportPlan.build(read(file), mine: StoredData(), catalog: catalog.all, newId: (p) => p);
      expect([for (final e in plan.newExercises) e.name], isEmpty);
      expect(plan.sessions, isNotEmpty);
    }
  });
}
