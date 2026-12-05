// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// Ink's own slot, on any part's style: how far a part stands out.
double _blend(double a, double b, double t) => a + (b - a) * t;
const inkRelief = RawStyleSlot<double>('ink.relief', lerp: _blend);

/// Ink's button as it ships: the last layer, under every style given.
final inkButtonDefaults = RawStyle(
  backgroundColor: const WidgetStatePropertyAll(Color(0xFF1E293B)),
  foregroundColor: const WidgetStatePropertyAll(Color(0xFFFFFFFF)),
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  motion: const RawMotion.spring(dampingRatio: 0.9, stiffness: 1400),
  slots: {
    inkRelief: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed) ? 0.0 : 1.0,
    ),
  },
);

/// An app's button in its own colours: a design system's `styleFrom` is
/// `RawStyle.from` in its own state tones.
final saveStyle = RawStyle.from(
  backgroundColor: const Color(0xFF0F766E),
  foregroundColor: const Color(0xFFFFFFFF),
  borderRadius: const BorderRadius.all(Radius.circular(6)),
);

/// What Ink's button draws at [states]: its own style, then the button
/// theme's, then the theme-wide style, then Ink's defaults; each slot from
/// the first layer that sets it.
({Color? fill, double relief, RawMotion? motion}) inkButtonAt(
  Set<WidgetState> states, {
  RawStyle? style,
  RawStyle? buttonTheme,
  RawStyle? theme,
}) {
  final resolved = RawStyleOf([
    style,
    buttonTheme,
    theme,
    inkButtonDefaults,
  ], states);
  return (
    fill: resolved.backgroundColor,
    relief: resolved.slot(inkRelief) ?? 1,
    motion: resolved.motion,
  );
}
