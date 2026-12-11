import 'package:flutter/widgets.dart';

import 'grid.dart';

/// A scroll controller whose positions move in whole art pixels, so a list's
/// cached layers stay on the art grid while it scrolls, drags and flings
/// included.
///
/// ```dart
/// final controller = PixelScrollController(grid: PixelGrid.of(context));
/// ListView(controller: controller, children: rows)
/// ```
///
/// {@category Grid}
class PixelScrollController extends ScrollController {
  /// A controller on [grid].
  PixelScrollController({
    required this.grid,
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
  });

  /// The art grid positions snap to; set it when the density changes.
  PixelGrid grid;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _PixelScrollPosition(
    grid: () => grid,
    physics: physics,
    context: context,
    initialPixels: grid.round(initialScrollOffset) * grid.unit,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _PixelScrollPosition extends ScrollPositionWithSingleContext {
  _PixelScrollPosition({
    required this.grid,
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  final PixelGrid Function() grid;

  double _snap(double value) {
    final g = grid();
    return value.isFinite ? g.round(value) * g.unit : value;
  }

  @override
  double setPixels(double newPixels) => super.setPixels(_snap(newPixels));

  @override
  void forcePixels(double value) => super.forcePixels(_snap(value));

  @override
  void correctPixels(double value) => super.correctPixels(_snap(value));
}

/// Scroll physics whose flings settle on whole art pixels.
///
/// {@category Grid}
class PixelScrollPhysics extends ScrollPhysics {
  /// Settles on [grid].
  const PixelScrollPhysics({required this.grid, super.parent});

  /// The art grid.
  final PixelGrid grid;

  @override
  PixelScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      PixelScrollPhysics(grid: grid, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final inner = super.createBallisticSimulation(position, velocity);
    return inner == null ? null : _SnappedSimulation(inner, grid);
  }
}

class _SnappedSimulation extends Simulation {
  _SnappedSimulation(this.inner, this.grid) : super(tolerance: inner.tolerance);

  final Simulation inner;
  final PixelGrid grid;

  @override
  double x(double time) => grid.round(inner.x(time)) * grid.unit;

  @override
  double dx(double time) => inner.dx(time);

  @override
  bool isDone(double time) => inner.isDone(time);
}

/// Sizes [child] to whole art pixels from the view's top left, so parts
/// pinned to the bottom or the end (bars, docks) land on the art grid; the
/// rest, under one art pixel, shows [color].
///
/// {@category Grid}
class PixelViewport extends StatelessWidget {
  /// Puts [child] on whole art pixels over [color].
  const PixelViewport({super.key, required this.color, required this.child});

  /// The colour of the strip under one art pixel at the bottom and end.
  final Color color;

  /// The screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return ColoredBox(
      color: color,
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: grid.floorExtent(constraints.maxWidth),
            height: grid.floorExtent(constraints.maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}
