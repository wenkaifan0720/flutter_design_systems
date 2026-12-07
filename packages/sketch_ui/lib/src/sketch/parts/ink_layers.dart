/// A group's frame with its paper and its line laid apart and its rows
/// between them: [SketchDecorationPainter] draws each layer, and the line's
/// outline clips what the rows and the paper draw (not where the rows are
/// tapped).
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../effects.dart';
import '../pen.dart';
import '../pencil.dart';
import '../theme.dart';

// The closed edge [ink]'s line bows along round a box of [size], the one
// its paper fills, as SketchInkPainter draws it: what the wall clips its
// rows and its paper to.
Path _outline(
  Size size, {
  required SketchDecoration ink,
  required int seed,
  required TextDirection textDirection,
  required SketchEffects effects,
}) {
  if (size.isEmpty) return Path();
  final roughness = effects.line;
  final past = effects.past;
  final rect = Offset.zero & size;
  final short = size.shortestSide;
  final wobble =
      math.min(
        SketchMetrics.maxWobble * ink.wobbleScale,
        SketchMetrics.wobble(size),
      ) *
      roughness;
  final over = SketchMetrics.overshootFor(size, past);
  final shape = ink.shape;
  final round = ink.round && shape == null;
  final radii = round
      ? BorderRadius.circular(short / 2)
      : ink.radii.resolve(textDirection);
  final rrect = radii.toRRect(rect);
  final looped = round || radii != BorderRadius.zero;
  // A steadier line moves inside its box, up to half its weight, so a
  // straight edge lands on whole pixels as a fine pen's does (a line
  // centred on the box's edge straddles two rows of half-tone); the drawn
  // hand's line straddles the edge.
  final steady = (1 - roughness).clamp(0.0, 1.0);
  final inset = ink.stroke / 2 * steady;
  final lineRect = rect.deflate(inset);
  final lineRRect = rrect.deflate(inset);
  final edge = ink.edge;
  final lined = edge != null && edge.a > 0;
  // The line, and the closed edge it bows along: the paper and the wash
  // follow it, so nothing shows between them (a dialog over the dim).
  final outline = lined && !round ? Path() : null;
  if (shape != null) {
    final drawn = outline ?? Path();
    SketchPencil.trace(
      seed,
      shape.getOuterPath(
        outline == null ? rect : lineRect,
        textDirection: textDirection,
      ),
      wobble: wobble,
      over: outline == null ? 0 : 0.12 * past,
      fill: drawn,
      bowing: effects.bowing,
    );
    return drawn;
  }
  if (outline == null) {
    // Paper with no line of its own is laid by hand, as SketchInkPainter
    // lays it.
    if (round && (size.width - size.height).abs() < 0.5) {
      return SketchPencil.disc(
        seed,
        rect,
        wobble: math.min(1.4, 0.045 * short) * roughness,
      );
    }
    final laid = Path();
    if (looped) {
      SketchPencil.loop(
        seed,
        rrect,
        wobble: wobble,
        over: 0,
        fill: laid,
        bowing: effects.bowing,
      );
    } else {
      SketchPencil.box(
        seed,
        rect,
        wobble: wobble,
        overshoot: 0,
        fill: laid,
        bowing: effects.bowing,
      );
    }
    return laid;
  }
  if (looped) {
    SketchPencil.loop(
      seed,
      lineRRect,
      wobble: wobble,
      over: 0.12 * past,
      fill: outline,
      bowing: effects.bowing,
    );
  } else {
    SketchPencil.box(
      seed,
      lineRect,
      wobble: wobble,
      overshoot: over,
      fill: outline,
      bowing: effects.bowing,
    );
  }
  return outline;
}

/// A group's frame: its paper behind [child], [child] clipped to the line's
/// edge, and the line drawn over it, so a row that slides (a swipe) or
/// takes an overlay stays inside the wall, and the line runs whole past every
/// row.
class SketchWallFrame extends StatelessWidget {
  /// A frame of [decoration] round [child].
  const SketchWallFrame({
    super.key,
    SketchDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
    SketchInk? ink,
    required this.seed,
    required this.child,
  }) : assert(decoration != null || ink != null, 'decoration is required'),
       decoration = (decoration ?? ink) as SketchDecoration;

  /// What to draw.
  final SketchDecoration decoration;

  /// What to draw.
  @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
  SketchInk get ink => decoration;

  /// The seed its lines are drawn from.
  final int seed;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final effects = theme.effects;
    final pen = theme.pen;
    final direction = Directionality.of(context);
    return CustomPaint(
      painter: _Layer(decoration, seed, direction, effects, pen, paper: true),
      foregroundPainter: _Layer(
        decoration,
        seed,
        direction,
        effects,
        pen,
        paper: false,
      ),
      child: _DrawnClip(
        clipper: _Wall(decoration, seed, direction, effects),
        child: child,
      ),
    );
  }
}

// One of the frame's two layers: the paper (its fill, wash, hatching and
// focus hatch, inside the line's outline) or the line alone.
class _Layer extends CustomPainter {
  const _Layer(
    this.ink,
    this.seed,
    this.textDirection,
    this.effects,
    this.pen, {
    required this.paper,
  });

  final SketchDecoration ink;
  final int seed;
  final TextDirection textDirection;
  final SketchEffects effects;
  final SketchPen pen;
  final bool paper;

