import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../history/history_stats.dart';
import '../models/profile.dart';
import '../pro/pro.dart';
import '../pro/pro_features.dart';
import '../pro/pro_screen.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../workout/session_log.dart';
import 'session_detail_screen.dart';
import 'week_recap_screen.dart';
import '../widgets/whole_words.dart';

/// The Storico tab: a heatmap of the last weeks, the week's numbers and the
/// list of workouts.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.units, this.today});

  final UnitSystem units;

  /// Fixed in tests; the real date otherwise.
  final DateTime? today;

  static const weeks = 17;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final now = today ?? DateTime.now();
    final stats = HistoryStats(state.sessions, plan: state.weekPlan);
    final thisWeek = weekStart(now);
    // The running week once it has a workout, otherwise the one before.
    final shown = stats.inWeek(thisWeek).isNotEmpty ? thisWeek : addDays(thisWeek, -7);
    final summary = stats.week(shown);
    final streak = stats.currentStreak(now);
    final list = stats.sessions.reversed.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      children: [
        Text(l.historyTitle, style: StillsetFonts.heading(32)),
        const SizedBox(height: 18),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(l.lastWeeks(weeks).toUpperCase(), style: StillsetFonts.label()),
                  if (streak > 0)
                    Text(l.streakWeeks(streak), style: const TextStyle(fontSize: 12, color: StillsetColors.work)),
                ],
              ),
              const SizedBox(width: double.infinity, height: 14),
              _Heatmap(stats: stats, today: now, weeks: weeks),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _WeekCard(
          summary: summary,
          units: units,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => WeekRecapScreen(summary: summary, units: units),
            ),
          ),
        ),
        if (list.isNotEmpty) const _ProgressRow(),
        const SizedBox(height: 24),
        SectionLabel(l.sessions),
        const SizedBox(height: 6),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l.noSessions, style: const TextStyle(color: StillsetColors.textSecondary)),
          ),
        for (final s in list.take(60))
          _SessionRow(
            session: s,
            label: fmt.dayShort(s.startedAt),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SessionDetailScreen(session: s, units: units),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Progressi": the charts of a build that has them, or what Pro offers until
/// it is bought. A build without them shows nothing.
class _ProgressRow extends StatelessWidget {
  const _ProgressRow();

  @override
  Widget build(BuildContext context) {
    final charts = ProFeaturesScope.maybeOf(context);
    final pro = ProScope.of(context);
    if (charts is! ProCharts || !(pro.available || pro.unlocked)) return const SizedBox.shrink();
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SurfaceCard(
        key: const Key('history.progress'),
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => pro.unlocked ? (charts as ProCharts).progress(context) : const ProScreen(),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.trending_up_rounded, color: StillsetColors.work),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l.progressTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      if (!pro.unlocked) const ProBadge(),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(l.progressHint, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.stats, required this.today, required this.weeks});

  final HistoryStats stats;
  final DateTime today;
  final int weeks;

  static const _levels = [StillsetColors.surfaceRaised, Color(0xFF2F5B2B), Color(0xFF6CC24A), StillsetColors.work];

  @override
  Widget build(BuildContext context) {
    final fmt = Fmt.of(context);
    final perDay = stats.setsPerDay();
    final first = addDays(weekStart(today), -7 * (weeks - 1));
    final day = DateTime(today.year, today.month, today.day);

    return LayoutBuilder(
      builder: (context, c) {
        const gap = 4.0;
        final cell = ((c.maxWidth - gap * (weeks - 1)) / weeks).clamp(6.0, 18.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var w = 0; w < weeks; w++) ...[
                  if (w > 0) const SizedBox(width: gap),
                  Column(
                    children: [
                      for (var d = 0; d < 7; d++) ...[
                        if (d > 0) const SizedBox(height: gap),
                        _cell(addDays(first, w * 7 + d), day, perDay, cell),
                      ],
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(14),
              child: Stack(
                children: [
                  for (var w = 0; w < weeks; w++)
                    if (_startsMonth(addDays(first, w * 7)))
                      Positioned(
                        left: w * (cell + gap),
                        child: Text(
                          fmt.monthShort(addDays(first, w * 7 + 6)),
                          style: const TextStyle(fontSize: 11, color: StillsetColors.textTertiary),
                        ),
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Whether the week starting [monday] holds the 1st of a month.
  static bool _startsMonth(DateTime monday) {
    final sunday = addDays(monday, 6);
    return sunday.month != monday.month || monday.day == 1;
  }

  Widget _cell(DateTime date, DateTime today, Map<DateTime, int> perDay, double size) {
    final future = date.isAfter(today);
    final level = HistoryStats.level(perDay[date] ?? 0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: future ? Colors.transparent : _levels[level],
        borderRadius: BorderRadius.circular(size * 0.22),
        border: future ? Border.all(color: StillsetColors.border) : null,
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.summary, required this.units, required this.onTap});

  final WeekSummary summary;
  final UnitSystem units;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final change = summary.volumeChange;
    return Semantics(
      button: true,
      label: l.openWeekRecap,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: StillsetGradients.work),
        padding: const EdgeInsets.all(1.5),
        child: Material(
          color: StillsetColors.surface,
          borderRadius: BorderRadius.circular(18.5),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('history.week'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.weekOf(fmt.weekRange(summary.start)).toUpperCase(), style: StillsetFonts.label()),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Figure(
                        value: summary.planned > 0
                            ? '${summary.sessions.length}/${summary.planned}'
                            : '${summary.sessions.length}',
                        label: l.statWorkouts,
                        color: StillsetColors.work,
                      ),
                      _Figure(value: Fmt.hoursMinutes(summary.activeTime), label: l.statTime),
                      _Figure(
                        value: change == null ? fmt.volume(summary.volumeKg, units) : fmt.percentChange(change),
                        label: l.statVolume,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: StillsetFonts.heading(26, color: color)),
          ),
          const SizedBox(height: 2),
          WholeWords(label, style: const TextStyle(fontSize: 12, color: StillsetColors.textSecondary)),
        ],
      ),
    ),
  );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.label, required this.onTap});

  final SessionLog session;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fmt = Fmt.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: StillsetColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(label, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.sessionLine(
                      Fmt.hoursMinutes(session.activeTime),
                      fmt.exercises(session.completedExercises),
                    ),
                    style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
