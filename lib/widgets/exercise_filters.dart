import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/stillset_theme.dart';
import 'common.dart';
import 'exercise_placeholder.dart';
import 'first_run_guide.dart';
import 'format.dart';

/// The filters of the exercise list, side by side. Each is as wide as its
/// label asks, so that short names leave room to the long ones.
class FilterRow extends StatelessWidget {
  const FilterRow(this.filters, {super.key});

  final List<FilterButton> filters;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final (i, f) in filters.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(flex: f.label.length + (f.count > 1 ? 9 : 7), child: f),
          ],
        ],
      );
}

/// A filter of the exercise list: its name, or the one thing chosen in it, or
/// its name and how many are. Opens its choices.
class FilterButton extends StatelessWidget {
  FilterButton({super.key, required String name, required List<String> chosen, required this.onTap})
      : label = chosen.length == 1 ? chosen.single : name,
        count = chosen.length;

  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    final color = active ? GuideScope.chosen(context) : StillsetColors.textPrimary;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? Color.alphaBlend(color.withValues(alpha: .1), StillsetColors.surface) : StillsetColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: active ? color : StillsetColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
            child: Row(
              children: [
                Expanded(
                  // Three in a row: a long word shrinks rather than being cut.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.4,
                      child: Text(
                        count > 1 ? '$label  $count' : label,
                        maxLines: 1,
                        style: TextStyle(fontWeight: FontWeight.w600, color: color),
                      ),
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, size: 18, color: active ? color : StillsetColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What an option can be narrowed to, with a line that explains each.
typedef FilterParts<T> = Map<T, ({String label, String hint})>;

/// The choices of one filter, as tiles; more than one can be on. [onChanged]
/// is told at every tap and [count] says how many exercises are left.
///
/// An option with [parts] opens them under its row once it is on: with none
/// of them on it counts whole, otherwise only for those.
Future<void> showFilterSheet<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required Set<T> chosen,
  Map<T, FilterParts<T>> parts = const {},
  Equipment? Function(T option)? outline,
  required int Function() count,
  required ValueChanged<Set<T>> onChanged,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: StillsetColors.surface,
      builder: (_) => _FilterSheet<T>(
        title: title,
        options: options,
        initial: chosen,
        parts: parts,
        outline: outline,
        count: count,
        onChanged: onChanged,
      ),
    );

class _FilterSheet<T> extends StatefulWidget {
  const _FilterSheet({
    required this.title,
    required this.options,
    required this.initial,
    required this.parts,
    required this.outline,
    required this.count,
    required this.onChanged,
  });

  final String title;
  final Map<T, String> options;
  final Set<T> initial;
  final Map<T, FilterParts<T>> parts;
  final Equipment? Function(T option)? outline;
  final int Function() count;
  final ValueChanged<Set<T>> onChanged;

  @override
  State<_FilterSheet<T>> createState() => _FilterSheetState<T>();
}

class _FilterSheetState<T> extends State<_FilterSheet<T>> {
  late final _chosen = {...widget.initial};

  void _change(VoidCallback change) => setState(() {
        change();
        widget.onChanged({..._chosen});
      });

  /// An option that goes off takes its parts with it.
  void _toggle(T option) => _change(() {
        if (_chosen.remove(option)) {
          _chosen.removeAll(_parts(option).keys);
        } else {
          _chosen.add(option);
        }
      });

  FilterParts<T> _parts(T option) => widget.parts[option] ?? const {};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final entries = widget.options.entries.toList();
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(child: Text(widget.title, style: StillsetFonts.heading(22))),
                  if (_chosen.isNotEmpty)
                    TextButton(
                      key: const Key('filter.clear'),
                      onPressed: () => _change(_chosen.clear),
                      child: Text(l.filterClear),
                    ),
                ],
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i += 3) ...[
                    _row(3, [for (final e in entries.skip(i).take(3)) _tile(e.key, e.value)]),
                    for (final e in entries.skip(i).take(3))
                      if (_chosen.contains(e.key) && _parts(e.key).isNotEmpty) _partsOf(e.key, e.value),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: GradientButton(
              key: const Key('filter.show'),
              label: l.showNExercises(widget.count()),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  /// [columns] tiles side by side, as tall as the tallest.
  Widget _row(int columns, List<Widget> tiles) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: i < tiles.length ? tiles[i] : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );

  Widget _partsOf(T option, String name) {
    final l = context.l10n;
    final parts = _parts(option).entries.toList();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: StillsetColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
            child: Text(
              parts.any((p) => _chosen.contains(p.key)) ? l.muscleGroupOnly(name) : l.muscleGroupWhole(name),
              style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
            ),
          ),
          for (var i = 0; i < parts.length; i += 2)
            _row(2, [for (final p in parts.skip(i).take(2)) _tile(p.key, p.value.label, hint: p.value.hint)]),
        ],
      ),
    );
  }

  Widget _tile(T option, String label, {String? hint}) {
    final on = _chosen.contains(option);
    final accent = StillsetColors.work;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on
            ? Color.alphaBlend(accent.withValues(alpha: .1), StillsetColors.surfaceRaised)
            : StillsetColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: on ? accent : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _toggle(option),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: hint == null ? 12 : 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.outline != null) ...[
                  SizedBox.square(
                    dimension: 48,
                    // Typed by hand: no drawing of its own.
                    child: switch (widget.outline!(option)) {
                      final q? => EquipmentOutline(equipment: q, color: on ? accent : StillsetColors.textSecondary),
                      null => Icon(Icons.sell_outlined, size: 26, color: on ? accent : StillsetColors.textSecondary),
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                // Three tiles in a row leave little room for larger text.
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: _wholeWord(
                    label,
                    oneLine: hint != null,
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: hint == null ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: on ? accent : StillsetColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (hint != null)
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hint,
                        maxLines: 1,
                        style: const TextStyle(fontSize: 12, color: StillsetColors.textSecondary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A single word shrinks to its tile rather than breaking in two, and so
  /// does what stays on [oneLine].
  Widget _wholeWord(String label, Widget text, {bool oneLine = false}) =>
      label.contains(' ') && !oneLine ? text : FittedBox(fit: BoxFit.scaleDown, child: text);
}
