/// Lacquer's ornament as parts: the Deco step, the sunburst fan, the speed
/// lines, the zigzag band, the eggshell band, the lozenge and the seal.
/// Ornament stays on large surfaces and off the text: the frame in a
/// card's, a dialog's and a sheet's border, its band under a bar, speed
/// lines beside a section's title, never behind a line of text.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'border.dart';
import 'paint.dart';
import 'theme.dart';

/// The Deco cut: each corner cut by [step] (stepped twice by default),
/// [cut] the cut's whole extent on all four, or [corners] each its own
/// (Lacquer's cards, dialogs and sheets). A corner's `x` is how far the cut
/// reaches along the top or the bottom edge, its `y` along the side, so
/// every corner is free; cuts that overrun a side scale down together, as a
/// rounded rectangle's radii do. The frame and the inlay follow it.
///
/// ```dart
/// ShapeDecoration(color: c.surface, shape: const LacquerDecoBorder(cut: 10))
/// ```
class LacquerDecoBorder extends OutlinedBorder {
  /// Corners cut across [cut] (or [corners]) by [step], the edge drawn with
  /// [side].
  const LacquerDecoBorder({
    super.side,
    this.cut = 10,
    this.corners,
    this.step = LacquerStep.setback,
    this.foot = true,
  });

  /// How far along each side the corner's cut reaches, on all four; a
  /// negative cut is none.
  final double cut;

  /// Each corner's cut, over [cut]; null, [cut] on all four.
  final BorderRadiusGeometry? corners;

  /// How each corner is cut.
  final LacquerStep step;

  /// Whether the bottom corners are cut too (false: a sheet's foot stays
  /// square at the screen's edge).
  final bool foot;

  /// Each corner's cut in [textDirection]; [cut] on all four (no more than
  /// half the shorter side of [rect], as 0.3 drew it) when [corners] is null.
  BorderRadius cutsFor(Rect rect, {TextDirection? textDirection}) =>
      corners?.resolve(textDirection) ??
      BorderRadius.circular(
        math.max(0.0, math.min(cut, rect.shortestSide / 2)),
      );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  /// The path of this cut round [rect]; [cut], when given, on all four in
  /// place of the border's own.
  Path pathFor(Rect rect, {double cut = -1, TextDirection? textDirection}) =>
      cut >= 0
      ? lacquerCutPath(
          rect,
          BorderRadius.circular(
            math.max(0.0, math.min(cut, rect.shortestSide / 2)),
          ),
          step: step,
          foot: foot,
        )
      : lacquerCutPath(
          rect,
          cutsFor(rect, textDirection: textDirection),
          step: step,
          foot: foot,
        );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect.deflate(side.strokeInset), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      pathFor(rect.deflate(side.width / 2), textDirection: textDirection),
      side.toPaint()..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  LacquerDecoBorder scale(double t) => LacquerDecoBorder(
    side: side.scale(t),
    cut: cut * t,
    corners: corners == null ? null : corners! * t,
    step: step,
    foot: foot,
  );

