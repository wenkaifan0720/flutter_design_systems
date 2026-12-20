/// A dashboard figure, [LedgerStat], and a chat message, [LedgerMessageBubble],
/// on ui_core's [RawStat] and [RawChatMessage].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../pie/pie.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, RawChatStatus, RawStatValuePart;

/// A dashboard figure set as one of the ledger's facts: its name in the
/// caps rubric, the figure in the engraved serif, the change after its arrow
/// in the green or the vermilion, what it is measured against, an optional
/// sparkline and a mono footnote, between the dark head rule and a
/// hairline.
///
/// [delta] is the change's magnitude and [deltaUp] its direction; a sign
/// already on [delta] is dropped. [deltaGood] owns the colour and defaults
/// to [deltaUp] (higher is better): set it when the two part ways, as for
/// latency or an error rate. The change is never colour alone: it carries
/// its sign and a triangle that points the way it moved.
///
/// A screen reader hears one node: the label, then the figure, its change in
/// words, the comparison, the sparkline's phrase and the footnote ("Revenue,
/// \$12,400, up 12%, vs last month, Updated 5 min ago").
///
/// ```dart
/// LedgerStat(label: 'Revenue', value: r'$12,400', delta: '12%', detail: 'vs last month')
/// ```
///
/// {@category Display}
class LedgerStat extends StatelessWidget {
  /// A figure and what it counts.
  const LedgerStat({
    super.key,
    required this.label,
    required this.value,
    this.valueParts,
    this.delta,
    this.deltaUp = true,
    this.deltaGood,
    this.detail,
    this.footnote,
    this.history,
    this.historySummary,
  });

  /// What the figure counts.
  final String label;

  /// The figure, already formatted (`\$12,400`, `7h 45m`).
  final String value;

  /// The figure in parts, so a unit prints smaller and quieter on the
  /// figure's baseline (`7h 45m` as `7`, `h`, ` 45`, `m`); null prints
  /// [value] as one run. A screen reader hears [value].
  final List<RawStatValuePart>? valueParts;

  /// The change's magnitude, already formatted (`12%`); a leading sign is
  /// dropped: [deltaUp] says which way.
  final String? delta;

  /// Which way the figure moved.
  final bool deltaUp;

  /// Whether that move is good news; null takes [deltaUp].
  final bool? deltaGood;

  /// What the change is measured against (`vs last month`), or with no
  /// change a fact about the figure.
  final String? detail;

  /// A line under everything, read last (`Updated 5 min ago`).
  final String? footnote;

  /// The figure over time, oldest first, the last now: a sparkline that a
  /// screen reader skips.
  final List<double>? history;

  /// [history] in one phrase (`rising for 6 weeks`), heard in place of the
  /// sparkline.
  final String? historySummary;

  @override
  Widget build(BuildContext context) {
    final signed = delta;
    return RawStat(
      label: label,
      value: value,
      valueParts: valueParts,
      change: signed?.replaceFirst(RegExp(r'^[+\-−±]\s*'), ''),
      trend: signed == null
          ? null
          : deltaUp
          ? RawStatTrend.up
          : RawStatTrend.down,
      // deltaGood owns the colour: a rise is good unless it says otherwise.
      increaseIsPositive: (deltaGood ?? deltaUp) == deltaUp,
      comparison: detail,
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: _drawn,
    );
  }

  Widget _drawn(BuildContext context, RawStatDetails d) {
    final t = context.ledgerTheme;
    final figure = t.figureSmall.copyWith(color: t.textPrimary);
    final unit = figure.copyWith(
      fontSize: figure.fontSize! * 0.6,
      letterSpacing: 0,
      color: t.textSecondary,
    );
    final tone = switch (d.sentiment) {
      RawStatSentiment.positive => t.moneyIn,
      RawStatSentiment.negative => t.over,
      RawStatSentiment.neutral => t.textSecondary,
    };
    final signed = d.signedChange;
    final note = d.comparison;
    final series = d.history;
    final foot = d.footnote;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: t.headRule, width: 1.5),
          bottom: BorderSide(color: t.border),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              upperCaseFor(d.label, Localizations.maybeLocaleOf(context)),
              semanticsLabel: d.label,
              style: t.label.copyWith(color: t.textSecondary),
            ),
            const SizedBox(height: 4.0),
            RawStatValue(
              fit: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final part in d.valueParts)
                      TextSpan(
                        text: part.text,
                        style: part.isUnit ? unit : null,
                      ),
                  ],
                ),
                style: figure,
              ),
            ),
            if (signed != null || note != null) ...[
              const SizedBox(height: 4.0),
              Wrap(
                spacing: 4.0 * 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (signed != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          d.trend == RawStatTrend.up
                              ? LucideIcons.arrowUpRight
                              : LucideIcons.arrowDownRight,
                          size: 18,
                          color: tone,
                        ),
                        const SizedBox(width: 4.0),
                        Flexible(
                          child: Text(
                            signed,
                            style: t.body
                                .copyWith(fontWeight: FontWeight.w600)
                                .copyWith(color: tone),
                          ),
                        ),
                      ],
                    ),
                  if (note != null)
                    Text(note, style: t.body.copyWith(color: t.textSecondary)),
                ],
              ),
            ],
            if (series.length > 1) ...[
              const SizedBox(height: 4.0 * 2),
              LedgerSparkline(
                label: d.label,
                values: series,
                width: double.infinity,
                height: 28,
              ),
            ],
            if (foot != null) ...[
              const SizedBox(height: 4.0 * 2),
              Text(foot, style: t.body.copyWith(color: t.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('delta', delta, defaultValue: null))
      ..add(FlagProperty('deltaUp', value: deltaUp, ifFalse: 'deltaUp: false'))
      ..add(
        DiagnosticsProperty<bool>('deltaGood', deltaGood, defaultValue: null),
      )
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      );
  }
}

/// One message of a conversation on the ledger's paper: another's on the
/// alternate paper, yours in the accent with its own ink. At most four fifths
/// of the thread's width; the time and status in the mono meta line.
///
/// A run of messages from one sender reads as one block: the corners on the
/// sender's side tighten where the run goes on. The sender's name stands over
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
/// LedgerMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class LedgerMessageBubble extends StatelessWidget {
  /// A message bubble that shows [text].
  const LedgerMessageBubble({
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

  /// Whether you sent it: at the end, in the accent.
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
    final t = context.ledgerTheme;
    final round = ledgerStep(t, RawCorner.large).topLeft;
    final tight = const Radius.circular(4);
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    final quiet = d.isFailed ? t.over : t.textSecondary;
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
    final ink = d.isOutgoing ? t.onAccent : t.textPrimary;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 14.0 : 3.0),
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
                    start: 14.0,
                    bottom: 4.0,
                  ),
                  child: Text(
                    name,
                    style: t.bodySmall.copyWith(
                      color: t.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: d.isOutgoing ? t.accent : t.surfaceAlt,
                  borderRadius: radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(text, style: t.body.copyWith(color: ink)),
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
                          upperCaseFor(
                            meta.join(' · '),
                            Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: meta.join(' · '),
                          style: t.meta.copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        Icon(
                          glyph == RawGlyph.clock
                              ? LucideIcons.clock
                              : glyph == RawGlyph.error
                              ? LucideIcons.circleAlert
                              : LucideIcons.check,
                          size: 14,
                          color: d.status == RawChatStatus.read
                              ? t.accentText
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: LedgerButton(
                    Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
                    onPressed: retry,
                    size: LedgerButtonSize.small,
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
