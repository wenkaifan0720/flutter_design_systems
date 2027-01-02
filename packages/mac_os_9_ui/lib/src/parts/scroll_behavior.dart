import 'package:flutter/widgets.dart';

import 'scroll_bar.dart';

/// How the scroll views of an app scroll: on a desktop with a [MacOs9Scrollbar]
/// beside them while there is something to scroll.
///
/// A scroll view that goes sideways has no bar; put it in a [MacOs9ScrollArea]
/// for one.
///
/// {@category App}
class MacOs9ScrollBehavior extends ScrollBehavior {
  /// The way that this package scrolls.
  const MacOs9ScrollBehavior();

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
