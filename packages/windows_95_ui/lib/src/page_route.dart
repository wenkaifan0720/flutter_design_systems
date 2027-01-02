import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A page of a [Win95App]. It is there at once, without a transition.
///
/// A swipe from the edge goes back on iOS, the system's back gesture on
/// Android.
///
/// {@category App}
class Win95PageRoute<T> extends RawPageRoute<T> {
  /// A page built by [builder].
  Win95PageRoute({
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

/// A page for a router's list of pages, as a [Win95PageRoute].
///
/// ```dart
/// Navigator(
///   pages: [
///     const Win95Page<void>(child: Tasks()),
///     if (open != null) Win95Page<void>(child: TaskPage(open!)),
///   ],
///   onDidRemovePage: (page) => close(),
/// )
/// ```
///
/// {@category App}
class Win95Page<T> extends RawPage<T> {
  /// A page with [child].
  const Win95Page({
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
