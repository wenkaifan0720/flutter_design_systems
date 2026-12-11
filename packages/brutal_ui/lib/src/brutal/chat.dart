/// Brutal's chat bubble: [BrutalMessageBubble], one message on a square
/// slab in the rule.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// One chat message: a square slab in the look's rule, the surface for an
/// incoming message at the reading start, the lead block for the app
/// user's own at the end, at most four fifths of the width.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name in caption type over the first incoming one, the time and the
/// [status] (its glyph and words) under the last, and a step of space
/// after it. A message that could not be sent says "Not sent" in the
/// danger colour, with a Try again button when [onRetry] is given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [BrutalContextMenu] for Copy, Reply and
/// Delete on a long press, a right click or the menu key.
///
/// ```dart
/// BrutalMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class BrutalMessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const BrutalMessageBubble({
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

  /// The slab's style: its `fill`, `foreground`, `edge` and `padding`.
  final BrutalStyle? style;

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
      final theme = BrutalTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ?? (d.isOutgoing ? c.lead : c.surface);
      final ink = layered.foregroundColor ?? c.onColor(fill);
      final quiet = type.caption.copyWith(color: c.textMuted);
      final end = d.isOutgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start;
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? BrutalSpacing.regular : BrutalSpacing.tight,
        ),
        child: LayoutBuilder(
          builder: (context, room) => Column(
            crossAxisAlignment: end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!d.isOutgoing && d.opensRun && sender != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: BrutalSpacing.tight),
                  child: Text(
                    sender!,
                    style: type.caption.copyWith(color: c.foreground),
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
                  child: BrutalSurface(
                    decoration: BrutalSurfaceDecoration(
                      fill: fill,
                      border:
                          layered.side?.color ??
                          layered.sideColor ??
                          (d.isFailed ? c.danger : theme.ruleColor),
                      foreground: ink,
                    ),
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: BrutalSpacing.medium,
                            vertical: BrutalSpacing.small,
                          ),
                      child: DefaultTextStyle.merge(
                        style: type.body.copyWith(color: ink),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BrutalSpacing.tight),
                    child: Wrap(
                      spacing: BrutalSpacing.tight,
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
                            color: d.isFailed ? c.danger : c.foreground,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? type.caption.copyWith(color: c.danger)
                                : status == RawChatStatus.read
                                ? type.caption.copyWith(color: c.foreground)
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                BrutalButton.text(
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
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
