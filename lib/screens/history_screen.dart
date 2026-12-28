import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../history/history_stats.dart';
import '../models/profile.dart';
import '../pro/pro.dart';
import '../pro/pro_features.dart';
import '../pro/pro_screen.dart';
import '../theme/stillset_theme.dart';
import '../widgets/above_ring.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/home_tabs.dart';
import '../widgets/workout_visuals.dart';
import '../workout/session_log.dart';
import 'session_detail_screen.dart';
import 'week_recap_screen.dart';
import '../widgets/whole_words.dart';

/// The Storico tab: a week in the ring, done out of planned, its numbers and
/// its workouts. The bars below are the last weeks, and a finger on them
/// chooses which one to look at.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.units, this.clock = DateTime.now});

  final UnitSystem units;

  /// Fixed in tests.
  final DateTime Function() clock;

  static const weeks = 16;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  /// The Monday of the week chosen; null for the last one worth showing.
  DateTime? _picked;

  /// The ring fills, then the rest comes in.
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _wait ??= Timer(FillingRing.time * .7, _enter.forward);
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _enter.dispose();
    super.dispose();
  }

  void _open(WidgetBuilder page, {bool dialog = false}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(fullscreenDialog: dialog, builder: page));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final units = widget.units;
    final thisWeek = weekStart(widget.clock());
    final first = addDays(thisWeek, -7 * (HistoryScreen.weeks - 1));
    final stats = HistoryStats(state.sessions, plan: state.weekPlan);
    final last = stats.lastTrainedWeek(widget.clock());
    // Someone back after months starts from now.
    final monday = _picked ?? (stats.sessions.isEmpty || last.isBefore(first) ? thisWeek : last);
    final summary = stats.week(monday);
    final done = summary.sessions.length;
    final planned = summary.planned;
    // Half a week is not less than a whole one.
    final change = monday == thisWeek ? null : summary.volumeChange;
    final ofWeek = monday == thisWeek ? l.thisWeek : l.weekOf(fmt.weekRange(monday));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        FadeTransition(
          opacity: _enter,
          child: AboveRing(
            taken: HomeTabs.height + HomeTabs.top,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ofWeek.toUpperCase(),
                  style: StillsetFonts.label(color: monday == thisWeek ? StillsetColors.work : null),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Figure(value: Fmt.hoursMinutes(summary.activeTime), label: l.statTime),
                    _Figure(
                      value: fmt.volume(summary.volumeKg, units),
                      label: change == null ? l.statVolume : l.volumeChange(fmt.percentChange(change)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        FillingRing(
          key: const Key('history.ring'),
          progress: done == 0
              ? 0
              : planned == 0
                  ? 1
                  : done / planned,
          colors: RingColors.work,
          child: FadeTransition(
            opacity: _enter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$done', style: StillsetFonts.heading(68)),
                Text(
                  planned == 0 ? l.workoutsWord(done) : l.ofPlanned(planned),
                  style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeTransition(
          opacity: _enter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stats.sessions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(l.noSessions, style: TextStyle(color: StillsetColors.textSecondary)),
                )
              else ...[
                _Weeks(
                  counts: [
                    for (var w = 0; w < HistoryScreen.weeks; w++) stats.inWeek(addDays(first, 7 * w)).length,
                  ],
                  first: first,
                  selected: (HistoryScreen.weeks - 1 - (thisWeek.difference(monday).inHours / (24 * 7)).round())
                      .clamp(0, HistoryScreen.weeks - 1),
                  onSelect: (w) => setState(() => _picked = addDays(first, 7 * w)),
                ),
                const SizedBox(height: 10),
                for (final s in summary.sessions)
                  _SessionRow(
                    session: s,
                    label: fmt.dayShort(s.startedAt),
                    onTap: () => _open((_) => SessionDetailScreen(session: s, units: units)),
                  ),
                if (done > 0)
                  _LinkRow(
                    key: const Key('history.week'),
                    title: l.weekRecap,
                    detail: l.streakWeeks(summary.streak),
                    onTap: () => _open((_) => WeekRecapScreen(summary: summary, units: units), dialog: true),
                  ),
                _LinkRow(
                  key: const Key('history.all'),
                  title: l.allWorkouts,
                  onTap: () => _open((_) => _AllWorkoutsScreen(units: units)),
                ),
                const _ProgressRow(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One bar a week, as high as its workouts are many. A finger slides along
/// them; for screen readers it is a slider.
class _Weeks extends StatelessWidget {
  const _Weeks({required this.counts, required this.first, required this.selected, required this.onSelect});

  /// Workouts of each week, the oldest first.
  final List<int> counts;

  /// The Monday of the first one.
  final DateTime first;
  final int selected;
  final ValueChanged<int> onSelect;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final top = math.max(3, counts.reduce(math.max));
    String say(int w) => '${l.weekOf(fmt.weekRange(addDays(first, 7 * w)))}, ${counts[w]} ${l.workoutsWord(counts[w])}';

    void choose(int w) {
      if (w == selected || w < 0 || w >= counts.length) return;
      HapticFeedback.selectionClick();
      onSelect(w);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final step = box.maxWidth / counts.length;
        void at(Offset local) => choose((local.dx / step).floor().clamp(0, counts.length - 1));
        return Semantics(
          slider: true,
          label: l.tabHistory,
          value: say(selected),
          increasedValue: selected + 1 < counts.length ? say(selected + 1) : null,
          decreasedValue: selected > 0 ? say(selected - 1) : null,
          onIncrease: selected + 1 < counts.length ? () => choose(selected + 1) : null,
          onDecrease: selected > 0 ? () => choose(selected - 1) : null,
          excludeSemantics: true,
          child: GestureDetector(
            key: const Key('history.weeks'),
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => at(d.localPosition),
            onHorizontalDragStart: (d) => at(d.localPosition),
            onHorizontalDragUpdate: (d) => at(d.localPosition),
            child: Column(
              children: [
                SizedBox(
                  height: _height,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (w, n) in counts.indexed)
                        Expanded(
                          child: Container(
                            height: n == 0 ? 4 : _height * n / top,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: w == selected
                                  ? StillsetColors.work
                                  : n == 0
                                      ? StillsetColors.surfaceRaised
                                      : StillsetColors.set.history.first,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(16),
                  child: Stack(
                    children: [
                      for (var w = 0; w < counts.length; w++)
                        if (_startsMonth(addDays(first, w * 7)))
                          Positioned(
                            left: w * step + 3,
                            child: Text(
                              fmt.monthShort(addDays(first, w * 7 + 6)),
                              style: TextStyle(fontSize: 11, color: StillsetColors.textTertiary),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Whether the week starting [monday] holds the 1st of a month.
  static bool _startsMonth(DateTime monday) => addDays(monday, 6).month != monday.month || monday.day == 1;
}

/// Every workout saved, the latest first, month by month.
class _AllWorkoutsScreen extends StatelessWidget {
  const _AllWorkoutsScreen({required this.units});

  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final list = HistoryStats(state.sessions, plan: state.weekPlan).sessions.reversed.toList();
    bool opensMonth(int i) => i == 0 || !DateUtils.isSameMonth(list[i].startedAt, list[i - 1].startedAt);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(context.l10n.allWorkouts, style: StillsetFonts.heading(20))),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final row = _SessionRow(
              session: list[i],
              label: fmt.dayShort(list[i].startedAt),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => SessionDetailScreen(session: list[i], units: units)),
              ),
            );
            if (!opensMonth(i)) return row;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                SectionLabel(fmt.monthOf(list[i].startedAt)),
                row,
              ],
            );
          },
        ),
      ),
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
            Icon(Icons.trending_up_rounded, color: StillsetColors.work),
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
                  Text(l.progressHint, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: StillsetFonts.heading(26)),
          ),
          const SizedBox(height: 2),
          WholeWords(label, style: TextStyle(fontSize: 12, color: StillsetColors.textSecondary)),
        ],
      ),
    ),
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({super.key, required this.title, this.detail, required this.onTap});

  final String title;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: StillsetColors.border))),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: StillsetFonts.weight(
                        TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                        FontWeight.w600,
                      ),
                    ),
                    if (detail case final detail?)
                      Text(detail, style: TextStyle(fontSize: 13, color: StillsetColors.work)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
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
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: StillsetColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(label, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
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
                    style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
