/// How an Appliance part says the keys are on it without a line round it:
/// a raised key's light leaking from under it onto the housing, a window's
/// backlight coming on, a lamp lighting beside a printed part.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../material.dart';
import '../theme.dart';

/// How far a focused key's light leaks past its foot onto the housing.
const double applianceLeakReach = 8;

/// How soft that leak is.
const double applianceLeakBlur = 3;

/// How tall the band of light along a lit window's foot is.
const double applianceBacklightReach = 6;

/// The warmth a lit backlight lays over the whole window.
const double applianceBacklightWash = 0.12;

/// The diameter of the lamp a focused printed part lights beside it.
const double applianceFocusLampSize = 8;

/// The gap between that lamp and the part.
const double applianceFocusLampGap = 3;

/// A raised part's lamp light leaking softly from under [r] onto what holds
/// it, in [light]: deepest along its foot, a breath at its sides, none over
/// its top. Paint it before the part: the part covers the rest.
void paintApplianceLeak(Canvas canvas, RRect r, Color light) {
  if (light.a <= 0) return;
  final under = RRect.fromLTRBAndCorners(
    r.left - 1.5,
    r.top + r.height * 0.35,
    r.right + 1.5,
    r.bottom + applianceLeakReach,
    topLeft: r.tlRadius,
    topRight: r.trRadius,
    bottomLeft: r.blRadius + const Radius.circular(2),
    bottomRight: r.brRadius + const Radius.circular(2),
  );
  // The glow on the housing, and the light from the gap along the foot.
  final slit = Rect.fromLTRB(
    r.left + r.blRadiusX * 0.5,
    r.bottom - 2,
    r.right - r.brRadiusX * 0.5,
    r.bottom + 6,
  );
  canvas
    ..drawRRect(
      under,
      Paint()
        ..color = light.withValues(alpha: light.a * 0.95)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          applianceLeakBlur,
        ),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(slit, const Radius.circular(2.5)),
      Paint()
        ..color = light
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
    );
}

/// The same leak under a part of any [outline].
void paintApplianceLeakPath(Canvas canvas, Path outline, Color light) {
  if (light.a <= 0) return;
  final b = outline.getBounds();
  canvas
    ..save()
    ..clipRect(
      Rect.fromLTRB(b.left - 12, b.center.dy, b.right + 12, b.bottom + 16),
    )
    ..drawPath(
      outline.shift(const Offset(0, applianceLeakReach - 2)),
      Paint()
        ..color = light.withValues(alpha: light.a * 0.95)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          applianceLeakBlur,
        ),
    )
    ..restore();
}

/// A window's backlight inside [outline] (bounds [bounds]), in [light]: a
/// warm wash over the whole, and the light coming in along its foot, where
/// the lamp sits, fading up the glass. No line round it.
void paintApplianceBacklightPath(
  Canvas canvas,
  Path outline,
  Rect bounds,
  Color light,
) {
  if (light.a <= 0) return;
  final reach = math.min(applianceBacklightReach * 2, bounds.height * 0.6);
  canvas
    ..save()
    ..clipPath(outline)
    ..drawRect(
      bounds,
      Paint()
        ..color = light.withValues(alpha: light.a * applianceBacklightWash),
    )
    ..drawRect(
      Rect.fromLTRB(
        bounds.left,
        bounds.bottom - reach,
        bounds.right,
        bounds.bottom,
      ),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                light.withValues(alpha: light.a * 0.9),
                light.withValues(alpha: light.a * 0.55),
                light.withValues(alpha: 0),
              ],
              stops: const [0, 0.4, 1],
            ).createShader(
              Rect.fromLTRB(
                bounds.left,
                bounds.bottom - reach,
                bounds.right,
                bounds.bottom,
              ),
            ),
    )
    ..restore();
}

/// [paintApplianceBacklightPath] in a rounded window [r].
void paintApplianceBacklight(Canvas canvas, RRect r, Color light) =>
    paintApplianceBacklightPath(
      canvas,
      Path()..addRRect(r),
      r.outerRect,
      light,
    );

