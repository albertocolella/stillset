import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/profile.dart';
import '../models/routine.dart';
import 'csv_table.dart';
import 'openset_import.dart';

/// The apps whose exports Stillset reads. Each parser is written from the
/// file format alone; no code comes from those apps.
enum ImportSource {
  gymmane('GymMane'),
  strong('Strong'),
  hevy('Hevy'),
  fitnotes('FitNotes'),
  lyfta('Lyfta'),
  jefit('JEFIT'),
  fitbod('Fitbod'),
  stronglifts('StrongLifts'),
  alphaProgression('Alpha Progression'),
  openset('OpenSet'),
  generic('CSV');

  const ImportSource(this.label);
  final String label;
}

/// One set as the other app recorded it. Warm-up sets are left out.
class ImportedSet {
  const ImportedSet({required this.exercise, this.muscle, this.reps, this.seconds, this.weightKg, this.incline});

  final String exercise;

  /// The other app's muscle or category name, used for new exercises.
  final String? muscle;
  final int? reps;
  final int? seconds;
  final double? weightKg;

  /// How steep the treadmill was, in percent.
  final double? incline;
}

class ImportedWorkout {
  const ImportedWorkout({required this.title, required this.start, this.end, required this.sets});

  final String title;
  final DateTime start;
  final DateTime? end;
  final List<ImportedSet> sets;
}

class ImportedPlannedSet {
  const ImportedPlannedSet({this.reps, this.seconds, this.weightKg, this.incline, this.type = SetType.normal});

  final int? reps;
  final int? seconds;
  final double? weightKg;
  final double? incline;
  final SetType type;
}

class ImportedRoutineExercise {
  const ImportedRoutineExercise({
    required this.name,
    this.muscle,
    required this.sets,
    this.restSeconds,
    this.note,
    this.linkedToNext = false,
  });

  final String name;
  final String? muscle;
  final List<ImportedPlannedSet> sets;
  final int? restSeconds;
  final String? note;

  /// In a superset with the next one.
  final bool linkedToNext;
}

class ImportedRoutine {
  const ImportedRoutine({required this.sourceId, required this.name, required this.exercises});

  /// The routine's id in the other app, used by [ImportedData.weekdays].
  final String sourceId;
  final String name;
  final List<ImportedRoutineExercise> exercises;
}

/// What a file holds, still in the other app's terms.
class ImportedData {
  const ImportedData({
    required this.source,
    required this.workouts,
    this.routines = const [],
    this.weekdays = const {},
    this.skippedExercises = 0,
  });

  final ImportSource source;
  final List<ImportedWorkout> workouts;
  final List<ImportedRoutine> routines;

  /// Weekday (1 = Monday) to the other app's routine ids for that day.
  final Map<int, List<String>> weekdays;

  /// Exercises of its routines that Stillset has no way to hold.
  final int skippedExercises;
}

/// Reads an export of another app: a GymMane backup (.zip or .json) or a CSV
/// from GymMane, Strong, Hevy, FitNotes, Lyfta, JEFIT, Fitbod, StrongLifts,
/// Alpha Progression, or any file with date, exercise and reps or weight
/// columns. Weights without a unit are read in [units].
/// OpenSet files are read whatever app they come from.
/// Throws [FormatException] when the file is none of these.
ImportedData parseOtherAppExport(Uint8List bytes, {UnitSystem units = UnitSystem.metric}) {
  if (OpenSetImport.documents(bytes) case final docs?) return OpenSetImport.parse(docs);
  if (bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
    final archive = ZipDecoder().decodeBytes(bytes);
    for (final file in archive.files) {
      if (file.isFile && file.name.toLowerCase().endsWith('.json')) {
        final json = jsonDecode(utf8.decode(file.content, allowMalformed: true));
        if (json is Map && _isGymMane(json)) return _gymMane(json.cast<String, Object?>());
      }
    }
    throw const FormatException('No backup found in this archive');
  }

  final text = utf8.decode(bytes, allowMalformed: true);
  final trimmed = text.trimLeft().replaceFirst('\uFEFF', '');
  if (trimmed.startsWith('{')) {
    final json = jsonDecode(trimmed);
    if (json is Map && _isGymMane(json)) return _gymMane(json.cast<String, Object?>());
    throw const FormatException('Unknown JSON file');
  }

  final lb = units == UnitSystem.imperial;
  if (_jefitSection(text, 'EXERCISE LOGS') case final logs?) return _jefit(text, logs, lb);
  if (_alphaProgression(text) case final data?) return data;

  final table = CsvTable.parse(text);
  if (table.has('exercise_title') && table.has('start_time')) return _hevy(table);
  if (table.has('exercise name') && table.has('set order')) return _strong(table, lb);
  if (table.has('iswarmup')) return _fitbod(table);
  if (table.has('exercise') && table.has('set 1 (reps)')) return _strongLifts(table);
  if (table.has('title') && table.has('exercise') && table.has('set type')) return _lyfta(table, lb);
  if (table.has('exercise') && table.has('muscle') && table.has('weight_kg')) return _gymManeCsv(table);
  if (table.has('exercise') && table.has('category')) return _fitNotes(table, lb);
  return _generic(table, lb);
}

