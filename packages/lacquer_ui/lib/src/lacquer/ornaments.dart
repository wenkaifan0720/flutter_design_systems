/// Lacquer's ornament as parts: the Deco step, the sunburst fan, the speed
/// lines, the zigzag band, the eggshell band, the lozenge and the seal.
/// Ornament stays on large surfaces and off the words: the frame in a
/// card's, a dialog's and a sheet's border, its band under a bar, speed
/// lines beside a section's title, never behind a line of text.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'border.dart';
import 'paint.dart';
import 'theme.dart';

/// The Deco cut: each corner stepped twice, [cut] the steps' whole extent
/// (Lacquer's cards, dialogs and sheets). Symmetric, so it reads the same
/// in either direction.
///
/// ```dart
/// ShapeDecoration(color: c.surface, shape: const LacquerDecoBorder(cut: 10))
/// ```
class LacquerDecoBorder extends OutlinedBorder {
  /// Corners stepped across [cut], the edge drawn with [side].
  const LacquerDecoBorder({super.side, this.cut = 10, this.foot = true})
    : assert(cut >= 0);

  /// How far along each side the corner's steps reach.
  final double cut;

  /// Whether the bottom corners are cut too (false: a sheet's foot stays
  /// square at the screen's edge).
  final bool foot;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  /// The path of this cut round [rect].
  Path pathFor(Rect rect, {double cut = -1}) =>
      lacquerDecoPath(rect, cut < 0 ? this.cut : cut, foot: foot);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      pathFor(rect.deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => pathFor(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      pathFor(rect.deflate(side.width / 2)),
      side.toPaint()..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  LacquerDecoBorder scale(double t) =>
      LacquerDecoBorder(side: side.scale(t), cut: cut * t, foot: foot);

  @override
  LacquerDecoBorder copyWith({BorderSide? side, double? cut, bool? foot}) =>
      LacquerDecoBorder(
        side: side ?? this.side,
        cut: cut ?? this.cut,
        foot: foot ?? this.foot,
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is LacquerDecoBorder
      ? LacquerDecoBorder(
          side: BorderSide.lerp(a.side, side, t),
          cut: a.cut + (cut - a.cut) * t,
          foot: t < 0.5 ? a.foot : foot,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is LacquerDecoBorder
      ? LacquerDecoBorder(
          side: BorderSide.lerp(side, b.side, t),
          cut: cut + (b.cut - cut) * t,
          foot: t < 0.5 ? foot : b.foot,
        )
      : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is LacquerDecoBorder &&
      other.side == side &&
      other.cut == cut &&
      other.foot == foot;

  @override
  int get hashCode => Object.hash(side, cut, foot);

  @override
  String toString() => 'LacquerDecoBorder($side, cut: $cut, foot: $foot)';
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
  const LacquerZigzagBand({super.key});

  /// Its height.
  static const double height = 9;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ZigzagPainter(LacquerTheme.of(context).colors),
      ),
    ),
  );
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
/// strings (chevron), or pearls and batons between them (pearl), running
/// clean to both ends of its pane. Decorative.
///
/// ```dart
/// const LacquerFrameBand()
/// ```
class LacquerFrameBand extends StatelessWidget {
  /// A band.
  const LacquerFrameBand({super.key, this.fill});

  /// The lacquer it lies on, for the keystone's bezel; the ground when
  /// null.
  final Color? fill;

  /// Its height.
  static const double height = 9;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _FrameBandPainter(
            theme.colors,
            theme.frame,
            fill ?? theme.colors.ground,
          ),
        ),
      ),
    );
  }
}

class _FrameBandPainter extends CustomPainter {
  const _FrameBandPainter(this.colors, this.frame, this.fill);

  final LacquerColors colors;
  final LacquerFrame frame;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintFrameBand(
    canvas,
    Offset.zero & size,
    colors,
    frame,
    fill: fill,
  );

  @override
  bool shouldRepaint(_FrameBandPainter old) =>
      old.colors != colors || old.frame != frame || old.fill != fill;
}

/// A band of eggshell mosaic under a brass line, laid out from its centre
/// so both halves match: a card's foot. A band only, never behind words.
/// Decorative.
///
/// ```dart
/// const LacquerEggshellBand()
/// ```
class LacquerEggshellBand extends StatelessWidget {
  /// A band.
  const LacquerEggshellBand({super.key});

  /// Its height.
  static const double height = 12;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _EggshellPainter(LacquerTheme.of(context).colors),
      ),
    ),
  );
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
  const LacquerSeal({super.key, this.size = 20});

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SealPainter(LacquerTheme.of(context).colors.seal),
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
