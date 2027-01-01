import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// A short text that explains [child]. It opens when the mouse has been over it
/// for half a second, on a long press, and with the keyboard focus.
///
/// ```dart
/// AuroraTooltip(
///   message: 'Start a timer',
///   child: AuroraIconButton(
///     icon: const AuroraIcon(AuroraIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class AuroraTooltip extends StatelessWidget {
  /// A tooltip with [message] or [richMessage] for [child].
  const AuroraTooltip({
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

  /// Its style, over [AuroraThemeData.tooltipStyle]: the background, the text,
  /// the corners and the space inside.
  final AuroraStyle? style;

  /// What it explains.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 7,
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
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: AuroraOpening(
        part: part,
        animation: animation,
        face: AuroraFace(
          fill: c.float,
          hairline: 0.12,
          radius: 10,
          reach: 0,
          lift: 10,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
