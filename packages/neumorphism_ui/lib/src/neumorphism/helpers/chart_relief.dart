// A chart's relief: a groove pressed into the well and a mark raised out of it, the light from the top start as on
// every surface of the look. The marks stay flat ink: only their edges catch the light or fall in shadow.
import 'dart:math' as math;
import 'dart:ui';

import '../theme.dart';

/// Presses [shape] into the ground: the wall on the light's side (the top start) in shadow, the far wall lit. Flat,
/// or with no [relief] left, a faint wash of the quiet tone says where it is. [rtl] moves the light to the right.
void neumorphicChartGroove(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  bool flat = false,
  bool rtl = false,
  double relief = 1,
}) {
  if (flat || relief <= 0) {
    canvas.drawPath(shape, Paint()..color = c.quiet.withValues(alpha: .3));
    return;
  }
  final side = rtl ? -1.0 : 1.0;
  final frame = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(shape.getBounds().inflate(12))
    ..addPath(shape, Offset.zero);
  Paint soft(Color color) => Paint()
    ..color = color.withValues(alpha: color.a * relief)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6);
  canvas
    ..save()
    ..clipPath(shape)
    ..drawPath(frame.shift(Offset(1.5 * side, 1.5)), soft(c.shadowInset))
    ..drawPath(frame.shift(Offset(-1.5 * side, -1.5)), soft(c.innerHighlight))
    ..restore();
}

/// Raises [shape] in [ink] out of the ground: lit at the top start, its shadow at the bottom end; [lifted] stands it
/// higher (the picked mark), [risen] higher still, its paired shadows deeper and crisper (the mark the keys are on, as
/// keyboard focus raises any part). Flat, it is the ink alone.
void neumorphicChartRaised(
  Canvas canvas,
  Path shape,
  Color ink,
  NeumorphicColors c, {
  bool lifted = false,
  bool risen = false,
  bool flat = false,
  bool rtl = false,
  double relief = 1,
}) {
  if (!flat && relief > 0) {
    final side = rtl ? -1.0 : 1.0;
    final d = risen
        ? 4.0
        : lifted
        ? 2.5
        : 1.25;
    final blur = MaskFilter.blur(
      BlurStyle.normal,
      risen
          ? 2.5
          : lifted
          ? 3.5
          : 1.75,
    );
    canvas
      ..drawPath(
        shape.shift(Offset(d * side, d)),
        Paint()
          ..color = c.shadow.withValues(alpha: c.shadow.a * relief)
          ..maskFilter = blur,
      )
      ..drawPath(
        shape.shift(Offset(-d * side, -d)),
        Paint()
          ..color = c.highlight.withValues(alpha: c.highlight.a * relief)
          ..maskFilter = blur,
      );
  }
  canvas.drawPath(shape, Paint()..color = ink);
}

/// The perceptual lightness (CIE L*, 0 to 100) of a colour of [luminance].
double neumorphicLightness(double luminance) => luminance > 216 / 24389
    ? 116 * math.pow(luminance, 1 / 3).toDouble() - 16
    : luminance * 24389 / 27;

/// [ink] taken toward white or black until its lightness (CIE L*) is
/// [lightness].
Color neumorphicAtLightness(Color ink, double lightness) {
  final target = lightness > 8
      ? math.pow((lightness + 16) / 116, 3).toDouble()
      : lightness * 27 / 24389;
  final lighter = target > ink.computeLuminance();
  final end = lighter ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  var low = 0.0, high = 1.0;
  for (var i = 0; i < 28; i++) {
    final middle = (low + high) / 2;
    final color = Color.lerp(ink, end, middle)!;
    if ((color.computeLuminance() < target) == lighter) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return Color.lerp(ink, end, (low + high) / 2)!;
}

/// A picked mark's ink: [ink] a step further from the ground, by night
/// lighter.
Color neumorphicPickedInk(NeumorphicColors c, Color ink) =>
    neumorphicAtLightness(
      ink,
      (neumorphicLightness(ink.computeLuminance()) + (c.dark ? 12 : -12)).clamp(
        0.0,
        100.0,
      ),
    );
