import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A popover's window: the surface, framed, its light from the top, rising
/// in three steps with [animation] (at once without one), [child] 6 art
/// pixels in. A date picker's calendar stands on one, and a popover of an
/// app's own.
///
/// ```dart
/// PixelPopoverWindow(animation: info.animation, child: const Text('Saved to the shelf'))
/// ```
///
/// {@category Overlays}
class PixelPopoverWindow extends StatelessWidget {
  /// A window round [child].
  const PixelPopoverWindow({
    super.key,
    required this.child,
    this.animation,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Its travel, 0 to 1; null, open.
  final Animation<double>? animation;

  /// Overrides, over [PixelThemeData.popoverStyle]: the window
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its frame
  /// (`sideColor`) and the room inside it (`padding`, whole art pixels).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `padding` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.popoverStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelInsetsFor(Directionality.of(context), 6, 6, 6, 6);
    final drop = theme.effects.light ? 2 : 0;
    final travel = animation;
    final inside = Padding(
      padding: EdgeInsets.fromLTRB(
        room.left * u,
        room.top * u,
        room.right * u,
        (room.bottom + drop) * u,
      ),
      child: child,
    );
    return PixelPaint(
      painter: (canvas) => canvas.window(
        colors: c,
        effects: theme.effects,
        ramp: look.ramp(c.surface),
        edge: look.sideColor,
        corner: PixelCorners.medium,
      ),
      child: travel == null
          ? inside
          : AnimatedBuilder(
              animation: travel,
              builder: (context, child) => PixelReveal(
                fraction: const PixelSteps(3)
                    .transform(travel.value.clamp(0.0, 1.0)),
                child: child,
              ),
              child: inside,
            ),
    );
  }
}
