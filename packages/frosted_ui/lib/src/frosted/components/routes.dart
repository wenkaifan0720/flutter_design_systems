import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../theme.dart';
import 'page_motion.dart';

/// The [Page] for a route pushed off a root: it stands [child] on the
/// theme's background and moves as every page under [FrostedTheme] does, the
/// same on every platform: it settles in as a pane laid on the page under
/// it (24 px toward the end as it clears in, 300 ms; that page stands still)
/// and lifts off the way it came. On iOS a drag from the start edge takes
/// it back; under Reduce Motion it is a cut.
///
/// Its chrome is derived, never authored: an [FrostedScaffold] inside reads the
/// route's register and draws the glass back button. A router's page builder
/// returns one, keyed by its route; on a media background the host stands it in
/// the dark tokens under a light status bar.
///
/// ```dart
/// Navigator(pages: [FrostedPage<void>(name: 'account', child: AccountPage())], onDidRemovePage: (page) {})
/// ```
class FrostedPage<T> extends Page<T> {
  /// Creates a [FrostedPage].
  const FrostedPage({
    required this.child,
    this.maintainState = true,
    this.fullscreenDialog = false,
    super.key,
    super.name,
  });

  /// The page's content, under its scaffold.
  final Widget child;

  /// Whether the route keeps its state while another covers it.
  final bool maintainState;

  /// Whether the route is a full-screen dialog: on iOS it rises from the
  /// bottom and its way back is a close.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) => _FrostedPageRoute<T>(this);
}

/// A page pushed as Frosted pushes one, for [Navigator.push] and
/// [FrostedApp]'s named routes: [builder]'s page on the theme's background,
/// settling in as a pane laid on the page under it and lifting off the way it
/// came, the same on every platform; on iOS a drag from the start edge takes
/// it back, under Reduce Motion it is a cut. [FrostedPage] is the same route
/// for a router's pages.
///
/// ```dart
/// Navigator.of(context).push(FrostedPageRoute<void>(builder: (context) => const AccountPage()))
/// ```
class FrostedPageRoute<T> extends PageRoute<T> with _FrostedPush<T> {
  /// A route showing [builder]'s page.
  FrostedPageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
    super.fullscreenDialog,
    super.allowSnapshotting,
  });

  /// Builds the page, under its scaffold.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Widget buildContent(BuildContext context) => ColoredBox(
    color: context.frostedTheme.colorScheme.background,
    child: builder(context),
  );

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

// A route that reads its page on every build, so a page updated in place
// (same key, new child) shows its new content.
class _FrostedPageRoute<T> extends PageRoute<T> with _FrostedPush<T> {
  _FrostedPageRoute(FrostedPage<T> page) : super(settings: page);

  FrostedPage<T> get _page => settings as FrostedPage<T>;

  @override
  Widget buildContent(BuildContext context) => ColoredBox(
    color: context.frostedTheme.colorScheme.background,
    child: _page.child,
  );

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

// Frosted's page route: its content ([buildContent]) in a route scope for
// screen readers, pushed by [frostedPageTransitions] for the platform in force
// ([RawPlatformScope.of]).
mixin _FrostedPush<T> on PageRoute<T> {
  /// The page, under its scaffold.
  Widget buildContent(BuildContext context);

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
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // Out under the next page unless it is a full-screen dialog, where that
  // page moves with a push of its own: Frosted's, or one it hands down.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      (nextRoute is! PageRoute<T> || !nextRoute.fullscreenDialog) &&
      (nextRoute is _FrostedPush ||
          (nextRoute is ModalRoute<T> &&
              nextRoute.delegatedTransition != null));

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  // The controller is made once: a push that changed with the platform takes
  // its durations here.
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

  PageTransitionsBuilder _pushAt(BuildContext? context) =>
      frostedPageTransitions[context == null
          ? defaultTargetPlatform
          : RawPlatformScope.of(context)] ??
      const FrostedPageMotion();

  @override
  Duration get transitionDuration =>
      _pushAt(navigator?.context).transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _pushAt(navigator?.context).reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _pushAt(navigator?.context).delegatedTransition;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _pushAt(context)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
