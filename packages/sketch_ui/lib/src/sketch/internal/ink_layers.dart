/// A group's frame with its paper and its line laid apart and its rows
/// between them: [SketchInkPainter] draws each layer, and the line's
/// outline clips what the rows and the paper draw (not where the rows are
/// tapped).
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../effects.dart';
import '../pencil.dart';
import '../theme.dart';

// The closed edge [ink]'s line bows along round a box of [size], the one
// its paper fills, as SketchInkPainter draws it: what the wall clips its
// rows and its paper to.
Path _outline(
  Size size, {
  required SketchInk ink,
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
        SketchMetrics.wobbleShare * short,
      ) *
      roughness;
  final over = SketchMetrics.overshootFor(size, past);
  final radii = ink.round
      ? BorderRadius.circular(short / 2)
      : ink.radii.resolve(textDirection);
  final rrect = radii.toRRect(rect);
  final looped = ink.round || radii != BorderRadius.zero;
  // A steadier line moves inside its box, up to half its weight, so a
  // straight edge lands on whole pixels as a fine pen's does (a line
  // centred on the box's edge straddles two rows of half-tone); the drawn
  // hand's line straddles the edge.
  final steady = ((1 - roughness) / (1 - SketchEffects.leastWobble)).clamp(
    0.0,
    1.0,
  );
  final inset = ink.stroke / 2 * steady;
  final lineRect = rect.deflate(inset);
  final lineRRect = rrect.deflate(inset);
  final edge = ink.edge;
  final lined = edge != null && edge.a > 0;
  // The line, and the closed edge it bows along: the paper and the wash
  // follow it, so nothing shows between them (a dialog over the dim).
  final outline = lined && !ink.round ? Path() : null;
  if (outline == null) return Path()..addRRect(rrect);
  if (looped) {
    SketchPencil.loop(
      seed,
      lineRRect,
      wobble: wobble,
      over: 0.12 * past,
      fill: outline,
    );
  } else {
    SketchPencil.box(
      seed,
      lineRect,
      wobble: wobble,
      overshoot: over,
      fill: outline,
    );
  }
  return outline;
}

/// A group's frame: its paper behind [child], [child] clipped to the line's
/// edge, and the line drawn over it, so a row that slides (a swipe) or
/// takes a wash stays inside the wall, and the line runs whole past every
/// row.
class SketchWallFrame extends StatelessWidget {
  /// A frame of [ink] round [child].
  const SketchWallFrame({
    super.key,
    required this.ink,
    required this.seed,
    required this.child,
  });

  /// What to draw.
  final SketchInk ink;

  /// The seed its lines are drawn from.
  final int seed;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final effects = SketchTheme.of(context).effects;
    final direction = Directionality.of(context);
    return CustomPaint(
      painter: _Layer(ink, seed, direction, effects, paper: true),
      foregroundPainter: _Layer(ink, seed, direction, effects, paper: false),
      child: _DrawnClip(
        clipper: _Wall(ink, seed, direction, effects),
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
    this.effects, {
    required this.paper,
  });

  final SketchInk ink;
  final int seed;
  final TextDirection textDirection;
  final SketchEffects effects;
  final bool paper;

  @override
  void paint(Canvas canvas, Size size) {
    if (paper) {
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
      SketchInkPainter(
        ink: SketchInk(
          fill: ink.fill,
          wash: ink.wash,
          hatch: ink.hatch,
          hatchBand: ink.hatchBand,
          focus: ink.focus,
          stroke: ink.stroke,
          round: ink.round,
          radii: ink.radii,
          wobbleScale: ink.wobbleScale,
        ),
        seed: seed,
        textDirection: textDirection,
        effects: effects,
      ).paint(canvas, size);
      canvas.restore();
    } else {
      SketchInkPainter(
        ink: SketchInk(
          edge: ink.edge,
          stroke: ink.stroke,
          emphasis: ink.emphasis,
          round: ink.round,
          radii: ink.radii,
          wobbleScale: ink.wobbleScale,
        ),
        seed: seed,
        textDirection: textDirection,
        effects: effects,
      ).paint(canvas, size);
    }
  }

  @override
  bool shouldRepaint(_Layer old) =>
      old.ink != ink ||
      old.seed != seed ||
      old.textDirection != textDirection ||
      old.effects != effects ||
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

  final SketchInk ink;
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
