import 'dart:ui' show Color;

/// The dark colours a [ColorSet] stands on: what lies behind everything, the
/// cards on it, and the greys of the texts, tinted alike.
enum Ground {
  aqua(
    background: Color(0xFF081614),
    surface: Color(0xFF122523),
    raised: Color(0xFF1A3835),
    border: Color(0xFF204441),
    textSoft: Color(0xFFD3DDDB),
    textSecondary: Color(0xFFB8C8C6),
    textTertiary: Color(0xFFA2B4B2),
  ),
  rose(
    background: Color(0xFF190F15),
    surface: Color(0xFF2A1C24),
    raised: Color(0xFF3F2A36),
    border: Color(0xFF4D3442),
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
/// launch screen stay [aqua].
///
/// The [free] ones are for everyone, the others come with Pro.
enum ColorSet {
  aqua(
    free: true,
    ground: Ground.aqua,
    work: [Color(0xFFB5FFE0), Color(0xFF45DEC6), Color(0xFF1F8FD0)],
    rest: [Color(0xFFDCCBFF), Color(0xFFB69FFF), Color(0xFF7B5CFF)],
    accent: Color(0xFF45DEC6),
    button: [Color(0xFF17C5AD), Color(0xFF09AB96)],
    workLight: [Color(0xFF00322F), Color(0xFF002825), Color(0xFF081D1B)],
    restLight: [Color(0xFF2C2443), Color(0xFF221D34), Color(0xFF191624)],
    history: [Color(0xFF1F5F56), Color(0xFF329D8D)],
    danger: Color(0xFFFF7A7A),
  ),
  pink(
    free: true,
    ground: Ground.rose,
    work: [Color(0xFFFFC4B8), Color(0xFFFF7AB8), Color(0xFFB84FE0)],
    accent: Color(0xFFFF7AB8),
    button: [Color(0xFFE663A2), Color(0xFFCC508D)],
    workLight: [Color(0xFF3D1E30), Color(0xFF301826), Color(0xFF22141C)],
    restLight: [Color(0xFF182A46), Color(0xFF142136), Color(0xFF111925)],
    history: [Color(0xFF6E3F57), Color(0xFFB35C86)],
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
  ),
  blue(
    work: [Color(0xFFBFECFF), Color(0xFF5CC8FF), Color(0xFF4A7DFF)],
    rest: [Color(0xFFE4F7A0), Color(0xFF8BE38B), Color(0xFF2FB98A)],
    accent: Color(0xFF5CC8FF),
    button: [Color(0xFF5CC8FF), Color(0xFF45B2EA)],
    workLight: [Color(0xFF1B313D), Color(0xFF16252E), Color(0xFF0F1418)],
    restLight: [Color(0xFF253625), Color(0xFF1D291E), Color(0xFF111612)],
    history: [Color(0xFF315264), Color(0xFF4588AB)],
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

  /// This set where it can be used, else [aqua].
  ColorSet allowed({required bool pro}) => free || pro ? this : aqua;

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

  /// The two middle steps of the squares in Storico.
  final List<Color> history;
  final Color amber;
  final Color danger;
}
