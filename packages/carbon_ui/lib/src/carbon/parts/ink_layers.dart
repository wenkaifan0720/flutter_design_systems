/// A group's plane with its rows on it: the plane behind, the rows
/// clipped to its outline (so a row that slides stays inside), its frame and
/// rules drawn over them.
library;

import 'package:flutter/widgets.dart';

import '../layer.dart';

/// A group's plane: [ink]'s fill and wash behind [child], [child] clipped to
/// its outline, and its frame and rules drawn over it, so a row that slides
/// (a swipe) or takes a wash stays inside the group.
class CarbonWallFrame extends StatelessWidget {
  /// A plane of [ink] under [child].
  const CarbonWallFrame({super.key, required this.ink, required this.child});

  /// What to paint.
  final CarbonInk ink;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return CustomPaint(
      painter: CarbonInkPainter(
        ink: CarbonInk(
          fill: ink.fill,
          wash: ink.wash,
          round: ink.round,
          radii: ink.radii,
          shape: ink.shape,
          shadows: ink.shadows,
        ),
        textDirection: direction,
      ),
      foregroundPainter: CarbonInkPainter(
        ink: CarbonInk(
          edge: ink.edge,
          stroke: ink.stroke,
          rules: ink.rules,
          round: ink.round,
          radii: ink.radii,
          shape: ink.shape,
        ),
        textDirection: direction,
      ),
      child: ClipPath(clipper: _Outline(ink, direction), child: child),
    );
  }
}

class _Outline extends CustomClipper<Path> {
  const _Outline(this.ink, this.direction);

  final CarbonInk ink;
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      carbonInkOutline(ink, Offset.zero & size, direction);

  @override
  bool shouldReclip(_Outline old) =>
      old.ink != ink || old.direction != direction;
}

/// A wash of [color] behind [child], square unless [radius] rounds it; it
/// reaches [bleed] past [child]'s box on each side.
class CarbonWash extends StatelessWidget {
  /// A wash of [color] behind [child].
  const CarbonWash({
    super.key,
    required this.color,
    required this.child,
    this.radius = 0,
    this.bleed = EdgeInsets.zero,
  });

  /// The wash; null or clear: none.
  final Color? color;

  /// What stands on it.
  final Widget child;

  /// Its corners' radius.
  final double radius;

  /// How far it reaches past [child]'s box on each side.
  final EdgeInsets bleed;

  @override
  Widget build(BuildContext context) {
    final wash = color;
    final painter = wash == null || wash.a == 0
        ? null
        : CarbonInkPainter(
            ink: CarbonInk(
              fill: wash,
              radii: BorderRadiusDirectional.all(Radius.circular(radius)),
            ),
            textDirection: Directionality.of(context),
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
