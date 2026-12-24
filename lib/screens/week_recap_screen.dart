import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../history/history_stats.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/workout_visuals.dart';
import '../widgets/whole_words.dart';

/// The Monday recap of the week just ended; also opened from the Storico tab.
class WeekRecapScreen extends StatelessWidget {
  const WeekRecapScreen({super.key, required this.summary, required this.units, this.onSeeNewWeek});

  final WeekSummary summary;
  final UnitSystem units;

  /// Shown as the bottom button when the recap opens by itself on Monday.
  final VoidCallback? onSeeNewWeek;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final done = summary.sessions.length;
    final planned = summary.planned;
    final change = summary.volumeChange;
    final better = summary.improvements;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  key: const Key('recap.close'),
                  tooltip: l.close,
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: StillsetColors.surface,
                    side: const BorderSide(color: StillsetColors.border),
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (onSeeNewWeek != null) Text(l.recapHeader.toUpperCase(), style: StillsetFonts.label()),
                    const SizedBox(height: 6),
                    Text(l.recapTitle(fmt.weekRange(summary.start)), style: StillsetFonts.heading(30)),
                    const SizedBox(height: 24),
                    Center(
                      child: SizedBox(
                        width: 220,
                        child: ProgressRing(
                          progress: planned == 0 ? (done > 0 ? 1 : 0) : done / planned,
                          colors: RingColors.work,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(planned == 0 ? '$done' : '$done/$planned', style: StillsetFonts.heading(52)),
                              Text(l.workoutsDone,
                                  style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _Stat(value: Fmt.hoursMinutes(summary.activeTime), label: l.totalTime),
                        _Stat(
                          value: fmt.volume(summary.volumeKg, units),
                          label: change == null ? l.statVolume : l.volumeChange(fmt.percentChange(change)),
                        ),
                        _Stat(value: '${summary.streak}', label: l.weeksInARow),
                      ],
                    ),
                    if (better.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.improvements(better.length).toUpperCase(), style: StillsetFonts.label(color: StillsetColors.amber)),
                            for (final i in better) ...[
                              const SizedBox(height: 6),
                              Text(
                                l.improvementText(
                                  context.exerciseName(i.best.exerciseId, i.best.name),
                                  fmt.performed(i.best, units),
                                  fmt.beaten(i.previous, i.best, units),
                                ),
                                style: const TextStyle(fontSize: 15, height: 1.4),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onSeeNewWeek != null)
                GradientButton(key: const Key('recap.newWeek'), label: l.seeNewWeek, onPressed: onSeeNewWeek),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
          children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: StillsetFonts.heading(24))),
            const SizedBox(height: 2),
            WholeWords(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: StillsetColors.textSecondary)),
          ],
        ),
        ),
      );
}
