import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../grid/grid.dart';
import 'scroll_bar.dart';

/// How the scroll views of an app scroll: on a desktop with a [MacOs9Scrollbar]
/// beside them while there is something to scroll.
///
/// A scroll view that goes sideways has no bar; put it in a [MacOs9ScrollArea]
/// for one.
///
/// {@category App}
class MacOs9ScrollBehavior extends ScrollBehavior {
  /// The way that pages and lists scroll.
  const MacOs9ScrollBehavior();

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux
        when axisDirectionToAxis(details.direction) == Axis.vertical &&
            details.controller != null =>
      MacOs9ScrollFrame(controller: details.controller!, child: child),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// The room that the bar at the side of a scroll view takes at [context]: none where
/// there are no bars, as with a finger.
double macOs9ScrollBarRoom(BuildContext context) {
  final behavior = ScrollConfiguration.of(context);
  return behavior is MacOs9ScrollBehavior &&
          const {
            TargetPlatform.macOS,
            TargetPlatform.windows,
            TargetPlatform.linux,
          }.contains(behavior.getPlatform(context))
      ? MacOs9Grid.of(context).size(macOs9BarWidth)
      : 0;
}