  @override
  LacquerDecoBorder copyWith({
    BorderSide? side,
    double? cut,
    BorderRadiusGeometry? corners,
    LacquerStep? step,
    bool? foot,
  }) => LacquerDecoBorder(
    side: side ?? this.side,
    cut: cut ?? this.cut,
    corners: corners ?? this.corners,
    step: step ?? this.step,
    foot: foot ?? this.foot,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is LacquerDecoBorder
      ? LacquerDecoBorder(
          side: BorderSide.lerp(a.side, side, t),
          cut: a.cut + (cut - a.cut) * t,
          corners: a.corners == null && corners == null
              ? null
              : BorderRadiusGeometry.lerp(
                  a.corners ?? BorderRadius.circular(a.cut),
                  corners ?? BorderRadius.circular(cut),
                  t,
                ),
          step: t < 0.5 ? a.step : step,
          foot: t < 0.5 ? a.foot : foot,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is LacquerDecoBorder
      ? LacquerDecoBorder(
          side: BorderSide.lerp(side, b.side, t),
          cut: cut + (b.cut - cut) * t,
          corners: corners == null && b.corners == null
              ? null
              : BorderRadiusGeometry.lerp(
                  corners ?? BorderRadius.circular(cut),
                  b.corners ?? BorderRadius.circular(b.cut),
                  t,
                ),
          step: t < 0.5 ? step : b.step,
          foot: t < 0.5 ? foot : b.foot,
        )
      : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is LacquerDecoBorder &&
      other.side == side &&
      other.cut == cut &&
      other.corners == corners &&
      other.step == step &&
      other.foot == foot;

  @override
  int get hashCode => Object.hash(side, cut, corners, step, foot);

  @override
  String toString() =>
      'LacquerDecoBorder($side, cut: $cut, corners: $corners, step: ${step.name}, foot: $foot)';
}

/// A Deco sunburst fan in brass, [width] wide and half as tall: thirteen
/// rays on a half-disc of lacquer, an arc along their tips, a stepped
/// plinth at their foot. Standing alone it marks an empty page. Decorative: a screen
/// reader skips it.
///
/// ```dart
/// const LacquerFan(width: 64)
/// ```
class LacquerFan extends StatelessWidget {
  /// A fan.
  const LacquerFan({super.key, this.width = 72, this.color, this.opacity = 1});

  /// Its width; its height is half.
  final double width;

  /// Its brass; the theme's when null.
  final Color? color;

  /// How strongly it shows.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    final colors = color == null ? c : c.copyWith(metal: color);
    return ExcludeSemantics(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: Size(width, width / 2),
          painter: _FanPainter(colors),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

class _FanPainter extends CustomPainter {
  const _FanPainter(this.colors);

  final LacquerColors colors;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintSunburst(
    canvas,
    Offset(size.width / 2, size.height),
    size.width / 2 - 1,
    colors,
    backing: const Color(0x00000000),
  );

  @override
  bool shouldRepaint(_FanPainter old) => old.colors != colors;
}

/// Three brass speed lines (a line and two hairlines) running out at
/// their end: a section's rule, beside its title. Decorative.
///
/// ```dart
/// const LacquerSpeedLines()
/// ```
class LacquerSpeedLines extends StatelessWidget {
  /// Speed lines.
  const LacquerSpeedLines({super.key, this.color});

  /// Their brass; the theme's when null.
  final Color? color;

  /// Their height.
  static const double height = 11;

  @override
  Widget build(BuildContext context) {
    final c = color ?? LacquerTheme.of(context).colors.metal;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _SpeedPainter(c, Directionality.of(context)),
        ),
      ),
    );
  }
}

class _SpeedPainter extends CustomPainter {
  const _SpeedPainter(this.color, this.direction);

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintSpeedLines(
    canvas,
    Offset.zero & size,
    color,
    direction: direction,
  );

  @override
  bool shouldRepaint(_SpeedPainter old) =>
      old.color != color || old.direction != direction;
}

/// The band under an app bar: a brass zigzag on ebony between two brass
/// lines, fading out alike at both ends. Decorative.
///
/// ```dart
/// const LacquerZigzagBand()
/// ```
class LacquerZigzagBand extends StatelessWidget {
  /// A band.
  const LacquerZigzagBand({super.key, this.color});

  /// Its brass; the theme's when null.
  final Color? color;

  /// Its height.
  static const double height = 9;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ZigzagPainter(color == null ? c : c.copyWith(metal: color)),
        ),
      ),
    );
  }
}

class _ZigzagPainter extends CustomPainter {
  const _ZigzagPainter(this.colors);

  final LacquerColors colors;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintZigzagBand(canvas, Offset.zero & size, colors);

  @override
  bool shouldRepaint(_ZigzagPainter old) => old.colors != colors;
}

/// The band under an app bar in the theme's [LacquerFrame]: two strings
/// with three crosscuts at the centre (ribbed), a chevron fret between two
/// strings (chevron), pearls and batons between them (pearl), or a diamond
/// chain or a cloud scroll at the theme's [LacquerPitch], running clean to
/// both ends of its pane; a split rail breaks its lower string at the
/// middle. Decorative.
///
/// ```dart
/// const LacquerFrameBand()
/// ```
class LacquerFrameBand extends StatelessWidget {
  /// A band.
  const LacquerFrameBand({super.key, this.fill, this.color, this.style});

