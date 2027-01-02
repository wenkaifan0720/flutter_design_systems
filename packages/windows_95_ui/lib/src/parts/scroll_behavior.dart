import 'package:flutter/widgets.dart';

import 'scroll_bar.dart';

/// How the scroll views of a [Win95App] scroll: on a desktop with a
/// [Win95Scrollbar] beside them while there is something to scroll.
///
/// A scroll view that goes sideways has no bar; put it in a [Win95ScrollArea]
/// for one.
///
/// {@category App}
class Win95ScrollBehavior extends ScrollBehavior {
  /// The way that this package scrolls.
  const Win95ScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux
        when axisDirectionToAxis(details.direction) == Axis.vertical &&
            details.controller != null =>
      Win95ScrollFrame(controller: details.controller!, child: child),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
