import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import 'common.dart';
import 'groups.dart';
import 'status.dart';

/// Which side of a thread a [StreamlineChatBubble] is on.
///
/// {@category Display}
typedef StreamlineChatSide = RawChatSide;

/// Where a message falls in a run from one sender.
/// `RawChatMessage.runPositionsOf` works it out for a whole thread.
///
/// {@category Display}
typedef StreamlineChatRunPosition = RawChatRunPosition;

/// Where a sent message stands.
///
/// {@category Display}
typedef StreamlineChatStatus = RawChatStatus;

/// A message of a conversation on an enamel plaque: yours in custard (brass
/// by Space night) at the end of the thread, theirs in the enamel of the
/// cards at its start.
///
/// The time is printed small under the last of a run. A pilot lamp beside
/// yours is dark while the message is on its way and lit once it has gone;
/// one that failed has a red lamp, its words, and a link to send it again.
///
/// ```dart
/// StreamlineChatBubble(
///   side: StreamlineChatSide.outgoing,
///   text: 'See you on the platform',
///   time: DateTime(2026, 11, 12, 18, 4),
///   status: StreamlineChatStatus.read,
/// )
/// ```
///
/// {@category Display}
class StreamlineChatBubble extends StatelessWidget {
  /// A plaque reading [text] on [side].
  const StreamlineChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = StreamlineChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
  });

  /// Whose message it is.
  final StreamlineChatSide side;

  /// The message.
  final String text;

  /// Where it falls in a run from one sender: the first has the sender's
  /// name over it, the last the time under it.
  final StreamlineChatRunPosition position;

  /// Who sent an incoming message.
  final String? sender;

  /// When it was sent.
  final DateTime? time;

  /// Where a message you sent stands.
  final StreamlineChatStatus? status;

  /// Sends a failed message again.
  final VoidCallback? onRetry;

  /// Whether times read 24-hour; the platform's setting when null.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: side,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
    builder: (context, d) {
      final m = Metal.of(context);
      final type = m.theme.textTheme;
      final out = d.isOutgoing;
      final plaque = InkPaint(
        painter: _Plaque(
          m,
          yours: out,
          seated: streamlineSeated(context, StreamlineChatBubble),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_textInset, 11, _textInset, 12),
          child: Text(
            text,
            // A message reads in its own language's direction, whatever the
            // app's is.
            textDirection: RawTabBar.labelDirectionOf(context, text),
            style: type.body.copyWith(
              color: out ? m.colors.onNeutral : m.colors.ink,
            ),
          ),
        ),
      );
      return LayoutBuilder(
        builder: (context, box) => Padding(
          padding: EdgeInsets.only(
            bottom: d.retry != null
                ? 0
                : d.closesRun
                ? 14
                : 5,
          ),
          child: Align(
            alignment: d.alignment,
            widthFactor: box.hasBoundedWidth ? null : 1,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // Four fifths of the thread, and no wider than reads well.
                maxWidth: math.min(
                  box.maxWidth * 0.8,
                  MediaQuery.textScalerOf(context).scale(16) * 30,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: out
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (sender case final name? when !out && d.opensRun)
                    // The name over a run and the time under it stand on the
                    // plaque text's edge: one edge for the words round a run.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _textInset,
                        0,
                        _textInset,
                        5,
                      ),
                      child: Text(name, style: type.small),
                    ),
                  plaque,
                  if (d.closesRun || d.isFailed) _Foot(d),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StreamlineChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(EnumProperty<StreamlineChatRunPosition>('position', position))
      ..add(
        EnumProperty<StreamlineChatStatus>(
          'status',
          status,
          defaultValue: null,
        ),
      );
  }
}

class _Plaque extends CustomPainter {
  _Plaque(this.m, {required this.yours, required this.seated});

