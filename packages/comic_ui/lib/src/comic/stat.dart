/// Comic's stat tile: [ComicStat], one figure in a panel under its caption.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'chart.dart' show ComicSparkline;
import 'component_themes.dart';
import 'frames.dart' show ComicCaption, ComicPanel, ComicSpeaker;
import 'knobs.dart' show ComicSpace;
import 'layout.dart' show comicWidestWord;
import 'parts/lettering.dart' show comicDisplayFor;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawStatTrend, RawStatValuePart;

// A free caption's frame round its words: its padding, its rule and the step
// its shape stands in, both sides.
const double _captionChrome = 48;

/// One figure in a panel: its [label] in a narrator's caption box, the
/// [value] lettered large under it, and, with a [change] and its [trend],
/// an arrow and the signed change in bold, in the success tone for good news
/// and the danger tone for bad (whichever way a rise counts:
/// [increaseIsPositive]; plain when it held), beside the [comparison]. A
/// [history] draws a [ComicSparkline] under them and a [footnote] closes it.
///
/// A screen reader hears one node: the label as its name, then the figure,
/// the change in words, the comparison, [historySummary] and the footnote
/// ("Revenue": "\$12,400, up 12%, vs last month"). With [onPressed] the
/// panel is a button that says the same.
///
/// A figure too long for its panel shrinks to fit (its baseline with it):
/// stats in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up. Units smaller than the figure go in [valueParts].
///
/// ```dart
/// ComicStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class ComicStat extends StatelessWidget {
  /// A stat reading [value] under [label].
  const ComicStat({
    super.key,
    required this.label,
    required this.value,
    this.valueParts,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.footnote,
    this.captionTone = ComicSpeaker.narrator,
    this.onPressed,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What it counts: "Revenue".
  final String label;

  /// The figure, as read: "\$12,400".
  final String value;

  /// The figure drawn in parts, units smaller ("15" "h" " 45" "m"); null:
  /// [value] whole.
  final List<RawStatValuePart>? valueParts;

  /// How much it moved, without a sign ("12%"); null shows no change.
  final String? change;

  /// Which way it moved; given with [change].
  final RawStatTrend? trend;

  /// Whether a rise is good news; false for a figure where less is better
  /// (refunds, minutes late).
  final bool increaseIsPositive;

  /// What it is measured against ("vs last month").
  final String? comparison;

  /// Recent values for a sparkline, oldest first, the last one now; null
  /// draws none.
  final List<double>? history;

  /// The sparkline in one phrase ("rising for 6 months"), heard in its
  /// place.
  final String? historySummary;

  /// A line under it all ("Updated 5 min ago").
  final String? footnote;

  /// Who speaks the caption: the narrator's yellow box by default.
  final ComicSpeaker captionTone;

  /// Opens what it counts; null: it is not a button.
  final VoidCallback? onPressed;

  /// Its panel's style (see [ComicPanel.style]).
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final type = t.type;
    final stat = RawStat(
      label: label,
      value: value,
      valueParts: valueParts,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      history: history,
      historySummary: historySummary,
      footnote: footnote,
      builder: (context, d) {
        final figure = comicDisplayFor(
          d.value,
          type.section,
          locale: Localizations.maybeLocaleOf(context),
        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: ComicSpace.close,
          children: [
            // The narrator's caption box, boxed on its four sides. A column
            // too narrow for its widest word at large text sets the box
            // smaller rather than break the word.
            LayoutBuilder(
              builder: (context, room) {
                final caption = ComicCaption(
                  Text(d.label),
                  tone: captionTone,
                  free: true,
                );
                final needs =
                    comicWidestWord(
                      upperCaseFor(
                        d.label,
                        Localizations.maybeLocaleOf(context),
                      ),
                      type.text(
                        12,
                        1.3,
                        weight: FontWeight.w800,
                        tracking: .05,
                      ),
                      textScaler: MediaQuery.textScalerOf(context),
                    ) +
                    _captionChrome;
                if (!room.maxWidth.isFinite || needs <= room.maxWidth) {
                  return caption;
                }
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(width: needs, child: caption),
                );
              },
            ),
            RawStatValue(
              fit: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final part in d.valueParts)
                      TextSpan(
                        text: part.text,
                        style: part.isUnit
                            ? TextStyle(fontSize: type.item.fontSize)
                            : null,
                      ),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
                style: figure,
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: ComicSpace.close,
                runSpacing: ComicSpace.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    _Change(
                      words: moved,
                      trend: d.trend!,
                      sentiment: d.sentiment,
                    ),
                  if (d.comparison case final words?)
                    Text(
                      words,
                      style: type.small.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            if (d.history.isNotEmpty)
              LayoutBuilder(
                builder: (context, room) => ComicSparkline(
                  semanticLabel: historySummary ?? label,
                  values: d.history,
                  width: room.maxWidth.isFinite ? room.maxWidth : 120,
                  height: 32,
                ),
              ),
            if (d.footnote case final note?)
              Text(note, style: type.meta.copyWith(color: c.textSecondary)),
          ],
        );
      },
    );
    final panel = ComicPanel(style: style, onPressed: onPressed, child: stat);
    // A panel that is a button says the stat's sentence as its own.
    return onPressed == null ? panel : MergeSemantics(child: panel);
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
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<RawStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'a fall is good news',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(
        EnumProperty<ComicSpeaker>(
          'captionTone',
          captionTone,
          defaultValue: ComicSpeaker.narrator,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// The change: its arrow and the signed figure, bold, in the success tone for
// good news, the danger tone for bad, the text colour when it held.
class _Change extends StatelessWidget {
  const _Change({
    required this.words,
    required this.trend,
    required this.sentiment,
  });

  final String words;
  final RawStatTrend trend;
  final RawStatSentiment sentiment;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final ink = switch (sentiment) {
      RawStatSentiment.positive => c.tones.success,
      RawStatSentiment.negative => c.tones.danger,
      RawStatSentiment.neutral => c.text,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ComicSpace.tight,
      children: [
        Icon(
          switch (trend) {
            RawStatTrend.up => LucideIcons.arrowUp,
            RawStatTrend.down => LucideIcons.arrowDown,
            RawStatTrend.flat => LucideIcons.minus,
          },
          size: MediaQuery.textScalerOf(context).scale(18),
          color: ink,
        ),
        Flexible(
          child: Text(
            words,
            style: t.type.data.copyWith(
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
