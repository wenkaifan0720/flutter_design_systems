import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPopover;

/// Leaves what a widget opens over the page, a sheet or a popover, open under a route that comes over it, an alert most of all: whoever pushed
/// the route, and on whichever navigator round the page.
///
/// A [RawPopover], which those are built on, closes under a route, as a menu should, unless something on it holds it open.
mixin StaysUnder<T extends StatefulWidget> on State<T> {
  Completer<void>? _hold;
  bool _covered = false;

  /// A place on what is open; null while nothing is.
  BuildContext? get openPlace;

  /// Whether a route lies over it, or has just gone and still has the keyboard.
  bool get covered => _covered;

  /// [covered] has changed.
  void coveredChanged();

  /// Whether a route lies over the page now: on its own navigator, or on one round that.
  bool get routeOver {
    for (var route = ModalRoute.of(context); route != null;) {
      if (!route.isCurrent) return true;
      final navigator = route.navigator;
      route = navigator == null ? null : ModalRoute.of(navigator.context);
    }
    return false;
  }

  /// Closes [popover], whose glass has gone: under a route too.
  void shut(MenuController popover) {
    if (!_letGo()) return popover.close();
    // Once the popover has heard that nothing holds it any more.
    scheduleMicrotask(() => popover.isOpen ? popover.close() : null);
  }

  bool _letGo() {
    final hold = _hold;
    _hold = null;
    hold?.complete();
    return hold != null;
  }

  // Whether the keyboard is in another route than the page's. An app in the background has it on the root scope.
  bool get _keyboardAway {
    final now = FocusManager.instance.primaryFocus,
        navigator = Navigator.maybeOf(context)?.focusNode;
    if (now == null ||
        navigator == null ||
        now == FocusManager.instance.rootScope) {
      return false;
    }
    final here = Focus.maybeOf(context, scopeOk: true, createDependency: false);
    for (final node in [?here, ...?here?.ancestors]) {
      if (node.parent == navigator) {
        return now != node && !now.ancestors.contains(node);
      }
    }
    return false;
  }

  void _look() {
    final place = openPlace;
    if (place == null && !_covered) return;
    final over = routeOver;
    if (over && place != null && _hold == null) {
      final hold = _hold = Completer();
      RawPopover.stayOpenWhile(place, hold.future);
    }
    if (over == _covered || !over && _keyboardAway) return;
    _covered = over;
    if (!over) _letGo();
    coveredChanged();
  }

  @override
  void initState() {
    super.initState();
    // Hears of a route on a navigator round the page's own, which takes the keyboard.
    FocusManager.instance.addListener(_look);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ModalRoute.isCurrentOf(context);
    _look();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_look);
    _letGo();
    super.dispose();
  }
}
