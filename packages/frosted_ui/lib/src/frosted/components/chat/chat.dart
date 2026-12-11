/// Frosted's chat bubble: [FrostedMessageBubble], one message on a pane of
/// glass.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/css_shadow.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// One chat message on a pane rounded 18: the tile's frosted glass, its
/// light along the top and its hairline edge, for an incoming message at the
/// reading start; the act's ink (the look's gradient, the words in its own
/// ink) for the app user's own at the end; at most four fifths of the
/// width.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name over the first incoming one, the time and the [status] (its glyph
/// and words) under the last, and a step of space after it. A message that
/// could not be sent is edged in the danger red and says "Not sent" under
/// it, with a Try again button when [onRetry] is given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [FrostedContextMenu] for Copy, Reply and
/// Delete on a long press, a right click or the menu key.
///
/// ```dart
/// FrostedMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class FrostedMessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const FrostedMessageBubble({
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

  /// The pane's style: a plate round the message, its text and glyphs
  /// ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle` and `shadows`.
  final FrostedStyle? style;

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
      final t = FrostedTheme.pageOf(context);
      final c = t.colorScheme;
      final type = t.textTheme;
      final radius = BorderRadius.circular(
        t.corner(RawCorner.large, FrostedCorners.r18),
      );
      final failed = d.isFailed
          ? (c.danger, const EdgeInsets.all(FrostedStrokes.heavy))
          : null;
      final words = frostedText(
        context,
        child ?? Text(text),
        type.bodyLarge.c(d.isOutgoing ? c.onButton : c.textPrimary),
      );
      final content = Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedSpacing.s14,
          vertical: FrostedSpacing.s10,
        ),
        child: d.isOutgoing
            ? FrostedPageForegroundScope.onFill(context, words)
            : words,
      );
      // Theirs on the tile's glass (its light along the top, its hairline
      // edge just outside); the user's own in the act's ink.
      final pane = d.isOutgoing
          ? FrostedGlass(
              material: FrostedMaterial.paint,
              radius: radius,
              gradients: [c.buttonFill],
              edge: failed?.$1,
              edges:
                  failed?.$2 ??
                  const EdgeInsets.all(FrostedChromeMetrics.outline),
              sheen: c.buttonSheen,
              shadows: t.shadows.button,
              child: content,
            )
          : FrostedGlass(
              material: FrostedMaterial.sheer,
              radius: radius,
              color: t.glass.fill,
              edge: failed?.$1,
              edges:
                  failed?.$2 ??
                  const EdgeInsets.all(FrostedChromeMetrics.outline),
              sheen: t.glass.rim,
              shadows: [
                if (failed == null)
                  frostedShadow(
                    color: t.glass.edge,
                    spread: FrostedStrokes.regular,
                  ),
                ...t.shadows.tile,
              ],
              child: content,
            );
      final quiet = type.bodySmall.c(c.textSecondary);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? FrostedSpacing.s16 : FrostedSpacing.s4,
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
                    start: FrostedSpacing.s14,
                    bottom: FrostedSpacing.s4,
                  ),
                  child: Text(sender!, style: quiet.medium),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: FrostedStyled(layers: [style], child: pane),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: FrostedSpacing.s4,
                      left: FrostedSpacing.s14,
                      right: FrostedSpacing.s14,
                    ),
                    child: Wrap(
                      spacing: FrostedSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => FrostedGlyphs.clock,
                              RawChatStatus.sent => FrostedGlyphs.check,
                              RawChatStatus.delivered ||
                              RawChatStatus.read => LucideIcons.checkCheck,
                              RawChatStatus.failed => FrostedGlyphs.danger,
                            },
                            size: MediaQuery.textScalerOf(context).scale(14),
                            color: d.isFailed
                                ? c.danger
                                : status == RawChatStatus.read
                                ? c.accentText
                                : quiet.color,
                          ),
                        if (d.statusLabel case final said?)
                          Text(
                            said,
                            style: d.isFailed
                                ? quiet.c(c.danger).semibold
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                Padding(
                  padding: const EdgeInsets.only(top: FrostedSpacing.s4),
                  child: FrostedButton.quiet(
                    onPressed: retry,
                    size: FrostedButtonSize.small,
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
