import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A page of a [MacOsXApp]. It is there at once, without a transition.
///
/// A swipe from the edge goes back on iOS, the system's back gesture on
/// Android.
///
/// {@category App}
class MacOsXPageRoute<T> extends RawPageRoute<T> {
  /// A page built by [builder].
  MacOsXPageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
  }) : super(
         builder: (context) => RawStatusBarScrollToTop(child: builder(context)),
         transitionsBuilder: const _AtOnce(),
       );
}

/// A page for a router's list of pages, as a [MacOsXPageRoute].
///
/// ```dart
/// Navigator(
///   pages: [
///     const MacOsXPage<void>(child: Tasks()),
///     if (open != null) MacOsXPage<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class MacOsXPage<T> extends RawPage<T> {
  /// A page with [child].
  const MacOsXPage({
    required super.child,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.key,
    super.canPop,
    super.onPopInvoked,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(transitionsBuilder: const _AtOnce());

  @override
  Widget get child => RawStatusBarScrollToTop(child: super.child);
}

class _AtOnce extends PageTransitionsBuilder {
  const _AtOnce();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
