import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'bevel_button.dart';

/// Who sent the message of a [MacOs9ChatBubble].
///
/// {@category Lists}
typedef MacOs9ChatSide = RawChatSide;

/// Where a [MacOs9ChatBubble] is among several messages of one person.
///
/// {@category Lists}
typedef MacOs9ChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or failed.
///
/// {@category Lists}
typedef MacOs9ChatStatus = RawChatStatus;

/// A message in a chat, as a balloon with a tail. Your own are at the end, the
/// others' at the start.
///
/// ```dart
/// MacOs9ChatBubble(
///   side: MacOs9ChatSide.incoming,
///   sender: 'Quill',
///   avatar: const MacOs9Avatar.agent(initials: 'Q'),
///   text: 'Three plants have a newer name.',
///   time: message.time,
/// )
/// ```
///
/// {@category Lists}
class MacOs9ChatBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const MacOs9ChatBubble({
    super.key,
    required this.side,
    required String this.text,
    this.position = MacOs9ChatRunPosition.single,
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
  const MacOs9ChatBubble.custom({
    super.key,
    required this.side,
    required Widget this.child,
    this.position = MacOs9ChatRunPosition.single,
    this.sender,
    this.avatar,
    this.time,
    this.alwaysUse24HourFormat,
    this.style,
  }) : text = null,
       status = null,
       onRetry = null;

  /// Who sent it.
  final MacOs9ChatSide side;

  /// The text; null in a message with a [child].
  final String? text;

  /// What the message shows in place of a text.
  final Widget? child;

  /// Where it is among several messages of one person.
  final MacOs9ChatRunPosition position;

  /// The name of the sender, at the top of the first of several messages.
  final String? sender;

  /// The picture of the sender beside the first of several messages, usually a
  /// [MacOs9Avatar]. Without one the message begins at the side.
  final Widget? avatar;

  /// When it was sent, at the top of the first of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final MacOs9ChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [MacOs9ThemeData.bubbleStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final own = side == MacOs9ChatSide.outgoing;
    final opens =
        position == MacOs9ChatRunPosition.single ||
        position == MacOs9ChatRunPosition.first;
    final closes =
        position == MacOs9ChatRunPosition.single ||
        position == MacOs9ChatRunPosition.last;
    final look = MacOs9StyleOf([style, theme.bubbleStyle], const {});
    final words = look.text(theme.textTheme.list);
    final ink = look.foregroundColor ?? c.text;
    final ground =
        look.backgroundColor ??
        (own
            ? c.selection
            : c.isDark
            ? c.shades[9]
            : c.field);
    final (beside, above, below) = touched ? (14, 10, 10) : (9, 6, 7);
    final caption = theme.textTheme.caption;
    final name = own ? null : sender;
    // The tail points to the picture of the sender, or to the side.
    final tail = own ? closes : opens;
    final balloon = MacOs9Paint(
      painter: (canvas) =>
          _paintBalloon(canvas, c, ground, own: own, tail: tail),
      child: macOs9Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: child == null
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          children: [
            if (opens && (name != null || time != null))
              macOs9Padding(
                context,
                MacOs9Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (name != null)
                      Flexible(
                        child: macOs9Padding(
                          context,
                          macOs9Label(
                            Text(name),
                            style: macOs9SmallTitle(context),
                            color: ink,
                          ),
                          end: 6,
                        ),
                      ),
                    if (time != null)
                      macOs9Label(
                        Text(time),
                        style: caption,
                        color: own && c.isDark ? c.text : c.secondaryText,
                      ),
                  ],
                ),
                bottom: 4,
              ),
            child ??
                macOs9Label(
                  Text(text!),
                  style: words,
                  color: ink,
                  maxLines: null,
                ),
          ],
        ),
        start: beside + (own ? 0 : _tail),
        top: above,
        end: beside + (own ? _tail : 0) + 2,
        bottom: below + 2,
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
        balloon,
        if (retry != null || closes && status != null)
          macOs9Padding(
            context,
            MacOs9Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status != null)
                  Flexible(
                    child: macOs9Label(
                      Text(status),
                      style: caption,
                      color: this.status == MacOs9ChatStatus.failed
                          ? c.error
                          : c.secondaryText,
                    ),
                  ),
                if (retry != null)
                  macOs9Padding(
                    context,
                    MacOs9BevelButton(
                      onPressed: retry,
                      style: MacOs9Style(
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(
                            horizontal: grid.size(8),
                            vertical: grid.size(2),
                          ),
                        ),
                        minimumSize: WidgetStatePropertyAll(
                          Size(0, grid.size(touched ? 28 : 18)),
                        ),
                        textStyle: WidgetStatePropertyAll(
                          macOs9SmallTitle(context),
                        ),
                      ),
                      child: Text(
                        RawWidgetsLocalizations.of(context).retryButtonLabel,
                      ),
                    ),
                    start: 8,
                  ),
              ],
            ),
            top: 2,
            end: own ? _tail + 2 : 0,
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
            macOs9Padding(
              context,
              Visibility.maintain(visible: opens, child: avatar),
              end: 4,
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
      ..add(EnumProperty<MacOs9ChatSide>('side', side))
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(
        EnumProperty<MacOs9ChatStatus>('status', status, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// How far the tail reaches out of the balloon.
const int _tail = 8;

// A balloon with a soft shadow of 2 pixels below it and at the end.
void _paintBalloon(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  Color ground, {
  required bool own,
  required bool tail,
}) {
  final x = own ? 0 : _tail;
  final w = canvas.width - _tail - 2, h = canvas.height - 2;
  void round(int x, int y, int w, int h, Color color) => canvas
    ..rect(x + 6, y, w - 12, h, color)
    ..rect(x + 3, y + 1, 3, h - 2, color)
    ..rect(x + w - 6, y + 1, 3, h - 2, color)
    ..rect(x + 2, y + 2, 1, h - 4, color)
    ..rect(x + w - 3, y + 2, 1, h - 4, color)
    ..rect(x + 1, y + 3, 1, h - 6, color)
    ..rect(x + w - 2, y + 3, 1, h - 6, color)
    ..rect(x, y + 6, 1, h - 12, color)
    ..rect(x + w - 1, y + 6, 1, h - 12, color);
  final line = c.shades[0];
  round(x + 2, 2, w, h, c.isDark ? _darkShadow : _shadow);
  round(x, 0, w, h, line);
  round(x + 1, 1, w - 2, h - 2, ground);
  if (!tail) return;
  for (var i = 0; i < _tail; i++) {
    if (own) {
      // Up from a flat edge near the lower corner.
      final at = x + w + _tail - 1 - i, y = h - 13;
      canvas
        ..rect(at, y - i - 1, 1, i + 2, line)
        ..rect(at, y - i, 1, i, ground);
    } else {
      final at = i, y = math.min(12, h - 10 - _tail);
      canvas
        ..rect(at, y, 1, i + 2, line)
        ..rect(at, y + 1, 1, i, ground);
    }
  }
  // Open to the balloon.
  own
      ? canvas.rect(x + w - 1, h - 12 - _tail, 1, _tail - 1, ground)
      : canvas.rect(x, math.min(12, h - 10 - _tail) + 1, 1, _tail - 1, ground);
}

const Color _shadow = Color(0x40000000), _darkShadow = Color(0x88000000);
