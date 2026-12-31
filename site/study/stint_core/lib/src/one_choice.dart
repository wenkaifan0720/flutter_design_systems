import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawRovingFocusGroup, RawRovingFocusItem;

/// Makes buttons of which one is chosen, such as chips, work as radio buttons.
///
/// Tab reaches them once, and the arrow keys choose the next one. A screen
/// reader hears each as a radio button. The name of the choice belongs on a
/// [Semantics] around it, with the role of a radio group.
class StintOneChoice<T extends Object> extends StatefulWidget {
  /// The [options] as buttons, [value] being chosen.
  const StintOneChoice({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.button,
    required this.layout,
  });

  /// The chosen option.
  final T? value;

  /// The options, each with its label.
  final List<(T, String)> options;

  /// Called with the option that an arrow key goes to.
  final ValueChanged<T> onChanged;

  /// Builds the button of an option, which takes the focus node.
  final Widget Function(T option, String name, FocusNode focusNode) button;

  /// Lays out the buttons.
  final Widget Function(List<Widget> buttons) layout;

  @override
  State<StintOneChoice<T>> createState() => _StintOneChoiceState<T>();
}

class _StintOneChoiceState<T extends Object> extends State<StintOneChoice<T>> {
  final _nodes = <T, FocusNode>{};

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Widget _option(T option, String name) {
    final node = _nodes[option] ??= FocusNode();
    final chosen = option == widget.value;
    return RawRovingFocusItem(
      focusNode: node,
      selected: chosen,
      onMovedTo: () {
        if (!chosen) widget.onChanged(option);
      },
      child: MergeSemantics(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: chosen,
          child: widget.button(option, name, node),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RawRovingFocusGroup(
    child: widget.layout([
      for (final (option, name) in widget.options) _option(option, name),
    ]),
  );
}
