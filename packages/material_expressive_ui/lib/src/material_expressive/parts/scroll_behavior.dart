import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'behaviour_platform.dart';

import 'package:flutter/foundation.dart';

/// [ExpressiveApp]'s scrolling: Material's on the host's platform (a stretch
/// past the end on Android, a glow on Fuchsia, a scrollbar on a desktop), in
/// the theme's colours.
class ExpressiveAppScrollBehavior extends ScrollBehavior {
  /// The app's scrolling.
  const ExpressiveAppScrollBehavior();

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      ExpressiveBehaviourPlatform.maybeOf(context) ?? defaultTargetPlatform;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) == Axis.horizontal) return child;
    return switch (getPlatform(context)) {
      TargetPlatform.linux || TargetPlatform.macOS || TargetPlatform.windows =>
        ExpressiveAppScrollbar(controller: details.controller, child: child),
      TargetPlatform.android ||
      TargetPlatform.fuchsia ||
      TargetPlatform.iOS => child,
    };
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    TargetPlatform.fuchsia => GlowingOverscrollIndicator(
      axisDirection: details.direction,
      color: ExpressiveTheme.of(context).colors.secondary,
      child: child,
    ),
    TargetPlatform.iOS ||
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => child,
  };
}

/// A desktop scrollbar as Material draws one, in the theme's `onSurface`: a
/// faint thumb that darkens while the pointer is over it and more while it is
/// dragged, 8 wide with round ends, fading 600 ms after the scroll stops.
class ExpressiveAppScrollbar extends RawScrollbar {
  /// A scrollbar for [child]'s scroll view.
  const ExpressiveAppScrollbar({
    super.key,
    required super.child,
    super.controller,
  }) : super(
         fadeDuration: const Duration(milliseconds: 300),
         timeToFade: const Duration(milliseconds: 600),
         pressDuration: Duration.zero,
         notificationPredicate: defaultScrollNotificationPredicate,
       );

  @override
  RawScrollbarState<ExpressiveAppScrollbar> createState() =>
      _ExpressiveAppScrollbarState();
}

class _ExpressiveAppScrollbarState
    extends RawScrollbarState<ExpressiveAppScrollbar> {
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  )..addListener(updateScrollbarPainter);
  bool _dragging = false;
  bool _hovering = false;

  @override
  bool get showScrollbar => false;

  @override
  bool get enableGestures => true;

  // Material's thumb: idle, under the pointer, dragged.
  Color get _thumb {
    final theme = ExpressiveTheme.of(context);
    final onSurface = theme.colors.onSurface;
    final light = theme.brightness == Brightness.light;
    if (_dragging) return onSurface.withValues(alpha: light ? 0.6 : 0.75);
    return Color.lerp(
      onSurface.withValues(alpha: light ? 0.1 : 0.3),
      onSurface.withValues(alpha: light ? 0.5 : 0.65),
      _hover.value,
    )!;
  }

  @override
  void updateScrollbarPainter() {
    scrollbarPainter
      ..color = _thumb
      ..trackColor = const Color(0x00000000)
      ..trackBorderColor = const Color(0x00000000)
      ..textDirection = Directionality.of(context)
      ..thickness = 8
      ..radius = const Radius.circular(8)
      ..crossAxisMargin = 2
      ..mainAxisMargin = 0
      ..minLength = 48
      ..padding = MediaQuery.paddingOf(context)
      ..scrollbarOrientation = widget.scrollbarOrientation
      ..ignorePointer = !enableGestures;
  }

  @override
  void handleThumbPressStart(Offset localPosition) {
    super.handleThumbPressStart(localPosition);
    setState(() => _dragging = true);
  }

  @override
  void handleThumbPressEnd(Offset localPosition, Velocity velocity) {
    super.handleThumbPressEnd(localPosition, velocity);
    setState(() => _dragging = false);
  }

  @override
  void handleHover(PointerHoverEvent event) {
    super.handleHover(event);
    if (isPointerOverScrollbar(event.position, event.kind, forHover: true)) {
      setState(() => _hovering = true);
      _hover.forward();
    } else if (_hovering) {
      setState(() => _hovering = false);
      _hover.reverse();
    }
  }

  @override
  void handleHoverExit(PointerExitEvent event) {
    super.handleHoverExit(event);
    setState(() => _hovering = false);
    _hover.reverse();
  }

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }
}
