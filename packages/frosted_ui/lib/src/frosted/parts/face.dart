import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/glass.dart';
import '../materials.dart';
import '../merge.dart';
import '../theme.dart';
import 'plain_web.dart';
import 'styled.dart';

export '../components/glass.dart' show FrostedOnGlass;
export '../materials.dart' show FrostedMaterial;

/// The border of glass: white in light mode, and [dark] in dark mode.
Color frostedLitEdge(FrostedThemeData t, Color dark) =>
    t.isDark ? dark : FrostedChromeMetrics.litEdge;

/// The colour of an empty control, as a checkbox that isn't checked, so that it
/// can be seen on a pale page. It is weaker when it isn't [enabled], and null
/// in dark mode, where the glass is enough.
Color? frostedOpening(FrostedThemeData t, {bool enabled = true}) => t.isDark
    ? null
    : t.colorScheme.textPrimary.withValues(
        alpha: enabled
            ? FrostedChromeMetrics.openingStepLight
            : FrostedChromeMetrics.openingStepOffLight,
      );

/// The material of a checkbox, a radio button or the track of a switch:
/// [glass], or a plain colour in light mode when it isn't [enabled], because
/// pale glass would look darker there.
FrostedMaterial frostedOpeningMaterial(
  FrostedThemeData t,
  FrostedMaterial glass, {
  required bool enabled,
}) => enabled || t.isDark ? glass : FrostedMaterial.paint;

/// The line inside the border of a dialog: none in light mode, and that of the
/// glass in dark mode (null).
Color? frostedSlabRing(FrostedThemeData t) =>
    t.isDark ? null : const Color(0x00000000);

// The luminance of the darkest place on the theme's dawn: its ground, or a
// wash of its light over it at its strongest.

/// How much clearer the glass below it is: more under the pointer, and most
/// with the keyboard focus, which Frosted shows in this way.
///
/// [FrostedFocusRing] puts it round a control. Only the outermost
/// [FrostedGlass] changes, and not what is on it.
class FrostedClearing extends InheritedWidget {
  /// Makes the glass in [child] clearer by [level], and its border lighter by
  /// [lit].
  const FrostedClearing({
    required this.level,
    required super.child,
    this.lit = 0,
    super.key,
  });

  /// How much clearer, from 0 to 1.
  final double level;

  /// How much lighter the border is, from 0 to 1: 1 with the keyboard focus,
  /// and half of it under the pointer.
  final double lit;

  /// The [level] under the pointer.
  static const double hover = .45;

  /// The [level] at [context].
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedClearing>()?.level ?? 0;

  /// The [lit] at [context], for a component that draws its own border.
  static double litOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedClearing>()?.lit ?? 0;

  @override
  bool updateShouldNotify(FrostedClearing old) =>
      old.level != level || old.lit != lit;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('level', level))
      ..add(DoubleProperty('lit', lit));
  }
}

/// How much of the glass is there, for a panel that opens or closes: its blur
/// and its colour grow with [value]. An [Opacity] can't do that, because the
/// blur has nothing behind it then.
///
/// Where a whole widget fades, as in a [FrostedSwap], set [face] to 1 and keep
/// [value] at 0 until it has appeared.
class FrostedPresence extends InheritedWidget {
  /// Shows the glass in [child] as far as [value].
  const FrostedPresence({
    required this.value,
    this.face,
    required super.child,
    super.key,
  });

  /// How much of the blur is there, from 0 to 1.
  final double value;

  /// How much of the colour, the border and the content is there; null uses
  /// [value].
  final double? face;

  /// The nearest [value], or null without one.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedPresence>()?.value;

  /// The nearest [face], or null without one.
  static double? faceOf(BuildContext context) {
    final nearest = context
        .dependOnInheritedWidgetOfExactType<FrostedPresence>();
    return nearest?.face ?? nearest?.value;
  }

  @override
  bool updateShouldNotify(FrostedPresence old) =>
      old.value != value || old.face != face;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('face', face, defaultValue: null));
  }
}

/// Marks a component that becomes clearer by itself, as the row of a menu, so
/// that a [FrostedFocusRing] inside it doesn't do it again.
class FrostedClearingHeld extends InheritedWidget {
  /// Marks [child].
  const FrostedClearingHeld({required super.child, super.key});

  /// Whether something above [context] is marked.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrostedClearingHeld>() != null;

  @override
  bool updateShouldNotify(FrostedClearingHeld old) => false;
}

/// Makes a [child] clearer by [level], or at once under Reduce Motion: what is
/// behind its [outline] ([FrostedClearPatch]), and its glass unless [inside].
/// With [lit] its border also becomes lighter.
///
/// [FrostedFocusRing] uses it, and the rows of menus.
class FrostedCleared extends StatelessWidget {
  /// Makes [child] clearer by [level].
  const FrostedCleared({
    required this.level,
    required this.outline,
    required this.child,
    this.lit = 0,
    this.pressed = false,
    this.insets = EdgeInsets.zero,
    this.inside = false,
    super.key,
  });

  /// How much clearer, from 0 to 1.
  final double level;

  /// Whether it is pressed, for a row that doesn't become smaller.
  final bool pressed;

  /// How much lighter the border is, from 0 to 1.
  final double lit;

  /// The shape of the component.
  final ShapeBorder outline;

  /// The distance of the shape from the edges of [child].
  final EdgeInsetsGeometry insets;

  /// Whether only what is behind the component becomes clearer, and not its own
  /// glass.
  final bool inside;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) => _Cleared(
    level: level,
    lit: lit,
    pressed: pressed,
    outline: outline,
    insets: insets.resolve(Directionality.maybeOf(context)),
    inside: inside,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('level', level))
      ..add(DoubleProperty('lit', lit))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(DiagnosticsProperty<ShapeBorder>('outline', outline))
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('insets', insets))
      ..add(DiagnosticsProperty<bool>('inside', inside));
  }
}

class _Cleared extends StatefulWidget {
  const _Cleared({
    required this.level,
    required this.lit,
    required this.pressed,
    required this.outline,
    required this.insets,
    required this.inside,
    required this.child,
  });

  final double level;
  final double lit;
  final bool pressed;
  final ShapeBorder outline;
  final EdgeInsets insets;
  final bool inside;
  final Widget child;

  @override
  State<_Cleared> createState() => _ClearedState();
}

// How far a face under a pointer steps toward the middle in dark mode: white to
// 94%, black to 6%.
const double _pointerStep = .06;

// In light mode the step is nearly twice as far: light glass shades to about
// 1.25:1 against its face at rest (at .06 it stood at 1.15:1, too faint to
// find). A dark face (the ink act) lightens by as much.
const double _pointerStepDay = .11;

// A row held down steps further than under a pointer, its words still over
// 4.5:1 on the face.
const double _pressedStep = 1.6;

// Steps what is under [outline] toward the middle by [step]: light pixels
// darken and dark pixels lighten by it, a mid grey stays. White laid by
// exclusion, so a clear layer under it takes no more than a breath of white.
class _PointerStep extends CustomPainter {
  const _PointerStep({
    required this.step,
    required this.outline,
    required this.textDirection,
  });

