import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'balloon.dart';
import 'common.dart';

/// A balloon with a short text about a control. It points at the control while the
/// mouse rests on it, on a long press and when the control gets the keyboard's
/// focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// MacOs9Tooltip(
///   message: 'Stops the timer and keeps the time.',
///   child: MacOs9Button(onPressed: stop, child: const Text('Stop')),
/// )
/// ```
///
/// {@category Status}
class MacOs9Tooltip extends StatefulWidget {
  /// A balloon for [child].
  const MacOs9Tooltip({
    super.key,
    required this.message,
    this.style,
    required this.child,
  });

  /// The text, which a screen reader says too.
  final String message;

  /// Its style, over [MacOs9ThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

  /// The control.
  final Widget child;

  @override
  State<MacOs9Tooltip> createState() => _MacOs9TooltipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9TooltipState extends State<MacOs9Tooltip> {
  static const int _width = 175;

  MacOs9BalloonSide _side = const MacOs9BalloonSide();

  // [told] hears where the balloon is, which stays while the mouse is on it.
  Offset _place(TooltipPositionContext at, TooltipPositionDelegate told) {
    final place = _side.place(
      context,
      Rect.fromCenter(
        center: at.target,
        width: at.targetSize.width,
        height: at.targetSize.height,
      ),
      at.tooltipSize,
      at.overlaySize,
    );
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    told(
      TooltipPositionContext(
        target: place + Offset(isRtl ? at.tooltipSize.width : 0, 0),
        targetSize: Size.zero,
        tooltipSize: at.tooltipSize,
        verticalOffset: 0,
        overlaySize: at.overlaySize,
      ),
    );
    return place;
  }

  void _choose() {
    final target = context.findRenderObject();
    final overlay = Overlay.of(context).context.findRenderObject();
    if (target is! RenderBox || overlay is! RenderBox) return;
    _side = MacOs9BalloonSide.of(
      context,
      target.localToGlobal(Offset.zero, ancestor: overlay) & target.size,
      overlay.size,
      width: _width + 2 * MacOs9Balloon.edge + 12,
    );
  }

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        gap: 0,
        margin: 0,
        flip: false,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      builder: (context, told) => RawTooltip(
        semanticsTooltip: widget.message,
        hoverDelay: const Duration(milliseconds: 600),
        animationStyle: AnimationStyle.noAnimation,
        positionDelegate: (at) => _place(at, told),
        ignorePointer: true,
        tooltipBuilder: (context, _) {
          _choose();
          return ExcludeSemantics(child: Builder(builder: _build));
        },
        child: RawTooltipFocusTrigger(child: widget.child),
      ),
    ),
  );

  Widget _build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final layers = [widget.style, theme.tooltipStyle];
    final look = MacOs9StyleOf(layers, const {});
    final words = look.text(theme.textTheme.caption);
    return MacOs9Balloon(
      side: _side,
      width: _width * macOs9TimesOf(context, words),
      layers: layers,
      child: macOs9Label(
        Text(widget.message),
        style: words,
        color: look.foregroundColor ?? theme.colors.text,
        maxLines: null,
      ),
    );
  }
}