const _lbToKg = 0.45359237;

bool _isGymMane(Map json) => json.containsKey('sessions') && json.containsKey('routines');

// ---------------------------------------------------------------- GymMane

ImportedData _gymMane(Map<String, Object?> json) {
  List<Map<String, Object?>> list(Object? raw) {
    if (raw is String) raw = jsonDecode(raw);
    return [for (final e in raw as List? ?? const []) (e as Map).cast<String, Object?>()];
  }

  // GymMane routines only list exercise ids: names come from the logged
  // sessions and the custom exercises.
  final names = <String, String>{};
  final muscles = <String, String>{};
  for (final c in list(json['custom'])) {
    if (c['id'] case final String id) {
      names[id] = c['n'] as String? ?? id;
      if (c['p'] case final String p) muscles[id] = p;
    }
  }

  final routinesRaw = list(json['routines']);
  final routineNames = {for (final r in routinesRaw) r['id'] as String: r['n'] as String? ?? 'Routine'};

  final workouts = <ImportedWorkout>[];
  for (final s in list(json['sessions'])) {
    final start = DateTime.tryParse(s['d'] as String? ?? '');
    if (start == null) continue;
    final seconds = (s['dur'] as num?)?.toInt() ?? 0;
    final sets = <ImportedSet>[];
    for (final e in list(s['ex'])) {
      final id = e['id'] as String?;
      final name = e['n'] as String? ?? id ?? '?';
      if (id != null) {
        names.putIfAbsent(id, () => name);
        if (e['p'] case final String p) muscles.putIfAbsent(id, () => p);
      }
      for (final set in list(e['s'])) {
        if ((set['k'] as num?)?.toInt() == 1) continue; // warm-up
        final reps = (set['r'] as num?)?.toInt() ?? 0;
        final secs = (set['t'] as num?)?.toInt();
        final kg = (set['w'] as num?)?.toDouble() ?? 0;
        if (reps <= 0 && (secs ?? 0) <= 0) continue;
        sets.add(ImportedSet(
          exercise: name,
          muscle: e['p'] as String?,
          reps: reps > 0 ? reps : null,
          seconds: reps > 0 ? null : secs,
          weightKg: kg > 0 ? kg : null,
        ));
      }
    }
    if (sets.isEmpty) continue;
    workouts.add(ImportedWorkout(
      title: s['n'] as String? ?? routineNames[s['r']] ?? 'GymMane',
      start: start,
      end: seconds > 0 ? start.add(Duration(seconds: seconds)) : null,
      sets: sets,
    ));
  }

  final routines = <ImportedRoutine>[];
  for (final r in routinesRaw) {
    if (r['a'] == true) continue; // archived
    final plan = (r['p'] as Map?)?.cast<String, Object?>() ?? const {};
    final counts = (r['s'] as Map?)?.cast<String, Object?>() ?? const {};
    final rests = (r['r'] as Map?)?.cast<String, Object?>() ?? const {};
    final notes = (r['notes'] as Map?)?.cast<String, Object?>() ?? const {};
    final exercises = <ImportedRoutineExercise>[];
    for (final slot in [for (final s in r['ex'] as List? ?? const []) s as String]) {
      final id = slot.split('#').first;
      final name = names[id];
      if (name == null) continue;
      final planned = <ImportedPlannedSet>[
        for (final p in list(plan[slot]))
          if ((p['k'] as num?)?.toInt() != 1)
            ImportedPlannedSet(
              reps: (p['r'] as num?)?.toInt(),
              seconds: (p['t'] as num?)?.toInt(),
              weightKg: (p['w'] as num?)?.toDouble(),
            ),
      ];
      final count = (counts[slot] as num?)?.toInt() ?? 3;
      exercises.add(ImportedRoutineExercise(
        name: name,
        muscle: muscles[id],
        sets: planned.isNotEmpty ? planned : List.filled(count, const ImportedPlannedSet(reps: 10)),
        restSeconds: (rests[slot] as num?)?.toInt(),
        note: notes[slot] as String?,
      ));
    }
    if (exercises.isEmpty) continue;
    routines.add(ImportedRoutine(sourceId: r['id'] as String, name: routineNames[r['id']]!, exercises: exercises));
  }

  final weekdays = <int, List<String>>{};
  final weekly = (json['weeklyPlan'] as Map?)?.cast<String, Object?>() ?? const {};
  final extras = (json['planExtras'] as Map?)?.cast<String, Object?>() ?? const {};
  for (var d = 1; d <= 7; d++) {
    final ids = [
      if (weekly['$d'] case final String id) id,
      for (final id in extras['$d'] as List? ?? const []) id as String,
    ].where(routineNames.containsKey).toList();
    if (ids.isNotEmpty) weekdays[d] = ids;
  }

  return ImportedData(source: ImportSource.gymmane, workouts: workouts, routines: routines, weekdays: weekdays);
}

