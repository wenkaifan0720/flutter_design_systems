import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Who sent the message of a [Win95ChatBubble].
///
/// {@category Lists}
typedef Win95ChatSide = RawChatSide;

/// Where a [Win95ChatBubble] is among several messages of one person.
///
/// {@category Lists}
typedef Win95ChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or failed.
///
/// {@category Lists}
typedef Win95ChatStatus = RawChatStatus;

/// A message in a chat. Your own are at the end, the others' at the start.
///
/// ```dart
/// Win95ChatBubble(
///   side: Win95ChatSide.incoming,
///   sender: 'Quill',
///   avatar: const Win95Avatar.agent(initials: 'Q'),
///   text: 'Three plants have a newer name.',
///   time: message.time,
/// )
/// ```
///
/// {@category Lists}
class Win95ChatBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const Win95ChatBubble({
    super.key,
    required this.side,
    required String this.text,
    this.position = Win95ChatRunPosition.single,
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
  const Win95ChatBubble.custom({
    super.key,
    required this.side,
    required Widget this.child,
    this.position = Win95ChatRunPosition.single,
    this.sender,
    this.avatar,
    this.time,
    this.alwaysUse24HourFormat,
    this.style,
  }) : text = null,
       status = null,
       onRetry = null;

  /// Who sent it.
  final Win95ChatSide side;

  /// The text; null in a message with a [child].
  final String? text;

  /// What the message shows in place of a text.
  final Widget? child;

  /// Where it is among several messages of one person.
  final Win95ChatRunPosition position;

  /// The name of the sender, above the first of several messages.
  final String? sender;

  /// The picture of the sender beside the first of several messages, usually a
  /// [Win95Avatar]. Without one the message begins at the side.
  final Widget? avatar;

  /// When it was sent, above the first of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final Win95ChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [Win95ThemeData.bubbleStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final own = side == Win95ChatSide.outgoing;
    final opens =
        position == Win95ChatRunPosition.single ||
        position == Win95ChatRunPosition.first;
    final closes =
        position == Win95ChatRunPosition.single ||
        position == Win95ChatRunPosition.last;
    final look = Win95StyleOf([style, theme.bubbleStyle], const {});
    final words = look.text(theme.textTheme.body);
    final ink = look.foregroundColor ?? (own ? c.onSelection : c.fieldText);
    final ground = look.backgroundColor ?? (own ? c.selection : c.field);
    final (beside, above, below) = touched ? (12, 10, 11) : (6, 4, 5);
    Widget line(String text, TextStyle style, Color color) =>
        win95Label(context, Text(text), style: style, color: color);
    final caption = theme.textTheme.caption;
    final name = own ? null : sender;
    final bubble = Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, ground);
        if (own) {
          canvas
            ..rect(0, 0, w - 1, 1, c.bubbleLight)
            ..rect(0, 1, 1, h - 2, c.bubbleLight)
            ..rect(0, h - 1, w, 1, const Color(0xFF000000))
            ..rect(w - 1, 0, 1, h - 1, const Color(0xFF000000));
        } else {
          canvas.edge(Win95Edge.status, c);
        }
      },
      child: win95Padding(
        context,
        child ??
            win95Label(
              context,
              Text(text!),
              style: words,
              color: ink,
              maxLines: null,
            ),
        start: beside,
        top: above,
        end: beside,
        bottom: below,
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
          win95Padding(
            context,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (name != null)
                  Flexible(
                    child: win95Padding(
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
          win95Padding(
            context,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status != null)
                  Flexible(
                    child: line(
                      status,
                      caption,
                      this.status == Win95ChatStatus.failed
                          ? c.error
                          : c.secondaryText,
                    ),
                  ),
                if (retry != null)
                  win95Padding(
                    context,
                    Win95Link(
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
      ..add(EnumProperty<Win95ChatSide>('side', side))
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(EnumProperty<Win95ChatStatus>('status', status, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
