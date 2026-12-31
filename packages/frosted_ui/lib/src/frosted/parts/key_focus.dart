import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import '../components/pressable/pressable.dart';

/// Gives a control the keyboard focus and its [keys], as a slider or a stepper,
/// and shows the focus with a [FrostedFocusRing] after a key, but not after a
/// press. For Frosted's own components.
class FrostedKeyFocus extends StatefulWidget {
  /// Gives [child] the focus and its [keys].
  const FrostedKeyFocus({
    required this.enabled,
    required this.keys,
    required this.radius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    this.ringInside = false,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Whether it can have the focus.
  final bool enabled;

  /// What each key does.
  final Map<LogicalKeyboardKey, VoidCallback> keys;

  /// The corner radius of the focus ring.
  final double radius;

  /// The distance of the focus ring from the edges of [child].
  final EdgeInsets ringInsets;

  /// Whether only what is behind the control becomes clearer, as for a tab of
  /// the navigation bar.
  final bool ringInside;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// The control.
  final Widget child;

  @override
  State<FrostedKeyFocus> createState() => _FrostedKeyFocusState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(
        DiagnosticsProperty<Map<LogicalKeyboardKey, VoidCallback>>(
          'keys',
          keys,
        ),
      )
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<EdgeInsets>('ringInsets', ringInsets))
      ..add(DiagnosticsProperty<bool>('ringInside', ringInside))
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(DiagnosticsProperty<bool>('autofocus', autofocus));
  }
}

class _FrostedKeyFocusState extends State<FrostedKeyFocus> {
  static final _presses = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  bool _hovered = false;
  late final RawFocusShown _focus;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = widget.ringInsets;
    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // The control announces itself; focus adds no node of its own.
      includeSemantics: false,
      canRequestFocus: widget.enabled,
      skipTraversal: !widget.enabled,
      onFocusChange: _focus.onFocusChange,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
          return KeyEventResult.ignored;
        }
        final action = widget.keys[event.logicalKey];
        if (!widget.enabled || action == null) return KeyEventResult.ignored;
        // Held down, Enter and Space press once. An arrow goes on.
        if (event is KeyDownEvent || !_presses.contains(event.logicalKey)) {
          action();
        }
        return KeyEventResult.handled;
      },
      // The frost clears while the keyboard holds it, a little under a
      // resting pointer, easing in and out.
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: FrostedFocusRing(
          shown: _focus.value,
          hovered: _hovered && widget.enabled,
          radius: widget.radius,
          insets: at,
          inside: widget.ringInside,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Tells a control whether the [FrostedKeyFocus] in it has the focus, so that a
/// screen reader can be told too. For Frosted's own components.
class FrostedFocusHeard extends StatefulWidget {
  /// Tells [builder] about the focus.
  const FrostedFocusHeard({required this.builder, super.key});

  /// Builds the control, with whether it has the focus.
  final Widget Function(BuildContext context, bool focused) builder;

  @override
  State<FrostedFocusHeard> createState() => _FrostedFocusHeardState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<
        Widget Function(BuildContext context, bool focused)
      >.has('builder', builder),
    );
  }
}

class _FrostedFocusHeardState extends State<FrostedFocusHeard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    // Hears the focus under it and takes none.
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (on) {
      if (on != _focused) setState(() => _focused = on);
    },
    child: Builder(builder: (context) => widget.builder(context, _focused)),
  );
}