  final double step;
  final ShapeBorder outline;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (step <= 0) return;
    canvas.drawPath(
      outline.getOuterPath(Offset.zero & size, textDirection: textDirection),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: step)
        ..blendMode = BlendMode.exclusion,
    );
  }

  @override
  bool shouldRepaint(_PointerStep old) =>
      old.step != step ||
      old.outline != outline ||
      old.textDirection != textDirection;
}

class _ClearedState extends State<_Cleared> {
  @override
  Widget build(BuildContext context) {
    final at = widget.insets;
    final motion = FrostedMotion.of(context);
    final t = context.frostedTheme;
    // Under a pointer (the rim half lit) the face takes one step toward
    // the middle: white glass shades a little, dark glass and a solid dark
    // face lighten, so the step shows in light and dark mode.
    final step = t.isDark ? _pointerStep : _pointerStepDay;
    final veil = widget.pressed
        ? step * _pressedStep
        : widget.lit > 0 && widget.lit < 1
        ? step
        : 0.0;
    Widget placed(Widget child) => Positioned(
      left: at.left,
      top: at.top,
      right: at.right,
      bottom: at.bottom,
      child: IgnorePointer(child: child),
    );
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        // In light mode the keyboard's part rises a little: a close, faint
        // shadow under it, outside its outline. In dark mode, under the keys
        // only, the cleared glass glows on the dark behind it, as the ink act's
        // does.
        placed(
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.lit),
            duration: motion.fast,
            curve: motion.curve,
            builder: (context, lift, _) => lift <= 0
                ? const SizedBox.shrink()
                : _Rise(
                    outline: widget.outline,
                    shadows: t.isDark ? _nightGlow(lift) : frostedLift(t, lift),
                    textDirection: Directionality.maybeOf(context),
                    pixels: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
                  ),
          ),
        ),
        // Under the face, so it never touches the face's words.
        placed(
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.level),
            duration: motion.fast,
            curve: motion.curve,
            builder: (context, cleared, _) =>
                FrostedClearPatch(level: cleared, outline: widget.outline),
          ),
        ),
        if (widget.inside)
          FrostedClearing(level: 0, child: widget.child)
        else
          FrostedClearing(
            level: widget.level,
            lit: widget.lit,
            child: widget.child,
          ),
        // Over the face: the pointer's step.
        placed(
          TweenAnimationBuilder<double>(
            tween: Tween(end: veil),
            duration: motion.fast,
            curve: motion.curve,
            // Nothing of its own at rest: a box that paints there would
            // read as the part's face.
            builder: (context, step, _) => step <= 0
                ? const SizedBox.shrink()
                : CustomPaint(
                    painter: _PointerStep(
                      step: step,
                      outline: widget.outline,
                      textDirection: Directionality.maybeOf(context),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// The shadow of a component with the keyboard focus in light mode, at [lit]
/// from 0 to 1. In dark mode there is none, because the lighter border is
/// enough. A larger component has a larger shadow.
List<BoxShadow> frostedLift(FrostedThemeData t, double lit) {
  if (t.isDark || lit <= 0) return const <BoxShadow>[];
  final raised = t.shadows.raised;
  final shade = raised.isEmpty
      ? const Color(0x2E2A2464)
      : raised.first.color.withValues(alpha: 1);
  final strength = raised.isEmpty ? .16 : raised.first.color.a;
  // One close shadow: raised a little, its edge soft but near the part. Under
  // the keyboard a second, deeper one, so the part stands clear of its
  // neighbours at a glance.
  final keys = _keysOf(lit);
  return [
    BoxShadow(
      color: shade.withValues(alpha: math.min(.16, strength) * lit),
      offset: Offset(0, 3 * lit),
      blurRadius: 10 * lit,
      spreadRadius: -2,
    ),
    if (keys > 0)
      BoxShadow(
        color: shade.withValues(alpha: _keysShade * keys),
        offset: const Offset(0, 4),
        blurRadius: 12,
        spreadRadius: -1,
      ),
  ];
}

// How deep the keyboard's shadow is in light mode.
const double _keysShade = .4;

// How far a rim's light [lit] is past a pointer's half: the keyboard's share.
double _keysOf(double lit) =>
    ((lit - _pointerLit) / (1 - _pointerLit)).clamp(0.0, 1.0);

// The line between [outer] and [inner]. In a browser one of an even width round
// even corners is drawn as a line: for a box with another cut out of it the engine
// has a program for each kind of cut, and the page stands still while it is compiled.
void _drawLine(Canvas canvas, RRect outer, RRect inner, Paint paint) {
  if (frostedOnWeb) {
    final box = outer.scaleRadii(), r = box.tlRadius;
    final wide = inner.left - box.left;
    if (r.x == r.y &&
        r.x >= wide &&
        box.trRadius == r &&
        box.blRadius == r &&
        box.brRadius == r &&
        (inner.top - box.top - wide).abs() < .001 &&
        (box.right - inner.right - wide).abs() < .001 &&
        (box.bottom - inner.bottom - wide).abs() < .001) {
      return canvas.drawRRect(
        box.deflate(wide / 2),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = wide,
      );
    }
  }
  canvas.drawDRRect(outer, inner, paint);
}

// [shadows], the first on top as in CSS, outside [part] alone. A blur would cost
// the web's engine passes of its own in every frame, and one more to take the
// part out of it.
void _castOutside(
  Canvas canvas,
  RRect part,
  List<BoxShadow> shadows,
  double pixels,
) {
  for (final s in shadows.reversed) {
    if (s.blurRadius == 0 && s.offset == Offset.zero) {
      // A line round the part.
      final line = RawCornerBorder.outsetRRect(part, s.spreadRadius);
      if (s.spreadRadius > 0) {
        _drawLine(canvas, line, part, Paint()..color = s.color);
      }
      continue;
    }
    paintSoftShadow(
      canvas,
      part,
      color: s.color,
      sigma: s.blurSigma,
      offset: s.offset,
      spread: s.spreadRadius,
      outside: true,
      pixelRatio: pixels,
    );
  }
}

// [shadows] cast by [outline], drawn only outside it: glass never shows its
// own shadow through itself.
class _Rise extends LeafRenderObjectWidget {
  const _Rise({
    required this.outline,
    required this.shadows,
    required this.textDirection,
    required this.pixels,
  });

  // Device pixels per point.
  final double pixels;

  final ShapeBorder outline;
  final List<BoxShadow> shadows;
  final TextDirection? textDirection;

  @override
  _RenderRise createRenderObject(BuildContext context) => _RenderRise(
    outline: outline,
    shadows: shadows,
    textDirection: textDirection,
    pixels: pixels,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRise box) => box
    ..pixels = pixels
    ..outline = outline
    ..shadows = shadows
    ..textDirection = textDirection;
}

class _RenderRise extends RenderBox {
  _RenderRise({
    required this._outline,
    required this._shadows,
    required this._textDirection,
    required this._pixels,
  });

  double _pixels;
  set pixels(double v) {
    if (v == _pixels) return;
    _pixels = v;
    markNeedsPaint();
  }

  ShapeBorder _outline;
  set outline(ShapeBorder v) {
    if (v == _outline) return;
    _outline = v;
    markNeedsPaint();
  }

  List<BoxShadow> _shadows;
  set shadows(List<BoxShadow> v) {
    if (listEquals(v, _shadows)) return;
    _shadows = v;
    markNeedsPaint();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_shadows.isEmpty) return;
    final box = offset & size;
    final canvas = context.canvas;
    // [frostedLift] is drawn for a part 36 high; a smaller one (a check, a
    // knob) casts it smaller, a larger one (a row, a card) a little larger.
    final k = (size.shortestSide / 36).clamp(.55, 1.25);
    final shadows = [for (final s in _shadows) s.scale(k)];
    var reach = 0.0;
    for (final s in shadows) {
      reach = math.max(
        reach,
        s.offset.distance + s.spreadRadius.abs() + s.blurRadius * 2,
      );
    }
    // Outside the part only. On the web a round part's come without a blur.
    final round = frostedOnWeb
        ? RawCornerBorder.maybeRRect(
            _outline,
            box,
            textDirection: _textDirection,
          )
        : null;
    if (round != null) {
      return _castOutside(canvas, round, shadows, _pixels);
    }
    // Any other is clipped round it, or taken out of the shadows
    // where such a clip costs a picture in every frame.
    final outline = _outline.getOuterPath(box, textDirection: _textDirection);
    final cutOut = frostedWithoutWasm;
    if (cutOut) {
      canvas.saveLayer(box.inflate(reach), Paint());
    } else {
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(box.inflate(reach))
            ..addPath(outline, Offset.zero),
        );
    }
    for (final s in shadows.reversed) {
      paintBoxShadow(
        canvas,
        RRect.fromRectXY(box.inflate(s.spreadRadius), 0, 0),
        s,
        shape: _outline,
        textDirection: _textDirection,
      );
    }
    if (cutOut) {
      canvas.drawPath(outline, Paint()..blendMode = BlendMode.dstOut);
    }
    canvas.restore();
  }
}

/// Whether [rim] is a dark border, as that of an empty checkbox. It stays as it
/// is with the focus, and the light is inside it.
bool frostedRimIsBoundary(Color rim) =>
    rim.a >= .5 && rim.withValues(alpha: 1).computeLuminance() < .3;

// How much light the ink's face lets through under the keyboard, in light
// and in dark mode.
const double _inkDay = .24, _inkNight = .1;

/// The colour over a dark button, or a checkbox or a switch that is on, with
/// the keyboard focus: a pale white in light mode, and a pale black in dark
/// mode.
Color frostedInkLight(FrostedThemeData t, double lit) => t.isDark
    ? const Color(0xFF000000).withValues(alpha: _inkNight * _keysOf(lit))
    : const Color(0xFFFFFFFF).withValues(alpha: _inkDay * _keysOf(lit));

// How strongly lit paint glass glows on the dark behind it.
const double _litGlow = 0.45;

// The light a resting pointer leaves on a part (FrostedFocusRing's).
const double _pointerLit = 0.5;

// In dark mode the light a part lit by the keyboard casts on the dark behind
// it: white, soft, outside its outline; none under a pointer's half light.
List<BoxShadow> _nightGlow(double lit) {
  final keys = _keysOf(lit);
  if (keys <= 0) return const [];
  return [
    BoxShadow(
      color: const Color(0xFFFFFFFF).withValues(alpha: _litGlow * keys),
      blurRadius: 12,
      spreadRadius: 2,
    ),
  ];
}

/// The colour of a border [rim] with the focus, at [lit] from 0 to 1. It
/// becomes lighter, but not plain white in dark mode.
Color frostedRimLight(FrostedThemeData t, Color? rim, double lit) {
  final white = t.isDark ? const Color(0xE6FFFFFF) : const Color(0xFFFFFFFF);
  if (rim == null) return white.withValues(alpha: white.a * lit);
  final light = const Color(0xFFFFFFFF).withValues(
    alpha: t.isDark
        ? math.max(rim.a, math.min(.55, rim.a + .3))
        : math.max(rim.a, math.min(1.0, rim.a + .4)),
  );
  // The light comes in over the rim: mixed as light is, by how much of each
  // is there, so a faint dark rim half lit is nearly white and never a grey
  // line between its own shade and the light.
  if (lit <= 0) return rim;
  if (lit >= 1) return light;
  final at = lit;
  final alpha = rim.a * (1 - at) + light.a * at;
  double mix(double from, double to) =>
      (from * rim.a * (1 - at) + to * light.a * at) / alpha;
  return Color.from(
    alpha: alpha,
    red: mix(rim.r, light.r),
    green: mix(rim.g, light.g),
    blue: mix(rim.b, light.b),
  );
}

/// What is behind a component that becomes clearer by [level]: less white and
/// more colour, inside [outline].
///
/// In light mode it never becomes darker than what the text of the theme is
/// made for, so that the text stays easy to read.
class FrostedClearPatch extends StatelessWidget {
  /// Makes what is behind [outline] clearer by [level].
  const FrostedClearPatch({
    required this.level,
    required this.outline,
    super.key,
  });

  /// How much clearer; 0 draws nothing.
  final double level;

  /// The shape of the component.
  final ShapeBorder outline;

  /// How much of the white goes away at most, in light and in dark mode.
  static const double light = .65, dark = .45;

  /// The old name of [light].
  @Deprecated('Use light. This was deprecated after frosted_ui 5.6.0.')
  static const double day = light;

  /// The old name of [dark].
  @Deprecated('Use dark. This was deprecated after frosted_ui 5.6.0.')
  static const double night = dark;

  /// How much more colour shows at most.
  static const double colour = 1;

  /// The grey towards which the colours move in light mode, from the glass of
  /// the theme over black.
  static double fixedPoint(FrostedThemeData t) {
    final m = t.materials;
    var most = 0.0;
    for (final g in [m.sheer, m.pane, m.well, m.slab, m.bar]) {
      final c = g.backgroundOver(const Color(0xFF000000));
      most = math.max(most, math.max(c.r, math.max(c.g, c.b)));
    }
    return most;
  }

  /// The colour matrix for [level], and what is added after it.
  static (List<double>, double) of(FrostedThemeData t, double level) {
    final m = frostedSaturate(1 + colour * level);
    final k = 1 - (t.isDark ? dark : light) * level;
    for (var i = 0; i < 15; i++) {
      if (i % 5 < 4) m[i] *= k;
    }
    return (m, t.isDark ? 0.0 : fixedPoint(t) * (1 - k));
  }

  @override
  Widget build(BuildContext context) {
    if (level <= 0) return const SizedBox.shrink();
    final (matrix, lift) = of(context.frostedTheme, level);
    return RawBackdropBlur(
      sigma: 0,
      colors: [
        for (var i = 0; i < 20; i++)
          // The offset column is in 0 to 255.
          i == 4 || i == 9 || i == 14 ? lift * 255 : matrix[i],
      ],
      shape: outline,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('level', level))
      ..add(DiagnosticsProperty<ShapeBorder>('outline', outline));
  }
}

/// A blur with more colour, as `backdrop-filter: blur(24px) saturate(130%)` in
/// CSS.
ui.ImageFilter frostedFrost({
  double blur = FrostedChromeMetrics.frostBlur,
  double saturation = FrostedChromeMetrics.frostSaturation,
}) => ui.ImageFilter.compose(
  outer: ui.ColorFilter.matrix(frostedSaturate(saturation)),
  inner: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
);

/// The colour matrix of `saturate(s)` in CSS.
List<double> frostedSaturate(double s) => <double>[
  0.213 + 0.787 * s,
  0.715 - 0.715 * s,
  0.072 - 0.072 * s,
  0,
  0,
  0.213 - 0.213 * s,
  0.715 + 0.285 * s,
  0.072 - 0.072 * s,
  0,
  0,
  0.213 - 0.213 * s,
  0.715 - 0.715 * s,
  0.072 + 0.928 * s,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

/// The corners of the theme in another style, as cut corners
/// ([RawCornerScale.style]). A surface with fully round ends keeps them.
@immutable
class _ThemeCut extends OutlinedBorder {
  /// Corners with [borderRadius] in [style].
  const _ThemeCut({
    required this.style,
    required this.borderRadius,
    super.side,
  });

  /// The style of the corners.
  final RawCornerStyle style;

  /// The radius of the corners.
  final BorderRadius borderRadius;

  OutlinedBorder _at(Rect rect) {
    final half = rect.shortestSide / 2;
    final r = borderRadius;
    final full = [
      r.topLeft,
      r.topRight,
      r.bottomLeft,
      r.bottomRight,
    ].every((c) => c.x >= half - .01 && c.y >= half - .01);
    return full
        ? RoundedRectangleBorder(side: side, borderRadius: borderRadius)
        : RawCornerBorder(side: side, style: style, borderRadius: borderRadius);
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _at(rect).paint(canvas, rect, textDirection: textDirection);

  @override
  _ThemeCut scale(double t) => _ThemeCut(
    style: style,
    borderRadius: borderRadius * t,
    side: side.scale(t),
  );

  @override
  _ThemeCut copyWith({BorderSide? side}) => _ThemeCut(
    style: style,
    borderRadius: borderRadius,
    side: side ?? this.side,
  );

  @override
  bool operator ==(Object other) =>
      other is _ThemeCut &&
      other.style == style &&
      other.borderRadius == borderRadius &&
      other.side == side;

  @override
  int get hashCode => Object.hash(style, borderRadius, side);

  @override
  String toString() => '_ThemeCut(${style.name}, $borderRadius)';
}

// [outline] as this build draws it. In a web build without WebAssembly an
// eased corner is a plain round one of its radius: the engine there draws a
// picture of every eased outline, again in each frame of a scroll. Apps and
// WebAssembly builds keep the eased corner, and any other outline is drawn as
// given.
OutlinedBorder _asDrawn(OutlinedBorder outline) {
  if (!frostedWithoutWasm) return outline;
  return switch (outline) {
    _ThemeCut(
      style: RawCornerStyle.continuous,
      :final side,
      :final borderRadius,
    ) =>
      RoundedRectangleBorder(side: side, borderRadius: borderRadius),
    RoundedSuperellipseBorder(:final side, :final borderRadius) =>
      RoundedRectangleBorder(side: side, borderRadius: borderRadius),
    RawCornerBorder(
      style: RawCornerStyle.continuous,
      styles: null,
      full: false,
      :final side,
      :final borderRadius,
    ) =>
      RoundedRectangleBorder(side: side, borderRadius: borderRadius),
    _ => outline,
  };
}

/// A surface of glass or of a plain colour, with its border, its shadows and
/// its content.
///
/// Glass blurs what is behind it. On other glass it isn't blurred again, but
/// becomes lighter ([merge]). Under Reduce Transparency it is opaque.
///
/// A change of its colours is smooth, or at once under Reduce Motion. For
/// Frosted's own components.
class FrostedGlass extends StatelessWidget {
  /// A surface of a [material] round its [child].
  const FrostedGlass({
    required this.material,
    required this.radius,
    this.shape,
    this.color,
    this.gradients = const <Gradient>[],
    this.overlayColor,
    this.edge,
    this.edges = const EdgeInsets.all(FrostedChromeMetrics.outline),
    this.sheen,
    this.ring,
    this.litFromAbove = false,
    this.shadows = const <BoxShadow>[],
    this.padding = EdgeInsets.zero,
    this.clipChild = false,
    this.merge,
    this.extendBelow = 0,
    this.child,
    super.key,
  }) : assert(extendBelow >= 0);

  /// What the surface is made of.
  final FrostedMaterial material;

  /// How far it is drawn on below its box. A panel at the bottom of the screen
  /// runs off it, and shows no edge there. Defaults to 0.
  final double extendBelow;

  /// Whether it becomes lighter on other glass ([FrostedMerge.merge]) or blurs
  /// what is behind it by itself ([FrostedMerge.separate]). Null uses the
  /// nearest [FrostedMergeScope], or else [FrostedThemeData.merges].
  final FrostedMerge? merge;

  /// The corners.
  final BorderRadius radius;

  /// The shape from a style, instead of [radius].
  final OutlinedBorder? shape;

  /// A colour over the background, as for the pointer.
  final Color? overlayColor;

  /// A plain colour below the [gradients].
  final Color? color;

  /// The gradients. The first is at the bottom, unlike in CSS.
  final List<Gradient> gradients;

  /// The colour of the border; null draws none.
  final Color? edge;

  /// The width of the border on each side; 0 leaves a side out.
  final EdgeInsets edges;

  /// The light at the top edge.
  final Color? sheen;

  /// The colour of the line inside the border.
  final Color? ring;

  /// Whether the border and the line inside it are strongest at the top and
  /// fade towards the bottom. False draws them the same all round.
  final bool litFromAbove;

  /// The shadows. The first is on top, as in CSS.
  final List<BoxShadow> shadows;

  /// The padding, inside the border.
  final EdgeInsets padding;

  /// Whether the child is cut off at the shape.
  final bool clipChild;

  /// The content.
  final Widget? child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<FrostedMaterial>('material', material))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('edge', edge, defaultValue: null))
      ..add(ColorProperty('ring', ring, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows));
    properties.add(DiagnosticsProperty<BorderRadius>('radius', radius));
    properties.add(DiagnosticsProperty<OutlinedBorder>('shape', shape));
    properties.add(ColorProperty('overlayColor', overlayColor));
    properties.add(IterableProperty<Gradient>('gradients', gradients));
    properties.add(DiagnosticsProperty<EdgeInsets>('edges', edges));
    properties.add(ColorProperty('sheen', sheen));
    properties.add(DiagnosticsProperty<bool>('litFromAbove', litFromAbove));
    properties.add(DiagnosticsProperty<EdgeInsets>('padding', padding));
    properties.add(DiagnosticsProperty<bool>('clipChild', clipChild));
    properties.add(
      EnumProperty<FrostedMerge>('merge', merge, defaultValue: null),
    );
    properties.add(DoubleProperty('extendBelow', extendBelow, defaultValue: 0));
  }

  @override
  Widget build(BuildContext context) {
    // A styled part's outermost face draws its style's face slots in place of
    // its own (FrostedStyled.surface); the faces inside it draw their own.
    final offered = FrostedPartSurface.offeredTo(context);
    if (offered != null) {
      return FrostedPartSurface.taken(child: _styledBy(offered, context));
    }
    // A change of outline from one state to another (an app's corners, a
    // style's shape) eases with the paint, as the rest of the face does:
    // the clip, the blur and the paint follow the eased outline, so no
    // corner snaps.
    final style = context.frostedTheme.shapeScheme.corners.style;
    final outline = _asDrawn(
      shape ??
          (style == RawCornerStyle.round
              ? RoundedRectangleBorder(borderRadius: radius)
              : _ThemeCut(style: style, borderRadius: radius)),
    );
    final motion = FrostedMotion.of(context);
    return TweenAnimationBuilder<ShapeBorder?>(
      tween: _OutlineTween(end: outline),
      duration: motion.fast,
      curve: motion.curve,
      builder: (context, eased, _) =>
          _drawn(context, eased is OutlinedBorder ? eased : outline),
    );
  }

  // This face with [p]'s slots in place of its own: an app's fill is laid
  // as paint (no glass, no gradients under it), as the parts' own styles
  // draw one; an app's side takes the face's ring with it.
  FrostedGlass _styledBy(FrostedPartSurface p, BuildContext context) {
    final side = p.side;
    final none =
        side != null && (side.style == BorderStyle.none || side.width <= 0);
    final fill = p.fill;
    return FrostedGlass(
      material: fill != null ? FrostedMaterial.paint : material,
      radius: radius,
      shape: p.outlineIn(context.frostedTheme) ?? shape,
      color: fill ?? color,
      gradients: fill != null ? const <Gradient>[] : gradients,
      overlayColor: p.overlay ?? overlayColor,
      edge: side != null ? (none ? null : side.color) : p.edge ?? edge,
      edges: side != null && !none ? EdgeInsets.all(side.width) : edges,
      sheen: sheen,
      ring: side != null || p.edge != null ? null : ring,
      litFromAbove: litFromAbove,
      shadows:
          p.shadows ??
          (p.depth == null ? shadows : frostedAtDepth(shadows, p.depth!)),
      padding: p.padding ?? padding,
      clipChild: clipChild,
      merge: merge,
      extendBelow: extendBelow,
      child: child,
    );
  }

  // Whether the face is ink: solid paint, dark in light mode and light in
  // dark mode.
  bool _isInk(FrostedThemeData t) {
    final fills = [?color, for (final g in gradients) ...g.colors];
    return fills.isNotEmpty &&
        fills.every((c) => c.a > .5 && (c.computeLuminance() > .5) == t.isDark);
  }

  Widget _drawn(BuildContext context, OutlinedBorder cut) {
    final direction = Directionality.maybeOf(context);
    final corners = cut is RoundedRectangleBorder
        ? cut.borderRadius.resolve(direction)
        : radius;
    final path = cut is RoundedRectangleBorder ? null : cut;
    final outline = path ?? RoundedRectangleBorder(borderRadius: corners);
    Widget clip(Widget child) => path == null
        ? RawClipRRect(borderRadius: corners, child: child)
        : ClipPath(
            clipper: ShapeBorderClipper(shape: path, textDirection: direction),
            child: child,
          );
    // What is laid over a pane is drawn in its shape, where that is a round box.
    Widget over(CustomPainter painter) => path == null
        ? CustomPaint(painter: painter)
        : clip(CustomPaint(painter: painter));
    // As CSS's border box: the edge takes room of its own inside the face.
    final room = edge == null ? padding : padding + edges;
    Widget? inside = child == null
        ? null
        : Padding(padding: room, child: child);
    final recipe = material.isGlass
        ? context.frostedTheme.materials.of(material)
        : null;
    // On glass it is raised a step, unless it stands as on the page.
    final stands =
        FrostedOnGlass.of(context) &&
        FrostedMerge.resolve(context, own: merge, kind: FrostedGlass) ==
            FrostedMerge.merge;
    final onGlass = recipe != null && stands;
    final opaque = recipe != null && frostedOpaqueAt(context);
    if (inside != null && recipe != null) {
      inside = FrostedOnGlass(material: material, child: inside);
    }
    // Words on a fill (glass, a plate of paint) keep the theme's own ink
    // where the page's take the backdrop's (FrostedPageForeground).
    final page = FrostedPageForegroundScope.maybeOf(context);
    if (inside != null &&
        page != null &&
        page.on &&
        (recipe != null ||
            page.carries(color, gradients, tint: overlayColor))) {
      inside = FrostedPageForegroundScope.onFill(context, inside);
    }
    // A part's focus clears its own face and lights its own rim, not the
    // faces it holds.
    final clearing = FrostedClearing.of(context);
    final lit = FrostedClearing.litOf(context);
    if (inside != null) inside = FrostedClearing(level: 0, child: inside);
    // A panel forming: this glass's frost at the presence's share, the
    // surfaces it holds whole within it.
    final presence = FrostedPresence.maybeOf(context);
    final formed = (presence ?? 1).clamp(0.0, 1.0);
    // There with nothing forming too: what the face holds would begin again
    // under another shape of tree once a panel or a row has arrived.
    if (inside != null) inside = FrostedPresence(value: 1, child: inside);
    if (inside != null && clipChild) inside = clip(inside);
    // Glass's own layers under the face's: the tint (raised on glass, opaque
    // without transparency), then the face's fill over it.
    // Cleared, glass on glass thins its milk (a well's shade, which lowers
    // it, stays); glass over the page clears its blur below.
    final base = recipe == null
        ? null
        : opaque
        ? recipe.opaque
        : onGlass && recipe.raised.computeLuminance() > .5
        ? recipe.raised.withValues(alpha: recipe.raised.a * (1 - .5 * clearing))
        : onGlass
        ? recipe.raised
        : recipe.tint;
    final rim = ring ?? recipe?.rim;
    final t = context.frostedTheme;
    // Over the night sky, a fill of paint that lets the sky through (a chosen
    // plate on the page) softens what is behind it as sheer glass does: no
    // star reads as a mark beside its words. Glass blurs its own.
    final c = color;
    final softens =
        recipe == null &&
        t.backdrop.kind == FrostedBackdropKind.night &&
        c != null &&
        c.a > 0 &&
        c.a < 1 &&
        !stands;
    // Lit, the rim it has catches a little more light: its ring when it has
    // one, else its edge. A part with neither, or whose rim is its dark
    // boundary (an empty check's), takes the clearing alone: no line is
    // drawn where the glass has none.
    var (ringLit, edgeLit) = (rim, edge);
    var sheenLit = sheen ?? recipe?.sheen;
    var glow = const <BoxShadow>[];
    var wash = overlayColor;
    if (lit > 0) {
      if (rim != null) {
        if (!frostedRimIsBoundary(rim)) ringLit = frostedRimLight(t, rim, lit);
      } else if (edge case final edge?) {
        if (!frostedRimIsBoundary(edge)) {
          edgeLit = frostedRimLight(t, edge, lit);
        }
      } else if (sheenLit != null && lit > _pointerLit) {
        // Paint with no rim (the ink act), under the keyboard only (a
        // pointer's half light leaves it be): the light it catches along its
        // top brightens, and in dark mode the lit glass glows on what is behind
        // it.
        sheenLit = frostedRimLight(t, sheenLit, _keysOf(lit));
        if (t.isDark) glow = _nightGlow(lit);
      }
      // Ink (the main button, a check that is on) is too solid to clear:
      // under the keyboard its face lets more of the light through instead,
      // dark ink lighter, light ink a little darker.
      if (lit > _pointerLit && recipe == null && _isInk(t)) {
        final through = frostedInkLight(t, lit);
        wash = wash == null ? through : Color.alphaBlend(wash, through);
      }
    }
    final motion = FrostedMotion.of(context);
    // Glass's rim and sheen catch the theme's light (FrostedRim): its
    // strength, its width and the side it comes from. A well's rim says where
    // to press or to write (an empty check, a switch, a field), so it is never
    // under the look's own strength, whatever the panes' is.
    final knob = recipe == null
        ? FrostedRim.look
        : material == FrostedMaterial.well && t.rim.strength < 1
        ? t.rim.copyWith(strength: 1)
        : t.rim;
    Color? caught(Color? c) => c == null ? null : knob.lit(c);
    Widget face = _FacePaint(
      style: _FaceStyle(
        base: base,
        color: color,
        gradients: gradients,
        wash: wash,
        edge: edgeLit,
        sheen: caught(sheenLit),
        shade: recipe?.shade,
        ring: caught(ringLit),
        shadows: [
          ...shadows.isEmpty && recipe != null && !onGlass
              ? recipe.shadows
              : shadows,
          ...glow,
        ],
      ),
      radius: corners,
      path: path,
      edged: edge != null,
      edges: edges,
      litFromAbove: litFromAbove,
      rim: knob,
      textDirection: direction,
      extendBelow: extendBelow,
      duration: motion.fast,
      curve: motion.curve,
      child: inside ?? SizedBox(width: room.horizontal, height: room.vertical),
    );
    // Forming, the face (its tint, fill, rim, shadows and what stands on
    // it) lays at the presence's share: an Opacity over paint alone, the
    // blur under it its own layer, never faded.
    final laid = (FrostedPresence.faceOf(context) ?? 1).clamp(0.0, 1.0);
    face = _Laid(opacity: laid, child: face);
    // Always a stack, the face its last child: a face turning from glass to
    // paint (a chip chosen) keeps its paint's state and eases.
    final shares =
        material == FrostedMaterial.sheer ||
        material == FrostedMaterial.pane ||
        material == FrostedMaterial.well;
    face = Stack(
      fit: StackFit.passthrough,
      children: [
        if (recipe != null && !opaque && !onGlass) ...[
          Positioned.fill(
            // None formed, none laid: a blur under an Opacity reads an empty
            // layer.
            child: formed <= 0
                ? const SizedBox.expand()
                : TweenAnimationBuilder<double>(
                    tween: Tween(end: clearing),
                    duration: motion.fast,
                    curve: motion.curve,
                    builder: (context, cleared, _) {
                      final (sigma, colors) = frostedPaneBlur(
                        recipe,
                        cleared,
                        presence: formed,
                      );
                      return RawBackdropBlur(
                        sigma: sigma,
                        colors: colors,
                        shape: outline,
                        grouped: shares,
                      );
                    },
                  ),
          ),
          // Light glass's floor, laid over the filtered backdrop.
          if (recipe.floor > 0)
            Positioned.fill(
              child: formed <= 0
                  ? const SizedBox.expand()
                  : over(
                      _Lift(
                        recipe.floor * formed,
                        path == null ? corners : null,
                      ),
                    ),
            ),
          // The theme's grain over the blur.
          if (!t.grain.isNone)
            Positioned.fill(
              child: over(
                _Grain(
                  t.grain,
                  MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
                  formed,
                  path == null ? corners : null,
                ),
              ),
            ),
        ],
        if (softens)
          Positioned.fill(
            child: formed <= 0
                ? const SizedBox.expand()
                : RawBackdropBlur(
                    sigma: t.materials.sheer.blur * formed,
                    shape: outline,
                  ),
          ),
        face,
      ],
    );
    return recipe != null && !opaque && !onGlass || softens
        ? RawBackdropSurface(child: face)
        : face;
  }
}

/// An [Opacity] without a layer of its own at 1.
class _Laid extends Opacity {
  const _Laid({required super.opacity, required super.child});

  @override
  RenderOpacity createRenderObject(BuildContext context) => _RenderLaid(
    opacity: opacity,
    alwaysIncludeSemantics: alwaysIncludeSemantics,
  );
}

class _RenderLaid extends RenderOpacity implements RawPaintsNothing {
  _RenderLaid({super.opacity, super.alwaysIncludeSemantics});

  // Also whether it is a repaint boundary.
  @override
  bool get alwaysNeedsCompositing =>
      super.alwaysNeedsCompositing && opacity < 1;
}

/// Lays white over what is behind light glass, so that it is never darker than
/// [floor].
class _Lift extends CustomPainter {
  const _Lift(this.floor, this.corners);

  final double floor;

  // The pane's, or null: it is cut to another shape.
  final BorderRadius? corners;

  @override
  void paint(Canvas canvas, Size size) => _drawIn(
    canvas,
    Offset.zero & size,
    corners,
    Paint()
      // Only where something is behind.
      ..blendMode = BlendMode.srcATop
      ..color = Color.fromRGBO(255, 255, 255, floor),
  );

  @override
  bool shouldRepaint(_Lift oldDelegate) =>
      oldDelegate.floor != floor || oldDelegate.corners != corners;
}

void _drawIn(Canvas canvas, Rect box, BorderRadius? corners, Paint paint) =>
    corners == null || corners == BorderRadius.zero
    ? canvas.drawRect(box, paint)
    : canvas.drawRRect(corners.toRRect(box), paint);

/// The fine grain of frosted glass ([FrostedGrain]), which stays as fine on a
/// sharp screen as on another.
class _Grain extends CustomPainter {
  const _Grain(this.grain, this.devicePixelRatio, this.formed, this.corners);

  final FrostedGrain grain;

  final double devicePixelRatio;

  // How far the frost has formed: the grain lies at that share.
  final double formed;

  // As in [_Lift].
  final BorderRadius? corners;

  static ui.Image? _tile;

  // 128 square of speckle, made once: a quarter of the pixels darker, a
  // quarter lighter, each by how far its draw falls from the middle.
  static ui.Image get tile => _tile ??= () {
    const n = 128;
    final random = math.Random(7);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final v = random.nextDouble();
        final Color? speck = v < .25
            ? Color.fromRGBO(0, 0, 0, (.25 - v) * 4)
            : v > .75
            ? Color.fromRGBO(255, 255, 255, (v - .75) * 4)
            : null;
        if (speck != null) {
          canvas.drawRect(
            Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
            Paint()..color = speck,
          );
        }
      }
    }
    return recorder.endRecording().toImageSync(n, n);
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final speck = grain.scale <= 0 ? 1.0 : grain.scale;
    final scale = speck / devicePixelRatio;
    _drawIn(
      canvas,
      Offset.zero & size,
      corners,
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          (grain.amount * formed).clamp(0.0, 1.0),
        )
        ..filterQuality = speck > 1 ? FilterQuality.low : FilterQuality.none
        ..shader = ImageShader(
          tile,
          TileMode.repeated,
          TileMode.repeated,
          Matrix4.diagonal3Values(scale, scale, 1).storage,
        ),
    );
  }

  @override
  bool shouldRepaint(_Grain oldDelegate) =>
      oldDelegate.grain != grain ||
      oldDelegate.devicePixelRatio != devicePixelRatio ||
      oldDelegate.formed != formed ||
      oldDelegate.corners != corners;
}

