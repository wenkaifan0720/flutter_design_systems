/// Brutal's material: a surface in one rule (square unless a theme or a style
/// gives a shape), a hard shadow under what you can press, the press that
/// slides the surface into it, and the focus mark. Every Brutal part is drawn
/// with [BrutalSurface]; a part that changes with its states draws
/// [AnimatedBrutalSurface], which moves from one [BrutalSurfaceDecoration] to the next on
/// a spring.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'options.dart';
import 'theme.dart';

/// A part's own hard shadow, on any part's style: its offset, colour and
/// fill in place of the theme's [BrutalThemeData.shadow] for that part.
///
/// ```dart
/// BrutalStyle(slots: {brutalShadowSlot: WidgetStatePropertyAll(BrutalShadow(offset: Offset(8, 8), fill: BrutalShadowFill.hatched))})
/// ```
const brutalShadowSlot = RawStyleSlot<BrutalShadow>(
  'brutal.shadow',
  lerp: BrutalShadow.lerp,
);

/// How a surface looks at one moment: what [BrutalSurface] paints and what
/// [AnimatedBrutalSurface] moves between.
typedef BrutalSurfaceDecoration = BrutalFace;

/// The same as [BrutalSurfaceDecoration], under its old name.
@Deprecated(
  'Use BrutalSurfaceDecoration. This was deprecated in brutal_ui 4.1.0.',
)
@immutable
class BrutalFace with Diagnosticable {
  /// A surface of [fill] in a rule of [border].
  const BrutalFace({
    required this.fill,
    required this.border,
    required this.foreground,
    this.shadow = const Color(0x00000000),
    this.travel = 0,
    this.focus = const Color(0x00000000),
    this.borderWidth,
    this.shape,
    this.corners,
    this.iconColor,
    this.shadows,
    this.depth,
    this.motion,
    this.backgroundBuilder,
    this.foregroundBuilder,
    this.states = const <WidgetState>{},
    this.cast,
  }) : assert(travel >= 0 && travel <= 1),
       assert(borderWidth == null || borderWidth >= 0);

  /// The surface's fill.
  final Color fill;

  /// The rule round the surface. Transparent for a part with no rule.
  final Color border;

  /// The text and icons on the surface.
  final Color foreground;

  /// The hard shadow's colour; transparent for a flat surface.
  final Color shadow;

  /// How far the surface has slid into its shadow: 0 at rest, 1 pressed home
  /// (the shadow gone under it).
  final double travel;

  /// The colour of the block along the lower edge while focused.
  final Color focus;

  /// The rule's width: null for the theme's
  /// ([BrutalThemeData.borderWidth]), 0 for a cell that shares its
  /// neighbours' rules.
  final double? borderWidth;

  /// The surface's outline: null for the theme's ([BrutalThemeData.shape],
  /// square by default). The rule, the shadow and the focus mark follow it.
  final OutlinedBorder? shape;

  /// Corner steps for the surface, drawn in [BrutalThemeData.cornerScale] when
  /// no [shape] is given: a part's style `corners`.
  final RawCorners? corners;

  /// The glyphs' colour on the typeface: null for [foreground].
  final Color? iconColor;

  /// Ordinary shadows in place of the hard shadow: a part's style `shadows`,
  /// cast from the surface's outline. Null for the hard shadow; empty for none.
  final List<BoxShadow>? shadows;

  /// How far the surface stands above its hard shadow, as a factor of the
  /// theme's offset: a part's style `depth`. Null for 1, the look's own; 0
  /// lays it flat.
  final double? depth;

  /// How an [AnimatedBrutalSurface] moves to this surface: a part's style
  /// `motion`. Null for the surface's own.
  final RawMotion? motion;

  /// Drawn on the surface under what stands on it, at [states]: a part's style
  /// `backgroundBuilder`.
  final RawStyleWidgetBuilder? backgroundBuilder;

  /// Drawn round what stands on the surface, at [states]: a part's style
  /// `foregroundBuilder`.
  final RawStyleWidgetBuilder? foregroundBuilder;

  /// The part's states, handed to [backgroundBuilder] and
  /// [foregroundBuilder].
  final Set<WidgetState> states;

  /// The part's own hard shadow ([brutalShadowSlot]): null for the theme's
  /// [BrutalThemeData.shadow]. [shadow] stays the colour it is drawn in.
  final BrutalShadow? cast;