/// Where the lamp beside a printed part [rect] sits: in a slide's or a
/// card's top start corner, in a row's own start margin, in a text key's
/// face under its legend, and under a short legend (a crumb, a link),
/// centred, where the next legend along the line leaves no room.
Offset applianceFocusLampAt(Rect rect, TextDirection direction) {
  const half = applianceFocusLampSize / 2;
  final ltr = direction == TextDirection.ltr;
  if (rect.height > 64) {
    const inset = 10 + half;
    return Offset(
      ltr ? rect.left + inset : rect.right - inset,
      rect.top + inset,
    );
  }
  if (rect.width >= rect.height * 4 && rect.width >= 120) {
    final inset = math.min(rect.height / 2, 6.0);
    return Offset(ltr ? rect.left + inset : rect.right - inset, rect.center.dy);
  }
  // A key-sized part holds its lamp in its own face, under its legend.
  if (rect.height >= 30) {
    return Offset(rect.center.dx, rect.bottom - applianceFocusLampGap - half);
  }
  return Offset(rect.center.dx, rect.bottom + applianceFocusLampGap + half);
}

/// A lit lamp at [centre] in [light]: its glow on the panel round it and
/// its lens, brightest in the middle.
void paintApplianceFocusLamp(Canvas canvas, Offset centre, Color light) {
  if (light.a <= 0) return;
  const r = applianceFocusLampSize / 2;
  canvas
    ..drawCircle(
      centre,
      r + 3,
      Paint()
        ..color = light.withValues(alpha: light.a * 0.75)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    )
    ..drawCircle(
      centre,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(
              light,
              const Color(0xFFFFFFFF),
              0.55,
            )!.withValues(alpha: light.a),
            light,
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: r)),
    );
}

/// How [ApplianceBacklit] shows the keys are on its part.
enum ApplianceBacklitForm {
  /// The part is a window: its backlight comes on.
  window,

  /// The part is printed: a lamp lights just before it.
  lamp,

  /// The part is a lamp of its own: its light blooms round it.
  bloom,
}

/// [child], a part with no face of its own (a rating's stars, a scroll
/// area, a page dot), showing the keys' focus while [lit] in light, no
/// line round it.
class ApplianceBacklit extends StatelessWidget {
  /// [child] lit while [lit], as [form] says, inside corners of [radius].
  const ApplianceBacklit({
    super.key,
    required this.lit,
    required this.child,
    this.form = ApplianceBacklitForm.window,
    this.radius = 0,
  });

  /// Whether the light is on.
  final bool lit;

  /// How the light shows.
  final ApplianceBacklitForm form;

  /// A window's corners.
  final double radius;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    // A lamp shows the focus colour as it is; a window's glass warms it by
    // night.
    final light =
        form == ApplianceBacklitForm.window && c.brightness == Brightness.dark
        ? applianceFocusLight(c.focus, c.surface, bottom: c.surface)
        : c.focus;
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: lit ? 1 : 0),
      duration: const Duration(milliseconds: 120),
      builder: (context, t, child) => CustomPaint(
        painter: form == ApplianceBacklitForm.window
            ? null
            : _Light(
                light.withValues(alpha: light.a * t),
                form,
                radius,
                direction,
              ),
        foregroundPainter: form == ApplianceBacklitForm.window
            ? _Light(
                light.withValues(alpha: light.a * t),
                form,
                radius,
                direction,
              )
            : null,
        child: child,
      ),
      child: child,
    );
  }
}

class _Light extends CustomPainter {
  const _Light(this.light, this.form, this.radius, this.direction);

  final Color light;
  final ApplianceBacklitForm form;
  final double radius;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (form) {
      case ApplianceBacklitForm.window:
        paintApplianceBacklight(
          canvas,
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          light,
        );
      case ApplianceBacklitForm.lamp:
        // Just before the part, on its centre line.
        const out = applianceFocusLampGap + applianceFocusLampSize / 2;
        paintApplianceFocusLamp(
          canvas,
          Offset(
            direction == TextDirection.ltr ? -out : size.width + out,
            size.height / 2,
          ),
          light,
        );
      case ApplianceBacklitForm.bloom:
        if (light.a <= 0) return;
        final reach = size.shortestSide / 2 + 4;
        canvas.drawCircle(
          rect.center,
          reach,
          Paint()
            ..shader =
                RadialGradient(
                  colors: [
                    light.withValues(alpha: light.a * 0.8),
                    light.withValues(alpha: light.a * 0.45),
                    light.withValues(alpha: 0),
                  ],
                  stops: const [0.2, 0.55, 1],
                ).createShader(
                  Rect.fromCircle(
                    center: rect.center,
                    radius: size.shortestSide / 2,
                  ),
                ),
        );
    }
  }

  @override
  bool shouldRepaint(_Light old) =>
      old.light != light ||
      old.form != form ||
      old.radius != radius ||
      old.direction != direction;
}
