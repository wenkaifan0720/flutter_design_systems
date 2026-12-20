import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import '../components/pressable/pressable.dart';

/// Keyboard reach for an adjustable control (the switch, the sliders, the
/// stepper, the segmented strip): it takes focus, answers [keys], and clears
/// its frost ([FrostedFocusRing]) while it holds the focus and the focus shows:
/// after a key, not after a press of a pointer ([RawFocusShown]).
/// Plumbing of the controls; pages never place one.
class FrostedKeyFocus extends StatefulWidget {
  /// Creates a [FrostedKeyFocus].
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

  /// Whether the control takes focus and keys at all.
  final bool enabled;

  /// What each key does.
  final Map<LogicalKeyboardKey, VoidCallback> keys;

  /// The cleared object's corner radius.
  final double radius;

  /// How far inside [child]'s box the cleared object stands.
  final EdgeInsets ringInsets;

  /// Whether only what is behind the object clears, not the surfaces it holds
  /// (a nav bar's tab).
  final bool ringInside;

  /// The caller's focus node; null keeps one of the widget's own.
  final FocusNode? focusNode;

  /// Whether the control takes focus when first shown.
  final bool autofocus;

  /// The part.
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
        action();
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

/// Whether the [FrostedKeyFocus] under it holds the focus, for the control's
/// node above it to say (`Semantics(focused: ...)`). A node that excludes
/// what it holds hears nothing of the focus inside it otherwise, and a screen
/// reader then hears nothing as Tab arrives. Plumbing of the controls; pages
/// never place one.
class FrostedFocusHeard extends StatefulWidget {
  /// Creates a [FrostedFocusHeard].
  const FrostedFocusHeard({required this.builder, super.key});

  /// The control, told whether the focus is in it.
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