  /// A copy with the given fields replaced.
  BrutalSurfaceDecoration copyWith({
    Color? fill,
    Color? border,
    Color? foreground,
    Color? shadow,
    double? travel,
    Color? focus,
    double? borderWidth,
    OutlinedBorder? shape,
    RawCorners? corners,
    Color? iconColor,
    List<BoxShadow>? shadows,
    double? depth,
    RawMotion? motion,
    RawStyleWidgetBuilder? backgroundBuilder,
    RawStyleWidgetBuilder? foregroundBuilder,
    Set<WidgetState>? states,
    BrutalShadow? cast,
  }) => BrutalSurfaceDecoration(
    fill: fill ?? this.fill,
    border: border ?? this.border,
    foreground: foreground ?? this.foreground,
    shadow: shadow ?? this.shadow,
    travel: travel ?? this.travel,
    focus: focus ?? this.focus,
    borderWidth: borderWidth ?? this.borderWidth,
    shape: shape ?? this.shape,
    corners: corners ?? this.corners,
    iconColor: iconColor ?? this.iconColor,
    shadows: shadows ?? this.shadows,
    depth: depth ?? this.depth,
    motion: motion ?? this.motion,
    backgroundBuilder: backgroundBuilder ?? this.backgroundBuilder,
    foregroundBuilder: foregroundBuilder ?? this.foregroundBuilder,
    states: states ?? this.states,
    cast: cast ?? this.cast,
  );

  /// Between [a] and [b] at [t].
  static BrutalSurfaceDecoration lerp(
    BrutalSurfaceDecoration a,
    BrutalSurfaceDecoration b,
    double t,
  ) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return BrutalSurfaceDecoration(
      fill: c(a.fill, b.fill),
      border: c(a.border, b.border),
      foreground: c(a.foreground, b.foreground),
      shadow: c(a.shadow, b.shadow),
      travel: (a.travel + (b.travel - a.travel) * t).clamp(0.0, 1.0),
      focus: c(a.focus, b.focus),
      borderWidth: a.borderWidth == null || b.borderWidth == null
          ? (t < 0.5 ? a.borderWidth : b.borderWidth)
          : a.borderWidth! + (b.borderWidth! - a.borderWidth!) * t,
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : (OutlinedBorder.lerp(a.shape, b.shape, t) ?? b.shape),
      corners: t < 0.5 ? a.corners : b.corners,
      iconColor: Color.lerp(a.iconColor, b.iconColor, t),
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
      depth: a.depth == null && b.depth == null
          ? null
          : (a.depth ?? 1) + ((b.depth ?? 1) - (a.depth ?? 1)) * t,
      motion: t < 0.5 ? a.motion : b.motion,
      backgroundBuilder: t < 0.5 ? a.backgroundBuilder : b.backgroundBuilder,
      foregroundBuilder: t < 0.5 ? a.foregroundBuilder : b.foregroundBuilder,
      states: t < 0.5 ? a.states : b.states,
      cast: a.cast == null || b.cast == null
          ? (t < 0.5 ? a.cast : b.cast)
          : BrutalShadow.lerp(a.cast!, b.cast!, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalSurfaceDecoration &&
      other.fill == fill &&
      other.border == border &&
      other.foreground == foreground &&
      other.shadow == shadow &&
      other.travel == travel &&
      other.focus == focus &&
      other.borderWidth == borderWidth &&
      other.shape == shape &&
      other.corners == corners &&
      other.iconColor == iconColor &&
      listEquals(other.shadows, shadows) &&
      other.depth == depth &&
      other.motion == motion &&
      other.backgroundBuilder == backgroundBuilder &&
      other.foregroundBuilder == foregroundBuilder &&
      setEquals(other.states, states) &&
      other.cast == cast;

  @override
  int get hashCode => Object.hash(
    fill,
    border,
    foreground,
    shadow,
    travel,
    focus,
    borderWidth,
    shape,
    corners,
    iconColor,
    shadows == null ? null : Object.hashAll(shadows!),
    depth,
    motion,
    backgroundBuilder,
    foregroundBuilder,
    Object.hashAllUnordered(states),
    cast,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('border', border))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('shadow', shadow))
      ..add(DoubleProperty('travel', travel))
      ..add(ColorProperty('focus', focus))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawCorners>('corners', corners, defaultValue: null),
      )
      ..add(ColorProperty('iconColor', iconColor, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BrutalShadow>('cast', cast, defaultValue: null),
      );
  }
}

/// Paints [decoration] round [child]: the hard shadow ([BrutalThemeData.shadow],
/// down and toward the end side by default), the surface moved by its press
/// ([BrutalSurfaceDecoration.travel], as [BrutalThemeData.press] says), and the rule of
/// [BrutalThemeData.borderWidth] unless the surface supplies its own width. The
/// outline is the surface's [BrutalSurfaceDecoration.shape], else the theme's
/// [BrutalThemeData.shape] for a surface that stands alone (one with a rule or
/// a shadow), else square. Keyboard focus draws [BrutalThemeData.focusStyle]:
/// by default a bar along the lower edge of the shadow on a raised surface and
/// the lower inside edge on a flat surface.
///
/// The surface occupies the size of its surface. Leave space for its hard
/// shadow where an ancestor clips its children.
///
/// It is the primitive every Brutal part is drawn with, public so an app's
/// own part can wear the look.
///
/// ```dart
/// BrutalSurface(decoration: BrutalSurfaceDecoration(fill: colors.surface, border: colors.foreground, foreground: colors.foreground, shadow: colors.foreground), child: const Padding(padding: EdgeInsets.all(16), child: Text('Raw')))
/// ```
class BrutalSurface extends StatelessWidget {
  /// [child] on [decoration].
  const BrutalSurface({
    super.key,
    BrutalSurfaceDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in brutal_ui 4.1.0.')
    BrutalSurfaceDecoration? face,
    this.child,
    this.clipBehavior = Clip.none,
  }) : assert((decoration ?? face) != null, 'BrutalSurface needs decoration.'),
       decoration =
           decoration ??
           face ??
           const BrutalSurfaceDecoration(
             fill: Color(0x00000000),
             border: Color(0x00000000),
             foreground: Color(0x00000000),
           );

