import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../ground.dart';
import 'routes.dart';
import 'sheet.dart';

/// The go_router [Page] for a route pushed off a root: a page route that
/// runs Minimal's push ([minimalPageTransitions]), whatever theme stands
/// around it.
///
/// A page on [MinimalBackground.media] (a feed root whose tab is
/// `MinimalNavItem.media`, a full-screen player pushed off one) stands in a
/// [MinimalBackgroundScope]: dark tokens and a light status bar. A surface
/// page is built as it is.
/// A go_router `pageBuilder` returns it with `key: state.pageKey`.
///
/// ```dart
/// MinimalPage<void>(key: const ValueKey('habit'), child: const HabitPage())
/// ```
class MinimalPage<T> extends Page<T> {
  /// A page showing [child].
  const MinimalPage({
    required this.child,
    this.background = MinimalBackground.surface,
    super.key,
    super.name,
  });

  /// The page's content.
  final Widget child;

  /// The background the page stands on.
  final MinimalBackground background;

  @override
  Route<T> createRoute(BuildContext context) => _MinimalPageRoute<T>(this);
}

/// A page pushed with Minimal's page change, as `MaterialPageRoute` is
/// Material's: [minimalPageTransitions] (a fade from the trailing side, with
/// iOS's swipe back), for [Navigator.push] in an app on [MinimalApp], which
/// builds its named routes with it too.
///
/// ```dart
/// Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const BookPage()))
/// ```
class MinimalPageRoute<T> extends PageRoute<T> with _MinimalPush<T> {
  /// A route showing what [builder] builds.
  MinimalPageRoute({
    required this.builder,
    super.settings,
    super.requestFocus,
    this.maintainState = true,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Widget buildContent(BuildContext context) => builder(context);

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

/// [MinimalPage]'s route: built from the page it currently carries, so a
/// page updated under the same key rebuilds in place.
class _MinimalPageRoute<T> extends PageRoute<T> with _MinimalPush<T> {
  _MinimalPageRoute(MinimalPage<T> page) : super(settings: page);

  MinimalPage<T> get _page => settings as MinimalPage<T>;

  @override
  Widget buildContent(BuildContext context) =>
      _page.background == MinimalBackground.surface
      ? _page.child
      : MinimalBackgroundScope(
          background: _page.background,
          child: _page.child,
        );

  @override
  bool get maintainState => true;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

// A Minimal page route: Minimal's push from [minimalPageTransitions] for the
// platform, and what a Material page route does round it (the page a route
// scope to a screen reader, no barrier, the page under it moving only for a
// page that moves with it).
mixin _MinimalPush<T> on PageRoute<T> {
  /// Builds the page the route shows.
  @protected
  Widget buildContent(BuildContext context);

  /// Whether the page is a route's scope to a screen reader, which hears a
  /// push or a pop as a move to a new screen. Defaults to true; false for a
  /// route that changes only part of the screen (a tab's content in a nested
  /// navigator).
  bool get includeRouteSemantics => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      // A full-screen dialog comes in over the page, which stays still; a
      // page moves under another Minimal page, or under one that hands it a
      // transition of its own (a Material or a Cupertino page).
      (nextRoute is! PageRoute<dynamic> || !nextRoute.fullscreenDialog) &&
      (nextRoute is _MinimalPush ||
          (nextRoute is ModalRoute<dynamic> &&
              nextRoute.delegatedTransition != null));

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is PageRoute && !fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = buildContent(context);
    return includeRouteSemantics
        ? Semantics(scopesRoute: true, explicitChildNodes: true, child: page)
        : page;
  }

  PageTransitionsBuilder get _push =>
      minimalPageTransitions[defaultTargetPlatform] ??
      const MinimalPageTransitions();

  @override
  Duration get transitionDuration => _push.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _push.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _push.delegatedTransition;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      // The platform in force (RawPlatformScope): iOS's swipe back where it
      // is iOS.
      (minimalPageTransitions[RawPlatformScope.of(context)] ??
              const MinimalPageTransitions())
          .buildTransitions<T>(
            this,
            context,
            animation,
            secondaryAnimation,
            child,
          );
}

/// The go_router [Page] whose route is Minimal's page sheet: the modal
/// card (or, with `drawer: true`, the edge-attached drawer), created on the
/// root navigator so it rides above the shell's bar. In a wide window
/// ([MinimalBottomSheet.centresAt]) the card stands centred over the page
/// instead ([MinimalBottomSheet.centredRoute]); the drawer stays a drawer.
/// A go_router route on the root navigator (`parentNavigatorKey:`) returns
/// it from its `pageBuilder` with `key: state.pageKey`.
///
/// ```dart
/// MinimalSheetPage<void>(key: const ValueKey('new-habit'), child: const NewHabitPage())
/// ```
class MinimalSheetPage<T> extends Page<T> {
  /// A sheet route's page around [child].
  const MinimalSheetPage({
    required this.child,
    this.drawer = false,
    super.key,
    super.name,
  });

  /// The page: a [MinimalScaffold].
  final Widget child;

  /// Whether it is the full-width drawer, rather than the inset card.
  final bool drawer;

  @override
  Route<T> createRoute(BuildContext context) =>
      !drawer && MinimalBottomSheet.centresAt(MediaQuery.sizeOf(context).width)
      ? MinimalBottomSheet.centredRoute<T>(
          context: context,
          settings: this,
          builder: (_) => child,
        )
      : MinimalBottomSheet.pageRoute<T>(
          context: context,
          settings: this,
          floating: !drawer,
          builder: (_) => child,
        );
}
