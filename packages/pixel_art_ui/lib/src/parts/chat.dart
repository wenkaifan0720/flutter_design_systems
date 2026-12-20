import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'actions.dart';
import 'common.dart';

/// Whose message a [PixelChatBubble] is.
///
/// {@category Data display}
typedef PixelChatSide = RawChatSide;

/// Where a [PixelChatBubble] stands in a run of one sender's messages.
///
/// {@category Data display}
typedef PixelChatRunPosition = RawChatRunPosition;

/// How far a sent message has got.
///
/// {@category Data display}
typedef PixelChatStatus = RawChatStatus;

/// A chat message: a stepped bubble at its sender's side, yours in the
/// fill colour at the reading end, theirs a window at the start. The last
/// of a run grows a pixel tail and says its time and how far it got; a
/// message that failed turns its outline to danger, with the glyph, the
/// words and a way to try again.
///
/// ```dart
/// PixelChatBubble(side: PixelChatSide.outgoing, text: 'On my way', time: sentAt, status: PixelChatStatus.delivered)
/// ```
///
/// {@category Data display}
class PixelChatBubble extends StatelessWidget {
  /// A message reading [text] from [side].
  const PixelChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = PixelChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose it is.
  final PixelChatSide side;

  /// Its words.
  final String text;

  /// Its place in a run of one sender's messages: the first names the
  /// sender, the last carries the tail, the time and the status.
  final PixelChatRunPosition position;

  /// Who sent it, over the first of an incoming run.
  final String? sender;

  /// When it was sent.
  final DateTime? time;

  /// How far it got; outgoing messages only.
  final PixelChatStatus? status;

  /// Sends a failed message again; null, no way offered.
  final VoidCallback? onRetry;

  /// Whether the time reads on a 24-hour clock; the reader's setting when
  /// null.
  final bool? alwaysUse24HourFormat;

  /// Overrides, over [PixelThemeData.chatBubbleStyle]; an outgoing bubble
  /// is `WidgetState.selected`.
  ///
  /// Reads only `backgroundColor`, `sideColor`, `foregroundColor`,
  /// `textStyle` and `padding`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final l = RawWidgetsLocalizations.of(context);
    return RawChatMessage(
      side: side,
      text: text,
      position: position,
      sender: sender,
      time: time,
      status: status,
      onRetry: onRetry,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      builder: (context, d) {
        final out = d.isOutgoing;
        final look = PixelStyleOf(
          [style, theme.chatBubbleStyle],
          {if (out) WidgetState.selected},
        );
        final ramp = look.ramp(out ? c.fill : c.surface);
        final ink = look.words(ramp.onFace);
        final alarm = c.isDark ? c.danger.light : c.danger.shade;
        final edge = d.isFailed ? c.danger.face : look.outline(c.edge);
        final tail = d.closesRun;
        final small = theme.textTheme.caption.copyWith(
          color: d.isFailed ? alarm : c.textMuted,
        );
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            (left: 4, top: 3, right: 4, bottom: 3);
        final who = sender;
        // Drawn as the other looks' receipts are, "15:41 · Read"; a screen reader
        // hears the bubble's own label, joined as a list.
        final meta = [?d.timeLabel, ?d.statusLabel].join(' · ');
        final retry = d.retry;
        final bubble = PixelPaint(
          minSize: const (12, 8),
          painter: (canvas) {
            final w = canvas.width;
            final h = canvas.height - (tail ? 3 : 0);
            canvas
              ..shape(PixelShape.box(w, h, PixelCorners.small), edge)
              ..shape(
                PixelShape.box(w - 2, h - 2, PixelCorners.small),
                ramp.face,
                dx: 1,
                dy: 1,
              );
            if (!tail) return;
            // The tail: three steps down toward the sender's side.
            void step(int from, int y, int n, Color colour) => canvas.startRect(
              out ? w - 3 - from - n : 3 + from,
              y,
              n,
              1,
              colour,
            );
            step(1, h - 1, 2, ramp.face);
            step(0, h, 1, edge);
            step(1, h, 2, ramp.face);
            step(3, h, 1, edge);
            step(0, h + 1, 1, edge);
            step(1, h + 1, 1, ramp.face);
            step(2, h + 1, 1, edge);
            step(0, h + 2, 2, edge);
          },
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              room.top * u,
              room.right * u,
              (room.bottom + (tail ? 3 : 0)) * u,
            ),
            child: PixelText(
              text,
              style: look.text(theme.textTheme.body).copyWith(color: ink),
            ),
          ),
        );
        return LayoutBuilder(
          builder: (context, constraints) => Align(
            alignment: d.alignment,
            widthFactor: constraints.maxWidth.isFinite ? null : 1,
            heightFactor: 1,
            child: ConstrainedBox(
              // A bubble keeps to four fifths of the thread.
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth.isFinite
                    ? grid.floorExtent(constraints.maxWidth * 0.8)
                    : grid.art(140),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: out
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!out && d.opensRun && who != null) ...[
                    PixelText(
                      who,
                      style: theme.textTheme.caption.copyWith(
                        color: c.textMuted,
                      ),
                      maxLines: 1,
                    ),
                    const PixelGapY(1),
                  ],
                  bubble,
                  if (tail && (meta.isNotEmpty || retry != null)) ...[
                    const PixelGapY(1),
                    Wrap(
                      alignment: out ? WrapAlignment.end : WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: grid.art(4),
                      children: [
                        if (d.isFailed)
                          PixelIcon(PixelIcons.error, color: alarm),
                        if (meta.isNotEmpty) PixelText(meta, style: small),
                        if (retry != null)
                          PixelLink(Text(l.retryButtonLabel), onPressed: retry),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<PixelChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<PixelChatStatus>('status', status, defaultValue: null),
      );
  }
}
