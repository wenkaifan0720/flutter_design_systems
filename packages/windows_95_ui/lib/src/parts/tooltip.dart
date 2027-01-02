import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'unroll.dart';

/// A short text about a control, shown below the pointer when it rests on the
/// control, on a long press or when the control gets the keyboard's focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// Win95Tooltip(
///   message: 'Bold',
///   child: Win95ToolButton(icon: const BoldSign(), onPressed: bold),
/// )
/// ```
///
/// {@category Status}
class Win95Tooltip extends StatefulWidget {
  /// A tooltip for [child].
  const Win95Tooltip({
    super.key,
    required this.message,
    this.style,
    required this.child,
  });

  /// The text, which a screen reader says too.
  final String message;

  /// Its style, over [Win95ThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  /// The control.
  final Widget child;

  @override
  State<Win95Tooltip> createState() => _Win95TooltipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95TooltipState extends State<Win95Tooltip> {
  // The mouse on the control, and where it was when the tooltip opened.
  Offset? _pointer, _opened;

  void _moved(PointerEvent event) => _pointer = event.position;

  void _left(PointerExitEvent event) => _pointer = _opened = null;

  Offset _place(TooltipPositionContext at) {
    final grid = Win95Grid.of(context);
    final pointer = _opened ??= _pointer;
    final Offset corner;
    var above = at.target.dy - at.targetSize.height / 2 - grid.size(2);
    if (pointer == null) {
      corner =
          at.target +
          Offset(
            -at.targetSize.width / 2,
            at.targetSize.height / 2 + grid.size(2),
          );
    } else {
      // Below the arrow of the pointer.
      final overlay =
          Overlay.of(context).context.findRenderObject()! as RenderBox;
      final tip = overlay.globalToLocal(pointer);
      corner = tip + Offset(0, grid.size(21));
      above = tip.dy - grid.size(2);
    }
    final Size(:width, :height) = at.overlaySize;
    // At the edge of the screen on a desktop, and a little beside it on a phone.
    final edge = Win95Theme.isTouched(context) ? grid.size(8) : 0.0;
    final low = corner.dy + at.tooltipSize.height > height - edge;
    return Offset(
      math.max(edge, math.min(corner.dx, width - edge - at.tooltipSize.width)),
      math.max(edge, low ? above - at.tooltipSize.height : corner.dy),
    );
  }

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: MouseRegion(
      opaque: false,
      onEnter: _moved,
      onHover: _moved,
      onExit: _left,
      child: RawTooltip(
        semanticsTooltip: widget.message,
        hoverDelay: const Duration(milliseconds: 600),
        dismissDelay: Duration.zero,
        animationStyle: AnimationStyle(
          duration: win95Slides(context)
              ? const Duration(milliseconds: 130)
              : Duration.zero,
          curve: Curves.linear,
          reverseDuration: Duration.zero,
        ),
        positionDelegate: _place,
        ignorePointer: true,
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          child: Win95Unroll(
            animation: animation,
            child: Builder(builder: _build),
          ),
        ),
        child: RawTooltipFocusTrigger(child: widget.child),
      ),
    ),
  );

  Widget _build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([widget.style, theme.tooltipStyle], const {});
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.tooltip,
        )
        ..outline(0, 0, canvas.width, canvas.height, c.onTooltip),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Win95Grid.of(context).size(300)),
        child: win95Padding(
          context,
          win95Label(
            context,
            Text(widget.message),
            style: look.text(theme.textTheme.body),
            color: look.foregroundColor ?? c.onTooltip,
            maxLines: null,
          ),
          start: 4,
          top: 2,
          end: 4,
          bottom: 2,
        ),
      ),
    );
  }
}