  /// The lacquer it lies on, for the keystone's bezel; the background when
  /// null.
  final Color? fill;

  /// Its brass; the theme's when null.
  final Color? color;

  /// The frame's own slots ([LacquerFrameSlots]: its band, pitch and
  /// structure) over the theme's [LacquerOrnament]; it has no corners, so
  /// no mount. An app bar hands it its own.
  final LacquerStyle? style;

  /// Its height for the frames as drawn; the wide bands
  /// ([LacquerFrame.diamondChain], [LacquerFrame.cloudScroll]) stand
  /// [wideHeight].
  static const double height = 9;

  /// The height of a wide band.
  static const double wideHeight = 14;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final frame = LacquerFrameChoice.of(
      theme.ornament,
      RawStyleOf([style], const {}),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: lacquerFrameBandHeight(frame.frame),
        width: double.infinity,
        child: CustomPaint(
          painter: _FrameBandPainter(
            color == null ? theme.colors : theme.colors.copyWith(metal: color),
            frame,
            fill ?? theme.colors.background,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _FrameBandPainter extends CustomPainter {
  const _FrameBandPainter(this.colors, this.frame, this.fill);

  final LacquerColors colors;
  final LacquerFrameChoice frame;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintFrameBand(
    canvas,
    Offset.zero & size,
    colors,
    frame.frame,
    fill: fill,
    pitch: frame.pitch,
    structure: frame.structure,
  );

  @override
  bool shouldRepaint(_FrameBandPainter old) =>
      old.colors != colors || old.frame != frame || old.fill != fill;
}

/// A band of eggshell mosaic under a brass line, laid out from its centre
/// so both halves match: a card's foot. A band only, never behind text.
/// Decorative.
///
/// ```dart
/// const LacquerEggshellBand()
/// ```
class LacquerEggshellBand extends StatelessWidget {
  /// A band.
  const LacquerEggshellBand({super.key, this.color});

  /// Its brass line; the theme's when null.
  final Color? color;

  /// Its height.
  static const double height = 12;

  @override
  Widget build(BuildContext context) {
    final c = LacquerTheme.of(context).colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _EggshellPainter(
            color == null ? c : c.copyWith(metal: color),
          ),
        ),
      ),
    );
  }
}

class _EggshellPainter extends CustomPainter {
  const _EggshellPainter(this.colors);

  final LacquerColors colors;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintEggshellBand(canvas, Offset.zero & size, colors);

  @override
  bool shouldRepaint(_EggshellPainter old) => old.colors != colors;
}

/// A brass lozenge: a list's bullet, a tag's pip. Decorative.
///
/// ```dart
/// const LacquerLozenge(size: 8)
/// ```
class LacquerLozenge extends StatelessWidget {
  /// A lozenge.
  const LacquerLozenge({super.key, this.size = 8, this.color});

  /// Its width and height.
  final double size;

  /// Its colour; the theme's brass when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? LacquerTheme.of(context).colors.metal;
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _LozengePainter(c)),
    );
  }
}

class _LozengePainter extends CustomPainter {
  const _LozengePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(size.center(Offset.zero), size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_LozengePainter old) => old.color != color;
}

/// The vermilion seal Lacquer sets at the end of a field in error, [size]
/// wide. Decorative: the field's message says what is wrong.
///
/// ```dart
/// const LacquerSeal()
/// ```
class LacquerSeal extends StatelessWidget {
  /// A seal.
  const LacquerSeal({super.key, this.size = 20, this.color});

  /// Its width and height.
  final double size;

  /// Its red; the theme's [LacquerColors.seal] when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SealPainter(color ?? LacquerTheme.of(context).colors.seal),
    ),
  );
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      lacquerPaintSeal(canvas, size.center(Offset.zero), size.width, color);

  @override
  bool shouldRepaint(_SealPainter old) => old.color != color;
}
