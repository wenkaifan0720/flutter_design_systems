import 'package:material_ui/material_ui.dart' show MaterialRouteTransitionMixin;
import 'package:flutter/widgets.dart';

import '../page_motion.dart';
import '../parts/behaviour_platform.dart';
import '../theme.dart';

/// The go_router [Page] for a route pushed off a root: its route is laid
/// down in Ledger's page motion (`LedgerPageTransitions`), standing on the theme's background.
///
/// Its chrome is derived, never authored: an [LedgerScreen] inside reads the
/// route's register and draws the round back button. Build one through
/// `ChromeRoutes.page(ledgerChrome, ...)`, which keys it and, on a media
/// background, stands it in the dark tokens under a light status bar.
///
/// ```dart
/// LedgerPage<void>(name: 'account', child: const AccountPage())
/// ```
class LedgerPage<T> extends Page<T> {
  /// The page for a pushed route of [child].
  const LedgerPage({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _LedgerPageRoute<T>(this);
}

/// The route of a [LedgerPage]: Ledger's page transition, its content on the theme's background, rebuilt from the page
/// whenever the page changes.
class _LedgerPageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  _LedgerPageRoute(LedgerPage<T> page) : super(settings: page);

  LedgerPage<T> get _page => settings as LedgerPage<T>;

  @override
  Widget buildContent(BuildContext context) =>
      ColoredBox(color: context.ledgerTheme.background, child: _page.child);

  @override
  bool get maintainState => true;

  // Ledger's motion for the host's platform, whatever Material theme stands
  // above: the mixin would read it from the nearest one.
  static PageTransitionsBuilder _motion(BuildContext context) =>
      ledgerPageTransitions[LedgerBehaviourPlatform.of(context)]!;

  @override
  Duration get transitionDuration =>
      _motion(navigator!.context).transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _motion(navigator!.context).reverseTransitionDuration;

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
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _motion(context)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}