  /// How it looks.
  final BrutalSurfaceDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in brutal_ui 4.1.0.')
  BrutalSurfaceDecoration get face => decoration;

  /// What stands on the surface, inside its rule.
  final Widget? child;

  /// Whether [child] is cut to the surface's outline when the surface has a shape
  /// (the theme's [BrutalThemeData.shape], or its own): [Clip.none] leaves
  /// it as it stands; any other cuts it, with the rule drawn over it, so the
  /// cells of a group (a chosen segment, a held key, a highlighted row) take the
  /// group's corners. A square surface cuts nothing.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final theme = BrutalTheme.of(context);
    final cast = decoration.cast ?? theme.shadow;
    final shift = cast.shiftIn(direction) * (decoration.depth ?? 1);
    final width = decoration.borderWidth ?? theme.borderWidth;
    final alone =
        (width > 0 && decoration.border.a > 0) ||
        decoration.shadow.a > 0 ||
        (decoration.shadows?.isNotEmpty ?? false);
    final shape =
        decoration.shape ??
        (decoration.corners == null
            ? null
            : theme.cornerScale.borderOf(decoration.corners!)) ??
        (alone ? theme.shape : null);
    final moved = switch (theme.press) {
      BrutalPress.sink => shift * decoration.travel,
      BrutalPress.lift => -shift * (decoration.travel / 2),
      BrutalPress.none => Offset.zero,
    };
    // A shaped group's cells are cut to its outline, half way into its rule,
    // and the rule is drawn over them: their fills take its corners, with
    // no seam where a fill meets the rule.
    final cut = clipBehavior != Clip.none && shape != null && width > 0;
    _SurfacePainter painter(_SurfaceLayer layer) => _SurfacePainter(
      face: decoration,
      width: width,
      shift: shift,
      moved: moved,
      shape: shape,
      line: theme.borderLine,
      shadow: cast,
      focusStyle: theme.focusStyle,
      direction: direction,
      layer: layer,
    );
    var content = _content(context, shape, direction);
    if (cut && content != null) {
      content = ClipPath(
        clipBehavior: clipBehavior,
        clipper: _InsideRule(
          shape: shape,
          width: width,
          single: theme.borderLine == BrutalBorderLine.single,
          direction: direction,
        ),
        child: content,
      );
    }
    return CustomPaint(
      painter: painter(cut ? _SurfaceLayer.under : _SurfaceLayer.all),
      foregroundPainter: cut ? painter(_SurfaceLayer.rule) : null,
      child: Transform.translate(
        offset: moved,
        child: Padding(padding: EdgeInsets.all(width), child: content),
      ),
    );
  }

  Widget? _content(
    BuildContext context,
    OutlinedBorder? shape,
    TextDirection direction,
  ) {
    var content = child;
    if (content != null) {
      content = IconTheme.merge(
        data: IconThemeData(
          color: decoration.iconColor ?? decoration.foreground,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: decoration.foreground),
          child: content,
        ),
      );
    }
    final over = decoration.foregroundBuilder;
    if (over != null) content = over(context, decoration.states, content);
    final under = decoration.backgroundBuilder;
    if (under == null) return content;
    final drawn = under(context, decoration.states, null);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: shape == null
              ? ClipRect(child: drawn)
              : ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: direction,
                  ),
                  child: drawn,
                ),
        ),
        ?content,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<BrutalSurfaceDecoration>('decoration', decoration),
    );
  }
}

// What a surface's painter draws: all of it, all but its rule (under a cut
// group's cells), or its rule alone (over them).
enum _SurfaceLayer { all, under, rule }

// A face's outline inside its rule, in its content's frame (the content
// stands inside the rule): half way into a single rule, inside a double
// one, so the cells' fills end under it.
class _InsideRule extends CustomClipper<Path> {
  const _InsideRule({
    required this.shape,
    required this.width,
    required this.single,
    required this.direction,
  });

  final OutlinedBorder shape;
  final double width;
  final bool single;
  final TextDirection direction;

  @override
  Path getClip(Size size) {
    final face = Rect.fromLTWH(
      -width,
      -width,
      size.width + 2 * width,
      size.height + 2 * width,
    );
    return shape
        .copyWith(side: BorderSide(width: single ? width / 2 : width))
        .getInnerPath(face, textDirection: direction);
  }

