import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../workout/routine_changes.dart';
import 'common.dart';
import 'format.dart';

/// "Aggiornare la routine?" at the end of a workout: what was changed with
/// − and +, to save for the next time. Nothing is saved without its button.
class RoutineChangesCard extends StatefulWidget {
  const RoutineChangesCard({super.key, required this.changes, required this.units});

  final List<RoutineChange> changes;
  final UnitSystem units;

  @override
  State<RoutineChangesCard> createState() => _RoutineChangesCardState();
}

class _RoutineChangesCardState extends State<RoutineChangesCard> {
  /// With a single change the button alone is the choice.
  late final bool _single = widget.changes.length == 1;
  late final Set<RoutineChange> _ticked = {
    for (final c in widget.changes)
      if (_single || c.suggested) c,
  };
  bool _saved = false;

  void _save({required bool undo}) {
    unawaited(AppScope.of(context).applyRoutineChanges([..._ticked], undo: undo));
    setState(() => _saved = !undo);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    int routines(Iterable<RoutineChange> changes) => {for (final c in changes) c.routineId}.length;
    if (_saved) {
      return SurfaceCard(
        key: const Key('summary.routineUpdated'),
        padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
        // With large text "Annulla" goes below.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_rounded, color: StillsetColors.work),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l.routineUpdated(routines(_ticked)),
                      style: StillsetFonts.weight(const TextStyle(fontSize: 15), FontWeight.w600),
                    ),
                  ),
                ],
              ),
              TextButton(
                key: const Key('summary.undoRoutine'),
                onPressed: () => _save(undo: true),
                style: TextButton.styleFrom(foregroundColor: StillsetColors.textSecondary),
                child: Text(l.undo),
              ),
            ],
          ),
        ),
      );
    }
    final count = routines(widget.changes);
    return SurfaceCard(
      key: const Key('summary.routineChanges'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.updateRoutineTitle(count), style: StillsetFonts.heading(20)),
          const SizedBox(height: 4),
          Text(l.updateRoutineHint, style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
          const SizedBox(height: 8),
          for (final (i, c) in widget.changes.indexed) ...[
            if (count > 1 && (i == 0 || widget.changes[i - 1].routineId != c.routineId))
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 6 : 12, bottom: 2),
                child: Text(c.routineName.toUpperCase(), style: StillsetFonts.label()),
              ),
            _row(c),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('summary.updateRoutine'),
              onPressed: _ticked.isEmpty ? null : () => _save(undo: false),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: Text(l.updateRoutine(count), textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(RoutineChange c) {
    final l = context.l10n;
    final on = _ticked.contains(c);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.exerciseName(c.exerciseId, c.name),
                  style: StillsetFonts.weight(
                    TextStyle(fontSize: 15, color: on ? StillsetColors.textPrimary : StillsetColors.textSecondary),
                    FontWeight.w600,
                  ),
                ),
                if (c.addsSets) _values('${c.from.length}', l.setsCount(c.to.length), on: on),
                for (final (from, to, numbers) in c.lines)
                  if (Fmt.of(context).change(from, to, widget.units) case (final before, final after))
                    _values(before, after, where: l.changedSets(numbers.length, Fmt.ranges(numbers)), on: on),
              ],
            ),
          ),
          if (!_single) ...[const SizedBox(width: 12), _Tick(on: on)],
        ],
      ),
    );
    if (_single) return row;
    return MergeSemantics(
      child: Semantics(
        checked: on,
        child: InkWell(
          key: Key('summary.change.${c.routineId}.${c.index}'),
          onTap: () => setState(() => on ? _ticked.remove(c) : _ticked.add(c)),
          child: row,
        ),
      ),
    );
  }

  /// "20 kg × 10 → 22,5 kg × 8 · serie 2-4", "3 → 4 serie".
  Widget _values(String before, String after, {String? where, required bool on}) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text.rich(
          TextSpan(
            style: const TextStyle(fontSize: 13.5, color: StillsetColors.textSecondary),
            children: [
              TextSpan(text: '$before → '),
              TextSpan(
                text: after,
                style: StillsetFonts.weight(
                  TextStyle(color: on ? StillsetColors.work : StillsetColors.textSecondary),
                  FontWeight.w600,
                ),
              ),
              if (where != null) TextSpan(text: ' · $where'),
            ],
          ),
        ),
      );
}

class _Tick extends StatelessWidget {
  const _Tick({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: on ? StillsetColors.work : null,
          borderRadius: BorderRadius.circular(8),
          border: on ? null : Border.all(color: StillsetColors.textTertiary, width: 1.5),
        ),
        child: on ? const Icon(Icons.check_rounded, size: 20, color: StillsetColors.background) : null,
      );
}
