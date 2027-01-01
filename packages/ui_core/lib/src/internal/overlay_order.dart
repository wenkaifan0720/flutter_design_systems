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
// Works round `_SemanticsSortGroup.sortedWithinKnot` in Flutter's semantics.dart
// (3.47), and can go once that keeps the order of siblings with one centre.
class OverlayOrder extends StatefulWidget {
  /// Round [child].
  const OverlayOrder({super.key, required this.child});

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
      : widget.child;
}
