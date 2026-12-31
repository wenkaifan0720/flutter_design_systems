/// [RetroDesktopStat], a number with its change, and
/// [RetroDesktopMessageBubble], a message in a chat.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/layout.dart';

import 'acts.dart';
import 'chart.dart';
import 'glyphs.dart';
import 'show.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, RawChatStatus, RawStatGroup, RawStatValuePart;

/// A number on a panel, such as a revenue, with how it changed.
///
/// Put several beside each other into a [RawStatGroup]: their numbers then have
/// the same size.
///
/// ```dart
/// RetroDesktopStat(label: 'Revenue', value: r'$12,400', delta: '12%', detail: 'vs last month')
/// ```
///
/// {@category Display}
class RetroDesktopStat extends StatelessWidget {
  /// The number [value], called [label].
  const RetroDesktopStat({
    super.key,
    required this.label,
    required this.value,
    this.valueParts,
    this.delta,
    this.deltaUp = true,
    @Deprecated(
      'Good and bad changes have the same colour. This has no effect. '
      'This was deprecated in retro_desktop_ui 5.12.0 and goes in 6.0.',
    )
    this.deltaGood,
    this.detail,
    this.footnote,
    this.history,
    this.historySummary,
  });

  /// What the number is.
  final String label;

  /// The number as text, such as "7h 45m".
  final String value;

  /// The number in pieces, to make a unit smaller; null writes [value]. A
  /// screen reader still reads [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, such as "12%". Don't write a plus or a minus:
  /// [deltaUp] adds it.
  final String? delta;

  /// Whether it went up.
  final bool deltaUp;

  /// Whether the change is a good one; null takes [deltaUp]. Retro Desktop
  /// shows good and bad changes in the same colour.
  @Deprecated(
    'Good and bad changes have the same colour. This has no effect. '
    'This was deprecated in retro_desktop_ui 5.12.0 and goes in 6.0.',
  )
  final bool? deltaGood;

  /// What the change is compared with, such as "vs last month".
  final String? detail;

  /// A small text at the bottom, such as "Updated 5 min ago".
  final String? footnote;

  /// Earlier values, the oldest first, for a small line chart. A screen reader
  /// doesn't read it.
  final List<double>? history;

  /// What [history] shows, such as "rising for 6 weeks", for a screen reader.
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
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final type = t.textTheme;
    final figure = type.big.copyWith(color: c.text);
    final unit = figure.copyWith(
      fontSize: figure.fontSize! * 0.6,
      letterSpacing: 0,
      color: c.textSecondary,
    );
    final tone = switch (d.sentiment) {
      RawStatSentiment.positive => c.text,
      RawStatSentiment.negative => c.text,
      RawStatSentiment.neutral => c.textSecondary,
    };
    final signed = d.signedChange;
    final note = d.comparison;
    final series = d.history;
    final foot = d.footnote;
    return RetroDesktopSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(d.label, style: type.caption.copyWith(color: c.textTertiary)),
          const SizedBox(height: 4.0),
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
            const SizedBox(height: 4.0),
            Wrap(
              spacing: 4.0 * 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (signed != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TrendMark(up: d.trend == RawStatTrend.up, color: tone),
                      const SizedBox(width: 4.0),
                      Flexible(
                        child: Text(
                          signed,
                          style: type.caption
                              .copyWith(color: c.text)
                              .copyWith(color: tone),
                        ),
                      ),
                    ],
                  ),
                if (note != null)
                  Text(note, style: type.note.copyWith(color: c.textSecondary)),
              ],
            ),
          ],
          if (series.length > 1) ...[
            const SizedBox(height: 4.0 * 2),
            LayoutBuilder(
              builder: (context, box) => RetroDesktopSparkline(
                semanticLabel: d.label,
                values: series,
                width: box.maxWidth,
              ),
            ),
          ],
          if (foot != null) ...[
            const SizedBox(height: 4.0 * 2),
            Text(foot, style: type.note.copyWith(color: c.textSecondary)),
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

/// The triangle that shows whether the number went up or down.
class _TrendMark extends StatelessWidget {
  const _TrendMark({required this.up, required this.color});

  final bool up;

  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(8);
    return retroDesktopOwnSize(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TrendPainter(up: up, color: color),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.up, required this.color});

  final bool up;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = math.min(size.height, w * 0.87);
    final top = (size.height - h) / 2;
    final path = up
        ? (Path()
            ..moveTo(w / 2, top)
            ..lineTo(w, top + h)
            ..lineTo(0, top + h))
        : (Path()
            ..moveTo(0, top)
            ..lineTo(w, top)
            ..lineTo(w / 2, top + h));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.up != up || old.color != color;
}

/// A message in a chat.
///
/// Give messages from the same person that follow each other their [position]:
/// the name is then above the first, and the time below the last.
///
/// ```dart
/// RetroDesktopMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class RetroDesktopMessageBubble extends StatelessWidget {
  /// A message that says [text].
  const RetroDesktopMessageBubble({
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

  /// Whether the user sent it.
  final bool outgoing;

  /// Whether it is the first, a middle or the last of several from the same
  /// person.
  final RawChatRunPosition position;

  /// Who sent it, above the message; not for one that the user sent.
  final String? sender;

  /// When it was sent.
  final DateTime? time;

  /// Whether it was sent, delivered or read; only for one that the user sent.
  final RawChatStatus? status;

  /// Called when "Try again" is pressed on a message that failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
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
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final type = t.textTheme;
    final round = Radius.zero;
    final tight = Radius.zero;
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    // The name and the time stand beside the bubble, on what it lies on.
    final here = retroDesktopThemeHere(context).colors;
    final quiet = d.isFailed ? here.text : here.textSecondary;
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
    final ink = d.isOutgoing ? c.onHighlight : c.text;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 12.0 : 4.0),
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
                    start: 0.0,
                    bottom: 4.0,
                  ),
                  child: Text(
                    name,
                    style: type.caption.copyWith(color: here.textSecondary),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: d.isOutgoing ? c.highlight : c.paper,
                  border: Border.all(color: c.outline),
                  borderRadius: radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(text, style: type.body.copyWith(color: ink)),
                ),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  // On the bubble's edge, as the sender's name over the run:
                  // one edge for the words round a run.
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Wrap(
                    spacing: 4.0,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(
                          meta.join(' · '),
                          style: type.meta.copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        RetroDesktopGlyph(
                          glyph,
                          size: 14,
                          color: d.status == RawChatStatus.read
                              ? here.text
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: RetroDesktopButton(
                    Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
                    onPressed: retry,
                    size: RetroDesktopButtonSize.small,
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
