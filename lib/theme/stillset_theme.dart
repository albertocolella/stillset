import 'package:material_ui/material_ui.dart';

import 'color_set.dart';

/// Colours and type from the Stillset mockups: near-black ground, one
/// gradient for work and progress, another for rest, "Pronto" and pause, amber for warnings.
/// Those come from the [ColorSet] in use, the rest never changes.
/// Gradients are for rings, bars and the logo; buttons are always a solid colour.
abstract final class StillsetColors {
  /// The set in use. [useColorSet] changes it on the screens already open.
  static ColorSet set = ColorSet.lime;

  static const background = Color(0xFF0B0B0C);
  static const surface = Color(0xFF141416);
  static const surfaceRaised = Color(0xFF1F1F22);
  static const border = Color(0xFF2A2A2E);
  static const textPrimary = Color(0xFFF4F4F5);
  static const textSecondary = Color(0xFFA1A1AA);
  static const textTertiary = Color(0xFF8A8A93);

  static Color get workLight => set.work[0];
  static Color get work => set.work[1];
  static Color get workDeep => set.work[2];

  static Color get restLight => set.rest[0];
  static Color get rest => set.rest[1];
  static Color get restDeep => set.rest[2];

  static Color get amber => set.amber;
  static Color get danger => set.danger;
}

/// Changes the colours and draws again all that is under [context]. Widgets
/// read [StillsetColors] directly, so the ones that did not change would
/// otherwise keep the old colours.
void useColorSet(ColorSet set, BuildContext context) {
  if (set == StillsetColors.set) return;
  StillsetColors.set = set;
  void redraw(Element e) {
    e.markNeedsBuild();
    if (e is RenderObjectElement) e.renderObject.markNeedsPaint();
    e.visitChildren(redraw);
  }

  redraw(context as Element);
}

abstract final class StillsetGradients {
  static LinearGradient get work => of(StillsetColors.set.work);
  static LinearGradient get rest => of(StillsetColors.set.rest);

  static LinearGradient of(List<Color> colors) =>
      LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors);
}

abstract final class StillsetFonts {
  static const body = 'Inter';
  static const display = 'SpaceGrotesk';

  /// The bundled fonts are variable fonts, so the weight is also set on the
  /// `wght` axis, which Flutter does not derive from [FontWeight] by itself.
  static TextStyle weight(TextStyle style, FontWeight weight) => style.copyWith(
        fontWeight: weight,
        fontVariations: [FontVariation('wght', weight.value.toDouble())],
      );

  static TextStyle heading(double size, {FontWeight weight = FontWeight.w600, Color? color}) =>
      StillsetFonts.weight(
        TextStyle(
          fontFamily: display,
          fontSize: size,
          height: 1.1,
          letterSpacing: size >= 28 ? -0.5 : 0,
          color: color ?? StillsetColors.textPrimary,
        ),
        weight,
      );

  /// Small uppercase label used above sections ("QUESTA SETTIMANA").
  static TextStyle label({Color? color}) => StillsetFonts.weight(
        TextStyle(
          fontFamily: body,
          fontSize: 12,
          letterSpacing: 1.2,
          color: color ?? StillsetColors.textSecondary,
        ),
        FontWeight.w600,
      );
}

/// [swipeBack] false leaves Android's back swipe to the app: otherwise the
/// page starts to go away under the finger, before anyone can be asked.
ThemeData buildStillsetTheme({bool swipeBack = true}) {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: StillsetFonts.body,
    pageTransitionsTheme: swipeBack
        ? null
        : PageTransitionsTheme(builders: {
            ...const PageTransitionsTheme().builders,
            // What the usual one does when there is no swipe.
            TargetPlatform.android: const FadeForwardsPageTransitionsBuilder(),
          }),
    scaffoldBackgroundColor: StillsetColors.background,
    colorScheme: ColorScheme.dark(
      primary: StillsetColors.work,
      onPrimary: StillsetColors.background,
      secondary: StillsetColors.rest,
      surface: StillsetColors.background,
      onSurface: StillsetColors.textPrimary,
      error: StillsetColors.danger,
    ),
  );

  return base.copyWith(
    // Else the bar turns greenish as soon as something scrolls under it.
    appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: StillsetColors.surface,
      hintStyle: const TextStyle(color: StillsetColors.textTertiary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: StillsetColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: StillsetColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: StillsetColors.work),
      ),
    ),
    // Without its own colours a selected chip takes the scheme's secondary,
    // which is the blue of the rests.
    chipTheme: ChipThemeData(
      backgroundColor: StillsetColors.surface,
      selectedColor: StillsetColors.work,
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected) ? StillsetColors.work : StillsetColors.border,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF0E0E10),
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => StillsetFonts.weight(
          TextStyle(
            fontSize: 11,
            color: states.contains(WidgetState.selected)
                ? StillsetColors.work
                : StillsetColors.textTertiary,
          ),
          FontWeight.w600,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? StillsetColors.work
              : StillsetColors.textTertiary,
        ),
      ),
    ),
  );
}
