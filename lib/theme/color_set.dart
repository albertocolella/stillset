import 'dart:ui' show Color;

/// The dark colours a [ColorSet] stands on: what lies behind everything, the
/// cards on it, and the greys of the texts, tinted alike.
enum Ground {
  night(
    background: Color(0xFF02070C),
    surface: Color(0xFF08141F),
    raised: Color(0xFF102433),
    border: Color(0xFF172F41),
    textSoft: Color(0xFFD3DBE2),
    textSecondary: Color(0xFFB8C5D0),
    textTertiary: Color(0xFFA2B1BD),
  ),
  rose(
    background: Color(0xFF090508),
    surface: Color(0xFF191115),
    raised: Color(0xFF2C1E26),
    border: Color(0xFF3A2732),
    textSoft: Color(0xFFE0D6DB),
    textSecondary: Color(0xFFCDC0C7),
    textTertiary: Color(0xFFB9ABB2),
  ),
  grey(
    background: Color(0xFF0B0B0C),
    surface: Color(0xFF141416),
    raised: Color(0xFF1F1F22),
    border: Color(0xFF2A2A2E),
    textSoft: Color(0xFFD4D4D8),
    textSecondary: Color(0xFFA1A1AA),
    textTertiary: Color(0xFF8A8A93),
  );

  const Ground({
    required this.background,
    required this.surface,
    required this.raised,
    required this.border,
    required this.textSoft,
    required this.textSecondary,
    required this.textTertiary,
  });

  final Color background;
  final Color surface;

  /// On a [surface], or the empty part of a ring or a bar.
  final Color raised;
  final Color border;

  /// For long texts, a little quieter than white.
  final Color textSoft;
  final Color textSecondary;
  final Color textTertiary;
}

/// The colours of work and progress, chosen in Profilo, each with a colour for
/// rests that can't be mistaken for it, also by who sees few colours, and with
/// its [Ground]. Errors and warnings move a little where they would look like
/// the work colour.
///
/// All are bright, because they go on a dark ground. The app icon and the
/// launch screen stay [blue], with the ring's blend from mint to blue.
///
/// The [free] ones are for everyone, the others come with Pro.
enum ColorSet {
  blue(
    free: true,
    ground: Ground.night,
    work: [Color(0xFFB5FFE0), Color(0xFF45DEC6), Color(0xFF1F8FD0)],
    rest: [Color(0xFFDCCBFF), Color(0xFFB69FFF), Color(0xFF7B5CFF)],
    accent: Color(0xFF58CBFF),
    button: [Color(0xFF3DBBFA), Color(0xFF1C9CE6)],
    workLight: [Color(0xFF05253C), Color(0xFF041A29), Color(0xFF030C14)],
    restLight: [Color(0xFF231B38), Color(0xFF181426), Color(0xFF0B0A12)],
    history: [Color(0xFF23577A), Color(0xFF3789B8)],
    danger: Color(0xFFFF7A7A),
  ),
  pink(
    free: true,
    ground: Ground.rose,
    work: [Color(0xFFFFA9B8), Color(0xFFFF5CAB), Color(0xFFBE46FF)],
    accent: Color(0xFFFF5CAB),
    button: [Color(0xFFFF5CAB), Color(0xFFF0469A)],
    workLight: [Color(0xFF361A2A), Color(0xFF25121D), Color(0xFF10090D)],
    restLight: [Color(0xFF122036), Color(0xFF0E1725), Color(0xFF080B11)],
    history: [Color(0xFF7A3558), Color(0xFFC24C86)],
    danger: Color(0xFFFF7A5C),
  ),
  orange(
    work: [Color(0xFFFFE07A), Color(0xFFFF9F45), Color(0xFFF0564A)],
    accent: Color(0xFFFF9F45),
    button: [Color(0xFFFF9F45), Color(0xFFEE8C32)],
    workLight: [Color(0xFF3C2917), Color(0xFF2D2014), Color(0xFF17120F)],
    restLight: [Color(0xFF1F2A3D), Color(0xFF19212E), Color(0xFF101318)],
    history: [Color(0xFF62452C), Color(0xFFAA6E38)],
    amber: Color(0xFFFFE45C),
    danger: Color(0xFFFF6B8F),
  ),
  violet(
    work: [Color(0xFFF0BBFF), Color(0xFFB794FF), Color(0xFF6C63FF)],
    rest: [Color(0xFFC2F7B4), Color(0xFF5FE0B0), Color(0xFF22A7B8)],
    accent: Color(0xFFB794FF),
    button: [Color(0xFFB794FF), Color(0xFFA581F0)],
    workLight: [Color(0xFF2D263D), Color(0xFF231E2E), Color(0xFF141218)],
    restLight: [Color(0xFF1C362D), Color(0xFF172923), Color(0xFF0F1614)],
    history: [Color(0xFF4D4264), Color(0xFF7D68AB)],
  );

  const ColorSet({
    this.free = false,
    this.ground = Ground.grey,
    required this.work,
    this.rest = const [Color(0xFF8FE3FF), Color(0xFF6EA8FF), Color(0xFF7B5CFF)],
    required this.accent,
    required this.button,
    required this.workLight,
    required this.restLight,
    required this.history,
    this.amber = const Color(0xFFFFB547),
    this.danger = const Color(0xFFFF7A7A),
  });

  /// Whether it needs no Pro.
  final bool free;

  /// This set where it can be used, else [blue].
  ColorSet allowed({required bool pro}) => free || pro ? this : blue;

  final Ground ground;

  /// Light, main and deep: the gradient of rings and bars.
  final List<Color> work;
  final List<Color> rest;

  /// The colour of work where there is no gradient: icons, muscles and chosen
  /// things.
  final Color accent;

  /// Top and bottom of the full buttons, close enough to be felt more than
  /// seen, and calmer than [work] because they are large.
  final List<Color> button;

  /// The light at the bottom of the workout, from the edge of the screen up.
  /// Low, so that the texts on it stay easy to read.
  final List<Color> workLight;
  final List<Color> restLight;

  /// The bars of the other weeks in Storico, and a brighter step.
  final List<Color> history;
  final Color amber;
  final Color danger;
}
