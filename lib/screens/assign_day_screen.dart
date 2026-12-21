import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/week_plan.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import 'routines_screen.dart';

/// Choose what a day holds: rest, or one or more routines in order, each one
/// optionally run on into the next. Applies to every week on that weekday or
/// to this date only.
class AssignDayScreen extends StatefulWidget {
  const AssignDayScreen({super.key, required this.date, required this.units});

  final DateTime date;
  final UnitSystem units;

  @override
  State<AssignDayScreen> createState() => _AssignDayScreenState();
}

class _AssignDayScreenState extends State<AssignDayScreen> {
  late List<String> _selected;

  /// Routine ids joined to the routine after them.
  late Set<String> _linked;
  late bool _everyWeek;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final state = AppScope.of(context);
    final plan = state.weekPlan.forDate(widget.date);
    _selected = [...plan.routineIds];
    _linked = {for (final i in plan.linkedToNext) plan.routineIds[i]};
    _everyWeek = !state.weekPlan.hasOverride(widget.date);
  }

  void _toggle(String id) => setState(() {
        if (!_selected.remove(id)) _selected.add(id);
        _linked.remove(id);
      });

  DayPlan get _plan => DayPlan(
        routineIds: List.of(_selected),
        linkedToNext: {
          for (var i = 0; i < _selected.length - 1; i++)
            if (_linked.contains(_selected[i])) i,
        },
      );

  Future<void> _save() async {
    await AppScope.of(context).assignDay(widget.date, _plan, everyWeek: _everyWeek);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _newRoutine() async {
    final created = await RoutinesScreen.openEditor(context, widget.units);
    if (created != null) setState(() => _selected.add(created.id));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final routines = state.routines;
    final rest = _selected.isEmpty;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text('Assegna routine', style: StillsetFonts.heading(20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(Fmt.capitalize(Fmt.date(widget.date)), style: StillsetFonts.heading(26)),
          const SizedBox(height: 6),
          const Text('Scegli una o più routine, nell\'ordine in cui le farai',
              style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
          const SizedBox(height: 18),
          _ChoiceRow(
            key: const Key('assign.rest'),
            title: 'Riposo',
            subtitle: 'nessuna routine',
            badge: rest ? const Icon(Icons.check_rounded, size: 16, color: StillsetColors.background) : null,
            onTap: () => setState(() {
              _selected.clear();
              _linked.clear();
            }),
          ),
          for (final r in routines) ...[
            const SizedBox(height: 10),
            _ChoiceRow(
              key: Key('assign.routine.${r.id}'),
              title: r.name,
              subtitle: '${Fmt.exercises(r.exercises.length)} · ${Fmt.minutes(r.estimatedDuration)}',
              badge: _selected.contains(r.id)
                  ? Text('${_selected.indexOf(r.id) + 1}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: StillsetColors.background))
                  : null,
              onTap: () => _toggle(r.id),
            ),
          ],
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _newRoutine,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Nuova routine'),
          ),
          if (_selected.length > 1) ...[
            const SizedBox(height: 16),
            const SectionLabel('Sessioni'),
            const SizedBox(height: 4),
            const Text('Le routine collegate partono una dopo l\'altra come un unico allenamento.',
                style: TextStyle(fontSize: 13, color: StillsetColors.textTertiary)),
            for (var i = 0; i < _selected.length - 1; i++)
              SwitchListTile(
                key: Key('assign.link.$i'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                    '${state.routineById(_selected[i])?.name ?? ''} → ${state.routineById(_selected[i + 1])?.name ?? ''}'),
                subtitle: const Text('Collega alla successiva'),
                value: _linked.contains(_selected[i]),
                onChanged: (v) => setState(() => v ? _linked.add(_selected[i]) : _linked.remove(_selected[i])),
              ),
          ],
          const SizedBox(height: 20),
          const SectionLabel('Vale per'),
          const SizedBox(height: 8),
          SegmentedChoice<bool>(
            options: {true: Fmt.everyWeekday(widget.date.weekday), false: 'Solo questa settimana'},
            selected: _everyWeek,
            onChanged: (v) => setState(() => _everyWeek = v),
          ),
        ],
      ),
      bottomNavigationBar: BottomAction(
        child: GradientButton(key: const Key('assign.save'), label: 'Salva', onPressed: _save),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({super.key, required this.title, required this.subtitle, required this.badge, required this.onTap});

  final String title;
  final String subtitle;

  /// Shown in a filled circle when the row is chosen; null when it isn't.
  final Widget? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chosen = badge != null;
    return Semantics(
      selected: chosen,
      child: SurfaceCard(
        onTap: onTap,
        borderColor: chosen ? StillsetColors.work : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                ],
              ),
            ),
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: chosen ? StillsetGradients.work : null,
                border: chosen ? null : Border.all(color: StillsetColors.border, width: 2),
              ),
              child: badge,
            ),
          ],
        ),
      ),
    );
  }
}
