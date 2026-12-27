// Three ways to make Hyper an app's own, written with the package's public
// settings only. Copy the one nearest your app and change what you like; none
// is part of the package's API.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart';

/// More on a screen, for an app of lists and tables: small corners, lower rows
/// and controls, and a bar that stands at the foot from side to side.
HyperThemeData compactTheme(Brightness brightness, {Color? accent}) {
  final feel = HyperFeel.standard.copyWith(
    accent: accent,
    corners: 0.5,
    give: HyperGive.none,
  );
  return brightness == Brightness.dark
      ? HyperThemeData.dark(
          feel: feel,
          density: RawDensity.compact,
          bar: HyperBarPlace.fixed,
        )
      : HyperThemeData.light(
          feel: feel,
          density: RawDensity.compact,
          bar: HyperBarPlace.fixed,
        );
}

/// Black on white, as if printed: square corners, grey cards on a white page,
/// nothing that floats, bends or tilts.
HyperThemeData squareTheme(Brightness brightness, {Color? accent}) {
  final isDark = brightness == Brightness.dark;
  final ink = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  final colors = isDark
      ? HyperColors.dark.copyWith(
          accent: ink,
          onAccent: const Color(0xFF000000),
          switchOn: ink,
          card: const Color(0xFF1C1C1C),
        )
      : HyperColors.light.copyWith(
          page: const Color(0xFFFFFFFF),
          card: const Color(0xFFF2F2F2),
          fill: const Color(0xFFEBEBEB),
          button: const Color(0xFFEBEBEB),
          fillOnCard: const Color(0xFFE2E2E2),
          buttonOnCard: const Color(0xFFE2E2E2),
          track: const Color(0xFFDCDCDC),
          off: const Color(0xFFD2D2D2),
          rule: const Color(0xFFD8D8D8),
          label: const Color(0xFF666666),
          accent: ink,
        );
  final base = isDark ? HyperThemeData.dark() : HyperThemeData.light();
  return base.copyWith(
    colors: colors,
    textTheme: HyperTextTheme.from(colors),
    bar: HyperBarPlace.fixed,
    feel: HyperFeel.standard.copyWith(
      accent: accent,
      corners: 0,
      smooth: 0,
      give: HyperGive.none,
      press: 2,
      lift: 0,
      glass: HyperGlass.off,
    ),
  );
}

/// The page in the accent's own colour, under white cards with rounder corners.
HyperThemeData tintTheme(Brightness brightness, {Color? accent}) {
  final isDark = brightness == Brightness.dark;
  final plain = isDark ? HyperColors.dark : HyperColors.light;
  final hue = accent ?? plain.accent;
  // The accent mixed into white, or in the dark look into black.
  Color tone(double share) => Color.lerp(
    isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
    hue,
    share,
  )!;
  final colors = isDark
      ? plain.copyWith(
          page: tone(0.16),
          card: tone(0.3),
          sheet: tone(0.24),
          cardOnSheet: tone(0.38),
          float: tone(0.28),
          menu: tone(0.32),
          fill: tone(0.3),
          fillOnCard: tone(0.42),
          fillOnSheet: tone(0.38),
          button: tone(0.34),
          buttonOnCard: tone(0.46),
          rule: tone(0.42),
        )
      : plain.copyWith(
          page: tone(0.2),
          sheet: tone(0.14),
          fill: tone(0.32),
          fillOnCard: tone(0.12),
          fillOnSheet: tone(0.26),
          button: tone(0.34),
          buttonOnCard: tone(0.14),
          off: tone(0.24),
          track: tone(0.14),
          rule: tone(0.18),
          hint: Color.lerp(hue, const Color(0xFF555555), 0.6),
          label: Color.lerp(hue, const Color(0xFF000000), 0.45),
        );
  final base = isDark ? HyperThemeData.dark() : HyperThemeData.light();
  return base.copyWith(
    colors: colors,
    textTheme: HyperTextTheme.from(colors),
    feel: HyperFeel.standard.copyWith(accent: accent, corners: 1.3),
  );
}
