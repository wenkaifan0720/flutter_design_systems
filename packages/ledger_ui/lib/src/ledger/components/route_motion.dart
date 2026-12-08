import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../page_motion.dart';

/// What Ledger's page routes share, as `MaterialRouteTransitionMixin` is
/// Material's: Ledger's motion for the platform in force
/// ([RawPlatformScope.of]), whatever theme stands above, the page a route's
/// scope to a screen reader, and the page under it moving out as the next one
/// comes in, unless the next is a full-screen dialog.
mixin LedgerRouteMotion<T> on PageRoute<T> {
  /// The page, without its transition.
  @protected
  Widget buildContent(BuildContext context);

  static PageTransitionsBuilder _motion(BuildContext context) =>
      ledgerPageTransitions[RawPlatformScope.of(context)]!;

  @override
  Duration get transitionDuration =>
      _motion(navigator!.context).transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _motion(navigator!.context).reverseTransitionDuration;

  // The controller is made once: a platform that changed since gives its
  // durations here.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _delegated;

  static Widget? _delegated(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) => _motion(context).delegatedTransition
      ?.call(context, animation, secondaryAnimation, allowSnapshotting, child);

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) {
    final notFullscreen =
        nextRoute is! PageRoute<T> || !nextRoute.fullscreenDialog;
    final delegated =
        nextRoute is ModalRoute<T> && nextRoute.delegatedTransition != null;
    return notFullscreen && (nextRoute is LedgerRouteMotion || delegated);
  }

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: buildContent(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _motion(context)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
