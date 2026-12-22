import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/body_weight.dart';
import '../models/profile.dart';
import '../pro/pro.dart';
import '../pro/pro_screen.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';

/// "72,0": body weight always with one decimal, in the person's unit.
String _oneDecimal(BuildContext context, double kg, UnitSystem units) =>
    NumberFormat('0.0', Fmt.of(context).locale).format(Fmt.weightValue(kg, units));

/// The Profile card: the latest weight, its change and a line of the last
/// 90 days, with "Registra peso".
class WeightCard extends StatelessWidget {
  const WeightCard({super.key, required this.profile, required this.onProfileChanged, this.today});

  final Profile profile;
  final ValueChanged<Profile> onProfileChanged;

  /// Fixed in tests; the real date otherwise.
  final DateTime? today;

  Future<void> _log(BuildContext context) async {
    final state = AppScope.of(context);
    final result = await Navigator.of(context).push<WeightEntry>(MaterialPageRoute(
      builder: (_) => LogWeightScreen(profile: profile, weights: state.weights, today: today),
    ));
    if (result == null) return;
    await state.logWeight(result.day, result.kg);
    // The newest weigh-in is the weight used for calories.
    if (state.weights.last.day == result.day) onProfileChanged(profile.copyWith(weightKg: result.kg));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final units = profile.units;
    final trend = WeightTrend(AppScope.of(context).weights, today ?? DateTime.now());
    final change = trend.change;
    return SurfaceCard(
      key: const Key('profile.weight'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel(l.weight)),
              if (trend.recent.length > 1)
                Text(l.lastNDays(WeightTrend.window),
                    style: const TextStyle(fontSize: 12, color: StillsetColors.textTertiary)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _oneDecimal(context, trend.latest?.kg ?? profile.weightKg, units),
                key: const Key('weight.latest'),
                style: StillsetFonts.heading(36),
              ),
              const SizedBox(width: 4),
              Text(Fmt.weightUnit(units), style: const TextStyle(color: StillsetColors.textSecondary)),
              const SizedBox(width: 12),
              if (change != null)
                Flexible(
                  child: Text(
                    l.weightChange(
                      '${change > 0 ? '+' : change < 0 ? '−' : '±'}${fmt.weight(change.abs(), units)}',
                      trend.changeDays!,
                    ),
                    key: const Key('weight.change'),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: StillsetColors.work),
                  ),
                ),
            ],
          ),
          if (trend.recent.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(painter: WeightLinePainter([for (final w in trend.recent) w.kg])),
            ),
          ] else ...[
            const SizedBox(height: 4),
            Text(l.logWeightHint, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('weight.log'),
              onPressed: () => _log(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                side: const BorderSide(color: StillsetColors.border),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.logWeight),
            ),
          ),
        ],
      ),
    );
  }
}

/// A line through the weigh-ins, lime, with a dot on the latest.
class WeightLinePainter extends CustomPainter {
  WeightLinePainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    var lo = values.reduce((a, b) => a < b ? a : b);
    var hi = values.reduce((a, b) => a > b ? a : b);
    // At least 2 kg of range, so small changes don't look like cliffs.
    if (hi - lo < 2) {
      final mid = (hi + lo) / 2;
      lo = mid - 1;
      hi = mid + 1;
    }
    Offset at(int i) => Offset(
          size.width * i / (values.length - 1),
          4 + (size.height - 8) * (1 - (values[i] - lo) / (hi - lo)),
        );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = StillsetGradients.work.createShader(Offset.zero & size),
    );
    canvas.drawCircle(at(values.length - 1), 4, Paint()..color = StillsetColors.workDeep);
  }

  @override
  bool shouldRepaint(WeightLinePainter old) => old.values != values;
}

/// "Registra peso": the day and the weight, plus the other measurements
/// that come with Pro. Pops the [WeightEntry] to save.
class LogWeightScreen extends StatefulWidget {
  const LogWeightScreen({super.key, required this.profile, required this.weights, this.today});

  final Profile profile;
  final List<WeightEntry> weights;
  final DateTime? today;

  @override
  State<LogWeightScreen> createState() => _LogWeightScreenState();
}