/// What a surface draws in a state, and what changes smoothly to the next one.
/// Its shape changes on its own.
@immutable
class _FaceStyle {
  const _FaceStyle({
    required this.base,
    required this.color,
    required this.gradients,
    required this.wash,
    required this.edge,
    required this.sheen,
    required this.shade,
    required this.ring,
    required this.shadows,
  });

  final Color? base;
  final Color? color;
  final List<Gradient> gradients;
  final Color? wash;
  final Color? edge;
  final Color? sheen;
  final Color? shade;
  final Color? ring;
  final List<BoxShadow> shadows;

  /// Mixes [a] and [b]. What only one of them has fades in or out.
  static _FaceStyle lerp(_FaceStyle a, _FaceStyle b, double t) => _FaceStyle(
    base: Color.lerp(a.base, b.base, t),
    color: Color.lerp(a.color, b.color, t),
    gradients: [
      for (var i = 0; i < math.max(a.gradients.length, b.gradients.length); i++)
        // One side has it at each index, so the lerp is never null.
        Gradient.lerp(
          i < a.gradients.length ? a.gradients[i] : null,
          i < b.gradients.length ? b.gradients[i] : null,
          t,
        )!,
    ],
    wash: Color.lerp(a.wash, b.wash, t),
    edge: Color.lerp(a.edge, b.edge, t),
    sheen: Color.lerp(a.sheen, b.sheen, t),
    shade: Color.lerp(a.shade, b.shade, t),
    ring: Color.lerp(a.ring, b.ring, t),
    shadows: BoxShadow.lerpList(a.shadows, b.shadows, t) ?? const [],
  );

