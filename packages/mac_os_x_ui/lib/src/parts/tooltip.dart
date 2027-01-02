import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu_surface.dart';

/// A short yellow note about a control, shown below the pointer when it rests on
/// the control, on a long press or when the control gets the keyboard's focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// MacOsXTooltip(
///   message: 'Delete the selected notes',
///   child: MacOsXIconButton(
///     semanticLabel: 'Delete',
///     onPressed: delete,
///     child: const MacOsXIcon(MacOsXIcons.remove),
///   ),
/// )
/// ```
///
/// {@category Status}
class MacOsXTooltip extends StatefulWidget {
  /// A note on [child].
  const MacOsXTooltip({
    super.key,
    required this.message,
    this.style,
    required this.child,
  });

  /// The text, which a screen reader says too.
  final String message;

  /// Its style, over [MacOsXThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOsXStyle? style;

  /// The control.
  final Widget child;

  @override
  State<MacOsXTooltip> createState() => _MacOsXTooltipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _MacOsXTooltipState extends State<MacOsXTooltip> {
  // The mouse on the control, and where it was when the note appeared.
  Offset? _pointer, _opened;

  void _moved(PointerEvent event) => _pointer = event.position;

  void _left(PointerExitEvent event) => _pointer = _opened = null;

  Offset _place(TooltipPositionContext at) {
    final pointer = _opened ??= _pointer;
    final Offset corner;
    var above = at.target.dy - at.targetSize.height / 2 - 4;
    if (pointer == null) {
      corner =
          at.target +
          Offset(-at.tooltipSize.width / 2, at.targetSize.height / 2 + 4);
    } else {
      // Below the arrow of the pointer.
      final overlay =
          Overlay.of(context).context.findRenderObject()! as RenderBox;
      final tip = overlay.globalToLocal(pointer);
      corner = tip + const Offset(0, 18);
      above = tip.dy - 4;
    }
    final Size(:width, :height) = at.overlaySize;
    final low = corner.dy + at.tooltipSize.height > height;
    return Offset(
      math.max(0, math.min(corner.dx, width - at.tooltipSize.width)),
      math.max(0, low ? above - at.tooltipSize.height : corner.dy),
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
        hoverDelay: const Duration(milliseconds: 1500),
        // Long enough for the mouse to go onto the note.
        dismissDelay: const Duration(milliseconds: 100),
        // At once, and away in half a second.
        animationStyle: RawMotionPolicy.of(context).reduceMotion
            ? AnimationStyle.noAnimation
            : const AnimationStyle(
                duration: Duration.zero,
                reverseDuration: Duration(milliseconds: 460),
                curve: Curves.linear,
              ),
        positionDelegate: _place,
        tooltipBuilder: (context, shown) => ExcludeSemantics(
          child: FadeTransition(
            opacity: shown,
            child: Builder(builder: _build),
          ),
        ),
        child: RawTooltipFocusTrigger(child: widget.child),
      ),
    ),
  );

  Widget _build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style, theme.tooltipStyle], const {});
    final words = theme.textTheme.caption.merge(look.textStyle);
    return MacOsXPaint(
      painter: (canvas) {
        final width = canvas.size.width, height = canvas.size.height;
        canvas
          ..shadow(0, 0, width, height, MacOsXMenuSurface.shadow)
          ..rect(0, 0, width, height, look.backgroundColor ?? c.tooltip);
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 260 * macOsXLineOf(context, words) / 13,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 2, 2, 3),
          child: macOsXLabel(
            Text(widget.message),
            style: words,
            color: look.foregroundColor ?? c.onTooltip,
            maxLines: null,
          ),
        ),
      ),
    );
  }
}
