/// Marks focus that ui_core gives back, such as when a popover closes, so that
/// a field doesn't open its list again, and focus that it puts on the first
/// control of what opens. Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Moves the focus where nobody went with it.
abstract final class RawQuietFocus {
  static FocusNode? _node;

  /// Focuses [node] and marks it as given back.
  static void restore(FocusNode node) {
    _node = node;
    node.requestFocus();
    // The focus moves in a microtask the request queued; the note lasts
    // until it has.
    scheduleMicrotask(() {
      if (identical(_node, node)) _node = null;
    });
  }

  /// Whether the focus is being given back.
  static bool get isRestoring {
    final node = _node;
    final primary = FocusManager.instance.primaryFocus;
    return node != null &&
        primary != null &&
        (identical(primary, node) || primary.ancestors.contains(node));
  }

  static FocusNode? _opened;

  /// Runs [move], with which a popover or a sheet that has just opened puts the
  /// focus on a control inside [surface], and marks that focus as its doing: a
  /// tooltip there stays down.
  static void open(FocusNode surface, VoidCallback move) {
    _opened = surface;
    move();
    // As above.
    scheduleMicrotask(() {
      if (identical(_opened, surface)) _opened = null;
    });
  }

  /// Whether what opened is putting the focus on a control of its own.
  static bool get isOpening =>
      _opened != null &&
      (FocusManager.instance.primaryFocus?.ancestors.contains(_opened) ??
          false);
}
