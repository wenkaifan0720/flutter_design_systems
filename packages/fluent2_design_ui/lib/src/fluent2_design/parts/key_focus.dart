import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import '../components/pressable/pressable.dart' show Fluent2FocusRing;

/// Keyboard reach for a control: it takes focus, answers [keys], and draws
/// Fluent's focus indicator while the keyboard, not a pointer, holds focus:
/// a 2 stroke of `strokeFocus2` on the control's own edge and a 1 stroke of
/// `strokeFocus1` inside it. Plumbing of the components; pages never place
/// one.
class Fluent2KeyFocus extends StatefulWidget {
  /// Gives [child] keyboard focus, [keys] and Fluent's focus indicator.
  const Fluent2KeyFocus({
    required this.enabled,
    required this.keys,
    required this.radius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    this.focusNode,
    this.autofocus = false,
    this.onFocus,
    super.key,
  });

  /// Whether the control takes focus and keys at all.
  final bool enabled;

  /// What each key does.
  final Map<LogicalKeyboardKey, VoidCallback> keys;

  /// The ringed object's corner radius.
  final double radius;

  /// How far inside [child]'s box the ringed object stands.
  final EdgeInsets ringInsets;

  /// The caller's focus node; null keeps one of the widget's own.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first builds.
  final bool autofocus;

  /// Told when the keyboard's focus arrives (true) or leaves (false).
  final ValueChanged<bool>? onFocus;

  /// The control's surface.
  final Widget child;

  @override
  State<Fluent2KeyFocus> createState() => _Fluent2KeyFocusState();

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
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(DiagnosticsProperty<bool>('autofocus', autofocus))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onFocus', onFocus));
  }
}

class _Fluent2KeyFocusState extends State<Fluent2KeyFocus> {
  bool _ring = false;
  late final RawFocusShown _shown;

  @override
  void initState() {
    super.initState();
    // Made with the control, not at its first focus: ui_core gives the web
    // page its cursors when a part that shows focus through it is built, and
    // a slider alone on a page showed the arrow until something took focus.
    _shown = RawFocusShown((on) {
      if (mounted && on != _ring) setState(() => _ring = on);
    });
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = widget.ringInsets;
    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // Focus says in the control's own node that it takes the focus and
      // whether it holds it, and takes it when a screen reader or the
      // browser's Tab gives it to that node: on the web the browser's focus
      // lands on the node, and without this the slider was two Tab stops,
      // one of them with no focus indicator.
      canRequestFocus: widget.enabled,
      skipTraversal: !widget.enabled,
      onFocusChange: (focused) {
        _shown.onFocusChange(focused);
        widget.onFocus?.call(_shown.value);
      },
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
          return KeyEventResult.ignored;
        }
        final action = widget.keys[event.logicalKey];
        if (!widget.enabled || action == null) return KeyEventResult.ignored;
        action();
        return KeyEventResult.handled;
      },
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_ring)
            Positioned(
              left: at.left,
              top: at.top,
              right: at.right,
              bottom: at.bottom,
              child: IgnorePointer(
                child: Fluent2FocusRing(radius: widget.radius),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fluent's focus indicator round [child] while [focused] and the keyboard,
/// not a pointer, holds focus: for a control whose focus ui_core keeps (a
/// rating, a number field, a wheel, a chart), which reports it in its
/// states. Plumbing of the components.
class Fluent2KeyRing extends StatefulWidget {
  /// Rings [child] while [focused] by the keyboard.
  const Fluent2KeyRing({
    required this.focused,
    required this.radius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    super.key,
  });

  /// Whether the control holds focus.
  final bool focused;

  /// The ringed object's corner radius.
  final double radius;

  /// How far inside [child]'s box the ringed object stands.
  final EdgeInsets ringInsets;

  /// The control's surface.
  final Widget child;

  @override
  State<Fluent2KeyRing> createState() => _Fluent2KeyRingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('focused', focused))
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<EdgeInsets>('ringInsets', ringInsets));
  }
}

class _Fluent2KeyRingState extends State<Fluent2KeyRing> {
  bool _ring = false;
  late final RawFocusShown _shown = RawFocusShown((on) {
    if (mounted && on != _ring) setState(() => _ring = on);
  });

  @override
  void initState() {
    super.initState();
    _shown.onFocusChange(widget.focused);
    _ring = _shown.value;
  }

  @override
  void didUpdateWidget(Fluent2KeyRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focused != oldWidget.focused) {
      _shown.onFocusChange(widget.focused);
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final at = widget.ringInsets;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (_ring)
          Positioned(
            left: at.left,
            top: at.top,
            right: at.right,
            bottom: at.bottom,
            child: IgnorePointer(
              child: Fluent2FocusRing(radius: widget.radius),
            ),
          ),
      ],
    );
  }
}
