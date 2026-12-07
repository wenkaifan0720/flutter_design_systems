/// A group's plane with its rows on it: the plane behind, the rows
/// clipped to its outline (so a row that slides stays inside), its frame and
/// rules drawn over them.
library;

import 'package:flutter/widgets.dart';

import '../layer.dart';

/// A group's plane: [decoration]'s fill and overlay behind [child], [child] clipped to
/// its outline, and its frame and rules drawn over it, so a row that slides
/// (a swipe) or takes an overlay stays inside the group.
class CarbonWallFrame extends StatelessWidget {
  /// A plane of [decoration] under [child].
  const CarbonWallFrame({
    super.key,
    CarbonDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
    CarbonDecoration? ink,
    required this.child,
  }) : assert((decoration ?? ink) != null, 'CarbonWallFrame needs decoration.'),
       decoration = decoration ?? ink ?? const CarbonDecoration();

  /// What to paint.
  final CarbonDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
  CarbonDecoration get ink => decoration;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return CustomPaint(
      painter: CarbonDecorationPainter(
        decoration: CarbonDecoration(
          fill: decoration.fill,
          overlayColor: decoration.overlayColor,
          round: decoration.round,
          radii: decoration.radii,
          shape: decoration.shape,
          shadows: decoration.shadows,
        ),
        textDirection: direction,
      ),
      foregroundPainter: CarbonDecorationPainter(
        decoration: CarbonDecoration(
          edge: decoration.edge,
          stroke: decoration.stroke,
          rules: decoration.rules,
          round: decoration.round,
          radii: decoration.radii,
          shape: decoration.shape,
        ),
        textDirection: direction,
      ),
      child: ClipPath(clipper: _Outline(decoration, direction), child: child),
    );
  }
}

class _Outline extends CustomClipper<Path> {
  const _Outline(this.ink, this.direction);

  final CarbonDecoration ink;
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      carbonDecorationOutline(ink, Offset.zero & size, direction);

  @override
  bool shouldReclip(_Outline old) =>
      old.ink != ink || old.direction != direction;
}

/// An overlay of [color] behind [child], square unless [radius] rounds it; it
/// reaches [bleed] past [child]'s box on each side.
typedef CarbonBackground = CarbonWash;

/// The same as [CarbonBackground], under its old name.
@Deprecated('Use CarbonBackground. This was deprecated in carbon_ui 0.2.1.')
class CarbonWash extends StatelessWidget {
  /// An overlay of [color] behind [child].
  const CarbonWash({
    super.key,
    required this.color,
    required this.child,
    this.radius = 0,
    this.bleed = EdgeInsets.zero,
  });

  /// The overlay; null or clear: none.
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
        : CarbonDecorationPainter(
            decoration: CarbonDecoration(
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
