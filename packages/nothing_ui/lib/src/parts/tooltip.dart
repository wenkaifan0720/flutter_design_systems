import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// A short text that explains [child]. It opens when the mouse has been over it
/// for half a second, on a long press, and with the keyboard focus.
///
/// ```dart
/// NothingTooltip(
///   message: 'Start a timer',
///   child: NothingIconButton(
///     icon: const NothingIcon(NothingIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class NothingTooltip extends StatelessWidget {
  /// A tooltip with [message] or [richMessage] for [child].
  const NothingTooltip({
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

  /// Its style, over [NothingThemeData.tooltipStyle]: the background, the text,
  /// the corners and the space inside.
  final NothingStyle? style;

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
            child: NothingOverPage(
              builder: (context) => _build(context, animation),
            ),
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: NothingOpening(
        part: part,
        animation: animation,
        face: NothingFace(
          fill: c.panel,
          line: part.openEdge,
          radius: math.min(10, part.corners.menu),
          lift: 10,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          child: DefaultTextStyle(
            style: part.text(part.type.secondary, part.ink(c.ink)),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
