import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../ground.dart';
import 'routes.dart';
import 'sheet.dart';

/// The go_router [Page] for a route pushed off a root: a page route that
/// runs Minimal's push ([minimalPageTransitions]), whatever theme stands
/// around it.
///
/// A page on [MinimalBackground.media] (a feed root whose tab is
/// `MinimalNavItem.media`, a full-screen player pushed off one) stands in a
/// [MinimalGroundScope]: dark tokens and a light status bar. A surface page is
/// built as it is.
/// A go_router `pageBuilder` returns it with `key: state.pageKey`.
///
/// ```dart
/// MinimalPage<void>(key: const ValueKey('habit'), child: const HabitPage())
/// ```
class MinimalPage<T> extends Page<T> {
  /// A page showing [child].
  const MinimalPage({
    required this.child,
    MinimalBackground background = MinimalBackground.surface,
    @Deprecated('Use background. This was deprecated in minimal_ui 4.1.0.')
    MinimalGround? ground,
    super.key,
    super.name,
  }) : background = ground == null
           ? background
           : ground == MinimalGround.media
           ? MinimalBackground.media
           : MinimalBackground.surface;

  /// The page's content.
  final Widget child;

  /// The background the page stands on.
  final MinimalBackground background;

  /// The background the page stands on.
  @Deprecated('Use background. This was deprecated in minimal_ui 4.1.0.')
  MinimalGround get ground => MinimalGround.values[background.index];

  @override
  Route<T> createRoute(BuildContext context) => _MinimalPageRoute<T>(this);
}

/// A page pushed with Minimal's page change, as `MaterialPageRoute` is
/// Material's: [minimalPageTransitions] (a fade from the trailing side, with
/// iOS's swipe back), for [Navigator.push] in an app on [MinimalApp], which
/// builds its named routes with it too.
///
/// It still mixes in Material's `MaterialRouteTransitionMixin`, which
/// minimal_ui 5.0 drops: treat it as a [PageRoute].
///
/// ```dart
/// Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const BookPage()))
/// ```
class MinimalPageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T>, _MinimalPush<T> {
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
class _MinimalPageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T>, _MinimalPush<T> {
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

// Minimal's push for a page route, from [minimalPageTransitions] for the
// platform, rather than from the push a Material theme names.
mixin _MinimalPush<T> on PageRoute<T> {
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
  ) => _push.buildTransitions<T>(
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
