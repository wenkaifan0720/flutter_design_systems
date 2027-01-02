// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrows.dart';
import 'common.dart';
import 'date_parts.dart';
import 'field.dart';
import 'text_field.dart';

/// A field for a date or a time, such as its hour and its minute, with the two
/// little arrows that change the one that has the focus.
class MacOs9PartsField extends StatefulWidget {
  const MacOs9PartsField({
    super.key,
    required this.labelText,
    required this.helperText,
    required this.errorText,
    required this.onStep,
    required this.style,
    this.below,
    required this.builder,
  });

  final String? labelText, helperText, errorText;

  /// Changes [part] by one, up or down. Null switches the field off.
  final void Function(RawDateSegmentType part, int by)? onStep;

  final MacOs9Style? style;

  /// What the field says by itself about its value, close below it.
  final Widget? below;

  /// Builds what is in [frame].
  final Widget Function(
    BuildContext context,
    MacOs9DateParts parts,
    RawDateFieldFrameBuilder frame,
  )
  builder;

  @override
  State<MacOs9PartsField> createState() => _MacOs9PartsFieldState();
}

class _MacOs9PartsFieldState extends State<MacOs9PartsField> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'MacOs9PartsField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  RawDateSegmentType? _part;

  // The parts in the order of the user's language.
  final List<RawDateSegmentType> _order = [];

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  void _step(int by) {
    if (!_parts.hasFocus && !MacOs9Theme.isTouched(context)) {
      _parts.traversalDescendants.firstOrNull?.requestFocus();
      _part = _order.firstOrNull;
    }
    final day = _order.contains(RawDateSegmentType.day)
        ? RawDateSegmentType.day
        : _order.firstOrNull;
    if (_part ?? day case final part?) widget.onStep?.call(part, by);
  }

  @override
  Widget build(BuildContext context) {
    _order.clear();
    final theme = MacOs9Theme.of(context);
    final enabled = widget.onStep != null;
    final touched = MacOs9Theme.isTouched(context);
    final parts = MacOs9DateParts(
      [widget.style, theme.textFieldStyle],
      enabled: enabled,
      onPart: (part) {
        if (part.states.contains(WidgetState.focused)) _part = part.type;
        if (!_order.contains(part.type)) _order.add(part.type);
      },
    );
    return MacOs9Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _parts,
      child: ListenableBuilder(
        listenable: _parts,
        builder: (context, _) {
          final lit = touched || _parts.hasFocus;
          final arrows = MacOs9Arrows(
            field: Focus(
              focusNode: _parts,
              includeSemantics: false,
              child: widget.builder(
                context,
                parts,
                (context, _, child) => parts.frame(
                  context,
                  child,
                  focused: _parts.hasFocus,
                  isError: widget.errorText != null,
                  height: MacOs9FieldWithArrows.height,
                ),
              ),
            ),
            focusNode: _parts,
            decrement: _Arrow(
              isUp: false,
              isLit: lit,
              onStep: enabled ? () => _step(-1) : null,
            ),
            increment: _Arrow(
              isUp: true,
              isLit: lit,
              onStep: enabled ? () => _step(1) : null,
            ),
          );
          final below = widget.below;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              arrows,
              if (below != null) macOs9Padding(context, below, top: 3),
            ],
          );
        },
      ),
    );
  }
}

// One of the little arrows, which goes on while it is held. A screen reader
// changes the parts of the field instead.
class _Arrow extends StatefulWidget {
  const _Arrow({required this.isUp, required this.isLit, required this.onStep});

  final bool isUp, isLit;
  final VoidCallback? onStep;

  @override
  State<_Arrow> createState() => _ArrowState();
}

class _ArrowState extends State<_Arrow> {
  Timer? _timer;
  bool _isHeld = false;

  void _down(PointerDownEvent event) {
    if (widget.onStep == null) return;
    setState(() => _isHeld = true);
    widget.onStep!();
    _timer = Timer(const Duration(milliseconds: 250), () {
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        widget.onStep?.call();
      });
    });
  }

  void _up(PointerEvent event) {
    _timer?.cancel();
    if (_isHeld) setState(() => _isHeld = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: MacOs9ArrowFace(
        isUp: widget.isUp,
        states: {
          if (widget.onStep == null || !widget.isLit) WidgetState.disabled,
          if (_isHeld) WidgetState.pressed,
        },
      ),
    ),
  );
}
