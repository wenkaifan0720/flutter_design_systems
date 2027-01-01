import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// A short text about a control. It is shown while the pointer is on the
/// control or the keyboard focus is, and after a long press.
///
/// ```dart
/// AntTooltip(
///   message: 'Change the words',
///   child: AntButton.icon(
///     onPressed: edit,
///     icon: const AntIcon(AntIcons.editOutlined),
///     semanticLabel: 'Edit',
///   ),
/// )
/// ```
///
/// {@category Overlays}
class AntTooltip extends StatelessWidget {
  /// A tooltip for [child].
  const AntTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.placement = AntPlacement.top,
    this.hue,
    this.wait = const Duration(milliseconds: 100),
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The text, which a screen reader says too.
  final String? message;

  /// Shown instead of [message].
  final Widget? richMessage;

  /// The side of the control where it opens, or the other side without space
  /// there.
  final AntPlacement placement;

  /// The colour; dark when null.
  final AntHue? hue;

  /// How long the pointer must stay on the control.
  final Duration wait;

  /// Its style, over [AntThemeData.tooltipStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: RawPopoverPlacement(
        side: antSideOf(placement),
        align: antAlignOf(placement),
        gap: 12,
        margin: 8,
        matchAnchorWidth: false,
        maxWidth: 250,
        preferredExtent: 48,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: wait,
        animationStyle: const AnimationStyle(
          duration: antFast,
          reverseDuration: antFast,
          curve: Curves.linear,
          reverseCurve: Curves.linear,
        ),
        positionDelegate: position,
        ignorePointer: richMessage == null,
        // The control says the message.
        tooltipBuilder: (context, animation) => RawTooltipContent(
          animation: animation,
          child: ExcludeSemantics(
            excluding: message != null,
            child: _build(context, animation),
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    final own = hue;
    final face = AntFace(
      fill:
          part.look.backgroundColor ??
          (own == null ? c.spotlight : c.hue(own)[6]),
      radius: part.corners.base,
      shadows: AntElevation.floating.shadows(isDark: c.isDark),
    );
    final at = RawTooltipPlacement.sideOf(context) ?? antSideOf(placement);
    final anchor = RawTooltipPlacement.anchorOf(context);
    return AntGrowing(
      animation: animation,
      side: at,
      child: CustomPaint(
        foregroundPainter: AntArrow(
          side: at,
          color: face.fill,
          leftToRight: part.direction == TextDirection.ltr,
          at: () => anchor?.value,
          repaint: anchor,
        ),
        child: part.surface(
          face,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 250,
              minWidth: 28,
              minHeight: part.metrics.controlHeight,
            ),
            child: Padding(
              padding: part.padding(
                EdgeInsets.symmetric(
                  horizontal: part.metrics.xs,
                  vertical: part.metrics.sm / 2,
                ),
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: DefaultTextStyle(
                  style: part.text(
                    part.type.base,
                    part.ink(own == null ? const Color(0xFFFFFFFF) : c.onSolid),
                  ),
                  child: richMessage ?? Text(message!),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(EnumProperty<AntPlacement>('placement', placement))
      ..add(EnumProperty<AntHue>('hue', hue, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// The box of a tooltip around [child], such as above the handle of a slider.
Widget antBubble(BuildContext context, Widget child) {
  final part = AntPart(context, [AntTheme.of(context).tooltipStyle], const {});
  final c = part.colors;
  final face = AntFace(
    fill: part.look.backgroundColor ?? c.spotlight,
    radius: part.corners.base,
    shadows: AntElevation.floating.shadows(isDark: c.isDark),
  );
  return CustomPaint(
    foregroundPainter: AntArrow(
      side: RawPopoverSide.above,
      color: face.fill,
      leftToRight: true,
    ),
    child: part.surface(
      face,
      child: Container(
        constraints: BoxConstraints(
          minWidth: 28,
          minHeight: part.metrics.controlHeight,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: part.metrics.xs,
          vertical: part.metrics.sm / 2,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DefaultTextStyle(
            style: part.text(part.type.base, part.ink(const Color(0xFFFFFFFF))),
            textAlign: TextAlign.center,
            child: child,
          ),
        ),
      ),
    ),
  );
}