ImportedData _gymManeCsv(CsvTable t) {
  final date = t.column(['date']);
  final ex = t.column(['exercise']);
  final muscle = t.column(['muscle']);
  final reps = t.column(['reps']);
  final kg = t.column(['weight_kg']);
  final secs = t.column(['duration_s']);
  final type = t.column(['set_type']);
  return ImportedData(
    source: ImportSource.gymmane,
    workouts: _byDay(t, 'GymMane', (row) {
      if (_cell(row, type).toLowerCase() == 'warmup') return null;
      return _set(_cell(row, ex), muscle: _cell(row, muscle), reps: _cell(row, reps), seconds: _cell(row, secs),
          weight: _cell(row, kg), lb: false);
    }, date),
  );
}

// ---------------------------------------------------------------- Strong

ImportedData _strong(CsvTable t, bool lbByDefault) {
  final date = t.column(['date']);
  final name = t.column(['workout name']);
  final duration = t.column(['duration', 'workout duration']);
  final ex = t.column(['exercise name']);
  final order = t.column(['set order']);
  final reps = t.column(['reps']);
  final secs = t.column(['seconds']);
  final kgCol = t.column(['weight (kg)']);
  final lbCol = t.column(['weight (lbs)', 'weight (lb)']);
  final plain = t.column(['weight']);
  final unit = t.column(['weight unit']);

  final groups = <String, List<List<String>>>{};
  for (final row in t.rows) {
    groups.putIfAbsent('${_cell(row, date)}|${_cell(row, name)}', () => []).add(row);
  }
  final workouts = <ImportedWorkout>[];
  for (final rows in groups.values) {
    final start = _parseDate(_cell(rows.first, date));
    if (start == null) continue;
    final sets = <ImportedSet>[];
    for (final row in rows) {
      if (_cell(row, order).toUpperCase() == 'W') continue; // warm-up
      final String weight;
      final bool lb;
      if (kgCol >= 0 && _cell(row, kgCol).isNotEmpty) {
        (weight, lb) = (_cell(row, kgCol), false);
      } else if (lbCol >= 0 && _cell(row, lbCol).isNotEmpty) {
        (weight, lb) = (_cell(row, lbCol), true);
      } else {
        final u = _cell(row, unit).toLowerCase();
        (weight, lb) = (_cell(row, plain), u.isEmpty ? lbByDefault : u.startsWith('lb'));
      }
      final s = _set(_cell(row, ex), reps: _cell(row, reps), seconds: _cell(row, secs), weight: weight, lb: lb);
      if (s != null) sets.add(s);
    }
    if (sets.isEmpty) continue;
    final length = _parseDuration(_cell(rows.first, duration));
    workouts.add(ImportedWorkout(
      title: _cell(rows.first, name).isEmpty ? 'Strong' : _cell(rows.first, name),
      start: start,
      end: length == null ? null : start.add(length),
      sets: sets,
    ));
  }
  return ImportedData(source: ImportSource.strong, workouts: workouts);
}

// ---------------------------------------------------------------- Hevy

