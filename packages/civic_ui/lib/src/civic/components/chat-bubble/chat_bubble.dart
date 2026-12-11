import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../link/link.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// One chat message: a card's rounded plate, the white surface for an
/// incoming message at the reading start, the action blue for the app
/// user's own at the end, at most four fifths of the width.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name in label type over the first incoming one, the time and the
/// [status] (its glyph and words, in small type) under the last, and a step
/// of space after it. A message that could not be sent is edged in the
/// danger colour and says "Not sent" in it, with a Try again link when
/// [onRetry] is given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [CivicContextMenu] for Copy, Reply and
/// Delete on a long press, a right click or the menu key.
///
/// ```dart
/// CivicMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class CivicMessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const CivicMessageBubble({
    super.key,
    required this.side,
    required this.text,
    this.child,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.style,
  });

  /// Whose message it is: [RawChatSide.outgoing] for the app user's own.
  final RawChatSide side;

  /// The message's words, drawn and heard.
  final String text;

  /// What the bubble shows in place of [text] (a picture, a link's card);
  /// [text] is still what a screen reader hears.
  final Widget? child;

  /// Where it stands in its sender's run.
  final RawChatRunPosition position;

  /// Who sent an incoming message, named over the first of a run.
  final String? sender;

  /// When it was sent, under the last of a run in the reader's clock.
  final DateTime? time;

  /// How far the app user's own message got.
  final RawChatStatus? status;

  /// Sends a failed message again: a Try again link and action.
  final VoidCallback? onRetry;

  /// Overrides: its plate ([RawStyle.backgroundColor]), its words
  /// ([RawStyle.foregroundColor]), its edge ([RawStyle.side]) and the space
  /// inside it ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `side` and `padding`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: side,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    builder: (context, d) {
      final t = context.civicTheme;
      final type = context.civicText;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ?? (d.isOutgoing ? t.action : t.surface);
      final ink =
          layered.foregroundColor ??
          (d.isOutgoing ? t.onAction : t.textPrimary);
      final small = type.bodySmall.copyWith(color: t.textSecondary);
      final radius = BorderRadius.circular(t.shapeScheme.corners.medium);
      final edge =
          layered.side ??
          (d.isFailed
              ? BorderSide(color: t.danger, width: 2)
              : BorderSide.none);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? CivicSpacing.s16 : CivicSpacing.s4,
        ),
        child: LayoutBuilder(
          builder: (context, room) => Column(
            crossAxisAlignment: d.isOutgoing
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!d.isOutgoing && d.opensRun && sender != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: CivicSpacing.s4),
                  child: Text(
                    sender!,
                    style: type.label.copyWith(color: t.textSecondary),
                  ),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: DecoratedBox(
                    // The edge is drawn over the plate, inside it, so a
                    // failed message keeps its size.
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.fromBorderSide(edge),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: radius,
                      ),
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: CivicSpacing.s16,
                              vertical: CivicSpacing.s12,
                            ),
                        child: DefaultTextStyle.merge(
                          style: type.body.copyWith(color: ink),
                          child: child ?? Text(text),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: CivicSpacing.s4),
                    child: Wrap(
                      spacing: CivicSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: small),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => LucideIcons.clock,
                              RawChatStatus.sent => LucideIcons.check,
                              RawChatStatus.delivered ||
                              RawChatStatus.read => LucideIcons.checkCheck,
                              RawChatStatus.failed => LucideIcons.circleAlert,
                            },
                            size: MediaQuery.textScalerOf(context).scale(16),
                            color: d.isFailed
                                ? t.danger
                                : status == RawChatStatus.read
                                ? t.action
                                : t.textSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? small.copyWith(
                                    color: t.danger,
                                    fontWeight: FontWeight.w700,
                                  )
                                : small,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                Padding(
                  padding: const EdgeInsets.only(top: CivicSpacing.s4),
                  child: CivicLink(
                    onPressed: retry,
                    child: Text(
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(EnumProperty<RawChatRunPosition>('position', position))
      ..add(StringProperty('sender', sender, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
