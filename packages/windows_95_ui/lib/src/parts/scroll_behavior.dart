import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../grid/grid.dart';
import 'scroll_bar.dart';

/// How the scroll views of a [Win95App] scroll: on a desktop with a
/// [Win95Scrollbar] beside them while there is something to scroll.
///
/// A scroll view that goes sideways has no bar; put it in a [Win95ScrollArea]
/// for one.
///
/// {@category App}
class Win95ScrollBehavior extends ScrollBehavior {
  /// The way that this design system scrolls.
  const Win95ScrollBehavior();

  // The one that the app is shown for, as in a picture of a phone.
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

/// How much room a [Win95ScrollBehavior] gives the bar beside what scrolls up and
/// down; 0 on a phone, and where the app scrolls in another way.
double win95ScrollBarRoom(BuildContext context) {
  final behavior = ScrollConfiguration.of(context);
  return behavior is Win95ScrollBehavior &&
          const {
            TargetPlatform.macOS,
            TargetPlatform.windows,
            TargetPlatform.linux,
          }.contains(behavior.getPlatform(context))
      ? Win95Grid.of(context).size(win95ScrollBarWidth)
      : 0;
}
