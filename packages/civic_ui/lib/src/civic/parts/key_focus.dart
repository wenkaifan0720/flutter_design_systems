import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

/// Builds with whether [node] holds the focus the keyboard gave it: the
/// focus shows (the yellow plate) only while the keyboard is in use, as a
/// pressable's does; a press that focuses a part shows none (ui_core's
/// [RawFocusShown]).
class CivicKeyFocus extends StatefulWidget {
  /// Follows [node].
  const CivicKeyFocus({super.key, required this.node, required this.builder});

  /// The node to follow.
  final FocusNode node;

  /// Builds with whether the focus shows.
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<CivicKeyFocus> createState() => _CivicKeyFocusState();
}

class _CivicKeyFocusState extends State<CivicKeyFocus> {
  bool _isShown = false;
  late final RawFocusShown _shown = RawFocusShown((on) {
    if (mounted && on != _isShown) setState(() => _isShown = on);
  });

  @override
  void initState() {
    super.initState();
    widget.node.addListener(_changed);
    _changed();
  }

  @override
  void didUpdateWidget(CivicKeyFocus old) {
    super.didUpdateWidget(old);
    if (old.node != widget.node) {
      old.node.removeListener(_changed);
      widget.node.addListener(_changed);
      _changed();
    }
  }

  @override
  void dispose() {
    widget.node.removeListener(_changed);
    _shown.dispose();
    super.dispose();
  }

  void _changed() => _shown.onFocusChange(widget.node.hasFocus);

  @override
  Widget build(BuildContext context) => widget.builder(context, _isShown);
}