  @override
  bool operator ==(Object other) =>
      other is _FaceStyle &&
      other.base == base &&
      other.color == color &&
      _FacePainter._same(other.gradients, gradients) &&
      other.wash == wash &&
      other.edge == edge &&
      other.sheen == sheen &&
      other.shade == shade &&
      other.ring == ring &&
      _FacePainter._same(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    base,
    color,
    Object.hashAll(gradients),
    wash,
    edge,
    sheen,
    shade,
    ring,
    Object.hashAll(shadows),
  );
}

// Between two outlines, as ShapeBorder.lerp eases them.
class _OutlineTween extends Tween<ShapeBorder?> {
  _OutlineTween({super.end});

  @override
  ShapeBorder? lerp(double t) => ShapeBorder.lerp(begin, end, t);
}

class _FaceStyleTween extends Tween<_FaceStyle> {
  _FaceStyleTween({super.begin});

  @override
  _FaceStyle lerp(double t) => _FaceStyle.lerp(begin!, end!, t);
}

/// Draws a surface, with a smooth change to a new [style].
class _FacePaint extends ImplicitlyAnimatedWidget {
  const _FacePaint({
    required this.style,
    required this.radius,
    required this.path,
    required this.edged,
    required this.edges,
    required this.litFromAbove,
    required this.rim,
    required this.textDirection,
    required this.extendBelow,
    required this.child,
    required super.duration,
    super.curve,
  });

