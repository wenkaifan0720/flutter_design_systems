/// The theme of a dialog or another route over the page.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/theme.dart';

/// Gives a route that is opened from [context] the theme of that place.
///
/// It follows a change between light and dark while the route is open.
Widget Function(Widget child) pixelRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return (child) => themes.wrap(_RouteDefaults(child: child));
}

// The look's own text and icons. The page's come with its themes, in the colours
// of the moment the route opened.
class _RouteDefaults extends StatelessWidget {
  const _RouteDefaults({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return IconTheme(
      data: IconThemeData(
        color: theme.colors.text,
        size: PixelGrid.of(context).art(12),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: theme.colors.text),
        child: child,
      ),
    );
  }
}

/// A dialog or a command palette. The bar that it closes to stands as long as
/// each of its steps, and is gone then.
class PixelModalRoute<T> extends RawModalDialogRoute<T> {
  /// A route that [builder] draws.
  PixelModalRoute({
    required super.builder,
    super.motion,
    super.isAlert,
    super.semanticLabel,
    super.barrierDismissible,
    super.barrierBuilder,
  });

  @override
  Simulation createSimulation({required bool forward}) {
    final way = super.createSimulation(forward: forward);
    return forward ? way : _Gone(way);
  }
}

/// A sheet. As a dialog in the middle of a wide window it goes as a
/// [PixelModalRoute] does; at the bottom of the window it slides all the way.
class PixelSheetRoute<T> extends RawBottomSheetRoute<T> {
  /// A route that [builder] draws.
  PixelSheetRoute({
    required super.builder,
    super.motion,
    super.constraints,
    super.dialogFrom,
    super.transitionBuilder,
    super.snapSizes,
    super.useSafeArea,
    super.coversNavigationBar,
    super.semanticLabel,
    super.barrierDismissible,
    super.barrierBuilder,
  });

  bool _isDialog = false;

  @override
  RawBottomSheetBuilder get builder => (context, details) {
    _isDialog = details.isDialog;
    return super.builder(context, details);
  };

  @override
  Simulation createSimulation({required bool forward}) {
    final way = super.createSimulation(forward: forward);
    return forward || !_isDialog ? way : _Gone(way);
  }
}

class _Gone extends Simulation {
  _Gone(this.way) : super(tolerance: way.tolerance);

  final Simulation way;

  // A step after the bar, which comes at a quarter of the way.
  static const double _left = .04;

  @override
  double x(double time) => way.x(time);

  @override
  double dx(double time) => way.dx(time);

  @override
  bool isDone(double time) => way.x(time) <= _left || way.isDone(time);
}