  @override
  bool shouldReclip(_InsideRule old) =>
      old.shape != shape ||
      old.width != width ||
      old.single != single ||
      old.direction != direction;
}

class _SurfacePainter extends CustomPainter {
  _SurfacePainter({
    required this.face,
    required this.width,
    required this.shift,
    required this.moved,
    required this.shape,
    required this.line,
    required this.shadow,
    required this.focusStyle,
    required this.direction,
    this.layer = _SurfaceLayer.all,
  });

  final _SurfaceLayer layer;

  final BrutalSurfaceDecoration face;
  final double width;
  final Offset shift;
  final Offset moved;
  final OutlinedBorder? shape;
  final BrutalBorderLine line;
  final BrutalShadow shadow;
  final BrutalFocusStyle focusStyle;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rest = Offset.zero & size;
    final shadowRect = rest.shift(shift);
    final faceRect = rest.shift(moved);
    if (layer == _SurfaceLayer.rule) {
      if (face.border.a > 0 && width > 0) {
        final shaped = shape;
        if (shaped == null) {
          _paintSquareRule(canvas, faceRect);
        } else {
          _paintShapedRule(canvas, faceRect, shaped);
        }
      }
      return;
    }
    final ruled = layer == _SurfaceLayer.all;
    final raw = face.shadows;
    final hasShadow = raw == null && face.shadow.a > 0 && shadow.casts;
    final shaped = shape;
    if (raw != null) {
      for (final s in raw) {
        final rect = faceRect.shift(s.offset).inflate(s.spreadRadius);
        final paint = s.toPaint();
        if (shaped == null) {
          canvas.drawRect(rect, paint);
        } else {
          canvas.drawPath(
            shaped.getOuterPath(rect, textDirection: direction),
            paint,
          );
        }
      }
    }
    // The shadow is hidden when the face sits on it (a sunk press).
    final hidden =
        face.travel >= 1 &&
        moved == shift &&
        shadow.fill != BrutalShadowFill.outline;
    final bar = focusStyle.form == BrutalFocusForm.bar && face.focus.a > 0;
    if (hasShadow && !hidden) {
      _paintShadow(canvas, shadowRect, shaped);
      if (bar) {
        _paintFocusBar(
          canvas,
          shadowRect,
          face.focus,
          focusStyle.width,
          shape: shaped,
          direction: direction,
        );
      }
    }
    if (shaped == null) {
      if (face.fill.a > 0) {
        canvas.drawRect(faceRect, Paint()..color = face.fill);
      }
      if (ruled && face.border.a > 0 && width > 0) {
        _paintSquareRule(canvas, faceRect);
      }
    } else {
      if (face.fill.a > 0) {
        canvas.drawPath(
          shaped.getOuterPath(faceRect, textDirection: direction),
          Paint()..color = face.fill,
        );
      }
      if (ruled && face.border.a > 0 && width > 0) {
        _paintShapedRule(canvas, faceRect, shaped);
      }
    }
    if (bar && (!hasShadow || hidden)) {
      _paintFocusBar(
        canvas,
        faceRect.deflate(width),
        face.focus,
        focusStyle.width,
        shape: shaped,
        direction: direction,
        clipTo: faceRect,
      );
    }
    if (focusStyle.form == BrutalFocusForm.outline && face.focus.a > 0) {
      final ring = faceRect.inflate(focusStyle.gap + focusStyle.width / 2);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = focusStyle.width
        ..color = face.focus;
      if (shaped == null) {
        canvas.drawRect(ring, paint);
      } else {
        canvas.drawPath(
          shaped.getOuterPath(ring, textDirection: direction),
          paint,
        );
      }
    }
  }

  void _paintShadow(Canvas canvas, Rect rect, OutlinedBorder? shaped) {
    final paint = Paint()..color = face.shadow;
    final path = shaped == null
        ? (Path()..addRect(rect))
        : shaped.getOuterPath(rect, textDirection: direction);
    switch (shadow.fill) {
      case BrutalShadowFill.solid:
        if (shaped == null) {
          canvas.drawRect(rect, paint);
        } else {
          canvas.drawPath(path, paint);
        }
      case BrutalShadowFill.outline:
        final w = width > 0 ? width : BrutalMetrics.borderWidth;
        final inner = rect.deflate(w / 2);
        final stroke = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..color = face.shadow;
        if (shaped == null) {
          canvas.drawRect(inner, stroke);
        } else {
          canvas.drawPath(
            shaped.getOuterPath(inner, textDirection: direction),
            stroke,
          );
        }
      case BrutalShadowFill.hatched:
      case BrutalShadowFill.striped:
      case BrutalShadowFill.dotted:
        canvas.save();
        canvas.clipPath(path);
        brutalPaintPattern(
          canvas,
          rect,
          shadow,
          face.shadow,
          ruleWidth: width > 0 ? width : BrutalMetrics.borderWidth,
        );
        canvas.restore();
    }
  }

  void _paintSquareRule(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = face.border;
    if (line == BrutalBorderLine.single) {
      canvas.drawRect(rect.deflate(width / 2), paint..strokeWidth = width);
      return;
    }
    final third = width / 3;
    paint.strokeWidth = third;
    canvas.drawRect(rect.deflate(third / 2), paint);
    canvas.drawRect(rect.deflate(width - third / 2), paint);
  }

  void _paintShapedRule(Canvas canvas, Rect rect, OutlinedBorder shaped) {
    if (line == BrutalBorderLine.single) {
      shaped
          .copyWith(
            side: BorderSide(color: face.border, width: width),
          )
          .paint(canvas, rect, textDirection: direction);
      return;
    }
    final third = width / 3;
    final side = BorderSide(color: face.border, width: third);
    shaped.copyWith(side: side).paint(canvas, rect, textDirection: direction);
    shaped
        .copyWith(side: side)
        .paint(canvas, rect.deflate(2 * third), textDirection: direction);
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      old.face != face ||
      old.width != width ||
      old.shift != shift ||
      old.moved != moved ||
      old.shape != shape ||
      old.line != line ||
      old.shadow != shadow ||
      old.focusStyle != focusStyle ||
      old.direction != direction ||
      old.layer != layer;
}

