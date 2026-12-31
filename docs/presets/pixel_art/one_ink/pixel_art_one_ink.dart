// One ink, a preset of Pixel based on dotgrain (MIT).
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) =>
    oneInkStyle(oneInkColors(brightness));

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// One ink: flat faces, keys on their bands, no light and no drop. What makes
/// it one ink is its colours, [oneInkColors].
PixelThemeData oneInkStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, effects: PixelEffects.quiet);

/// One ink's black on paper, paper on black in dark mode.
PixelColors oneInkColors(Brightness brightness) => _inked(
  brightness,
  ink: const Color(0xFF0A0A0A),
  paper: const Color(0xFFF2EFE6),
);

/// [ink] on [paper] in every role, turned round in dark mode.
PixelColors _inked(
  Brightness brightness, {
  required Color ink,
  required Color paper,
}) {
  final (on, ground) = brightness == Brightness.dark
      ? (paper, ink)
      : (ink, paper);
  final open = PixelRamp(
    light: ground,
    face: ground,
    shade: ground,
    band: on,
    edge: on,
    onFace: on,
  );
  final solid = PixelRamp(
    light: on,
    face: on,
    shade: on,
    band: on,
    edge: on,
    onFace: ground,
  );
  return PixelColors(
    brightness: brightness,
    background: ground,
    text: on,
    textMuted: on,
    textFaint: Color.lerp(on, ground, .4)!,
    edge: on,
    shadow: on,
    focus: on,
    selection: Color.lerp(ground, on, .14)!,
    surface: open,
    well: open,
    key: open,
    fill: solid,
    danger: solid,
    success: solid,
    warning: solid,
    info: solid,
  );
}
