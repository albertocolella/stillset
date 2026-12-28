import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'common.dart';
import 'first_run_guide.dart';
import 'format.dart';

/// "Giorni", L M M G V S D: the weekdays of a routine.
class DayCircles extends StatelessWidget {
  const DayCircles({super.key, required this.days, required this.onChanged});

  final Set<int> days;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final all = days.length == 7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SectionLabel(l.routineDays)),
            TextButton(
              key: const Key('routine.allDays'),
              onPressed: all ? null : () => onChanged({1, 2, 3, 4, 5, 6, 7}),
              child: Text(l.allDays),
            ),
          ],
        ),
        Row(children: [for (var d = 1; d <= 7; d++) Expanded(child: _circle(context, fmt, d))]),
      ],
    );
  }

  Widget _circle(BuildContext context, Fmt fmt, int day) {
    final lit = days.contains(day);
    void onTap() => onChanged(lit ? days.difference({day}) : {...days, day});
    return Semantics(
      button: true,
      selected: lit,
      label: fmt.weekday(day),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('routine.day.$day'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 40),
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // During the guide lime is only for what to tap.
                    color: switch (lit) {
                      true => GuideScope.running(context) ? StillsetColors.textPrimary : StillsetColors.work,
                      false => StillsetColors.surface,
                    },
                    border: lit ? null : Border.all(color: StillsetColors.border, width: 2),
                  ),
                  child: FittedBox(
                    child: Text(
                      fmt.weekdayLetter(day),
                      style: StillsetFonts.weight(
                        TextStyle(fontSize: 16, color: lit ? StillsetColors.background : StillsetColors.textSecondary),
                        FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