ImportedData _hevy(CsvTable t) {
  final title = t.column(['title']);
  final start = t.column(['start_time']);
  final end = t.column(['end_time']);
  final ex = t.column(['exercise_title']);
  final type = t.column(['set_type']);
  final kg = t.column(['weight_kg']);
  final lb = t.column(['weight_lbs', 'weight_lb']);
  final reps = t.column(['reps']);
  final secs = t.column(['duration_seconds']);

  final groups = <String, List<List<String>>>{};
  for (final row in t.rows) {
    groups.putIfAbsent('${_cell(row, start)}|${_cell(row, title)}', () => []).add(row);
  }
  final workouts = <ImportedWorkout>[];
  for (final rows in groups.values) {
    final from = _parseDate(_cell(rows.first, start));
    if (from == null) continue;
    final sets = <ImportedSet>[
      for (final row in rows)
        if (_cell(row, type).toLowerCase() != 'warmup')
          ?_set(
            _cell(row, ex),
            reps: _cell(row, reps),
            seconds: _cell(row, secs),
            weight: kg >= 0 ? _cell(row, kg) : _cell(row, lb),
            lb: kg < 0,
          ),
    ];
    if (sets.isEmpty) continue;
    workouts.add(ImportedWorkout(
      title: _cell(rows.first, title).isEmpty ? 'Hevy' : _cell(rows.first, title),
      start: from,
      end: _parseDate(_cell(rows.first, end)),
      sets: sets,
    ));
  }
  return ImportedData(source: ImportSource.hevy, workouts: workouts);
}

// ---------------------------------------------------------------- FitNotes

ImportedData _fitNotes(CsvTable t, bool lbByDefault) {
  final date = t.column(['date']);
  final ex = t.column(['exercise']);
  final category = t.column(['category']);
  final kg = t.column(['weight (kgs)', 'weight (kg)']);
  final lb = t.column(['weight (lbs)', 'weight (lb)']);
  final plain = t.column(['weight']);
  final unit = t.column(['weight unit']);
  final reps = t.column(['reps']);
  final time = t.column(['time', 'duration']);
  return ImportedData(
    source: ImportSource.fitnotes,
    workouts: _byDay(t, 'FitNotes', (row) {
      final String weight;
      final bool isLb;
      if (kg >= 0) {
        (weight, isLb) = (_cell(row, kg), false);
      } else if (lb >= 0) {
        (weight, isLb) = (_cell(row, lb), true);
      } else {
        final u = _cell(row, unit).toLowerCase();
        (weight, isLb) = (_cell(row, plain), u.isEmpty ? lbByDefault : u.startsWith('lb'));
      }
      final seconds = _parseDuration(_cell(row, time))?.inSeconds;
      return _set(_cell(row, ex),
          muscle: _cell(row, category), reps: _cell(row, reps), seconds: '${seconds ?? ''}', weight: weight, lb: isLb);
    }, date),
  );
}

// ---------------------------------------------------------------- Lyfta

ImportedData _lyfta(CsvTable t, bool lb) {
  final title = t.column(['title']);
  final date = t.column(['date']);
  final duration = t.column(['duration']);
  final ex = t.column(['exercise']);
  final weight = t.column(['weight']);
  final reps = t.column(['reps']);
  final time = t.column(['time']);
  final type = t.column(['set type']);

  final groups = <String, List<List<String>>>{};
  for (final row in t.rows) {
    groups.putIfAbsent('${_cell(row, date)}|${_cell(row, title)}', () => []).add(row);
  }
  final workouts = <ImportedWorkout>[];
  for (final rows in groups.values) {
    final start = _parseDate(_cell(rows.first, date));
    if (start == null) continue;
    final sets = <ImportedSet>[
      for (final row in rows)
        if (!_isWarmUp(_cell(row, type)))
          ?_set(
            _cell(row, ex),
            reps: _cell(row, reps),
            seconds: '${_parseDuration(_cell(row, time))?.inSeconds ?? ''}',
            weight: _cell(row, weight),
            lb: lb,
          ),
    ];
    if (sets.isEmpty) continue;
    final length = _parseDuration(_cell(rows.first, duration));
    workouts.add(ImportedWorkout(
      title: _cell(rows.first, title).isEmpty ? 'Lyfta' : _cell(rows.first, title),
      start: start,
      end: length == null ? null : start.add(length),
      sets: sets,
    ));
  }
  return ImportedData(source: ImportSource.lyfta, workouts: workouts);
}

// ---------------------------------------------------------------- JEFIT

/// One of the tables in a JEFIT file, each under a "### NAME ###" line.
CsvTable? _jefitSection(String text, String name) {
  final start = RegExp('^#{3}\\s*$name\\s*#+\\s*\$', multiLine: true).firstMatch(text);
  if (start == null) return null;
  final rest = text.substring(start.end);
  final end = RegExp(r'^#{3}', multiLine: true).firstMatch(rest);
  return CsvTable.parse(end == null ? rest : rest.substring(0, end.start));
}

