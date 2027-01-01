import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show HyperIconButton;
import 'common.dart';
import 'opening.dart';

/// A short text that explains [child], such as a [HyperIconButton]. It opens when
/// the mouse has been over it for half a second, on a long press, and with the
/// keyboard focus.
///
/// ```dart
/// HyperTooltip(
///   message: 'Start a timer',
///   child: HyperIconButton(
///     icon: const HyperIcon(HyperIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class HyperTooltip extends StatelessWidget {
  /// A tooltip with [message] or [richMessage] for [child].
  const HyperTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The text. A screen reader reads it too.
  final String? message;

  /// What is shown in place of [message], such as text with a shortcut.
  final Widget? richMessage;

  /// Its style, over [HyperThemeData.tooltipStyle]: the background, the text,
  /// the corners and the space inside.
  final HyperStyle? style;

  /// What it explains.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 280,
        preferredExtent: 48,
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
            child: _build(context, animation),
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: HyperOpening(
        part: part,
        animation: animation,
        least: 0.9,
        face: HyperFace(
          fill: c.menu,
          edge: part.floatEdge,
          edgeWidth: part.floatEdge == null ? 0 : 1,
          material: HyperMaterial.glass,
          radius: 12,
          smooth: HyperFace.soft,
          lift: HyperLift.high,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: DefaultTextStyle(
            style: part.text(part.theme.textTheme.secondary, part.ink(c.ink)),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
