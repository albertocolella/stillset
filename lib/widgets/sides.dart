import 'package:material_ui/material_ui.dart';

import '../l10n/side_names.dart';
import '../models/routine.dart';
import '../models/sides.dart';
import '../theme/stillset_theme.dart';
import 'common.dart';
import 'format.dart';

const _grey = TextStyle(fontSize: 14, height: 1.4, color: StillsetColors.textSecondary);

Future<T?> _showSheet<T>(BuildContext context, {required String title, required Widget child}) =>
    showModalBottomSheet<T>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Text(title, style: StillsetFonts.heading(22)), const SizedBox(height: 6), child],
          ),
        ),
      ),
    );

/// A setting about the two sides: its name, a hint, and what is chosen.
class SideSettingRow extends StatelessWidget {
  const SideSettingRow({super.key, required this.title, required this.hint, required this.value, required this.onTap});

  final String title;
  final String hint;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15)),
                      if (hint.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(hint, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (value.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 15, color: StillsetColors.textSecondary),
                    ),
                  ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
              ],
            ),
          ),
        ),
      );
}

/// The side to start from, chosen from two; null when closed.
Future<BodySide?> showSideChoice(
  BuildContext context, {
  required String title,
  String? hint,
  Limb limb = Limb.legs,
  bool whole = false,
  BodySide? selected,
  BodySide first = BodySide.right,
}) {
  final l = context.l10n;
  return _showSheet(
    context,
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hint != null) Text(hint, style: _grey),
        const SizedBox(height: 8),
        for (final side in [first, first.other])
          Builder(
            builder: (context) => ListTile(
              key: Key('side.${side.name}'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                whole ? l.sideName(side, limb) : l.sideShort(side, limb),
                style: const TextStyle(fontSize: 16),
              ),
              trailing: side == selected ? Icon(Icons.check_rounded, color: StillsetColors.work) : null,
              onTap: () => Navigator.pop(context, side),
            ),
          ),
      ],
    ),
  );
}

Widget _choices(BuildContext context, {required Limb limb, required SideChoice selected, required ValueChanged<SideChoice> onChanged, String? both, String keyPrefix = 'sides'}) {
  final l = context.l10n;
  return SegmentedChoice<SideChoice>(
    key: Key(keyPrefix),
    options: {
      SideChoice.left: l.sideShort(BodySide.left, limb),
      SideChoice.both: both ?? l.bothSides,
      SideChoice.right: l.sideShort(BodySide.right, limb),
    },
    selected: selected,
    onChanged: onChanged,
  );
}

/// "Lati da allenare": legs and arms apart. Every tap counts at once.
Future<void> showTrainedSides(BuildContext context, SidePrefs prefs, ValueChanged<SidePrefs> onChanged) =>
    _showSheet<void>(
      context,
      title: context.l10n.prefTrainedSides,
      child: StatefulBuilder(builder: (context, setState) {
        final l = context.l10n;
        void change(SidePrefs next) {
          setState(() => prefs = next);
          onChanged(next);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.trainedSidesBody, style: _grey),
            const SizedBox(height: 20),
            SectionLabel(l.groupLegs),
            const SizedBox(height: 8),
            _choices(
              context,
              keyPrefix: 'sides.legs',
              limb: Limb.legs,
              both: l.bothLimbs,
              selected: prefs.legs,
              onChanged: (v) => change(prefs.copyWith(legs: v)),
            ),
            const SizedBox(height: 18),
            SectionLabel(l.groupArms),
            const SizedBox(height: 8),
            _choices(
              context,
              keyPrefix: 'sides.arms',
              limb: Limb.arms,
              both: l.bothArms,
              selected: prefs.arms,
              onChanged: (v) => change(prefs.copyWith(arms: v)),
            ),
            const SizedBox(height: 18),
            Text(l.trainedSidesNote, style: _grey),
          ],
        );
      }),
    );

/// "Destra e sinistra" of one exercise of a routine: how its sets are split,
/// which sides to do and the first one. Every tap counts at once.
Future<void> showExerciseSides(
  BuildContext context,
  RoutineExercise exercise,
  SidePrefs prefs,
  ValueChanged<RoutineExercise> onChanged,
) =>
    _showSheet<void>(
      context,
      title: context.l10n.rightAndLeft,
      child: StatefulBuilder(builder: (context, setState) {
        final l = context.l10n;
        var e = exercise;
        void change(RoutineExercise next) {
          setState(() => exercise = next);
          onChanged(next);
        }

        final set = e.sets.first;
        final amount = set.reps != null ? '${set.reps}' : Fmt.duration(set.duration!);
        final limb = e.limb;
        Widget option(SideMode mode, String title, String hint) {
          final on = (e.sideMode ?? SideMode.together) == mode;
          return Semantics(
            button: true,
            selected: on,
            child: InkWell(
              key: Key('sides.mode.${mode.name}'),
              onTap: () => change(e.copyWith(sideMode: mode)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(hint, style: _grey),
                        ],
                      ),
                    ),
                    SizedBox(width: 32, child: on ? Icon(Icons.check_rounded, color: StillsetColors.work) : null),
                  ],
                ),
              ),
            ),
          );
        }

        final only = e.onlySide(prefs);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            option(SideMode.oneAtATime, l.sideModeOne, l.sideModeOneHint(amount)),
            option(SideMode.alternating, l.sideModeAlternating, l.sideModeAlternatingHint(amount)),
            option(SideMode.together, l.sideModeTogether, l.sideModeTogetherHint),
            if (e.isOneAtATime || e.isAlternating) ...[
              const SizedBox(height: 12),
              SectionLabel(l.sidesToDo),
              const SizedBox(height: 8),
              _choices(
                context,
                keyPrefix: 'sides.toDo',
                limb: limb,
                selected: e.sides ?? prefs.forLimb(limb),
                // The same as in Profilo follows Profilo, also later.
                onChanged: (v) => change(e.copyWith(sides: () => v == prefs.forLimb(limb) ? null : v)),
              ),
              if (e.sides == null) ...[const SizedBox(height: 6), Text(l.asInProfile, style: _grey)],
              if (only == null) ...[
                const SizedBox(height: 18),
                SectionLabel(l.prefStartSide),
                const SizedBox(height: 8),
                SegmentedChoice<BodySide>(
                  key: const Key('sides.first'),
                  options: {for (final side in BodySide.values) side: l.sideShort(side, limb)},
                  selected: e.startSide(prefs),
                  onChanged: (v) => change(e.copyWith(firstSide: () => v == prefs.first ? null : v)),
                ),
                if (e.firstSide == null) ...[const SizedBox(height: 6), Text(l.asInProfile, style: _grey)],
              ],
            ],
          ],
        );
      }),
    );

/// Asks once whether an exercise of a routine saved before the app could
/// split a set is to be split.
class AskSidesCard extends StatelessWidget {
  const AskSidesCard({super.key, required this.name, required this.sets, required this.onAnswer});

  final String name;

  /// What it becomes: "3 × 10 per lato".
  final String sets;
  final ValueChanged<SideMode> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final shape = OutlinedButton.styleFrom(minimumSize: const Size(0, 46));
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.askSidesTitle(name), style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
          const SizedBox(height: 6),
          Text(l.askSidesBody(sets), style: _grey),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('askSides.no'),
                  style: shape,
                  onPressed: () => onAnswer(SideMode.together),
                  child: Text(l.askSidesNo, textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('askSides.yes'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
                  onPressed: () => onAnswer(SideMode.oneAtATime),
                  child: Text(l.askSidesYes, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
