import 'package:flutter/widgets.dart';

import 'scroll_bar.dart';

/// How the scroll views of a [MacOsXApp] scroll: on a desktop with a
/// [MacOsXScrollbar] beside them while there is something to scroll.
///
/// A scroll view that goes sideways has no bar; put it in a [MacOsXScrollArea]
/// for one.
///
/// {@category App}
class MacOsXScrollBehavior extends ScrollBehavior {
  /// The way that this package scrolls.
  const MacOsXScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux
        when axisDirectionToAxis(details.direction) == Axis.vertical &&
            details.controller != null =>
      MacOsXScrollFrame(controller: details.controller!, child: child),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