  final _FaceStyle style;
  final BorderRadius radius;
  final OutlinedBorder? path;
  final bool edged;
  final EdgeInsets edges;
  final bool litFromAbove;
  final FrostedRim rim;
  final TextDirection? textDirection;
  final double extendBelow;
  final Widget child;

  @override
  AnimatedWidgetBaseState<_FacePaint> createState() => _FacePaintState();
}

class _FacePaintState extends AnimatedWidgetBaseState<_FacePaint> {
  _FaceStyleTween? _style;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _style = visitor(
      _style,
      widget.style,
      (value) => _FaceStyleTween(begin: value as _FaceStyle),
    ) as _FaceStyleTween?;
  }

  @override
  Widget build(BuildContext context) {
    final s = _style!.evaluate(animation);
    return CustomPaint(
      painter: _FacePainter(
        radius: widget.radius,
        path: widget.path,
        base: s.base,
        color: s.color,
        gradients: s.gradients,
        wash: s.wash,
        edge: s.edge,
        edged: widget.edged,
        edges: widget.edges,
        sheen: s.sheen,
        shade: s.shade,
        ring: s.ring,
        shadows: s.shadows,
        litFromAbove: widget.litFromAbove,
        rim: widget.rim,
        textDirection: widget.textDirection,
        pixels: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        extendBelow: widget.extendBelow,
      ),
      child: widget.child,
    );
  }
}