class _LogWeightScreenState extends State<LogWeightScreen> {
  late final DateTime _today = () {
    final t = widget.today ?? DateTime.now();
    return DateTime(t.year, t.month, t.day);
  }();
  late DateTime _day = _today;
  late double _kg = widget.weights.lastOrNull?.kg ?? widget.profile.weightKg;

  UnitSystem get _units => widget.profile.units;

  void _add(int steps) => setState(() {
        final shown = Fmt.weightValue(_kg, _units);
        final unit = _units == UnitSystem.metric ? 0.1 : 0.2;
        final next = ((shown / unit).round() + steps) * unit;
        _kg = (_units == UnitSystem.metric ? next : Units.lbToKg(next)).clamp(20, 400);
      });

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: _today,
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _type() async {
    final controller = TextEditingController(text: _oneDecimal(context, _kg, _units));
    final typed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.bodyWeight),
        content: TextField(
          key: const Key('weight.typed'),
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(suffixText: Fmt.weightUnit(_units)),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(context).pop(controller.text), child: Text(context.l10n.ok)),
        ],
      ),
    );
    controller.dispose();
    final value = double.tryParse((typed ?? '').replaceAll(',', '.'));
    if (value == null || value <= 0) return;
    setState(() => _kg = (_units == UnitSystem.metric ? value : Units.lbToKg(value)).clamp(20, 400));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final last = widget.weights.lastOrNull;
    final pro = ProScope.of(context);
    final length = _units == UnitSystem.metric ? 'cm' : 'in';
    final measures = [
      l.progressPhotos,
      l.measureIn(l.waist, length),
      l.measureIn(l.bodyFat, '%'),
      l.measureIn(l.chest, length),
      l.measureIn(l.biceps, length),
      l.measureIn(l.thighs, length),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text(l.logWeight, style: StillsetFonts.heading(20)),
        actions: [
          TextButton(
            key: const Key('weight.save'),
            onPressed: () => Navigator.of(context).pop(WeightEntry(day: _day, kg: _kg)),
            child: Text(l.save, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          InkWell(
            key: const Key('weight.day'),
            onTap: _pickDay,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Text(l.date, style: const TextStyle(fontSize: 15))),
                  Text(
                    _day == _today ? l.todayDate(fmt.dayMonth(_day)) : fmt.dayMonth(_day),
                    style: const TextStyle(fontSize: 15, color: StillsetColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: SectionLabel(l.bodyWeight.toUpperCase())),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundButton(key: const Key('weight.minus'), icon: Icons.remove_rounded, onPressed: () => _add(-1)),
              GestureDetector(
                key: const Key('weight.value'),
                onTap: _type,
                child: SizedBox(
                  width: 140,
                  child: Text(
                    _oneDecimal(context, _kg, _units),
                    textAlign: TextAlign.center,
                    style: StillsetFonts.heading(40),
                  ),
                ),
              ),
              _RoundButton(key: const Key('weight.plus'), icon: Icons.add_rounded, onPressed: () => _add(1)),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              last == null
                  ? l.tapToType(Fmt.weightUnit(_units))
                  : l.lastWeighIn(Fmt.weightUnit(_units), _oneDecimal(context, last.kg, _units), fmt.dayMonth(last.day)),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
            ),
          ),
          if (pro.available && !pro.unlocked) ...[
            const SizedBox(height: 32),
            Row(
              children: [
                SectionLabel(l.otherMeasures.toUpperCase()),
                const SizedBox(width: 8),
                const _SmallProBadge(),
              ],
            ),
            const SizedBox(height: 6),
            Text(l.otherMeasuresHint, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
            const SizedBox(height: 8),
            for (final label in measures)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label, style: const TextStyle(fontSize: 15, color: StillsetColors.textSecondary)),
                    ),
                    const Icon(Icons.lock_outline_rounded, size: 20, color: StillsetColors.textTertiary),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key('weight.discoverPro'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProScreen())),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: Text(l.discoverPro),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({super.key, required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: StillsetColors.surfaceRaised,
          fixedSize: const Size(52, 52),
        ),
        icon: Icon(icon),
      );
}

class _SmallProBadge extends StatelessWidget {
  const _SmallProBadge();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(gradient: StillsetGradients.work, borderRadius: BorderRadius.circular(6)),
        child: Text('PRO', style: StillsetFonts.heading(11, color: StillsetColors.background)),
      );
}
