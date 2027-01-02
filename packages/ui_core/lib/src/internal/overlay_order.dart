import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/widgets.dart';

/// Round what an overlay portal shows: in a browser it keeps its place behind
/// the page, and behind what was opened before it, in the tree of a screen
/// reader. Elsewhere it is [HeardWhenMoved].
// On the web the page and each open portal are siblings there, all as large as
// the window. Flutter orders siblings by where their centres are and has no
// answer for the same centre (`_SemanticsSortGroup.sortedWithinKnot` in
// semantics.dart, 3.47), so with a third one the page changes places with the
// second. The browser then takes the page out and puts it back, and the text
// field in it loses the keyboard.
class OverlayOrder extends StatefulWidget {
  /// Round [child].
  const OverlayOrder({super.key, this.hangs = true, required this.child});

  /// [HeardWhenMoved.hangs].
  final bool hangs;

  /// What the portal shows.
  final Widget child;

  @override
  State<OverlayOrder> createState() => _OverlayOrderState();
}

class _OverlayOrderState extends State<OverlayOrder> {
  // A route has 0 for its page and 1 for its barrier.
  static double _last = 1;

  final OrdinalSortKey _key = OrdinalSortKey(++_last);

  @override
  Widget build(BuildContext context) => kIsWeb
      ? Semantics(
          // The portal's own, so that the key is its node's: Flutter joins two
          // nodes only when both have the same.
          traversalChildIdentifier: context
              .findAncestorStateOfType<State<OverlayPortal>>(),
          sortKey: _key,
          child: widget.child,
        )
      : HeardWhenMoved(hangs: widget.hangs, child: widget.child);
}

/// Round what an overlay portal shows: on a Mac and on Windows a screen reader
/// still finds the page after the open portal has moved to another place in it,
/// by a [GlobalKey].
class HeardWhenMoved extends StatefulWidget {
  /// Round [child].
  const HeardWhenMoved({super.key, this.hangs = true, required this.child});

  /// Whether the semantics of [child] hang from the place of the portal in the
  /// page, as Flutter has it, and not from a node that stays.
  final bool hangs;

  /// What the portal shows.
  final Widget child;

  @override
  State<HeardWhenMoved> createState() => _HeardWhenMovedState();
}

class _HeardWhenMovedState extends State<HeardWhenMoved> {
  // Left out for one frame, and sent again whole with the next. Flutter sends
  // the semantics that have moved again, but not those of a portal, which only
  // hang from them; the engine doesn't take that. The portal has a node of its
  // own, also where nothing in it is for a reader, as in a slider's bubble: what
  // changes there is that it is hidden.
  bool _moved = false;

  @override
  void activate() {
    super.activate();
    if (!widget.hangs || !losesWhatMoves) return;
    _moved = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(() => _moved = false);
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    hidden: _moved ? true : null,
    child: ExcludeSemantics(excluding: _moved, child: widget.child),
  );
}

/// Whether Flutter's engine gives up an update of the semantics in which a node
/// has come under another one and isn't sent again itself: the page is gone for a
/// screen reader from then on, which only hears what opens next
/// (common/accessibility_bridge.cc, "will not be in the tree and is not the new
/// root").
// From Flutter 3.50.3 on such a node is sent again (flutter/flutter#193372): once
// that is the lowest we support, this, HeardWhenMoved and RawPopover's _keeps go.
bool get losesWhatMoves =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.windows => true,
      _ => false,
    };
