/// Carbon's chat bubble: [CarbonMessageBubble], one message on a layer.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// One chat message, as Carbon's AI chat sets one: square, in `body-01`,
/// an incoming message on `layer-01` edged in `border-subtle-01` at the
/// reading start, the app user's own on `layer-accent-01` at the end, at
/// most four fifths of the width.
///
/// A run of one sender's messages ([position]; work it out from a list with
/// [RawChatMessage.runPositionsOf]) stands close together: the [sender]'s
/// name in `label-01` over the first incoming one, the time and the
/// [status] (Carbon's `time`, `checkmark`, `checkmark--outline` or
/// `checkmark--filled`, and its words, in `helper-text-01`) under the
/// last, and a step of space after it. A message that could not be sent is
/// edged in `support-error` and says "Not sent" in `text-error` beside
/// `warning--filled`, with a ghost Try again button when [onRetry] is
/// given.
///
/// A screen reader hears one node: "Ana, On my way, 9:41 AM" or "You, See
/// you at six, 9:41 AM, Read"; a failed message with [onRetry] has a Try
/// again action. Wrap it in a [CarbonContextMenu] for Copy, Reply and
/// Delete on a long press, a right click or the menu key.
///
/// ```dart
/// CarbonMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
///
/// {@category Lists and data}
class CarbonMessageBubble extends StatelessWidget {
  /// A message reading [text], sent from [side].
  const CarbonMessageBubble({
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

  /// Sends a failed message again: a Try again button and action.
  final VoidCallback? onRetry;

  /// Overrides: its plane ([RawStyle.backgroundColor]), its words
  /// ([RawStyle.foregroundColor]), its edge ([RawStyle.side]) and the space
  /// inside it ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `side` and `padding`.
  final CarbonStyle? style;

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
      final theme = CarbonTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ??
          (d.isOutgoing ? c.layerAccent01 : c.layer01);
      final ink = layered.foregroundColor ?? c.textPrimary;
      final quiet = type.helperText01.copyWith(color: c.textSecondary);
      final glyph = MediaQuery.textScalerOf(context).scale(16);
      final edge =
          layered.side ??
          (d.isOutgoing
              ? BorderSide.none
              : BorderSide(color: c.borderSubtle01));
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun
              ? CarbonSpacing.spacing05
              : CarbonSpacing.spacing02,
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
                  padding: const EdgeInsets.only(
                    bottom: CarbonSpacing.spacing02,
                  ),
                  child: Text(sender!, style: type.label01),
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
                    // An error edge is drawn over the plane, inside it, so a
                    // failed message keeps its size.
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: d.isFailed
                          ? Border.all(color: c.supportError, width: 2)
                          : Border.fromBorderSide(edge),
                    ),
                    child: ColoredBox(
                      color: fill,
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: CarbonSpacing.spacing05,
                              vertical: CarbonSpacing.spacing04,
                            ),
                        child: DefaultTextStyle.merge(
                          style: type.body01.copyWith(color: ink),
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
                    padding: const EdgeInsets.only(
                      top: CarbonSpacing.spacing02,
                    ),
                    child: Wrap(
                      spacing: CarbonSpacing.spacing02,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => CarbonIcons.time,
                              RawChatStatus.sent => CarbonIcons.checkmark,
                              RawChatStatus.delivered =>
                                CarbonIcons.checkmarkOutline,
                              RawChatStatus.read => CarbonIcons.checkmarkFilled,
                              RawChatStatus.failed => CarbonIcons.warningFilled,
                            },
                            size: glyph,
                            color: d.isFailed
                                ? c.supportError
                                : status == RawChatStatus.read
                                ? c.iconPrimary
                                : c.iconSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(color: c.textError)
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                CarbonButton.text(
                  small: true,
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