class _FacePainter extends CustomPainter {
  const _FacePainter({
    required this.radius,
    required this.path,
    required this.base,
    required this.color,
    required this.gradients,
    required this.wash,
    required this.edge,
    required this.edged,
    required this.edges,
    required this.sheen,
    required this.shade,
    required this.ring,
    required this.shadows,
    required this.litFromAbove,
    required this.rim,
    required this.textDirection,
    required this.pixels,
    required this.extendBelow,
  });

  // Device pixels per point.
  final double pixels;

  final BorderRadius radius;
  final OutlinedBorder? path;
  final double extendBelow;
  final Color? base;
  final Color? color;
  final List<Gradient> gradients;
  final Color? wash;
  final Color? edge;

  /// Whether the border takes up space, which is that of the new state at once.
  final bool edged;
  final EdgeInsets edges;
  final Color? sheen;
  final Color? shade;
  final Color? ring;

  final List<BoxShadow> shadows;
  final bool litFromAbove;
  final FrostedRim rim;
  final TextDirection? textDirection;

  // Where the sheen's light comes from: 1 px (the rim's width) toward the
  // light, straight above for Frosted's own.
  Offset get _toLight {
    if (rim.angle == 0) return Offset(0, rim.width);
    final a = rim.angle * math.pi / 180;
    return Offset(-math.sin(a), math.cos(a)) * rim.width;
  }

