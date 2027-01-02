import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/widgets.dart';

/// Round what an overlay portal shows: in a browser it keeps its place behind
/// the page, and behind what was opened before it, in the tree of a screen
/// reader.
///
/// On the web the page and each open portal are siblings there, all as large as
/// the window. Flutter orders siblings by where their centres are and has no
/// answer for the same centre, so with a third one the page changes places with
/// the second. The browser then takes the page out and puts it back, and the
/// text field in it loses the keyboard.
///
/// On a Mac and on Windows a screen reader still finds the page after an open
/// portal has moved to another place in it, by a [GlobalKey]. Flutter sends the
/// semantics that have moved again, but not those of a portal, which only hang
/// from them, and the engine there doesn't take that.
// Works round `_SemanticsSortGroup.sortedWithinKnot` in Flutter's semantics.dart
// (3.47), and can go once that keeps the order of siblings with one centre.
class OverlayOrder extends StatefulWidget {
  /// Round [child].
  const OverlayOrder({super.key, this.hangs = true, required this.child});

  /// Whether the semantics of [child] hang from the place of the portal in the
  /// page, as Flutter has it, and not from a node that stays.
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

  // Moved: left out for one frame, and sent again whole with the next.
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
  Widget build(BuildContext context) => kIsWeb
      ? Semantics(
          // The portal's own, so that the key is its node's: Flutter joins two
          // nodes only when both have the same.
          traversalChildIdentifier: context
              .findAncestorStateOfType<State<OverlayPortal>>(),
          sortKey: _key,
          child: widget.child,
        )
      : ExcludeSemantics(excluding: _moved, child: widget.child);
}

/// Whether Flutter's engine gives up an update of the semantics in which a node
/// has come under another one and isn't sent again itself: the page is gone for a
/// screen reader from then on, which only hears what opens next
/// (common/accessibility_bridge.cc, "will not be in the tree and is not the new
/// root").
bool get losesWhatMoves =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.windows => true,
      _ => false,
    };