  @override
  void paint(Canvas canvas, Size size) {
    if (paper) {
      if (ink.shadows != null || ink.drawnShadow != null) {
        SketchDecorationPainter(
          decoration: SketchDecoration(
            shadows: ink.shadows,
            // The line's ink for a shadow that takes it, with no line drawn.
            drawnShadow: ink.drawnShadow?.color == null
                ? ink.drawnShadow?.copyWith(color: ink.edge)
                : ink.drawnShadow,
            shape: ink.shape,
            round: ink.round,
            radii: ink.radii,
            wobbleScale: ink.wobbleScale,
          ),
          seed: seed,
          textDirection: textDirection,
          effects: effects,
        ).paint(canvas, size);
      }
      canvas.save();
      canvas.clipPath(
        _outline(
          size,
          ink: ink,
          seed: seed,
          textDirection: textDirection,
          effects: effects,
        ),
      );
      SketchDecorationPainter(
        decoration: SketchDecoration(
          fill: ink.fill,
          overlay: ink.overlay,
          hatch: ink.hatch,
          hatchBand: ink.hatchBand,
          focus: ink.focus,
          stroke: ink.stroke,
          round: ink.round,
          radii: ink.radii,
          wobbleScale: ink.wobbleScale,
          shape: ink.shape,
        ),
        seed: seed,
        textDirection: textDirection,
        effects: effects,
      ).paint(canvas, size);
      canvas.restore();
    } else {
      SketchDecorationPainter(
        decoration: SketchDecoration(
          edge: ink.edge,
          stroke: ink.stroke,
          emphasis: ink.emphasis,
          round: ink.round,
          radii: ink.radii,
          wobbleScale: ink.wobbleScale,
          shape: ink.shape,
        ),
        seed: seed,
        textDirection: textDirection,
        effects: effects,
        pen: pen,
      ).paint(canvas, size);
    }
  }

  @override
  bool shouldRepaint(_Layer old) =>
      old.ink != ink ||
      old.seed != seed ||
      old.textDirection != textDirection ||
      old.effects != effects ||
      old.pen != pen ||
      old.paper != paper;
}

// A clip of what [child] draws alone: a tap reaches a row anywhere in its
// box, the box a screen reader outlines, though the line's edge bows a
// pixel inside it.
class _DrawnClip extends ClipPath {
  const _DrawnClip({required super.clipper, super.child});

  @override
  RenderClipPath createRenderObject(BuildContext context) =>
      _RenderDrawnClip(clipper: clipper, clipBehavior: clipBehavior);
}

class _RenderDrawnClip extends RenderClipPath {
  _RenderDrawnClip({super.clipper, super.clipBehavior});

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

class _Wall extends CustomClipper<Path> {
  const _Wall(this.ink, this.seed, this.textDirection, this.effects);

  final SketchDecoration ink;
  final int seed;
  final TextDirection textDirection;
  final SketchEffects effects;

  @override
  Path getClip(Size size) => _outline(
    size,
    ink: ink,
    seed: seed,
    textDirection: textDirection,
    effects: effects,
  );

  @override
  bool shouldReclip(_Wall old) =>
      old.ink != ink ||
      old.seed != seed ||
      old.textDirection != textDirection ||
      old.effects != effects;
}

/// An overlay laid by hand behind [child]: [color] (none when null) on paper
/// whose edge is the pencil's, never ruled: a row's hover or choice, a
/// chosen cell's tint.
class SketchHandHighlight extends StatelessWidget {
  /// An overlay of [color] behind [child].
  const SketchHandHighlight({
    super.key,
    required this.color,
    required this.child,
    this.seed = 0x7768,
    this.radius = 0,
    this.bleed = EdgeInsets.zero,
  });

  /// The overlay; null or clear: none.
  final Color? color;

  /// What stands on it.
  final Widget child;

  /// The seed its edge is drawn from.
  final int seed;

  /// Its corners' radius.
  final double radius;

  /// How far it reaches past [child]'s box on each side: under a clip or a
  /// line it meets (a segmented row's), so its hand edge never leaves a
  /// strip of paper inside that line.
  final EdgeInsets bleed;

  @override
  Widget build(BuildContext context) {
    final wash = color;
    final painter = wash == null || wash.a == 0
        ? null
        : SketchDecorationPainter(
            decoration: SketchDecoration(
              fill: wash,
              radii: BorderRadiusDirectional.all(Radius.circular(radius)),
            ),
            seed: seed,
            textDirection: Directionality.of(context),
            effects: SketchTheme.of(context).effects,
          );
    if (bleed == EdgeInsets.zero || painter == null) {
      return CustomPaint(painter: painter, child: child);
    }
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Positioned(
          left: -bleed.left,
          top: -bleed.top,
          right: -bleed.right,
          bottom: -bleed.bottom,
          child: CustomPaint(painter: painter),
        ),
        child,
      ],
    );
  }
}

/// The same as [SketchHandHighlight].
@Deprecated('Use SketchHandHighlight. This was deprecated in sketch_ui 4.1.0.')
class SketchHandWash extends SketchHandHighlight {
  /// The same as [SketchHandHighlight.new].
  const SketchHandWash({
    super.key,
    required super.color,
    required super.child,
    super.seed = 0x7768,
    super.radius = 0,
    super.bleed = EdgeInsets.zero,
  });
}
