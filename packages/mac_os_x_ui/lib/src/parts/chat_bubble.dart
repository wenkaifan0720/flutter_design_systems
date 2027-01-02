import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Who sent the message of a [MacOsXChatBubble].
///
/// {@category Lists}
typedef MacOsXChatSide = RawChatSide;

/// Where a [MacOsXChatBubble] is among several messages of one person.
///
/// {@category Lists}
typedef MacOsXChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or failed.
///
/// {@category Lists}
typedef MacOsXChatStatus = RawChatStatus;

/// A message in a chat. Your own are blue and at the end, the others' at the
/// start.
///
/// ```dart
/// MacOsXChatBubble(
///   side: MacOsXChatSide.incoming,
///   sender: 'Quill',
///   avatar: const MacOsXAvatar.agent(),
///   text: 'Three plants have a newer name.',
///   time: message.time,
/// )
/// ```
///
/// {@category Lists}
class MacOsXChatBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const MacOsXChatBubble({
    super.key,
    required this.side,
    required String this.text,
    this.position = MacOsXChatRunPosition.single,
    this.sender,
    this.avatar,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  }) : child = null;

  /// A message with something else than a text, such as a picture or what an
  /// agent is doing. A screen reader reads [child] as it is.
  const MacOsXChatBubble.custom({
    super.key,
    required this.side,
    required Widget this.child,
    this.position = MacOsXChatRunPosition.single,
    this.sender,
    this.avatar,
    this.time,
    this.alwaysUse24HourFormat,
    this.style,
  }) : text = null,
       status = null,
       onRetry = null;

  /// Who sent it.
  final MacOsXChatSide side;

  /// The text; null in a message with a [child].
  final String? text;

  /// What the message shows in place of a text.
  final Widget? child;

  /// Where it is among several messages of one person.
  final MacOsXChatRunPosition position;

  /// The name of the sender, above the first of several messages.
  final String? sender;

  /// The picture of the sender beside the first of several messages, usually a
  /// [MacOsXAvatar]. Without one the message begins at the side.
  final Widget? avatar;

  /// When it was sent, above the first of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final MacOsXChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [MacOsXThemeData.bubbleStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOsXStyle? style;

  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .3, down: 2, soft: 1, radius: 14),
  ], corner: 14);

  // From the top down.
  static const List<Color> _own = [
    Color(0xFFE6F2FF),
    Color(0xFFA9D0FA),
    Color(0xFFB6DAFC),
    Color(0xFFD3ECFF),
  ];
  static const List<Color> _darkOwn = [
    Color(0xFF5B93E6),
    Color(0xFF2C62C4),
    Color(0xFF3A76D8),
    Color(0xFF5B98EE),
  ];
  static const List<Color> _other = [
    Color(0xFFFFFFFF),
    Color(0xFFEDEDED),
    Color(0xFFF3F3F3),
    Color(0xFFFFFFFF),
  ];
  static const List<Color> _darkOther = [
    Color(0xFF5A5D65),
    Color(0xFF3B3D43),
    Color(0xFF43464D),
    Color(0xFF50535B),
  ];

  static void _surface(MacOsXCanvas canvas, bool own, Color? color) {
    final Size(:width, :height) = canvas.size;
    const round = BorderRadius.all(Radius.circular(14));
    canvas.shadow(0, 0, width, height, _shadow);
    if (color != null) {
      canvas.canvas.drawRRect(
        round.toRRect(Offset.zero & canvas.size),
        Paint()..color = color,
      );
    } else {
      final sheen = math.min(.4, 13 / height);
      canvas.blend(
        0,
        0,
        width,
        height,
        switch ((own, canvas.isDark)) {
          (true, false) => _own,
          (true, true) => _darkOwn,
          (false, false) => _other,
          (false, true) => _darkOther,
        },
        stops: [0, sheen, math.max(.6, sheen), 1],
        corners: round,
      );
    }
    if (own || canvas.isDark) {
      canvas.blend(6, 1.5, width - 12, 9, [
        canvas.either(const Color(0xF2FFFFFF), const Color(0x52FFFFFF)),
        const Color(0x00FFFFFF),
      ], corners: const BorderRadius.all(Radius.circular(5)));
    }
    canvas.canvas.drawRRect(
      round.toRRect(Offset.zero & canvas.size).deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = own
            ? canvas.either(const Color(0xFF6F9FD8), const Color(0xFF16325F))
            : canvas.either(const Color(0xFFA9A9A9), const Color(0xFF15161A)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    if (child == null) {
      return RawChatMessage(
        side: side,
        text: text!,
        position: position,
        sender: sender,
        time: time,
        status: status,
        onRetry: onRetry,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        builder: (context, message) => _build(
          context,
          time: message.timeLabel,
          status: message.statusLabel,
          retry: message.retry,
        ),
      );
    }
    final at = time;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: _build(
        context,
        time: at == null
            ? null
            : RawWidgetsLocalizations.of(context).formatTimeOfDay(
                RawTimeOfDay.fromDateTime(at.toLocal()),
                alwaysUse24HourFormat:
                    alwaysUse24HourFormat ??
                    MediaQuery.alwaysUse24HourFormatOf(context),
              ),
      ),
    );
  }

  Widget _build(
    BuildContext context, {
    required String? time,
    String? status,
    VoidCallback? retry,
  }) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final own = side == MacOsXChatSide.outgoing;
    final opens =
        position == MacOsXChatRunPosition.single ||
        position == MacOsXChatRunPosition.first;
    final closes =
        position == MacOsXChatRunPosition.single ||
        position == MacOsXChatRunPosition.last;
    final look = RawStyleOf([style, theme.bubbleStyle], const {});
    final caption = theme.textTheme.caption;
    Widget line(String text, TextStyle style, Color color) =>
        macOsXLabel(Text(text), style: style, color: color);
    final name = own ? null : sender;
    final ink = look.foregroundColor ?? c.text;
    final bubble = MacOsXPaint(
      painter: (canvas) => _surface(canvas, own, look.backgroundColor),
      child: Padding(
        padding: touched
            ? const EdgeInsets.fromLTRB(14, 9, 14, 10)
            : const EdgeInsets.fromLTRB(11, 5, 11, 7),
        child: macOsXLabel(
          child ?? Text(text!),
          style: theme.textTheme.body
              .copyWith(height: touched ? 4 / 3 : null)
              .merge(look.textStyle),
          color: ink,
          maxLines: null,
        ),
      ),
    );
    final message = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: own
          ? CrossAxisAlignment.end
          : child == null
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.stretch,
      children: [
        if (opens && (name != null || time != null))
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 0, 3, 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (name != null)
                  Flexible(
                    child: line(
                      name,
                      caption.copyWith(fontWeight: FontWeight.w700),
                      c.text,
                    ),
                  ),
                if (time != null) line(time, caption, c.secondaryText),
              ],
            ),
          ),
        bubble,
        if (retry != null || closes && status != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (status != null)
                  Flexible(
                    child: line(
                      status,
                      caption,
                      this.status == MacOsXChatStatus.failed
                          ? c.error
                          : c.secondaryText,
                    ),
                  ),
                if (retry != null)
                  MacOsXLink(
                    onPressed: retry,
                    style: MacOsXStyle(
                      textStyle: WidgetStatePropertyAll(caption),
                    ),
                    child: Text(
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
    final avatar = this.avatar;
    return LayoutBuilder(
      builder: (context, room) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: own
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (avatar != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: touched ? 9 : 7),
              child: Visibility.maintain(visible: opens, child: avatar),
            ),
          Flexible(
            child: ConstrainedBox(
              // A message leaves room at its other side, and anything else takes
              // the width there is.
              constraints: BoxConstraints(
                maxWidth: child != null
                    ? double.infinity
                    : math.max(0, room.maxWidth * .78),
              ),
              child: message,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MacOsXChatSide>('side', side))
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(
        EnumProperty<MacOsXChatStatus>('status', status, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