/// Fills [rect] with [shadow]'s pattern ([BrutalShadowFill.hatched],
/// [BrutalShadowFill.striped] or [BrutalShadowFill.dotted]) in [color]: what
/// a patterned hard shadow is drawn with, public so an app's own part can
/// cast one. Clip the canvas to the shadow's outline first; a solid or an
/// outline fill paints nothing here.
void brutalPaintPattern(
  Canvas canvas,
  Rect rect,
  BrutalShadow shadow,
  Color color, {
  double ruleWidth = BrutalMetrics.borderWidth,
}) {
  final weight = shadow.weight ?? ruleWidth;
  final own = shadow.spacing;
  final pitch = own != null && own > 0
      ? own
      : weight *
            switch (shadow.fill) {
              BrutalShadowFill.striped => 4,
              BrutalShadowFill.dotted => 3.5,
              _ => 3,
            };
  final paint = Paint()..color = color;
  switch (shadow.fill) {
    case BrutalShadowFill.dotted:
      final radius = weight;
      // Dots on a grid tied to the canvas, so neighbours' screens line up.
      final x0 = (rect.left / pitch).floorToDouble() * pitch;
      final y0 = (rect.top / pitch).floorToDouble() * pitch;
      for (var y = y0 + pitch / 2; y < rect.bottom + pitch; y += pitch) {
        for (var x = x0 + pitch / 2; x < rect.right + pitch; x += pitch) {
          canvas.drawCircle(Offset(x, y), radius, paint);
        }
      }
    case BrutalShadowFill.hatched:
    case BrutalShadowFill.striped:
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = shadow.fill == BrutalShadowFill.hatched
            ? weight
            : pitch / 2;
      // Lines at the angle, laid across the whole rectangle's diagonal.
      final centre = rect.center;
      final reach = rect.size.longestSide + pitch * 2;
      final along = Offset(math.cos(shadow.angle), -math.sin(shadow.angle));
      final across = Offset(-along.dy, along.dx);
      for (var d = -reach; d <= reach; d += pitch) {
        final mid = centre + across * d;
        canvas.drawLine(mid - along * reach, mid + along * reach, paint);
      }
    case BrutalShadowFill.solid:
    case BrutalShadowFill.outline:
      break;
  }
}

/// [BrutalSurface] that moves to each new [decoration] on its motion, from wherever
/// it is: a press, a release, a focus, a change of fill. The surface's own
/// [BrutalSurfaceDecoration.motion] (a part's style `motion`) wins, then [motion], then
/// the theme's [BrutalMotion.press]. A new surface mid-way turns from where the
/// surface stands, with no jump back. Under Reduce Motion the change is a
/// short fade, as `RawMotionPolicy` says; under `RawMotionMode.off` it lands
/// at once.
///
/// ```dart
/// AnimatedBrutalSurface(decoration: pressed ? resting.copyWith(travel: 1) : resting, child: const Text('Buy'))
/// ```
class AnimatedBrutalSurface extends StatefulWidget {
  /// [child] on a surface that moves to [decoration].
  const AnimatedBrutalSurface({
    super.key,
    BrutalSurfaceDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in brutal_ui 4.1.0.')
    BrutalSurfaceDecoration? face,
    this.motion,
    this.child,
    this.clipBehavior = Clip.none,
  }) : assert(
         (decoration ?? face) != null,
         'AnimatedBrutalSurface needs decoration.',
       ),
       decoration =
           decoration ??
           face ??
           const BrutalSurfaceDecoration(
             fill: Color(0x00000000),
             border: Color(0x00000000),
             foreground: Color(0x00000000),
           );

  /// The surface to arrive at.
  final BrutalSurfaceDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in brutal_ui 4.1.0.')
  BrutalSurfaceDecoration get face => decoration;

  /// How it moves: null for the theme's [BrutalMotion.press].
  final RawMotion? motion;

