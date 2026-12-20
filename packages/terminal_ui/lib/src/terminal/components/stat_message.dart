/// A dashboard figure, [TermStat], and a chat message, [TermMessageBubble],
/// on ui_core's [RawStat] and [RawChatMessage].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';
import 'charts.dart';
import 'pane.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, RawChatStatus, RawStatValuePart;

/// A dashboard figure in a box-drawn pane: its name cut into the pane's top
/// line, the figure on a double-size line as a VT100 draws one, the change
/// after its arrow in the success or the danger colour and what it is
/// measured against, an optional sparkline and a dim footnote.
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
/// TermStat(label: 'Revenue', value: r'$12,400', delta: '12%', detail: 'vs last month')
/// ```
///
/// {@category Display}
class TermStat extends StatelessWidget {
  /// A figure and what it counts.
  const TermStat({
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
    final theme = TermTheme.of(context);
    // One blank cell between words on a line, as a terminal leaves one.
    final cell = TermGrid.of(context, theme.grid).cellWidth;
    final figure = theme.displayStyle;
    final unit = figure.copyWith(color: theme.dim);
    final tone = switch (d.sentiment) {
      RawStatSentiment.positive => theme.success,
      RawStatSentiment.negative => theme.danger,
      RawStatSentiment.neutral => theme.dim,
    };
    final signed = d.signedChange;
    final note = d.comparison;
    final series = d.history;
    final foot = d.footnote;
    return TermPane(
      title: Text(d.label),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RawStatValue(
            fit: true,
            child: Text.rich(
              TextSpan(
                children: [
                  for (final part in d.valueParts)
                    TextSpan(text: part.text, style: part.isUnit ? unit : null),
                ],
              ),
              style: figure,
            ),
          ),
          if (signed != null || note != null) ...[
            const SizedBox(height: 0.0),
            Wrap(
              spacing: cell,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (signed != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        d.trend == RawStatTrend.up
                            ? theme.glyphs.up
                            : theme.glyphs.down,
                        style: theme.textStyle.copyWith(color: tone),
                      ),
                      SizedBox(width: cell),
                      Flexible(
                        child: Text(
                          signed,
                          style: theme.boldStyle.copyWith(color: tone),
                        ),
                      ),
                    ],
                  ),
                if (note != null) Text(note, style: theme.dimStyle),
              ],
            ),
          ],
          if (series.length > 1) ...[
            const SizedBox(height: 0.0 * 2),
            TermSparkline(values: series, semanticLabel: d.label),
          ],
          if (foot != null) ...[
            const SizedBox(height: 0.0 * 2),
            Text(foot, style: theme.dimStyle),
          ],
        ],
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

/// One message of a conversation in a box-drawn pane: another's framed in the
/// rule, yours in reverse video, the accent's fill with its own ink. At most
/// four fifths of the thread's width; the time and status dim under the run.
///
/// A run of messages from one sender reads as one block of panes. The sender's name stands over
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
/// TermMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class TermMessageBubble extends StatelessWidget {
  /// A message bubble that shows [text].
  const TermMessageBubble({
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

  /// Whether you sent it: at the end, in reverse video.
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
    final theme = TermTheme.of(context);
    // One blank cell between words on a line, as a terminal leaves one.
    final cell = TermGrid.of(context, theme.grid).cellWidth;
    final quiet = d.isFailed ? theme.danger : theme.dim;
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
    final ink = d.isOutgoing ? theme.onAccent : theme.foreground;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 16.0 : 0.0),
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
              // The name and the time stand on the bubble's line, half a
              // cell inside its box, where its fill starts and ends: at the
              // box's edge the read mark ran past the fill.
              if (!d.isOutgoing && d.opensRun && name != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: cell / 2),
                  child: Text(name, style: theme.boldStyle),
                ),
              TermPane(
                style: d.isOutgoing
                    ? TermStyle(
                        backgroundColor: WidgetStatePropertyAll(theme.accent),
                        foregroundColor: WidgetStatePropertyAll(theme.onAccent),
                        sideColor: WidgetStatePropertyAll(theme.accent),
                      )
                    : null,
                child: Text(text, style: theme.textStyle.copyWith(color: ink)),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: cell / 2),
                  child: Wrap(
                    spacing: cell,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(
                          meta.join(' · '),
                          style: theme.dimStyle.copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        Text(
                          glyph == RawGlyph.clock
                              ? '…'
                              : glyph == RawGlyph.error
                              ? theme.glyphs.cross
                              : theme.glyphs.check,
                          style: theme.textStyle.copyWith(
                            color: d.status == RawChatStatus.read
                                ? theme.accent
                                : quiet,
                          ),
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                TermButton(
                  label: Text(
                    RawWidgetsLocalizations.of(context).retryButtonLabel,
                  ),
                  onPressed: retry,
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
