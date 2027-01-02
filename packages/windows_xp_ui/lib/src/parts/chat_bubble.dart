import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_looks.dart';
import 'link.dart';

/// Who sent the message of a [WinXpChatBubble].
///
/// {@category Lists}
typedef WinXpChatSide = RawChatSide;

/// Where a [WinXpChatBubble] is among several messages of one person.
///
/// {@category Lists}
typedef WinXpChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or failed.
///
/// {@category Lists}
typedef WinXpChatStatus = RawChatStatus;

/// A message in a chat. Your own are at the end, the others' at the start.
///
/// ```dart
/// WinXpChatBubble(
///   side: WinXpChatSide.incoming,
///   sender: 'Quill',
///   avatar: const WinXpAvatar.agent(initials: 'Q'),
///   text: 'Three plants have a newer name.',
///   time: message.time,
/// )
/// ```
///
/// {@category Lists}
class WinXpChatBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const WinXpChatBubble({
    super.key,
    required this.side,
    required String this.text,
    this.position = WinXpChatRunPosition.single,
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
  const WinXpChatBubble.custom({
    super.key,
    required this.side,
    required Widget this.child,
    this.position = WinXpChatRunPosition.single,
    this.sender,
    this.avatar,
    this.time,
    this.alwaysUse24HourFormat,
    this.style,
  }) : text = null,
       status = null,
       onRetry = null;

  /// Who sent it.
  final WinXpChatSide side;

  /// The text; null in a message with a [child].
  final String? text;

  /// What the message shows in place of a text.
  final Widget? child;

  /// Where it is among several messages of one person.
  final WinXpChatRunPosition position;

  /// The name of the sender, above the first of several messages.
  final String? sender;

  /// The picture of the sender beside the first of several messages, usually a
  /// [WinXpAvatar]. Without one the message begins at the side.
  final Widget? avatar;

  /// When it was sent, above the first of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final WinXpChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [WinXpThemeData.bubbleStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final WinXpStyle? style;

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
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final own = side == WinXpChatSide.outgoing;
    final opens =
        position == WinXpChatRunPosition.single ||
        position == WinXpChatRunPosition.first;
    final closes =
        position == WinXpChatRunPosition.single ||
        position == WinXpChatRunPosition.last;
    final look = WinXpStyleOf([style, theme.bubbleStyle], const {});
    final words = look.text(theme.textTheme.body);
    final ink = look.foregroundColor ?? c.fieldText;
    final face = winXpBubbleLook(c, own: own, surface: look.backgroundColor);
    final (beside, above) = touched ? (13, 10) : (9, 6);
    Widget line(String text, TextStyle style, Color color) =>
        winXpLabel(context, Text(text), style: style, color: color);
    final caption = theme.textTheme.caption;
    final name = own ? null : sender;
    final bubble = WinXpPaint(
      painter: (canvas) => canvas.surface(
        face,
        area: (
          x: 0,
          y: 0,
          w: canvas.width,
          h: canvas.height + winXpBubbleShadow,
        ),
      ),
      child: winXpPadding(
        context,
        child ??
            winXpLabel(
              context,
              Text(text!),
              style: words,
              color: ink,
              maxLines: null,
            ),
        start: beside,
        top: above,
        end: beside,
        bottom: above,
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
          winXpPadding(
            context,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (name != null)
                  Flexible(
                    child: winXpPadding(
                      context,
                      line(
                        name,
                        caption.copyWith(fontWeight: FontWeight.w700),
                        c.text,
                      ),
                      end: 6,
                    ),
                  ),
                if (time != null) line(time, caption, c.secondaryText),
              ],
            ),
            bottom: 4,
          ),
        bubble,
        if (retry != null || closes && status != null)
          winXpPadding(
            context,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status != null)
                  Flexible(
                    child: line(
                      status,
                      caption,
                      this.status == WinXpChatStatus.failed
                          ? c.error
                          : c.secondaryText,
                    ),
                  ),
                if (retry != null)
                  winXpPadding(
                    context,
                    WinXpLink(
                      onPressed: retry,
                      child: Text(
                        RawWidgetsLocalizations.of(context).retryButtonLabel,
                      ),
                    ),
                    start: 8,
                  ),
              ],
            ),
            top: 2,
          ),
      ],
    );
    final avatar = this.avatar;
    final gap = grid.size(touched ? 10 : 6);
    return LayoutBuilder(
      builder: (context, room) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: own
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (avatar != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: gap),
              child: Visibility.maintain(visible: opens, child: avatar),
            ),
          Flexible(
            child: ConstrainedBox(
              // A message leaves room at its other side, and anything else takes
              // the width there is.
              constraints: BoxConstraints(
                maxWidth: child != null
                    ? double.infinity
                    : math.max(0, grid.size(grid.round(room.maxWidth * .78))),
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
      ..add(EnumProperty<WinXpChatSide>('side', side))
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(EnumProperty<WinXpChatStatus>('status', status, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
