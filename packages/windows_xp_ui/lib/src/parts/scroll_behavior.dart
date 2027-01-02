import 'package:flutter/widgets.dart';

import 'scroll_bar.dart';

/// How the scroll views of an app scroll: on a desktop with a
/// [WinXpScrollbar] beside them while there is something to scroll.
///
/// A scroll view that goes sideways has no bar; put it in a [WinXpScrollArea]
/// for one.
///
/// {@category App}
class WinXpScrollBehavior extends ScrollBehavior {
  /// The way that this package scrolls.
  const WinXpScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux
        when axisDirectionToAxis(details.direction) == Axis.vertical &&
            details.controller != null =>
      WinXpScrollFrame(controller: details.controller!, child: child),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
