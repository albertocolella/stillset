import 'dart:ui' show Color;

/// The colours of work and progress, chosen in Profilo, each with a colour for
/// rests that can't be mistaken for it, also by who sees few colours. Errors
/// and warnings move a little where they would look like the work colour.
///
/// All are bright, because they go on the app's near-black ground. The app
/// icon and the ring at launch stay lime.
///
/// The [free] ones are for everyone, the others come with Pro.
enum ColorSet {
  lime(
    free: true,
    work: [Color(0xFFF0FF7A), Color(0xFFB5F23D), Color(0xFF22C98A)],
    history: [Color(0xFF2F5B2B), Color(0xFF6CC24A)],
  ),
  pink(
    free: true,
    work: [Color(0xFFFFC4B8), Color(0xFFFF7AB8), Color(0xFFB84FE0)],
    history: [Color(0xFF623A4F), Color(0xFFAA577F)],
    danger: Color(0xFFFF6B4A),
  ),
  orange(
    work: [Color(0xFFFFE07A), Color(0xFFFF9F45), Color(0xFFF0564A)],
    history: [Color(0xFF62452C), Color(0xFFAA6E38)],
    amber: Color(0xFFFFE45C),
    danger: Color(0xFFFF6B8F),
  ),
  violet(
    work: [Color(0xFFF0BBFF), Color(0xFFB794FF), Color(0xFF6C63FF)],
    rest: [Color(0xFFC2F7B4), Color(0xFF5FE0B0), Color(0xFF22A7B8)],
    history: [Color(0xFF4D4264), Color(0xFF7D68AB)],
  ),
  blue(
    work: [Color(0xFFBFECFF), Color(0xFF5CC8FF), Color(0xFF4A7DFF)],
    rest: [Color(0xFFE4F7A0), Color(0xFF8BE38B), Color(0xFF2FB98A)],
    history: [Color(0xFF315264), Color(0xFF4588AB)],
  ),
  mint(
    work: [Color(0xFFC2FFC4), Color(0xFF3DE8C0), Color(0xFF1FA0C8)],
    rest: [Color(0xFFDABFFF), Color(0xFFA897FF), Color(0xFF6F5CF0)],
    history: [Color(0xFF285B51), Color(0xFF329C84)],
  );

  const ColorSet({
    this.free = false,
    required this.work,
    this.rest = const [Color(0xFF8FE3FF), Color(0xFF6EA8FF), Color(0xFF7B5CFF)],
    required this.history,
    this.amber = const Color(0xFFFFB547),
    this.danger = const Color(0xFFFF7A7A),
  });

  /// Whether it needs no Pro.
  final bool free;

  /// This set where it can be used, else lime.
  ColorSet allowed({required bool pro}) => free || pro ? this : lime;

  /// Light, main and deep: the gradient of rings and bars. The main one is
  /// also the colour of buttons, icons and muscles.
  final List<Color> work;
  final List<Color> rest;

  /// The two middle steps of the squares in Storico.
  final List<Color> history;
  final Color amber;
  final Color danger;
}