  // The ring's width.
  double get _ringWidth => FrostedChromeMetrics.outline * rim.width;

  /// The paint of the border and of the line inside it, which can fade towards
  /// the bottom.
  Paint _rim(Color color, Rect rect) => litFromAbove
      ? (Paint()
          ..shader = RawLinearGradient(
            begin: rim.angle == 0
                ? Alignment.topCenter
                : Alignment(
                    math.sin(rim.angle * math.pi / 180),
                    -math.cos(rim.angle * math.pi / 180),
                  ),
            end: rim.angle == 0
                ? Alignment.bottomCenter
                : Alignment(
                    -math.sin(rim.angle * math.pi / 180),
                    math.cos(rim.angle * math.pi / 180),
                  ),
            colors: [
              color,
              color.withValues(alpha: color.a * .3),
              color.withValues(alpha: 0),
            ],
            stops: const [0, .5, 1],
          ).createShader(rect))
      : (Paint()..color = color);

  @override
  void paint(Canvas canvas, Size size) {
    size = Size(size.width, size.height + extendBelow);
    final cut = path;
    if (cut != null) return _paintPath(canvas, Offset.zero & size, cut);
    final rect = Offset.zero & size;
    final outer = radius.toRRect(rect);
    if (shadows.isNotEmpty && frostedOnWeb) {
      _castOutside(canvas, outer, shadows, pixels);
    } else if (shadows.isNotEmpty) {
      var reach = 1.0;
      for (final s in shadows) {
        reach = math.max(
          reach,
          s.offset.distance + s.spreadRadius.abs() + 3 * s.blurSigma + 1,
        );
      }
      // The shadows lie outside the surface only: clipped round it, or, where
      // the engine draws a picture of such a clip in every frame, laid whole
      // and the surface's own shape taken out of them.
      final cutOut = frostedWithoutWasm;
      if (cutOut) {
        canvas.saveLayer(rect.inflate(reach), Paint());
      } else {
        canvas
          ..save()
          ..clipPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(rect.inflate(reach))
              ..addRRect(outer),
          );
      }
      // CSS stacks a box's shadows with the first on top.
      for (final s in shadows.reversed) {
        canvas.drawRRect(
          RawCornerBorder.outsetRRect(outer.shift(s.offset), s.spreadRadius),
          s.toPaint(),
        );
      }
      if (cutOut) {
        canvas.drawRRect(outer, Paint()..blendMode = BlendMode.dstOut);
      }
      canvas.restore();
    }
    final under = base;
    if (under != null) canvas.drawRRect(outer, Paint()..color = under);
    final fill = color;
    if (fill != null) canvas.drawRRect(outer, Paint()..color = fill);
    for (final g in gradients) {
      canvas.drawRRect(
        outer,
        Paint()..shader = g.createShader(rect, textDirection: textDirection),
      );
    }
    final over = wash;
    if (over != null) canvas.drawRRect(outer, Paint()..color = over);
    final inner = edged ? _inside(outer, edges) : outer;
    final dusk = shade;
    if (dusk != null) {
      _alongEdge(canvas, inner, const Offset(0, 2), dusk);
    }
    final light = sheen;
    if (light != null) {
      _alongEdge(canvas, inner, _toLight, light);
    }
    final inRing = ring;
    if (inRing != null) {
      _drawLine(canvas, inner, inner.deflate(_ringWidth), _rim(inRing, rect));
    }
    final line = edge;
    if (line != null) {
      _drawLine(canvas, outer, inner, _rim(line, rect));
    }
  }

  // What [face] moved by [by] leaves bare of it: the light or the shade along
  // one edge, between two round boxes and so without an outline of its own.
  static void _alongEdge(Canvas canvas, RRect face, Offset by, Color color) {
    if (frostedOnWeb) {
      return paintInnerShadow(
        canvas,
        face,
        color: color,
        sigma: 0,
        offset: by,
        clip: true,
      );
    }
    canvas
      ..save()
      ..clipRRect(face)
      ..drawDRRect(
        RawCornerBorder.outsetRRect(face, by.distance),
        face.shift(by),
        Paint()..color = color,
      )
      ..restore();
  }

  /// Draws the same surface in the shape [cut].
  void _paintPath(Canvas canvas, Rect rect, OutlinedBorder cut) {
    final dir = textDirection;
    Path pathIn(Rect r, [double width = 0]) => width <= 0
        ? cut.getOuterPath(r, textDirection: dir)
        : cut
              .copyWith(side: BorderSide(width: width))
              .getInnerPath(r, textDirection: dir);
    final outer = pathIn(rect);
    if (shadows.isNotEmpty) {
      var reach = 1.0;
      for (final s in shadows) {
        reach = math.max(
          reach,
          s.offset.distance + s.spreadRadius.abs() + 3 * s.blurSigma + 1,
        );
      }
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(reach))
          ..addPath(outer, Offset.zero),
      );
      for (final s in shadows.reversed) {
        // A spread grows the cut's corners with its sides, as an RRect's
        // inflate does, so a hard spread line runs concentric to the face.
        final grown = FrostedStyleLayers.around(cut, s.spreadRadius)!;
        paintBoxShadow(
          canvas,
          RRect.fromRectXY(rect.inflate(s.spreadRadius), 0, 0),
          s,
          shape: grown,
          textDirection: dir,
        );
      }
      canvas.restore();
    }
    final under = base;
    if (under != null) canvas.drawPath(outer, Paint()..color = under);
    final fill = color;
    if (fill != null) canvas.drawPath(outer, Paint()..color = fill);
    for (final g in gradients) {
      canvas.drawPath(
        outer,
        Paint()..shader = g.createShader(rect, textDirection: dir),
      );
    }
    final over = wash;
    if (over != null) canvas.drawPath(outer, Paint()..color = over);
    final width = edged ? edges.top : 0.0;
    final inner = pathIn(rect, width);
    final dusk = shade;
    if (dusk != null) {
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          inner,
          inner.shift(const Offset(0, 2)),
        ),
        Paint()..color = dusk,
      );
    }
    final light = sheen;
    if (light != null) {
      canvas.drawPath(
        Path.combine(PathOperation.difference, inner, inner.shift(_toLight)),
        Paint()..color = light,
      );
    }
    final inRing = ring;
    if (inRing != null) {
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addPath(inner, Offset.zero)
          ..addPath(pathIn(rect, width + _ringWidth), Offset.zero),
        _rim(inRing, rect),
      );
    }
    final line = edge;
    if (line != null && width > 0) {
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addPath(outer, Offset.zero)
          ..addPath(inner, Offset.zero),
        _rim(line, rect),
      );
    }
  }

  /// The shape inside the border.
  static RRect _inside(RRect o, EdgeInsets w) => RRect.fromLTRBAndCorners(
    o.left + w.left,
    o.top + w.top,
    o.right - w.right,
    o.bottom - w.bottom,
    topLeft: Radius.elliptical(
      math.max(0, o.tlRadiusX - w.left),
      math.max(0, o.tlRadiusY - w.top),
    ),
    topRight: Radius.elliptical(
      math.max(0, o.trRadiusX - w.right),
      math.max(0, o.trRadiusY - w.top),
    ),
    bottomRight: Radius.elliptical(
      math.max(0, o.brRadiusX - w.right),
      math.max(0, o.brRadiusY - w.bottom),
    ),
    bottomLeft: Radius.elliptical(
      math.max(0, o.blRadiusX - w.left),
      math.max(0, o.blRadiusY - w.bottom),
    ),
  );

  @override
  bool shouldRepaint(_FacePainter old) =>
      old.radius != radius ||
      old.path != path ||
      old.base != base ||
      old.color != color ||
      old.wash != wash ||
      !_same(old.gradients, gradients) ||
      old.edge != edge ||
      old.edged != edged ||
      old.edges != edges ||
      old.sheen != sheen ||
      old.shade != shade ||
      old.ring != ring ||
      !_same(old.shadows, shadows) ||
      old.textDirection != textDirection ||
      old.litFromAbove != litFromAbove ||
      old.pixels != pixels ||
      old.rim != rim ||
      old.extendBelow != extendBelow;

  static bool _same<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
