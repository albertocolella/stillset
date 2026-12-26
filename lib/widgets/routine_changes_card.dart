import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../workout/routine_changes.dart';
import 'common.dart';
import 'format.dart';

/// "Aggiornare la routine?" at the end of a workout: what was changed, each
/// with a button to save it for next time. Tapped again, it is taken back.
class RoutineChangesCard extends StatefulWidget {
  const RoutineChangesCard({super.key, required this.changes, required this.units});

  final List<RoutineChange> changes;
  final UnitSystem units;

  @override
  State<RoutineChangesCard> createState() => _RoutineChangesCardState();
}

class _RoutineChangesCardState extends State<RoutineChangesCard> {
  final Set<RoutineChange> _saved = {};

  /// Whether the last tap saved a change or took it back; null before any.
  bool? _lastSaved;

  /// Makes the message appear again when it says the same.
  int _taps = 0;

  void _toggle(RoutineChange change) {
    final undo = _saved.contains(change);
    unawaited(AppScope.of(context).applyRoutineChange(change, undo: undo));
    setState(() {
      undo ? _saved.remove(change) : _saved.add(change);
      _lastSaved = !undo;
      _taps++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final routines = {for (final c in widget.changes) c.routineId}.length;
    return SurfaceCard(
      key: const Key('summary.routineChanges'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.updateRoutineTitle(routines), style: StillsetFonts.heading(20)),
          const SizedBox(height: 4),
          _message(),
          const SizedBox(height: 8),
          for (final (i, c) in widget.changes.indexed) ...[
            if (routines > 1 && (i == 0 || widget.changes[i - 1].routineId != c.routineId))
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 6 : 12, bottom: 2),
                child: Text(c.routineName.toUpperCase(), style: StillsetFonts.label()),
              ),
            _row(c),
          ],
        ],
      ),
    );
  }

  /// What saving does, then what the last tap did. It stays in the card, so it
  /// covers no button and quick taps don't queue messages.
  Widget _message() {
    final l = context.l10n;
    final (text, color) = switch (_lastSaved) {
      null => (l.updateRoutineHint, StillsetColors.textSecondary),
      true => (l.routineUpdated, StillsetColors.work),
      false => (l.routineChangeUndone, StillsetColors.textSecondary),
    };
    return Semantics(
      liveRegion: _lastSaved != null,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_taps),
        tween: Tween(begin: _taps == 0 ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 300),
        builder: (context, shown, child) => Opacity(opacity: shown, child: child),
        // The first message, the longest, keeps its place: the rows below
        // don't move under the finger.
        child: Stack(
          children: [
            ExcludeSemantics(
              child: Opacity(opacity: 0, child: Text(l.updateRoutineHint, style: const TextStyle(fontSize: 14))),
            ),
            Text(text, key: const Key('summary.routineMessage'), style: TextStyle(fontSize: 14, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _row(RoutineChange c) {
    final l = context.l10n;
    final saved = _saved.contains(c);
    return MergeSemantics(
      child: Semantics(
        button: true,
        toggled: saved,
        hint: saved ? l.undo : l.updateRoutine,
        child: InkWell(
          key: Key('summary.change.${c.routineId}.${c.index}'),
          onTap: () => _toggle(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: _change(c)),
                const SizedBox(width: 10),
                _SaveMark(saved: saved),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _change(RoutineChange c) {
    final l = context.l10n;
    if (c.swap case (final from, final to)) {
      final grey = TextStyle(fontSize: 13.5, color: StillsetColors.textSecondary);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.exerciseName(from.exerciseId, from.name), style: grey),
          const SizedBox(height: 2),
          Text(
            '→ ${context.exerciseName(to.exerciseId, to.name)}',
            style: StillsetFonts.weight(const TextStyle(fontSize: 15), FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(Fmt.of(context).sets(to, widget.units), style: grey),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.exerciseName(c.exerciseId, c.name),
          style: StillsetFonts.weight(const TextStyle(fontSize: 15), FontWeight.w600),
        ),
        if (c.addsSets) _values('${c.from.length}', l.setsCount(c.to.length)),
        for (final (from, to, numbers) in c.lines)
          if (Fmt.of(context).change(from, to, widget.units) case (final before, final after))
            _values(before, after, where: l.changedSets(numbers.length, Fmt.ranges(numbers))),
      ],
    );
  }

  /// "20 kg × 10 → 22,5 kg × 8 · serie 2-4", "3 → 4 serie".
  Widget _values(String before, String after, {String? where}) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text.rich(
          TextSpan(
            style: const TextStyle(fontSize: 13.5, color: StillsetColors.textSecondary),
            children: [
              TextSpan(text: '$before → '),
              TextSpan(
                text: after,
                style: StillsetFonts.weight(const TextStyle(color: StillsetColors.textPrimary), FontWeight.w600),
              ),
              // Kept together when the line is too long.
              if (where != null) TextSpan(text: ' ·\u00a0${where.replaceAll(' ', '\u00a0')}'),
            ],
          ),
        ),
      );
}

/// Two circling arrows in an outlined circle, then a tick on solid lime once saved.
/// The whole row takes the tap.
class _SaveMark extends StatelessWidget {
  const _SaveMark({required this.saved});

  final bool saved;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: saved ? StillsetColors.work : StillsetColors.work.withValues(alpha: 0),
          border: Border.all(color: saved ? StillsetColors.work : StillsetColors.textSecondary, width: 1.5),
        ),
        child: Icon(
          saved ? Icons.check_rounded : Icons.sync_rounded,
          size: 22,
          color: saved ? StillsetColors.background : StillsetColors.textPrimary,
        ),
      );
}
