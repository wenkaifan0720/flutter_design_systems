import 'package:flutter/widgets.dart';

import 'menu.dart';

/// A menu that is open from the start, below what it is for. Put it there with a
/// [Positioned.fromRect], not inside a [MacOs9ContextMenu]: a press in that wouldn't
/// close it.
class MacOs9OpenMenu extends StatefulWidget {
  /// Opens a menu of [entries].
  const MacOs9OpenMenu({
    super.key,
    required this.entries,
    required this.semanticLabel,
    required this.onClosed,
  });

  /// The rows, in order.
  final List<MacOs9MenuEntry> entries;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called once it is closed: take it away then.
  final VoidCallback onClosed;

  @override
  State<MacOs9OpenMenu> createState() => _MacOs9OpenMenuState();
}

class _MacOs9OpenMenuState extends State<MacOs9OpenMenu> {
  late VoidCallback _open;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open();
    });
  }

  @override
  Widget build(BuildContext context) => MacOs9Menu(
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
