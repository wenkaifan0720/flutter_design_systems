/// The theme of a dialog or another route over the page.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// Gives a route that is opened from [context] the theme of that place.
///
/// It follows a change between light and dark while the route is open.
Widget Function(Widget child) polariscopeRouteTheme(
  BuildContext context, {
  bool rootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: rootNavigator);
  final themes = InheritedTheme.capture(
    from: polariscopeThemesFrom(context),
    to: navigator.context,
  );
  return (child) => themes.wrap(_RouteDefaults(child: child));
}

/// A dialog or a command palette, gone once nothing of its way out can be seen
/// any more.
///
/// The plate is never drawn translucent: until the spring had ended, it would
/// stand there whole.
class PolariscopeModalRoute<T> extends RawModalDialogRoute<T> {
  /// A route that [builder] draws.
  PolariscopeModalRoute({
    required super.builder,
    super.isAlert,
    super.semanticLabel,
    super.barrierDismissible,
    super.barrierColor,
  });

  @override
  Simulation createSimulation({required bool forward}) {
    final way = super.createSimulation(forward: forward);
    return forward ? way : _Gone(way);
  }
}

class _Gone extends Simulation {
  _Gone(this.way) : super(tolerance: way.tolerance);

  final Simulation way;

  // Of its way, a twenty-fifth of its height: under half a pixel on a phone.
  static const double _left = .015;

  @override
  double x(double time) => way.x(time);

  @override
  double dx(double time) => way.dx(time);

  @override
  bool isDone(double time) => way.x(time) <= _left || way.isDone(time);
}

// The look's own text and icons. The page's come with its themes, in the colours
// of the moment the route opened.
class _RouteDefaults extends StatelessWidget {
  const _RouteDefaults({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return IconTheme(
      data: IconThemeData(
        color: theme.colors.ink,
        size: 20,
        applyTextScaling: true,
      ),
      child: DefaultTextStyle(style: theme.textTheme.body, child: child),
    );
  }
}
