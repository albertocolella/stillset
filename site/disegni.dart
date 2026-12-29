// Writes the drawings of the site's demo, the only two that are shown there:
// img/disegno-corsa and img/disegno-squat, as .svg (one still pose) and .json
// (the whole movement).
//
// Usage: dart site/disegni.dart <folder of the drawings> <output folder>
//
// The drawings are in a private repository and are not open source, see
// NOTICE: site.yml runs this while it publishes, and nothing of it is committed.
import 'dart:convert';
import 'dart:io';

// The site is published without fetching the app's packages.
// ignore: avoid_relative_lib_imports
import '../lib/widgets/drawing_motion.dart';

const _shown = [
  (name: 'corsa', exercise: 'Running_Treadmill', body: 'male'),
  (name: 'squat', exercise: 'Barbell_Squat', body: 'female'),
];

const _rights = '2026 Alberto Colella, all rights reserved. Protected by copyright: do not copy, change or reuse.';

void main(List<String> args) {
  final [from, to] = args;
  for (final d in _shown) {
    final json = jsonDecode(File('$from/${d.exercise}.json').readAsStringSync()) as Map<String, Object?>;
    final poses = (json[d.body]! as List).cast<String>();
    File('$to/disegno-${d.name}.svg').writeAsStringSync(
      '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><!-- © $_rights -->'
      '<style>path{fill:none;stroke:#f4f4f5;stroke-width:3.4;stroke-linecap:round;stroke-linejoin:round}'
      '@media (max-width:100px){path{stroke-width:5}}</style><path d="${poses.first}"/></svg>',
    );
    // A whole turn has poses enough, and starts again from the first.
    final loops = json['loop'] == true;
    final all = loops ? [for (final p in poses) _write(Outline.parse(p))] : _filledIn(poses);
    File('$to/disegno-${d.name}.json').writeAsStringSync(jsonEncode({'©': _rights, if (loops) 'loop': true, 'pose': all}));
    stdout.writeln('${d.name}: ${poses.length} poses, ${all.length} with those in between');
  }
}

/// [poses] with two more between each and the next, as the app fills them in.
List<String> _filledIn(List<String> poses) {
  final steps = stepsBetween([for (final p in poses) [p]]);
  final outlines = [for (final p in poses) Outline.parse(p)];
  return [
    for (var i = 0; i < poses.length; i++) ...[
      _write(outlines[i]),
      if (i < steps.length)
        if (steps[i] case final s?) ...[
          _write(outlines[i], s.there.first, 1 / 3),
          _write(outlines[i + 1], s.back.first, 1 / 3),
        ],
    ],
  ];
}

/// The SVG path of [outline], to the half point, with every point moved by a
/// [part] of [steps].
String _write(Outline outline, [List<double>? steps, double part = 0]) {
  double at(int i) => ((outline.points[i] + (steps == null ? 0 : steps[i] * part)) * 2).round() / 2;
  final out = StringBuffer();
  var i = 0, x = 0.0, y = 0.0;
  for (final verb in outline.verbs) {
    if (verb == 0) x = y = 0;
    final numbers = [
      for (var k = i; k < i + 2 * (verb == 0 ? 1 : verb); k += 2) ...[at(k) - x, at(k + 1) - y],
    ];
    out
      ..write(switch (verb) { 0 => 'M', 1 => 'l', _ => 'c' })
      ..write(numbers.map((n) => n == n.roundToDouble() ? '${n.round()}' : '$n').join(' '));
    i += numbers.length;
    // The next line or curve starts from here; a move is absolute.
    x = at(i - 2);
    y = at(i - 1);
  }
  return out.toString();
}