ImportedData _jefit(String text, CsvTable logs, bool lbByDefault) {
  final setting = _jefitSection(text, 'SETTING');
  final mass = setting == null || setting.rows.isEmpty ? '' : _cell(setting.rows.first, setting.column(['mass']));
  final lb = mass.isEmpty ? lbByDefault : mass.toLowerCase().startsWith('lb');

  // When each workout started and ended, in Unix seconds.
  final times = <String, (DateTime, DateTime?)>{};
  if (_jefitSection(text, 'WORKOUT SESSIONS') case final t?) {
    final id = t.column(['_id']);
    final from = t.column(['starttime', 'starttimie']);
    final to = t.column(['endtime']);
    final total = t.column(['total_time']);
    for (final row in t.rows) {
      final start = _number(_cell(row, from))?.round() ?? 0;
      if (start <= 0) continue;
      var end = _number(_cell(row, to))?.round() ?? 0;
      if (end <= start) end = start + (_number(_cell(row, total))?.round() ?? 0);
      DateTime at(int s) => DateTime.fromMillisecondsSinceEpoch(s * 1000);
      times[_cell(row, id)] = (at(start), end > start ? at(end) : null);
    }
  }

  final session = logs.column(['belongsession']);
  final ex = logs.column(['ename']);
  final date = logs.column(['mydate']);
  final sets = logs.column(['logs']);
  final groups = <String, List<(String, String)>>{};
  final starts = <String, (DateTime, DateTime?)>{};
  for (final row in logs.rows) {
    final log = _cell(row, sets).replaceAll(RegExp(r'[\s,]+$'), '');
    if (log.isEmpty) continue;
    final day = _parseDate(_cell(row, date));
    final when = times[_cell(row, session)] ?? (day == null ? null : (DateTime(day.year, day.month, day.day), null));
    if (when == null) continue;
    final key = when.$1.toIso8601String();
    starts[key] = when;
    final done = groups.putIfAbsent(key, () => []);
    // JEFIT may write the exercise again at every set, each time with all the
    // sets so far: the longest one stays.
    final name = _cell(row, ex);
    final i = done.indexWhere((d) => d.$1 == name && '$log,'.startsWith('${d.$2},'));
    if (i < 0) {
      done.add((name, log));
    } else {
      done[i] = (name, log);
    }
  }
  final workouts = <ImportedWorkout>[];
  for (final MapEntry(:key, value: done) in groups.entries) {
    final read = <ImportedSet>[
      for (final (name, log) in done)
        // "40x8,40x8": weight and reps. Cardio has reps with decimals.
        if (!RegExp(r'x\s*\d+\.').hasMatch(log))
          for (final s in log.split(','))
            if (s.split('x') case [final weight, final reps])
              ?_set(name, reps: reps.trim(), weight: weight.trim(), lb: lb),
    ];
    if (read.isEmpty) continue;
    workouts.add(ImportedWorkout(title: 'JEFIT', start: starts[key]!.$1, end: starts[key]!.$2, sets: read));
  }
  return ImportedData(source: ImportSource.jefit, workouts: workouts);
}

// ---------------------------------------------------------------- Fitbod

/// Weights are always in kg, whatever the person uses in the app.
ImportedData _fitbod(CsvTable t) {
  final date = t.column(['date']);
  final ex = t.column(['exercise', 'exercise_name']);
  final reps = t.column(['reps']);
  final kg = t.column(['weight(kg)', 'weight_kg']);
  final secs = t.column(['duration(s)', 'duration_seconds']);
  final warmUp = t.column(['iswarmup']);
  final rows = [
    for (final row in t.rows)
      if (_cell(row, warmUp).toLowerCase() != 'true')
        if (_parseDate(_cell(row, date)) case final at?)
          if (_set(_cell(row, ex), reps: _cell(row, reps), seconds: _cell(row, secs), weight: _cell(row, kg), lb: false)
              case final s?)
            (at, s),
  ];
  // There is no workout column: a long gap begins another one.
  final groups = <List<(DateTime, ImportedSet)>>[];
  for (final row in rows) {
    final last = groups.lastOrNull?.last.$1;
    if (last == null || row.$1.difference(last).abs() > const Duration(hours: 2)) groups.add([]);
    groups.last.add(row);
  }
  return ImportedData(source: ImportSource.fitbod, workouts: [
    for (final g in groups) ImportedWorkout(title: 'Fitbod', start: g.first.$1, sets: [for (final (_, s) in g) s]),
  ]);
}

// ---------------------------------------------------------------- StrongLifts

