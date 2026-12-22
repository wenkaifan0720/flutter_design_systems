import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Gives the keyboard back once more where a surface over the page has gone, on the web with a screen reader's tree on.
///
/// There the browser's focus goes where that tree says, and moves only where Flutter's focus changes. When a surface over the page goes (a
/// menu, a sheet), the page's part of the tree is laid out anew a frame or two later: the keyboard given back before then is Flutter's, but
/// the browser drops it to the page's body, Flutter's goes with it, and the next Tab starts again from the top. Some frames after nothing
/// is [busy], this gives the keyboard to [node] once more, or, without one, to what had it a frame after the call, if it still has it or
/// nothing else has taken it. Elsewhere it does nothing.
void settleFocus({
  FocusNode? node,
  bool Function()? busy,
  required bool Function() alive,
}) {
  if (!kIsWeb || !SemanticsBinding.instance.semanticsEnabled) return;
  _next(
    () => _settle(
      node ?? FocusManager.instance.primaryFocus,
      node != null,
      busy ?? () => false,
      alive,
      0,
    ),
  );
}

void _next(VoidCallback step) => SchedulerBinding.instance
  ..addPostFrameCallback((_) => step())
  ..ensureVisualUpdate();

void _settle(
  FocusNode? node,
  bool given,
  bool Function() busy,
  bool Function() alive,
  int still,
) {
  if (!alive() ||
      node == null ||
      node is FocusScopeNode ||
      node.context == null) {
    return;
  }
  if (busy() || still < 6) {
    return _next(
      () => _settle(node, given, busy, alive, busy() ? 0 : still + 1),
    );
  }
  if (!node.hasPrimaryFocus) {
    // Dropped by the browser's focus as it left for the page's body, and taken by nothing else: back to it.
    final primary = FocusManager.instance.primaryFocus;
    if (!node.hasFocus &&
        (given || primary == null || primary is FocusScopeNode)) {
      node.requestFocus();
    }
    return;
  }
  // Given back already: the keyboard leaves it for a frame and comes back, so that the browser's focus follows.
  node.unfocus(disposition: UnfocusDisposition.scope);
  _next(() {
    if (alive() && node.context != null && !node.hasFocus) node.requestFocus();
  });
}
