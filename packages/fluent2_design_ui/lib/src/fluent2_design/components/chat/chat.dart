/// Fluent 2's chat bubble: [Fluent2MessageBubble], one message on a card
/// surface.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// One chat message as Fluent's chat sets it (derived: Fluent 2 has no
/// chat bubble; this one is composed from its card surface and type ramp):
/// an incoming message on the first layer at the reading start, the app
/// user's own on the brand's second background at the end, both 4 round,
/// `shadow2` in light and a hairline in dark, at most four fifths of the
/// width, the words in body1.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name over the first incoming one in caption1, the time and the [status]
/// (its glyph and words) under the last, and a step of space after it. A
/// message that could not be sent is edged in the danger stroke and says
/// "Not sent" in the danger text colour, with a Try again button when
/// [onRetry] is given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [Fluent2ContextMenu] for Copy, Reply and
/// Delete on a long press, a right click or the menu key.
///
/// ```dart
/// Fluent2MessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class Fluent2MessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const Fluent2MessageBubble({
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

  /// The bubble's style.
  ///
  /// Reads only `fill`, `foreground`, `side` and `padding`.
  final Fluent2Style? style;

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
      final t = context.fluent2Theme;
      final look = Fluent2StyleOf([style], const {});
      final fill =
          look.backgroundColor ?? (d.isOutgoing ? t.accentSubtle : t.surface);
      final ink = look.foregroundColor ?? t.textPrimary;
      final edge =
          look.side ??
          BorderSide(
            color: d.isFailed
                ? t.tone(Fluent2Tone.danger).border
                : t.isDark
                ? t.colors.neutralStroke2
                : t.colors.transparentStroke,
          );
      final quiet = t.caption1.c(t.textSecondary);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? t.spacing.l : t.spacing.xxs,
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
                  padding: EdgeInsets.only(bottom: t.spacing.xs),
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
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(t.radiusMedium),
                      border: Border.fromBorderSide(edge),
                      boxShadow: t.isDark ? null : t.shadows.shadow2,
                    ),
                    child: Padding(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: t.spacing.m,
                            vertical: t.spacing.s,
                          ),
                      child: DefaultTextStyle.merge(
                        style: t.body1.c(ink),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: EdgeInsets.only(top: t.spacing.xs),
                    child: Wrap(
                      spacing: t.spacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => Fluent2Icons.clock,
                              RawChatStatus.sent => Fluent2Icons.checkmark,
                              RawChatStatus.delivered =>
                                Fluent2Icons.checkmarkCircle,
                              RawChatStatus.read => Fluent2Icons.eye,
                              RawChatStatus.failed => Fluent2Icons.errorCircle,
                            },
                            size: MediaQuery.textScalerOf(context).scale(12),
                            color: d.isFailed
                                ? t.danger
                                : status == RawChatStatus.read
                                ? t.accentText
                                : t.textSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed ? quiet.c(t.danger) : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                Padding(
                  padding: EdgeInsets.only(top: t.spacing.xs),
                  child: Fluent2Button(
                    appearance: Fluent2ButtonAppearance.transparent,
                    size: Fluent2ButtonSize.small,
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
