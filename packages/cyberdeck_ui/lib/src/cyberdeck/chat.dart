/// Cyberdeck's chat bubble: [CyberdeckMessageBubble], one message on a cut
/// block.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// One chat message on a flat cut block: the surface on a rule for an
/// incoming message at the reading start, the fill text colour for the app
/// user's own at the end, at most four fifths of the width.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name over the first incoming one in the caption's capitals, the time as
/// a read-out and the [status] (its glyph and words) under the last, and a
/// step of space after it. A message that could not be sent is edged in the
/// danger text colour and says "Not sent" under it, with a Try again button
/// when [onRetry] is given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [CyberdeckContextMenu] for Copy, Reply and
/// Delete on a long press, a right click or the menu key.
///
/// ```dart
/// CyberdeckMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class CyberdeckMessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const CyberdeckMessageBubble({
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

  /// Who sent it: [RawChatSide.outgoing] is the app user's.
  final RawChatSide side;

  /// The message's words: drawn, and read.
  final String text;

  /// What the message holds, in [text]'s place (a photo); [text] still
  /// names it for a screen reader.
  final Widget? child;

  /// Where it sits in its sender's run.
  final RawChatRunPosition position;

  /// Who sent an incoming message, over the first of a run; an outgoing
  /// one is the user's ("You").
  final String? sender;

  /// When it was sent, under the last of a run on the reader's clock.
  final DateTime? time;

  /// What became of an outgoing message.
  final RawChatStatus? status;

  /// Sends a failed message again: a Try again button under it.
  final VoidCallback? onRetry;

  /// The block's style.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners` and `padding`.
  final CyberdeckStyle? style;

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
      final theme = CyberdeckTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ?? (d.isOutgoing ? c.fill : c.surface);
      final ink = layered.foregroundColor ?? (d.isOutgoing ? c.onFill : c.text);
      final edge =
          layered.side?.color ??
          layered.sideColor ??
          (d.isFailed
              ? c.danger
              : d.isOutgoing
              ? c.fillEdge
              : c.edge.withValues(alpha: 0.7));
      final (:border, defaultCut: _) = cyberdeckCut(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      );
      final quiet = type.mono.copyWith(color: c.textMuted);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? CyberdeckSpacing.large : CyberdeckSpacing.tight,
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
                  padding: const EdgeInsetsDirectional.only(
                    bottom: CyberdeckSpacing.tight,
                  ),
                  child: cyberdeckCaps(
                    context,
                    Text(
                      sender!,
                      style: type.caption.copyWith(color: c.textMuted),
                    ),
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
                  child: CyberdeckSurface(
                    border: border,
                    fill: fill,
                    edge: edge,
                    width:
                        layered.side?.width ??
                        (d.isFailed ? theme.stroke * 2 : theme.stroke),
                    foreground: ink,
                    builder: (context, foreground) => Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: CyberdeckSpacing.medium,
                            vertical: CyberdeckSpacing.small,
                          ),
                      child: DefaultTextStyle.merge(
                        style: type.body.copyWith(color: foreground),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
                    child: Wrap(
                      spacing: CyberdeckSpacing.tight,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => LucideIcons.clock,
                              RawChatStatus.sent => LucideIcons.check,
                              RawChatStatus.delivered ||
                              RawChatStatus.read => LucideIcons.checkCheck,
                              RawChatStatus.failed => LucideIcons.circleAlert,
                            },
                            size: MediaQuery.textScalerOf(context).scale(14),
                            // Read takes the look's line colour, as its
                            // links: no blue the palette has nowhere else.
                            color: d.isFailed
                                ? c.danger
                                : status == RawChatStatus.read
                                ? c.lineText
                                : c.textMuted,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(color: c.danger)
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                CyberdeckButton.text(
                  onPressed: retry,
                  child: Text(
                    RawWidgetsLocalizations.of(context).retryButtonLabel,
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
