import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/week_plan.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/hold_button.dart';

/// "Metti in pausa": the day training starts again, within a week, and what
/// stops meanwhile. Simple, but it takes a choice and a long press, so that
/// it is decided and not a way out of tonight's workout.
class PauseScreen extends StatefulWidget {
  const PauseScreen({super.key, required this.now});

  final DateTime now;

  @override
  State<PauseScreen> createState() => _PauseScreenState();
}

class _PauseScreenState extends State<PauseScreen> {
  DateTime? _back;

  /// The button was let go too early: maybe holding is the hard part.
  bool _otherWay = false;

  DateTime _dayAfter(int days) => DateTime(widget.now.year, widget.now.month, widget.now.day + days);

  Future<void> _pause() async {
    final navigator = Navigator.of(context);
    await AppScope.of(context).pauseUntil(_back!, now: widget.now);
    if (mounted) navigator.pop();
  }

  Future<void> _confirm() async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.pauseConfirm),
        scrollable: true,
        content: Text('${l.pauseFromTomorrow} ${l.pausedBack(Fmt.of(context).date(_back!))}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            key: const Key('pause.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.pauseStart),
          ),
        ],
      ),
    );
    if (yes == true && mounted) await _pause();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final today = state.trainedOn(widget.now) ? '' : state.planNames(state.weekPlan.dueOn(widget.now));
    final stops = <(DateTime, String)>[
      if (_back case final back?)
        for (var d = 1; _dayAfter(d).isBefore(back); d++)
          if (state.planNames(state.weekPlan.forDate(_dayAfter(d))) case final names when names.isNotEmpty)
            (_dayAfter(d), names),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text(l.pauseTitle, style: StillsetFonts.heading(20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(l.pauseQuestion, style: StillsetFonts.heading(28)),
          const SizedBox(height: 8),
          Text(
            [l.pauseFromTomorrow, if (today.isNotEmpty) l.pauseTodayStays(today)].join(' '),
            style: const TextStyle(fontSize: 14, height: 1.4, color: StillsetColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tomorrow is the first day of pause, so the day after is the
              // first to come back on.
              for (var d = 2; d <= Pause.maxDays + 1; d++) Expanded(child: _day(fmt, _dayAfter(d))),
            ],
          ),
          if (stops.isNotEmpty) ...[
            const SizedBox(height: 28),
            SectionLabel(l.pauseStops),
            for (final (date, names) in stops)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: '${fmt.dayShort(date)}   ',
                      style: const TextStyle(color: StillsetColors.textSecondary),
                    ),
                    TextSpan(text: names, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                  style: const TextStyle(fontSize: 15),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_otherWay && _back != null)
              TextButton(
                key: const Key('pause.otherWay'),
                onPressed: _confirm,
                style: TextButton.styleFrom(foregroundColor: StillsetColors.textSecondary),
                child: Text(l.pauseOtherWay, textAlign: TextAlign.center),
              ),
            HoldButton(
              key: const Key('pause.hold'),
              label: _back == null ? l.pausePickDay : l.pauseHold,
              semanticLabel: _back == null ? null : l.pauseStart,
              onHeld: _back == null ? null : _pause,
              onTapInstead: _confirm,
              onLetGo: () => setState(() => _otherWay = true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(Fmt fmt, DateTime date) {
    final chosen = date == _back;
    void choose() => setState(() => _back = date);
    return Semantics(
      button: true,
      selected: chosen,
      label: fmt.date(date),
      onTap: choose,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('pause.day.${date.day}'),
        behavior: HitTestBehavior.opaque,
        onTap: choose,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(
            children: [
              // The same height for all, so that the circles stay in line.
              SizedBox(
                height: 20,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    fmt.weekdayShort(date),
                    style: StillsetFonts.label(color: chosen ? StillsetColors.rest : null),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 44),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: chosen ? StillsetColors.rest : StillsetColors.surface,
                      border: chosen ? null : Border.all(color: StillsetColors.border, width: 2),
                    ),
                    child: FittedBox(
                      child: Text(
                        '${date.day}',
                        style: StillsetFonts.heading(16, color: chosen ? StillsetColors.background : null),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
