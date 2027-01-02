import 'package:flutter/widgets.dart';

import 'menu.dart';

/// A menu that is open from the start, below what it is for. Put it there with a
/// [Positioned.fromRect], not inside a [Win95ContextMenu]: a press in that wouldn't
/// close it.
class Win95OpenMenu extends StatefulWidget {
  /// Opens a menu of [entries].
  const Win95OpenMenu({
    super.key,
    required this.entries,
    required this.semanticLabel,
    required this.onClosed,
  });

  /// The rows, in order.
  final List<Win95MenuEntry> entries;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called once it is closed: take it away then.
  final VoidCallback onClosed;

  @override
  State<Win95OpenMenu> createState() => _Win95OpenMenuState();
}

class _Win95OpenMenuState extends State<Win95OpenMenu> {
  late VoidCallback _open;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open();
    });
  }

  @override
  Widget build(BuildContext context) => Win95Menu(
    entries: widget.entries,
    semanticLabel: widget.semanticLabel,
    onOpenChanged: (isOpen) {
      // The focus goes back first.
      if (!isOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) => widget.onClosed());
      }
    },
    builder: (context, anchor) {
      _open = anchor.open;
      return const IgnorePointer(child: SizedBox.expand());
    },
  );
}
