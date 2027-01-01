import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// The side of a widget on which something opens.
///
/// {@category Overlays}
typedef WeSide = RawPopoverSide;

/// A short text about a control, shown when the pointer stays on it, on a long
/// press or when it gets the keyboard's focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// WeTooltip(
///   message: 'Start a timer',
///   child: WeIconButton(
///     icon: const WeIcon(WeIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class WeTooltip extends StatelessWidget {
  /// A tooltip for [child].
  const WeTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.side = WeSide.below,
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The text.
  final String? message;

  /// Shown instead of [message], such as a text with a key.
  final Widget? richMessage;

  /// The side of [child] on which it opens. Without space there, it opens on
  /// the other side.
  final WeSide side;

  /// Its style, over [WeThemeData.tooltipStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  /// The widget that it explains.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: RawPopoverPlacement(
        side: side,
        align: RawPopoverAlign.center,
        // Clear of the line of focus round what it is about.
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 240,
        preferredExtent: side.isVertical ? 48 : 120,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: const Duration(milliseconds: 500),
        positionDelegate: position,
        ignorePointer: richMessage == null,
        tooltipBuilder: (context, animation) => RawTooltipContent(
          animation: animation,
          child: ExcludeSemantics(
            excluding: message != null,
            child: WeOverPage(builder: (context) => _build(context, animation)),
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: WeOpening(
        animation: animation,
        face: part.face(
          WeFace(fill: c.toast, radius: part.corners.control, lift: 1),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          child: DefaultTextStyle(
            style: part.text(
              part.type.secondary,
              part.ink(const Color(0xE6FFFFFF)),
            ),
            child: richMessage ?? Text(message!),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message, defaultValue: null))
      ..add(EnumProperty('side', side, defaultValue: WeSide.below))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