  final Metal m;
  final bool yours;
  final bool seated;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(
      c,
      rr(Offset.zero & s, m.theme.shapes.field),
      1.5,
      seated,
      shadow: 0.5,
    );
    // Flat enamel: a key is round and shines, this is only to read.
    final enamel = yours ? m.colors.neutral : m.enamel;
    c.rrect(
      face,
      vgrad(face.outerRect, [
        lighten(enamel, m.night && !yours ? 0.04 : 0.06),
        enamel,
      ]),
    );
    innerShadowTop(c, face, 1.6, const Color(0x1A000000));
  }

  @override
  bool shouldRepaint(_Plaque old) =>
      old.m != m || old.yours != yours || old.seated != seated;
}

/// Under a plaque: when it was sent, and the lamp that says where it stands.
// A plaque's text inset from its edge, which its sender's name and its time
// keep too.
const double _textInset = 17;

class _Foot extends StatelessWidget {
  const _Foot(this.d);

  final RawChatMessageDetails d;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final time = d.timeLabel;
    final status = d.status;
    final retry = d.retry;
    if (time == null && status == null) return const SizedBox.shrink();
    final small = m.theme.textTheme.small;
    // The words stand 5 px under the plaque. A link brings room round it for
    // a finger: each line of them is as tall, and what that puts over the
    // words is taken back, over the plaque.
    const reach = 40.0;
    final line =
        MediaQuery.textScalerOf(context).scale(small.fontSize!) *
        (small.height ?? 1.2);
    final under = retry == null ? 5.0 : 5 - math.max(0, reach - line) / 2;
    Widget words(Widget child) => retry == null
        ? child
        : ConstrainedBox(
            constraints: const BoxConstraints(minHeight: reach),
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          );
    final row = Padding(
      // The link's words stand 2 px inside it.
      padding: EdgeInsetsDirectional.fromSTEB(
        _textInset,
        math.max(0, under),
        retry == null ? _textInset : _textInset - 2,
        0,
      ),
      child: Wrap(
        alignment: d.isOutgoing ? WrapAlignment.end : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        children: [
          if (time != null)
            words(
              Text(
                spacedTime(time),
                style: small.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          if (status != null)
            words(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StatusLamp(status),
                  const Gap(6),
                  Flexible(
                    child: Text(
                      d.statusLabel!,
                      style: d.isFailed
                          ? small.copyWith(color: m.colors.error)
                          : small,
                    ),
                  ),
                ],
              ),
            ),
          if (retry != null)
            StreamlineLink(
              onPressed: retry,
              child: Text(
                RawWidgetsLocalizations.of(context).retryButtonLabel,
                style: TextStyle(fontSize: small.fontSize),
              ),
            ),
        ],
      ),
    );
    return under >= 0
        ? row
        : Transform.translate(offset: Offset(0, under), child: row);
  }
}

/// Dark on its way, lit once it has gone, red when it has not.
class _StatusLamp extends StatelessWidget {
  const _StatusLamp(this.status);

  final StreamlineChatStatus status;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final tone = status == StreamlineChatStatus.failed
        ? StreamlineTone.danger
        : StreamlineTone.success;
    // It grows with the words beside it.
    final size = MediaQuery.textScalerOf(context).scale(12);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: status == StreamlineChatStatus.sending ? 0 : 1),
      duration: still ? Duration.zero : const Duration(milliseconds: 220),
      builder: (context, lit, _) => InkPaint(
        size: Size.square(size),
        painter: _Lamp(m, toneColors(m.colors, tone).glass, lit),
      ),
    );
  }
}

class _Lamp extends CustomPainter {
  _Lamp(this.m, this.glass, this.lit);

  final Metal m;
  final Color glass;
  final double lit;

  @override
  void paint(Canvas c, Size s) =>
      m.pilot(c, s.center(Offset.zero), s.width / 3, glass, lit: lit);

  @override
  bool shouldRepaint(_Lamp old) =>
      old.m != m || old.glass != glass || old.lit != lit;
}
