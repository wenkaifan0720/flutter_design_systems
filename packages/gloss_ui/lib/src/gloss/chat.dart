/// Gloss's chat bubble: [GlossMessageBubble], one message on a glazed
/// bead.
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

/// One chat message on a glazed bead, rounded 18: white pearl for an
/// incoming message at the reading start, the jade gel for the app user's
/// own at the end, glossy and lit from inside, at most four fifths of the
/// width.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name over the first incoming one, the time and the [status] (its glyph
/// and words) under the last, and a step of space after it. A message that
/// could not be sent is set in the ruby gel instead of the jade (no rim) and
/// says "Not sent" under it, with a Try again button when [onRetry] is given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [GlossContextMenu] for Copy, Reply and Delete
/// on a long press, a right click or the menu key.
///
/// ```dart
/// GlossMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class GlossMessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const GlossMessageBubble({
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

  /// The bead's style.
  ///
  /// Reads only `foreground`, `side` and `padding`.
  final GlossStyle? style;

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
      final theme = GlossTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      // A message that could not be sent is set in the ruby gel, the
      // look's error in its own material; no rim round it.
      final bead =
          (d.isFailed
                  ? GlossSurfaceDecoration.ruby(c, radius: 18)
                  : d.isOutgoing
                  ? GlossSurfaceDecoration.gel(c, radius: 18)
                  : GlossSurfaceDecoration.pearl(c, radius: 18))
              .copyWith(side: layered.side);
      final ink = layered.foregroundColor ?? bead.foreground;
      final quiet = type.caption.copyWith(color: c.textSecondary);
      final inset =
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(
            horizontal: GlossSpacing.regular,
            vertical: GlossSpacing.small + 2,
          );
      // The name over a run and the time under it stand on the bubble
      // text's edge: one edge for the words round a run.
      final words = inset.resolve(Directionality.of(context));
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? GlossSpacing.large : GlossSpacing.small,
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
                  padding: EdgeInsets.only(
                    left: words.left,
                    right: words.right,
                    bottom: GlossSpacing.tight,
                  ),
                  child: Text(sender!, style: quiet),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: GlossSurface(
                    decoration: bead,
                    child: Padding(
                      padding: inset,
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
                    padding: EdgeInsets.only(
                      top: GlossSpacing.tight,
                      left: words.left,
                      right: words.right,
                    ),
                    child: Wrap(
                      spacing: GlossSpacing.tight,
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
                            size: MediaQuery.textScalerOf(context).scale(16),
                            color: d.isFailed
                                ? c.danger
                                : status == RawChatStatus.read
                                ? c.jadeText
                                : quiet.color,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(
                                    color: c.danger,
                                    fontWeight: FontWeight.w600,
                                  )
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                GlossButton.text(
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