/// One row for each exercise, with its sets side by side.
ImportedData _strongLifts(CsvTable t) {
  final date = t.column(['date (yyyy/mm/dd)', 'date']);
  final number = t.column(['workout']);
  final name = t.column(['workout name']);
  final ex = t.column(['exercise']);
  final from = t.column(['start time (h:mm)']);
  final to = t.column(['end time (h:mm)']);
  final sets = [
    for (var i = 1; t.has('set $i (reps)'); i++)
      (reps: t.column(['set $i (reps)']), kg: t.column(['set $i (kg)']), lb: t.column(['set $i (lb)'])),
  ];

  final groups = <String, List<List<String>>>{};
  for (final row in t.rows) {
    groups.putIfAbsent('${_cell(row, date)}|${_cell(row, number)}|${_cell(row, name)}', () => []).add(row);
  }
  final workouts = <ImportedWorkout>[];
  for (final rows in groups.values) {
    final day = _cell(rows.first, date);
    final start = _parseDate('$day ${_cell(rows.first, from)}') ?? _parseDate(day);
    if (start == null) continue;
    final read = <ImportedSet>[
      for (final row in rows)
        for (final s in sets)
          ?_set(_cell(row, ex), reps: _cell(row, s.reps), weight: _cell(row, s.kg >= 0 ? s.kg : s.lb), lb: s.kg < 0),
    ];
    if (read.isEmpty) continue;
    var end = _cell(rows.first, to).isEmpty ? null : _parseDate('$day ${_cell(rows.first, to)}');
    if (end != null && end.isBefore(start)) end = DateTime(end.year, end.month, end.day + 1, end.hour, end.minute);
    workouts.add(ImportedWorkout(
      title: _cell(rows.first, name).isEmpty ? 'StrongLifts' : _cell(rows.first, name),
      start: start,
      end: end,
      sets: read,
    ));
  }
  return ImportedData(source: ImportSource.stronglifts, workouts: workouts);
}

// ---------------------------------------------------------------- Alpha Progression

/// Not one table: a line for the workout (name, start, length), one for each
/// exercise ("1. Leg Extensions · Machine · 10 reps"), then its sets under
/// "#;KG;REPS". Null when [text] is something else.
ImportedData? _alphaProgression(String text) {
  final startOf = RegExp(r'^(\d{4})-(\d{2})-(\d{2}) (\d{1,2}):(\d{2})\s*([ap]m)?', caseSensitive: false);
  if (!RegExp(r'^"?#"?[;\t]', multiLine: true).hasMatch(text)) return null;
  final workouts = <ImportedWorkout>[];
  String? exercise;
  var columns = const <String>[];
  for (final row in CsvTable.records(text.replaceFirst('\uFEFF', ''), text.contains(';') ? ';' : '\t')) {
    final first = _cell(row, 0);
    if (startOf.firstMatch(_cell(row, 1)) case final m?) {
      var hour = int.parse(m[4]!);
      if (m[6]?.toLowerCase() == 'pm' && hour < 12) hour += 12;
      if (m[6]?.toLowerCase() == 'am' && hour == 12) hour = 0;
      final start = DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), hour, int.parse(m[5]!));
      // "1:05 hr", "45 min" or "38 sec".
      final length = _cell(row, 2).toLowerCase();
      final clock = RegExp(r'^(\d+):(\d{2})').firstMatch(length);
      final seconds = clock == null
          ? (_parseDuration(length)?.inSeconds ?? 0)
          : int.parse(clock[1]!) * 3600 + int.parse(clock[2]!) * 60;
      workouts.add(ImportedWorkout(
        title: first.isEmpty ? 'Alpha Progression' : first,
        start: start,
        end: seconds > 0 ? start.add(Duration(seconds: seconds)) : null,
        sets: [],
      ));
      exercise = null;
    } else if (RegExp(r'^\d+\.\s+(.+)$').firstMatch(first) case final m?) {
      final parts = m[1]!.split('·').map((p) => p.trim()).toList();
      exercise = parts.length > 2 ? '${parts.first} (${parts[1]})' : parts.first;
      columns = const [];
    } else if (first == '#') {
      columns = [for (final c in row) c.trim().toLowerCase()];
    } else if (exercise != null && workouts.isNotEmpty && columns.length > 2 && int.tryParse(first) != null) {
      final lb = columns[1].startsWith('lb');
      if (!lb && columns[1] != 'kg') continue; // cardio, by distance
      final timed = columns[2].startsWith('se');
      final s = _set(exercise,
          reps: timed ? '' : _cell(row, 2), seconds: timed ? _cell(row, 2) : '', weight: _cell(row, 1), lb: lb);
      if (s != null) workouts.last.sets.add(s);
    }
  }
  if (workouts.isEmpty) return null;
  return ImportedData(
    source: ImportSource.alphaProgression,
    workouts: [for (final w in workouts) if (w.sets.isNotEmpty) w],
  );
}

