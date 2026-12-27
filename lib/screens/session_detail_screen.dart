import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../l10n/side_names.dart';
import '../models/exercise_sides.dart';
import '../models/profile.dart';
import '../models/sides.dart';
import '../theme/stillset_theme.dart';
import '../widgets/format.dart';
import '../workout/session_log.dart';

/// One past workout: when, how long, and every set grouped by exercise.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.session, required this.units});

  final SessionLog session;
  final UnitSystem units;

  Future<void> _delete(BuildContext context) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteWorkoutTitle),
        content: Text(l.deleteWorkoutBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await AppScope.of(context).deleteSession(session.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final groups = <String, List<PerformedSet>>{};
    for (final s in session.sets) {
      groups.putIfAbsent(s.exerciseId, () => []).add(s);
    }
    final start = TimeOfDay.fromDateTime(session.startedAt).format(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        actions: [
          PopupMenuButton<String>(
            tooltip: l.moreOptions,
            onSelected: (_) => _delete(context),
            itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text(l.deleteWorkout))],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(session.title, style: StillsetFonts.heading(28)),
          const SizedBox(height: 4),
          Text(
            '${toCapitalized(fmt.date(session.startedAt))} · $start · ${Fmt.hoursMinutes(session.activeTime)}',
            style: const TextStyle(color: StillsetColors.textSecondary),
          ),
          const SizedBox(height: 20),
          for (final entry in groups.entries) ...[
            Text(context.exerciseName(entry.value.first.exerciseId, entry.value.first.name), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            for (final sides in wholeSets(entry.value))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${sides.first.setIndex + 1}',
                        style: const TextStyle(color: StillsetColors.textTertiary),
                      ),
                    ),
                    Expanded(child: Text(_set(sides, fmt), style: const TextStyle(fontSize: 15))),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  /// "× 10 · 20 kg", or side by side: "Destra 10 · Sinistra 8 · 20 kg". The
  /// weight goes with each side when it was not the same.
  String _set(List<PerformedSet> sides, Fmt fmt) {
    final first = sides.first;
    String? weight(PerformedSet s) => s.weightKg == null ? null : fmt.weight(s.weightKg!, units);
    if (first.side == null) {
      return [
        if (first.reps != null) '× ${first.reps}',
        if (first.duration != null) Fmt.duration(first.duration!),
        ?weight(first),
      ].join(' · ');
    }
    final limb = sidesById[first.exerciseId]?.limb ?? Limb.trunk;
    final same = sides.every((s) => s.weightKg == first.weightKg);
    return [
      for (final s in sides)
        [
          fmt.l10n.sideShort(s.side!, limb),
          s.reps != null ? '${s.reps}' : Fmt.duration(s.duration ?? Duration.zero),
          if (!same) '× ${weight(s) ?? '—'}',
        ].join(' '),
      if (same) ?weight(first),
    ].join(' · ');
  }

  static String toCapitalized(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
