/// Why an overlay is asked to open or close, and the callback that may
/// refuse it: ui_core's popovers, menus, dialogs and sheets ask their
/// `onOpenChangeRequested` before a person's open or close goes through.
library;

import 'package:flutter/foundation.dart';

/// What asked an overlay to open or close.
///
/// An overlay asks only for what a person did. Its controller's own open and
/// close, `Navigator.pop`, a route pushed over its anchor, the page
/// scrolling under it, the window resizing and another menu of its group
/// opening close it without asking.
///
/// {@category Overlays & routes}
enum RawOpenChangeReason {
  /// The anchor: pressed, or its keys (Enter, Space, Down on a menu button);
  /// for a context menu, the right click, long press, Shift+F10 or Menu key
  /// that opens it.
  anchor,

  /// The pointer resting on the anchor, or leaving it and the surface; a
  /// keyboard's focus arriving or leaving (a hover card).
  hover,

  /// A press outside it: on a route's barrier, outside a popover, or in a
  /// context menu's region.
  outsidePress,

  /// Escape, or a screen reader's dismiss gesture on a sheet.
  escape,

  /// The system back: Android's back button or gesture, the browser's back,
  /// or a `Navigator.maybePop` from elsewhere.
  back,

  /// A menu row chosen: refused, the menu stays open and the row's command
  /// still runs (a row that checks an option, say).
  itemPress,

  /// The overlay's own close: `RawPopoverInfo.close`, or a route's details'
  /// `close` (a close button).
  close,

  /// A sheet dragged or flung away; refused, it springs back open.
  drag,
}

/// A request to open or close an overlay, as its `onOpenChangeRequested`
/// hears it.
///
/// {@category Overlays & routes}
@immutable
class RawOpenChangeRequest {
  /// A request to open ([open] true) or close it, for [reason].
  const RawOpenChangeRequest({required this.open, required this.reason});

  /// Whether it is asked to open; false: to close.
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

/// Asked before an overlay opens or closes at a person's hand: true lets it,
/// false refuses and leaves it as it is. Asked again for the next request; a
/// refused close leaves the focus where it is.
///
/// A form that asks before its unsaved words are lost refuses Escape, a
/// barrier tap and Back, and keeps its own close button:
/// `(request) => request.open || request.reason == RawOpenChangeReason.close || !unsaved`.
///
/// {@category Overlays & routes}
typedef RawOpenChangeRequestCallback = bool Function(
  RawOpenChangeRequest request,
);