// ---------------------------------------------------------------- Generic CSV

ImportedData _generic(CsvTable t, bool lbByDefault) {
  final date = t.column(['date', 'data', 'datum', 'fecha', 'day', 'giorno', 'start_time', 'timestamp']);
  final ex = t.column(['exercise', 'esercizio', 'exercise name', 'exercise_name', 'name', 'nome', 'übung', 'ejercicio']);
  final reps = t.column(['reps', 'ripetizioni', 'repetitions', 'rip', 'wiederholungen', 'repeticiones']);
  final kg = t.column(['weight (kg)', 'weight_kg', 'kg', 'peso (kg)', 'peso_kg']);
  final lb = t.column(['weight (lbs)', 'weight_lbs', 'lbs', 'lb']);
  final plain = t.column(['weight', 'peso', 'gewicht', 'load', 'carico']);
  final secs = t.column(['seconds', 'secondi', 'duration_s', 'duration_seconds', 'time', 'tempo', 'duration', 'durata']);
  final muscle = t.column(['muscle', 'muscolo', 'category', 'categoria', 'body_part']);
  final title = t.column(['workout', 'workout name', 'workout_name', 'allenamento']);
  final type = t.column(['set_type', 'set type']);
  final unit = t.column(['unit', 'weight unit', 'weight_unit']);
  final incline = t.column(['incline']);
  if (date < 0 || ex < 0 || (reps < 0 && kg < 0 && lb < 0 && plain < 0 && secs < 0)) {
    throw const FormatException('Unknown CSV columns');
  }
  return ImportedData(
    source: ImportSource.generic,
    workouts: _byDay(t, 'Import', titleColumn: title, startColumn: t.column(['start_time']), endColumn: t.column(['end_time']), (row) {
      if (_isWarmUp(_cell(row, type))) return null;
      final u = _cell(row, unit).toLowerCase();
      final (weight, isLb) = kg >= 0
          ? (_cell(row, kg), false)
          : lb >= 0
              ? (_cell(row, lb), true)
              : (_cell(row, plain), u.isEmpty ? lbByDefault : u.startsWith('lb'));
      final seconds = _parseDuration(_cell(row, secs))?.inSeconds;
      return _set(_cell(row, ex),
          muscle: _cell(row, muscle), reps: _cell(row, reps), seconds: '${seconds ?? ''}', weight: weight, lb: isLb, incline: _cell(row, incline));
    }, date),
  );
}

// ---------------------------------------------------------------- helpers

/// "warmup", "WARMUP_SET", "Warm-up".
bool _isWarmUp(String type) => type.toLowerCase().replaceAll(RegExp('[^a-z]'), '').startsWith('warmup');

/// One workout per calendar day, or for each name in [titleColumn] and start
/// in [startColumn] that day.
List<ImportedWorkout> _byDay(
  CsvTable t,
  String title,
  ImportedSet? Function(List<String>) read,
  int dateColumn, {
  int titleColumn = -1,
  int startColumn = -1,
  int endColumn = -1,
}) {
  final days = <(DateTime, String), List<ImportedSet>>{};
  final ends = <(DateTime, String), DateTime?>{};
  for (final row in t.rows) {
    final d = _parseDate(_cell(row, dateColumn));
    if (d == null) continue;
    final s = read(row);
    if (s == null) continue;
    final name = _cell(row, titleColumn);
    final start = _parseDate(_cell(row, startColumn)) ?? DateTime(d.year, d.month, d.day);
    final key = (start, name.isEmpty ? title : name);
    days.putIfAbsent(key, () => []).add(s);
    ends.putIfAbsent(key, () => _parseDate(_cell(row, endColumn)));
  }
  return [
    for (final e in days.entries) ImportedWorkout(title: e.key.$2, start: e.key.$1, end: ends[e.key], sets: e.value),
  ];
}

String _cell(List<String> row, int i) => i >= 0 && i < row.length ? row[i].trim() : '';

