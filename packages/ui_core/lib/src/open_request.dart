/// Why an overlay is asked to open or close, and the callback that can refuse.
library;

import 'package:flutter/foundation.dart';

/// What asked an overlay to open or close.
///
/// An overlay asks only when the user opens or closes it. It doesn't ask when
/// its controller or `Navigator.pop` closes it, when another page covers it, or
/// when the page scrolls or the window changes size.
///
/// {@category Overlays & routes}
enum RawOpenChangeReason {
  /// The control it belongs to was pressed. For a context menu: the right
  /// click, long press or key that opens it.
  anchor,

  /// The pointer came to rest on its anchor or left it. For a hover card, also
  /// the keyboard focus.
  hover,

  /// A press outside it, or Tab out of a menu.
  outsidePress,

  /// Escape, or a screen reader's dismiss gesture on a sheet.
  escape,

  /// Android's back button or gesture, the browser's back, or a
  /// `Navigator.maybePop`.
  back,

  /// A menu item was chosen. If you refuse, the menu stays open and the item's
  /// action still runs.
  itemPress,

  /// Its own close button: `RawPopoverInfo.close` or the `close` of a route's
  /// details.
  close,

  /// A sheet was dragged or flung away. If you refuse, it springs back open.
  drag,
}

/// A request to open or close an overlay, given to its `onOpenChangeRequested`.
///
/// {@category Overlays & routes}
@immutable
class RawOpenChangeRequest {
  /// A request to open ([open] true) or close, for [reason].
  const RawOpenChangeRequest({required this.open, required this.reason});

  /// True for opening, false for closing.
  final bool open;

  /// What asked.
  final RawOpenChangeReason reason;

  @override
  bool operator ==(Object other) =>
      other is RawOpenChangeRequest &&
      other.open == open &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(open, reason);

  @override
  String toString() =>
      'RawOpenChangeRequest(${open ? 'open' : 'close'}, ${reason.name})';
}

/// Asked before the user opens or closes an overlay; return false to refuse.
///
/// A form with unsaved changes can refuse all but its own close button:
/// `(request) => request.open || request.reason == RawOpenChangeReason.close ||
/// !unsaved`.
///
/// {@category Overlays & routes}
typedef RawOpenChangeRequestCallback = bool Function(
  RawOpenChangeRequest request,
);
