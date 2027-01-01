/// Finds out whether something is open over a page. Inside ui_core; not
/// exported.
library;

import 'package:flutter/widgets.dart';

/// Whether a route of an outer [Navigator] covers the page of [context], such
/// as a dialog of the app over a page in a tab. Call it after a frame; it
/// doesn't rebuild [context].
bool isCoveredOutside(BuildContext context) {
  var inner = Navigator.maybeOf(context);
  while (inner != null) {
    final outer = inner.context.findAncestorStateOfType<NavigatorState>();
    if (outer == null) return false;
    Route<dynamic>? front;
    // The first one asked about is the one in front; none is popped.
    outer.popUntil((route) {
      front = route;
      return true;
    });
    if (front case final route? when !_holds(route, inner.context, outer)) {
      return true;
    }
    inner = outer;
  }
  return false;
}

/// Whether the page of [context] is the one the user is on: no route covers it,
/// neither one of its own [Navigator] nor one of an outer one. Call it after a
/// frame; it doesn't rebuild [context].
bool isInFront(BuildContext context) {
  var at = context;
  var navigator = at.findAncestorStateOfType<NavigatorState>();
  while (navigator != null) {
    Route<dynamic>? front;
    navigator.popUntil((route) {
      front = route;
      return true;
    });
    if (front case final route? when !_holds(route, at, navigator)) {
      return false;
    }
    at = navigator.context;
    navigator = at.findAncestorStateOfType<NavigatorState>();
  }
  return true;
}

/// A popover or a menu that can hold the page under it out of reach until it
/// closes.
abstract interface class SurfaceOverPage {
  /// Each one in the tree, open or not.
  static final Set<SurfaceOverPage> all = {};

  /// Whether it is open and holds the page out of reach.
  bool get holdsPage;

  /// What opens it.
  BuildContext get context;

  /// Whether [context] is in what it shows.
  bool shows(BuildContext context);
}

/// Whether an open popover or menu holds the page of [context] out of reach.
/// Call it after a frame; it doesn't rebuild [context].
bool isUnderSurface(BuildContext context) => SurfaceOverPage.all.any(
  (surface) =>
      surface.holdsPage &&
      !surface.shows(context) &&
      // A dialog opened over it is over it.
      isInFront(surface.context),
);

// Whether [context], somewhere in [navigator], is on the page of [route].
bool _holds(
  Route<dynamic> route,
  BuildContext context,
  NavigatorState navigator,
) {
  final page = route is ModalRoute ? route.subtreeContext : null;
  if (page == null) return false;
  var found = false;
  context.visitAncestorElements((element) {
    found = identical(element, page);
    return !found && !identical(element, navigator.context);
  });
  return found;
}