/// A set from raw cells; null when it has neither reps nor a time, or no
/// exercise name.
ImportedSet? _set(String exercise, {String? muscle, String reps = '', String seconds = '', String weight = '', String incline = '', required bool lb}) {
  if (exercise.isEmpty) return null;
  final r = _number(reps)?.round();
  final s = _number(seconds)?.round();
  final w = _number(weight);
  if ((r ?? 0) <= 0 && (s ?? 0) <= 0) return null;
  final kg = w == null || w <= 0 ? null : (lb ? w * _lbToKg : w);
  final slope = _number(incline);
  return ImportedSet(
    exercise: exercise,
    muscle: muscle == null || muscle.isEmpty ? null : muscle,
    reps: (r ?? 0) > 0 ? r : null,
    seconds: (r ?? 0) > 0 ? null : s,
    weightKg: kg == null ? null : double.parse(kg.toStringAsFixed(2)),
    incline: slope == null || slope <= 0 ? null : slope,
  );
}

/// "12.5", "12,5" or "1,234.5".
double? _number(String s) {
  if (s.isEmpty) return null;
  var v = s.replaceAll(RegExp(r'[^0-9,.\-]'), '');
  if (v.contains(',') && v.contains('.')) {
    v = v.replaceAll(',', '');
  } else {
    v = v.replaceAll(',', '.');
  }
  return double.tryParse(v);
}

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, //
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  'gen': 1, 'mag': 5, 'giu': 6, 'lug': 7, 'ago': 8, 'set': 9, 'ott': 10, 'dic': 12,
};

/// ISO dates ("2026-12-21 18:00:00"), Hevy's "21 Dec 2026, 18:00" and
/// "Dec 21, 2026, 6:00 PM", "21/12/2026" (day first) and "2026/12/21".
DateTime? _parseDate(String s) {
  s = s.trim();
  if (s.isEmpty) return null;
  final iso = DateTime.tryParse(s);
  if (iso != null) return iso.isUtc ? iso.toLocal() : iso;

  int hour(String? h, String? ampm) {
    var v = int.tryParse(h ?? '') ?? 0;
    final p = ampm?.toLowerCase();
    if (p == 'pm' && v < 12) v += 12;
    if (p == 'am' && v == 12) v = 0;
    return v;
  }

  const time = r'(?:,?\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?)?';
  var m = RegExp(r'^(\d{1,2})\s+([A-Za-z]{3})[a-z]*\.?\s+(\d{4})' + time).firstMatch(s);
  if (m != null) {
    final month = _months[m[2]!.toLowerCase()];
    if (month == null) return null;
    return DateTime(int.parse(m[3]!), month, int.parse(m[1]!), hour(m[4], m[7]), int.parse(m[5] ?? '0'),
        int.parse(m[6] ?? '0'));
  }
  m = RegExp(r'^([A-Za-z]{3})[a-z]*\.?\s+(\d{1,2}),?\s+(\d{4})' + time).firstMatch(s);
  if (m != null) {
    final month = _months[m[1]!.toLowerCase()];
    if (month == null) return null;
    return DateTime(int.parse(m[3]!), month, int.parse(m[2]!), hour(m[4], m[7]), int.parse(m[5] ?? '0'),
        int.parse(m[6] ?? '0'));
  }
  m = RegExp(r'^(\d{4})[/.](\d{1,2})[/.](\d{1,2})' + time).firstMatch(s);
  if (m != null) {
    return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), hour(m[4], m[7]), int.parse(m[5] ?? '0'),
        int.parse(m[6] ?? '0'));
  }
  m = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{4})' + time).firstMatch(s);
  if (m != null) {
    return DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!), hour(m[4], m[7]), int.parse(m[5] ?? '0'),
        int.parse(m[6] ?? '0'));
  }
  return null;
}

/// "1h 5m", "45m", "1:02:30", "90" (seconds).
Duration? _parseDuration(String s) {
  s = s.trim().toLowerCase();
  if (s.isEmpty) return null;
  final plain = double.tryParse(s.replaceAll(',', '.'));
  if (plain != null) return plain > 0 ? Duration(seconds: plain.round()) : null;
  final clock = RegExp(r'^(\d+):(\d{2})(?::(\d{2}))?$').firstMatch(s);
  if (clock != null) {
    final parts = [clock[1], clock[2], clock[3]].whereType<String>().map(int.parse).toList();
    final secs = parts.length == 3 ? parts[0] * 3600 + parts[1] * 60 + parts[2] : parts[0] * 60 + parts[1];
    return secs > 0 ? Duration(seconds: secs) : null;
  }
  var secs = 0;
  for (final m in RegExp(r'(\d+)\s*([hms])').allMatches(s)) {
    final v = int.parse(m[1]!);
    secs += switch (m[2]) { 'h' => v * 3600, 'm' => v * 60, _ => v };
  }
  return secs > 0 ? Duration(seconds: secs) : null;
}