  /// What stands on the surface.
  final Widget? child;

  /// Whether [child] is cut to the surface's outline
  /// ([BrutalSurface.clipBehavior]).
  final Clip clipBehavior;

  @override
  State<AnimatedBrutalSurface> createState() => _AnimatedBrutalSurfaceState();
}

class _AnimatedBrutalSurfaceState extends State<AnimatedBrutalSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..value = 1;
  late BrutalSurfaceDecoration _from = widget.decoration;
  late BrutalSurfaceDecoration _to = widget.decoration;

  BrutalSurfaceDecoration get _now =>
      BrutalSurfaceDecoration.lerp(_from, _to, _controller.value);

  @override
  void didUpdateWidget(AnimatedBrutalSurface old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    _from = _now;
    _to = widget.decoration;
    _controller.value = 0;
    final motion =
        widget.decoration.motion ??
        widget.motion ??
        BrutalTheme.of(context).motion.press;
    motion.drive(
      _controller,
      1,
      mode: RawMotionScope.of(context),
      effects: true,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => BrutalSurface(
      decoration: _now,
      clipBehavior: widget.clipBehavior,
      child: child,
    ),
    child: widget.child,
  );
}

void _paintFocusBar(
  Canvas canvas,
  Rect bounds,
  Color color,
  double width, {
  OutlinedBorder? shape,
  TextDirection direction = TextDirection.ltr,
  Rect? clipTo,
}) {
  if (bounds.isEmpty) return;
  final thickness = math.min(width, bounds.height);
  final bar = Rect.fromLTRB(
    bounds.left,
    bounds.bottom - thickness,
    bounds.right,
    bounds.bottom,
  );
  if (shape == null) {
    canvas.drawRect(bar, Paint()..color = color);
    return;
  }
  canvas.save();
  canvas.clipPath(
    shape.getInnerPath(clipTo ?? bounds, textDirection: direction),
  );
  canvas.drawRect(bar, Paint()..color = color);
  canvas.restore();
}

/// Marks keyboard focus along the inside lower edge of a shared cell.
class BrutalInsetFocusPainter extends CustomPainter {
  /// Creates a solid focus bar in [color].
  BrutalInsetFocusPainter(this.color);

  /// The colour of the bar.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    _paintFocusBar(
      canvas,
      (Offset.zero & size).deflate(BrutalMetrics.focusGap),
      color,
      BrutalMetrics.focusWidth,
    );
  }

  @override
  bool shouldRepaint(BrutalInsetFocusPainter old) => old.color != color;
}

/// A part's style layers ([RawStyleOf]) put on a [BrutalSurfaceDecoration]: the
/// style's `fill`, its `foreground`, its `edge` (or its `side`'s colour)
/// for the rule ([on]), and its `side`'s width, `shape` (or `borderRadius`,
/// or `corners`) for the surface's outline, with its `iconColor`, `shadows`,
/// `depth`, `motion`, `backgroundBuilder` and `foregroundBuilder` ([form]).
extension BrutalStyleFace on RawStyleOf {
  /// [decoration] in these layers' colours and outline.
  BrutalSurfaceDecoration on(BrutalSurfaceDecoration decoration) {
    final fill = backgroundColor;
    final foreground = foregroundColor;
    final edge = side?.color ?? sideColor;
    if (fill == null && foreground == null && edge == null) {
      return form(decoration);
    }
    return form(
      decoration.copyWith(fill: fill, foreground: foreground, border: edge),
    );
  }

  /// [decoration] as a cell of a group framed in these same layers (a
  /// segment, a stepper's key, a menu's row). The frame's outline cuts the group, so
  /// the cell's fill takes the frame's corners from that cut, or, inside a
  /// [BrutalNest], the frame's corners less the nest's inset (family rule
  /// 8); it takes none of these layers' `shape`, `borderRadius` or
  /// `corners`. Only a shape the app sets on the cell's [own] style gives it
  /// one of its own.
  BrutalSurfaceDecoration formCell(
    BuildContext context,
    BrutalSurfaceDecoration decoration, {
    RawStyleOf? own,
  }) {
    final mine = own;
    if (mine != null &&
        (mine.shape != null ||
            mine.borderRadius != null ||
            mine.corners != null)) {
      return form(decoration);
    }
    final cell = form(decoration, outline: false);
    final nest = BrutalNest.maybeOf(context);
    final shape = nest == null
        ? null
        : brutalNestedOutline(nest.outer, nest.inset);
    return shape == null ? cell : cell.copyWith(shape: shape);
  }

