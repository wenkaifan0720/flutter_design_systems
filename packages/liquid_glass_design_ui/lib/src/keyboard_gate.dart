import 'package:flutter/widgets.dart';

/// Keeps the keyboard out of [child] while it isn't [open].
///
/// An [ExcludeFocus] does the same with a focus node of its own, which `Focus.of` then finds on [child] instead of the one it lies in. This one has
/// a node only while it is closed.
class KeyboardGate extends StatefulWidget {
  /// Lets the keyboard in while it is [open].
  const KeyboardGate({super.key, required this.open, required this.child});

  /// Whether what is on [child] can have the focus.
  final bool open;

  /// What the keyboard is kept out of.
  final Widget child;

  @override
  State<KeyboardGate> createState() => _KeyboardGateState();
}

class _KeyboardGateState extends State<KeyboardGate> {
  // The child keeps its state as the node comes round it and goes.
  final _child = GlobalKey();

  @override
  void didUpdateWidget(KeyboardGate old) {
    super.didUpdateWidget(old);
    if (!old.open || widget.open) return;
    // What has the keyboard may be leaving the tree in this same build, where nobody can ask what it lies in: so after the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.open) return;
      final focused = FocusManager.instance.primaryFocus;
      if (focused?.context case final at? when at.mounted && _holds(at)) {
        focused!.unfocus(
          disposition: UnfocusDisposition.previouslyFocusedChild,
        );
      }
    });
  }

  bool _holds(BuildContext context) {
    final inside = _child.currentContext;
    var held = context == inside;
    if (!held) {
      context.visitAncestorElements((above) => !(held = above == inside));
    }
    return held;
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _child, child: widget.child);
    return widget.open ? child : ExcludeFocus(child: child);
  }
}
