/// A chat message, [SketchMessageBubble], on ui_core's [RawChatMessage].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'pencil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawChatRunPosition, RawChatStatus;

/// One message of a conversation pencilled on the page: another's in a box on
/// the raised paper, yours in the accent's pencil with its wash. At most four
/// fifths of the thread's width; the time and status under the run.
///
/// A run of messages from one sender reads as one block, each box cornered
/// as the theme's cards are. The sender's name stands over
/// the first incoming message of a run; the time and, for yours, what became
/// of it (sending, sent, delivered, read, not sent) stand under the last. A
/// message that failed says so in the danger colour, with a Try again control
/// when [onRetry] is given.
///
/// A screen reader hears one sentence per message ("Ana, On my way, 9:41 AM";
/// "You, See you at six, 9:41 AM, Read"). Work out [position] for a list with
/// [RawChatMessage.runPositionsOf], and where a time heading goes with
/// [RawChatMessage.breaksOf].
///
/// ```dart
/// SketchMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class SketchMessageBubble extends StatelessWidget {
  /// A message bubble that shows [text].
  const SketchMessageBubble({
    super.key,
    required this.text,
    this.outgoing = false,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
  });

  /// The message.
  final String text;

  /// Whether you sent it: at the end, in the accent's pencil.
  final bool outgoing;

  /// Where it sits in a run of messages from one sender.
  final RawChatRunPosition position;

  /// Who sent an incoming message, over the first of its run.
  final String? sender;

  /// When it was sent, under the last of its run, on the reader's clock.
  final DateTime? time;

  /// What became of an outgoing message, under the last of its run; an
  /// incoming message ignores it.
  final RawChatStatus? status;

  /// Sends a failed message again: a Try again control under it, and the same
  /// action for a screen reader.
  final VoidCallback? onRetry;

  /// Whether the time prints on a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: outgoing ? RawChatSide.outgoing : RawChatSide.incoming,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
    builder: _drawn,
  );

  Widget _drawn(BuildContext context, RawChatMessageDetails d) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final round = theme
        .radiiFor(const RawCorners.all(RawCorner.medium), const Size(240, 48))
        .topStart;
    final tight = theme
        .radiiFor(const RawCorners.all(RawCorner.medium), const Size(240, 48))
        .topStart;
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    final quiet = d.isFailed ? c.danger : c.textMuted;
    final glyph = switch (d.status) {
      RawChatStatus.sending => RawGlyph.clock,
      RawChatStatus.sent ||
      RawChatStatus.delivered ||
      RawChatStatus.read => RawGlyph.check,
      RawChatStatus.failed => RawGlyph.error,
      null => null,
    };
    final meta = [?d.timeLabel, ?d.statusLabel];
    final name = sender;
    final retry = d.retry;
    final ink = d.isOutgoing ? c.text : c.text;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 16.0 : 6.0),
      child: FractionallySizedBox(
        widthFactor: 0.8,
        alignment: d.alignment,
        child: Align(
          alignment: d.alignment,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: d.isOutgoing
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (!d.isOutgoing && d.opensRun && name != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 12.0,
                    bottom: 4.0,
                  ),
                  child: Text(
                    name,
                    style: type.labelSmall.copyWith(color: c.textMuted),
                  ),
                ),
              SketchFrame(
                seed: sketchSeed('bubble$text'),
                decoration: SketchDecoration(
                  fill: d.isOutgoing
                      ? SketchColors.mix(c.accent, 0.12, c.surface)
                      : c.raised,
                  edge: d.isOutgoing ? c.accent : c.pencil,
                  stroke: theme.stroke,
                  wobbleScale: 1.1,
                  radii: radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(text, style: type.body.copyWith(color: ink)),
                ),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  // On the bubble's edge, under its start (its end for one
                  // sent): set in, it lined up with neither the bubble nor the
                  // sender's name.
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Wrap(
                    spacing: 4.0,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(
                          meta.join(' · '),
                          style: type.labelSmall
                              .copyWith(color: c.textMuted)
                              .copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        sketchGlyph(
                          context,
                          glyph,
                          size: 14,
                          color: d.status == RawChatStatus.read
                              ? c.accent
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: SketchButton(
                    onPressed: retry,
                    small: true,
                    child: Text(
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(FlagProperty('outgoing', value: outgoing, ifTrue: 'outgoing'))
      ..add(
        EnumProperty<RawChatRunPosition>(
          'position',
          position,
          defaultValue: RawChatRunPosition.single,
        ),
      )
      ..add(StringProperty('sender', sender, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
        ),
      );
  }
}