  /// [decoration] with these layers' outline: the `side`'s width as the rule's
  /// (`BorderSide.none` draws none), and the `shape` (or the `corners`).
  /// A surface that shares its rules with its neighbours (width 0) keeps them
  /// shared.
  ///
  /// With [outline] false it takes none of the `shape`, `borderRadius` or
  /// `corners`: a cell whose group draws them ([formCell]).
  BrutalSurfaceDecoration form(
    BrutalSurfaceDecoration decoration, {
    bool outline = true,
  }) {
    final side = this.side;
    final radius = outline ? borderRadius : null;
    final shape = !outline
        ? null
        : this.shape ??
              (radius == null
                  ? null
                  : RoundedRectangleBorder(borderRadius: radius));
    final corners = outline ? this.corners : null;
    final iconColor = this.iconColor;
    final shadows = this.shadows;
    final depth = this.depth;
    final motion = this.motion;
    final under = backgroundBuilder;
    final over = foregroundBuilder;
    final cast = slot(brutalShadowSlot);
    if (cast == null &&
        side == null &&
        shape == null &&
        corners == null &&
        iconColor == null &&
        shadows == null &&
        depth == null &&
        motion == null &&
        under == null &&
        over == null) {
      return decoration;
    }
    final shared = decoration.borderWidth == 0;
    return BrutalSurfaceDecoration(
      fill: decoration.fill,
      border: decoration.border,
      foreground: decoration.foreground,
      travel: decoration.travel,
      focus: decoration.focus,
      borderWidth: shared || side == null
          ? decoration.borderWidth
          : (side.style == BorderStyle.none ? 0 : side.width),
      shape: shape ?? decoration.shape,
      corners: corners ?? decoration.corners,
      iconColor: iconColor ?? decoration.iconColor,
      shadows: shadows ?? decoration.shadows,
      depth: depth ?? decoration.depth,
      motion: motion ?? decoration.motion,
      backgroundBuilder: under ?? decoration.backgroundBuilder,
      foregroundBuilder: over ?? decoration.foregroundBuilder,
      states: under == null && over == null ? decoration.states : states,
      cast: cast ?? decoration.cast,
      // A part's own shadow colour, where the part casts one.
      shadow: cast?.color != null && decoration.shadow.a > 0
          ? cast!.color!
          : decoration.shadow,
    );
  }

  /// [base] with these layers' `textStyle` over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);

  /// A part's [base] size as these layers set it, as Material's buttons do:
  /// `fixedSize` (a side it leaves infinite keeps [base]'s), held within
  /// `minimumSize` and `maximumSize`. [base] itself when none is set.
  Size sizeOf(Size base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    double side(double base, double? fixed, double? min, double? max) {
      final v = fixed != null && fixed.isFinite ? fixed : base;
      final hi = max ?? double.infinity;
      final lo = math.min(min ?? 0, hi);
      return v.clamp(lo, hi);
    }

    return Size(
      side(base.width, fixed?.width, min?.width, max?.width),
      side(base.height, fixed?.height, min?.height, max?.height),
    );
  }

  /// A square part's [base] side as these layers set it: the shorter finite
  /// side of `fixedSize` (`Size.fromHeight(28)` gives 28), held within the
  /// longer side of `minimumSize` and the shorter of `maximumSize`.
  double squareOf(double base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    final asked = fixed == null
        ? double.infinity
        : math.min(
            fixed.width.isFinite ? fixed.width : double.infinity,
            fixed.height.isFinite ? fixed.height : double.infinity,
          );
    final hi = max == null ? double.infinity : max.shortestSide;
    final lo = math.min(min == null ? 0.0 : min.longestSide, hi);
    return (asked.isFinite ? asked : base).clamp(lo, hi);
  }

  /// A part's [base] constraints as these layers set them, as Material's
  /// buttons do: `minimumSize` and `maximumSize` replace the least and
  /// the most, and `fixedSize` fixes each side it gives as finite, held
  /// within the style's own `minimumSize` and `maximumSize` (the part's
  /// own least gives way to it). [base] itself when none is set.
  BoxConstraints boxOf(BoxConstraints base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    var box = BoxConstraints(
      minWidth: min?.width ?? base.minWidth,
      minHeight: min?.height ?? base.minHeight,
      maxWidth: max?.width ?? base.maxWidth,
      maxHeight: max?.height ?? base.maxHeight,
    ).normalize();
    if (fixed != null) {
      double held(double asked, double? lo, double? hi) {
        final least = lo ?? 0.0;
        return asked.clamp(least, math.max(least, hi ?? double.infinity));
      }

      if (fixed.width.isFinite) {
        final w = held(fixed.width, min?.width, max?.width);
        box = box.copyWith(minWidth: w, maxWidth: w);
      }
      if (fixed.height.isFinite) {
        final h = held(fixed.height, min?.height, max?.height);
        box = box.copyWith(minHeight: h, maxHeight: h);
      }
    }
    return box;
  }

  /// The constraints these layers' sizes give a part that has no size of
  /// its own (a badge, a plate round its content); null when none is set.
  BoxConstraints? get sizeConstraints =>
      minimumSize == null && maximumSize == null && fixedSize == null
      ? null
      : boxOf(const BoxConstraints());

