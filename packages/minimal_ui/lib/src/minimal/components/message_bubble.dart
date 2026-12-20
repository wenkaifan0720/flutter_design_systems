/// A chat message: [MinimalMessageBubble].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../shapes.dart';
import '../theme.dart';
import 'button.dart';

export 'package:ui_core/ui_core.dart' show RawChatRunPosition, RawChatStatus;

/// One message of a conversation: yours at the end on the primary fill,
/// another's at the start on the muted fill, at most four fifths of the
/// thread's width.
///
/// Every corner takes the medium radius, except where a run of messages from
/// one sender continues: there the sender's side tightens to 4, so a run reads
/// as one block. The sender's name stands over the first incoming message of a
/// run; the time and, for yours, what became of it (sending, sent, delivered,
/// read, not sent) stand under the last. A message that failed says so in the
/// destructive colour, with a Try again button when [onRetry] is given.
///
/// A screen reader hears one sentence per message ("Ana, On my way, 9:41 AM";
/// "You, See you at six, 9:41 AM, Read"), from ui_core's [RawChatMessage]. Work
/// out [position] for a list with [RawChatMessage.runPositionsOf], and where
/// a time heading goes with [RawChatMessage.breaksOf].
///
/// ```dart
/// MinimalMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class MinimalMessageBubble extends StatelessWidget {
  /// A message bubble that shows [text].
  const MinimalMessageBubble({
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

  /// Whether you sent it: at the end, on the primary fill.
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

  /// Sends a failed message again: a Try again button under it, and the same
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
    builder: _bubble,
  );

  Widget _bubble(BuildContext context, RawChatMessageDetails d) {
    final t = context.minimalTheme;
    final round = Radius.circular(MinimalShapes.radiusOf(t.shapes.medium));
    const tight = Radius.circular(4);
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    final ink = d.isOutgoing ? t.primaryForeground : t.foreground;
    final quiet = d.isFailed ? t.destructiveText : t.mutedForeground;
    final glyph = switch (d.status) {
      RawChatStatus.sending => LucideIcons.clock,
      RawChatStatus.sent => LucideIcons.check,
      RawChatStatus.delivered || RawChatStatus.read => LucideIcons.checkCheck,
      RawChatStatus.failed => LucideIcons.circleAlert,
      null => null,
    };
    final meta = [?d.timeLabel, if (d.isFailed) ?d.statusLabel];
    final name = sender;
    final retry = d.retry;
    return Padding(
      padding: EdgeInsets.only(
        bottom: d.closesRun ? MinimalSpacing.s12 : MinimalSpacing.s2,
      ),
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
                    start: MinimalSpacing.s12,
                    bottom: MinimalSpacing.s4,
                  ),
                  child: Text(name, style: t.caption.medium),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: d.isOutgoing ? t.primary : t.muted,
                  borderRadius: radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MinimalSpacing.s12,
                    vertical: MinimalSpacing.s8,
                  ),
                  child: Text(text, style: t.body.c(ink)),
                ),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  // On the bubble's edge, under its start (its end for one
                  // sent): set in, it lined up with neither the bubble nor the
                  // sender's name.
                  padding: const EdgeInsets.only(top: MinimalSpacing.s4),
                  child: Wrap(
                    spacing: MinimalSpacing.s4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(meta.join(' · '), style: t.caption.c(quiet)),
                      if (glyph != null)
                        MinimalIcon(
                          glyph,
                          size: MinimalIconSize.i14,
                          color: d.status == RawChatStatus.read
                              ? t.primaryText
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: MinimalSpacing.s4),
                  child: MinimalButton(
                    variant: MinimalButtonVariant.secondary,
                    size: MinimalButtonSize.small,
                    icon: const Icon(LucideIcons.rotateCw),
                    onPressed: retry,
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