  /// The outline these layers give a part in [theme]: their `shape`, else
  /// their `borderRadius`, else their `corners` in the theme's scale;
  /// null when they give none.
  OutlinedBorder? outlineIn(BrutalThemeData theme) {
    final shape = this.shape;
    if (shape is OutlinedBorder) return shape;
    final radius = borderRadius;
    if (radius != null) return RoundedRectangleBorder(borderRadius: radius);
    final corners = this.corners;
    return corners == null ? null : theme.cornerScale.borderOf(corners);
  }

  /// [child] held to these layers' sizes ([sizeConstraints]); [child]
  /// itself when none is set.
  Widget constrain(Widget child) => switch (sizeConstraints) {
    null => child,
    final box => ConstrainedBox(constraints: box, child: child),
  };
}

/// [child] in its tap target: the base for what reaches it (40 for a
/// finger, 24 for a pointer), raised to [layered]'s `tapTargetSize` where
/// that is larger. A style never takes it under the base.
Widget brutalTapTarget(
  BuildContext context,
  RawStyleOf? layered, {
  AlignmentGeometry alignment = AlignmentDirectional.center,
  required Widget child,
}) {
  final asked = layered?.tapTargetSize;
  if (asked == null) {
    return RawTapTargetPadding(alignment: alignment, child: child);
  }
  final floor = RawTapTargets.of(context).sizeOn();
  return RawTapTargetPadding(
    minSize: Size(
      math.max(asked.width, floor.width),
      math.max(asked.height, floor.height),
    ),
    alignment: alignment,
    child: child,
  );
}

/// The cursor a part's style layers ask for, state by state: null when no
/// layer sets one, so the part keeps its own (a hand over what presses).
MouseCursor? brutalCursor(List<RawStyle?> layers) {
  if (layers.every((s) => s?.mouseCursor == null)) return null;
  return WidgetStateMouseCursor.resolveWith(
    (states) =>
        RawStyleOf(layers, states).mouseCursor ??
        (states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click),
  );
}

/// A part's box from its style: at least [minimum] (the part's own minimum,
/// or the style's `minimumSize`), at most the style's `maximumSize`, and
/// its `fixedSize` on each axis that size gives, held within the style's
/// own `minimumSize` and `maximumSize`, as `ButtonStyle` sizes a button.
BoxConstraints brutalBox(RawStyleOf layered, Size minimum) => layered.boxOf(
  BoxConstraints(minWidth: minimum.width, minHeight: minimum.height),
);

/// The frame round a group (a list group, a table, a segmented row): a rule
/// of [width] in [color] round [fill], square as the look's own, or in
/// [shape] (a part's style's outline), else the theme's
/// [BrutalThemeData.shape], when it has one.
Decoration brutalFrame(
  BrutalThemeData theme,
  Color color,
  double width, {
  Color? fill,
  OutlinedBorder? shape,
}) {
  shape ??= theme.shape;
  if (shape == null) {
    return BoxDecoration(
      color: fill,
      border: Border.all(color: color, width: width),
    );
  }
  return ShapeDecoration(
    color: fill,
    shape: shape.copyWith(
      side: width <= 0
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    ),
  );
}

/// Clips [child] to a group's frame: a square, or [shape] (a part's style's
/// outline), else the theme's [BrutalThemeData.shape], when it has one, laid
/// out in the ambient reading direction (a shape's start corners stand at
/// the right, right to left).
Widget brutalClip(
  BrutalThemeData theme, {
  OutlinedBorder? shape,
  required Widget child,
}) {
  final outline = shape ?? theme.shape;
  if (outline == null) return ClipRect(child: child);
  return Builder(
    builder: (context) => ClipPath(
      clipper: ShapeBorderClipper(
        shape: outline,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
      child: child,
    ),
  );
}

/// The outline of a fill nested [inset] inside a frame of [outer]'s outline
/// (family rule 8): its corners concentric with the frame's, each the
/// frame's radius less the inset and never below 0
/// ([RawCornerBorder.inset]), with no side of its own; null for no outline.
OutlinedBorder? brutalNestedOutline(
  OutlinedBorder? outer,
  EdgeInsetsGeometry inset,
) => outer == null
    ? null
    : (RawCornerBorder.maybeFrom(outer)?.inset(inset) ?? outer).copyWith(
        side: BorderSide.none,
      );

/// The outline and inset of a frame whose cells stand [inset] inside it (a
/// palette's rows inside its space): a cell's fill takes the frame's corners
/// less the inset ([BrutalStyleFace.formCell]).
class BrutalNest extends InheritedWidget {
  /// Cells in [child] stand [inset] inside a frame of [outer]'s outline.
  const BrutalNest({
    super.key,
    required this.outer,
    required this.inset,
    required super.child,
  });

  /// The frame's outline; null for a square frame.
  final OutlinedBorder? outer;

  /// How far inside the frame's outer edge the cells stand.
  final EdgeInsetsGeometry inset;

  /// The nearest nest round [context], if any.
  static BrutalNest? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrutalNest>();

  @override
  bool updateShouldNotify(BrutalNest oldWidget) =>
      oldWidget.outer != outer || oldWidget.inset != inset;
}
