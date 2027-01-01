// Numbers, inked: bars of dots, a vote, a flow true to its amounts, stacked shares, a pie, counted units. Every part takes plain
// numbers and says nothing about what they count: a figure's words are the page's.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawChartBounds,
        RawChartTable,
        RawCorner,
        RawMeterPart,
        RawMotion,
        RawPartsMeter,
        RawPartsMeterBar,
        RawPartsMeterItem,
        RawPieChart,
        RawPieSlice,
        RawWidgetsLocalizations,
        upperCaseFor;

import '../balloons.dart';
import '../parts/geometry.dart';
import '../parts/lettering.dart' show comicDisplayFor, comicScaleLabelsMost;
import '../heads.dart';
import '../layout.dart';
import '../people.dart';
import '../ink.dart' show ComicScreen;
import '../press.dart';
import '../theme.dart';
import '../component_themes.dart';
import '../parts/style_guard.dart';
import '../styled.dart';
import '../parts/glyph_box.dart';
import '../knobs.dart' show ComicSpace;
import '../parts/chart_table.dart';
import '../parts/corners.dart';
import '../parts/pop.dart';

/// The colour of a [ComicBar].
enum ComicBarFill {
  /// A pattern in the second colour.
  dots,

  /// The yellow of captions, for the one in front.
  leading,

  /// The accent colour, for the current user.
  currentUser,
}

(Color, Color?) _barInks(ComicBarFill ink, ComicColors c) => switch (ink) {
  ComicBarFill.dots => (c.shadeTint, c.shade),
  ComicBarFill.leading => (c.caption, c.lampDot),
  ComicBarFill.currentUser => (c.primary, null),
};

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.share,
    required this.fill,
    required this.dot,
    required this.track,
    required this.line,
    required this.edge,
    required this.pitch,
    required this.radius,
    required this.dpr,
    required this.rtl,
    required this.shape,
    required this.screen,
  });
  final OutlinedBorder shape;
  final ComicScreen screen;
  final double share, edge, pitch, radius, dpr;
  final Color fill, track, line;
  final Color? dot;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size s) {
    final inner = (Offset.zero & s).deflate(edge);
    final inside = comicInsetShape(shape, edge).getOuterPath(inner);
    canvas.drawPath(inside, comicFillPaint(track));
    canvas.save();
    canvas.clipPath(inside);
    final w = inner.width * share.clamp(0, 1);
    if (w > 0) {
      final part = rtl
          ? Rect.fromLTWH(inner.right - w, inner.top, w, inner.height)
          : Rect.fromLTWH(inner.left, inner.top, w, inner.height);
      canvas.drawRect(part, comicFillPaint(fill));
      if (dot != null) {
        screen.paint(
          canvas,
          part,
          dot!,
          dpr: dpr,
          pitch: pitch,
          radius: radius,
        );
      }
      if (share < 1) {
        final x = rtl ? part.left + edge / 2 : part.right - edge / 2;
        canvas.drawLine(
          Offset(x, inner.top),
          Offset(x, inner.bottom),
          comicStrokePaint(line, edge),
        );
      }
    }
    canvas.restore();
    shape
        .copyWith(
          side: BorderSide(color: line, width: edge),
        )
        .paint(canvas, Offset.zero & s);
  }

  @override
  bool shouldRepaint(_BarPainter o) =>
      o.screen != screen ||
      o.share != share ||
      o.fill != fill ||
      o.dot != dot ||
      o.track != track ||
      o.line != line ||
      o.dpr != dpr ||
      o.rtl != rtl ||
      o.pitch != pitch ||
      o.radius != radius ||
      o.shape != shape ||
      o.edge != edge;
}

/// A bar that shows how much [value] is of [of].
///
/// It is as wide as it can be. With a [label], the label and the value are
/// above it.
///
/// ```dart
/// ComicBar(value: 5, of: 6, fill: ComicBarFill.leading, label: 'Pages drawn', figure: '5 of 6')
/// ```
class ComicBar extends StatelessWidget {
  /// A bar for [value].
  const ComicBar({
    super.key,
    this.style,
    required this.value,
    required this.of,
    this.fill = ComicBarFill.dots,
    this.height = 22,
    this.stamp,
    this.label,
    this.figure,
  });

  /// Its style, over [ComicComponentThemes.chartStyle].
  ///
  /// Doesn't use `shape`, `borderRadius`, `corners` and `padding`.
  final ComicStyle? style;

  /// The label above it.
  final String? label;

  /// The text of the value, shown only with a [label]; the number when null.
  final String? figure;

  /// The value. From 0 down the bar is empty, and from [of] up it is full.
  final num value;

  /// The whole, which fills the bar.
  final num of;

  /// The colour of the bar.
  final ComicBarFill fill;

  /// The height, in logical pixels.
  final double height;

  /// A short text on the bar, shown as a [ComicStamp].
  final String? stamp;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    final (barFill, dot) = _barInks(fill, c);
    final share = of <= 0 ? 0.0 : (value / of).clamp(0.0, 1.0).toDouble();
    final dense = height <= 18;
    final big = height >= 28;
    final bar = CustomPaint(
      painter: _BarPainter(
        share: share,
        fill: barFill,
        dot: dot,
        track: look.backgroundColor ?? c.track,
        line: (look.sideColor ?? look.side?.color ?? c.darkModeLine),
        edge: dense ? 2 : 2.5,
        pitch: big ? 11 : 8,
        radius: big ? 2.6 : 1.8,
        dpr: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
        rtl: Directionality.of(context) == TextDirection.rtl,
        shape: t.shapes.capsule,
        screen: t.screen,
      ),
    );
    if (label != null) {
      final count =
          figure ?? RawWidgetsLocalizations.of(context).formatFigure(value);
      return LimitedBox(
        maxWidth: 240,
        child: RawChartBounds(
          child: MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ComicFitRow(
                  fill: 0,
                  children: [
                    Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: comicTextStyle(
                        t.type.text(
                          14,
                          1.2,
                          weight: FontWeight.w700,
                          color: c.text,
                        ),
                        look,
                      ),
                    ),
                    Text(
                      count,
                      textAlign: TextAlign.end,
                      textDirection: _startsRightToLeft(count)
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: comicTextStyle(t.type.data, look),
                    ),
                  ],
                ),
                const SizedBox(height: ComicSpace.close),
                ComicBar(
                  style: style,
                  value: value,
                  of: of,
                  fill: fill,
                  height: height,
                  stamp: stamp,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return comicSized(
      look,
      LimitedBox(
        maxWidth: 240,
        child: SizedBox(
          height: height,
          child: stamp == null
              ? SizedBox.expand(child: bar)
              : LayoutBuilder(
                  builder: (context, box) {
                    final word = ComicStamp(stamp!, tight: true);
                    final x = box.maxWidth * share;
                    final inside = box.maxWidth - x < 66;
                    return Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        bar,
                        PositionedDirectional(
                          start: inside ? null : x + 4,
                          end: inside ? box.maxWidth - x + 5 : null,
                          top: 0,
                          bottom: 0,
                          child: Center(widthFactor: 1, child: word),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('figure', figure, defaultValue: null))
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(DiagnosticsProperty<num>('of', of))
      ..add(
        EnumProperty<ComicBarFill>(
          'fill',
          fill,
          defaultValue: ComicBarFill.dots,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: 22))
      ..add(StringProperty('stamp', stamp, defaultValue: null));
  }
}

/// A row of a [ComicBarList].
class ComicBarEntry {
  /// A row with [label] and [value].
  const ComicBarEntry(
    this.label,
    this.value, {
    this.figure,
    this.leading,
    this.suffix,
    this.isCurrentUser = false,
    this.isLeading = false,
  });

  /// {@macro comic.label}
  final String label;

  /// The value.
  final num value;

  /// Something small after the label, such as a star.
  final Widget? suffix;

  /// The text of the value; the number when null.
  final String? figure;

  /// Something before the label, usually a small [ComicPerson].
  final Widget? leading;

  /// Whether it belongs to the current user, which gives it the accent colour.
  final bool isCurrentUser;

  /// Whether it is the one in front, which gives it the yellow of captions.
  final bool isLeading;
}

/// Bars below each other on one scale, such as for a ranking.
///
/// ```dart
/// ComicBarList(of: 27, entries: const [ComicBarEntry('Sam', 25), ComicBarEntry('You', 24, isCurrentUser: true)])
/// ```
class ComicBarList extends StatelessWidget {
  /// A list with [entries].
  const ComicBarList({
    super.key,
    this.style,
    required this.entries,
    this.of,
    this.labelWidth,
  }) : assert(of == null || of > 0, 'a bar list\'s total is more than nothing');

  /// Its style, over [ComicComponentThemes.chartStyle].
  ///
  /// Doesn't use `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  /// The rows, in order.
  final List<ComicBarEntry> entries;

  /// The whole, which fills a bar; the largest value when null.
  final num? of;

  /// The width of the labels; when null, 52 on a phone and 60 on a desktop.
  final double? labelWidth;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The words' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _bars(context),
  );

  Widget _bars(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final whole =
        of ?? entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final hasHead = entries.any((e) => e.leading != null);
    // Every row's figure stands in one column as wide as the widest: each bar then runs on the same plot width, so a
    // larger value never draws shorter beside a longer figure.
    var figureStyle = DefaultTextStyle.of(context).style.merge(t.type.data);
    if (MediaQuery.boldTextOf(context)) {
      figureStyle = figureStyle.merge(
        const TextStyle(fontWeight: FontWeight.bold),
      );
    }
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    var figureWidth = t.desk ? 26.0 : 24.0;
    for (final e in entries) {
      final painter = TextPainter(
        text: TextSpan(
          text:
              e.figure ??
              RawWidgetsLocalizations.of(context).formatFigure(e.value),
          style: figureStyle,
        ),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      figureWidth = math.max(figureWidth, painter.width.ceilToDouble());
      painter.dispose();
    }
    return RawChartBounds(
      // The columns beside the bars, and something of the bars.
      minWidth:
          (hasHead ? 30 + ComicSpace.close : 0) +
          (labelWidth ?? (t.desk ? 60 : 52)) +
          figureWidth +
          2 * ComicSpace.close +
          48,
      child: ComicColumn(
        children: [
          for (final e in entries)
            Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    vertical: t.desk ? ComicSpace.close : ComicSpace.tight,
                  ),
              child: Row(
                children: [
                  if (hasHead) ...[
                    SizedBox(width: t.desk ? 30 : 28, child: e.leading),
                    const SizedBox(width: ComicSpace.close),
                  ],
                  SizedBox(
                    width: labelWidth ?? (t.desk ? 60 : 52),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            e.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: comicTextStyle(
                              t.type.text(
                                14,
                                1.2,
                                weight: FontWeight.w700,
                                color: e.isCurrentUser
                                    ? t.colors.primaryText
                                    : t.colors.text,
                              ),
                              look,
                            ),
                          ),
                        ),
                        if (e.suffix != null) ...[
                          const SizedBox(width: ComicSpace.fine),
                          e.suffix!,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: ComicSpace.close),
                  Expanded(
                    child: ComicBar(
                      style: style,
                      value: e.value,
                      of: whole,
                      height: 18,
                      fill: e.isCurrentUser
                          ? ComicBarFill.currentUser
                          : e.isLeading
                          ? ComicBarFill.leading
                          : ComicBarFill.dots,
                    ),
                  ),
                  const SizedBox(width: ComicSpace.close),
                  SizedBox(
                    width: figureWidth,
                    child: Text(
                      e.figure ??
                          RawWidgetsLocalizations.of(context)
                              .formatFigure(e.value),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      style: comicTextStyle(t.type.data, look),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicBarEntry>('entries', entries))
      ..add(DiagnosticsProperty<num>('of', of, defaultValue: null))
      ..add(DoubleProperty('labelWidth', labelWidth, defaultValue: null));
  }
}

/// An answer in a [ComicTally].
class ComicVote {
  /// An answer with [label] and [count].
  const ComicVote(
    this.label, {
    required this.count,
    this.note,
    this.people = const [],
    this.isLeading = false,
    this.stamp,
  }) : assert(count >= 0, 'a vote\'s count is never below nothing');

  /// {@macro comic.label}
  final String label;

  /// A quieter text beside the label, or below it when it is long.
  final String? note;

  /// A short text on its bar.
  final String? stamp;

  /// How many chose it.
  final int count;

  /// The people who chose it.
  final List<ComicPerson> people;

  /// Whether it is in front. Its number and its bar are then highlighted.
  final bool isLeading;
}

/// The result of a vote: a question, a bar for each answer, and who hasn't
/// answered yet.
///
/// ```dart
/// ComicTally(question: 'Which weekend?', subtitle: '5 of 6 voted', of: 6, options: const [ComicVote('The first', count: 5, isLeading: true, stamp: 'Leads'), ComicVote('The second', count: 2)], waiting: 'Waiting on one', yours: 'You picked 1')
/// ```
class ComicTally extends StatelessWidget {
  /// A result with [options].
  const ComicTally({
    super.key,
    this.style,
    this.question,
    this.subtitle,
    required this.of,
    required this.options,
    this.waitingPeople = const [],
    this.waiting,
    this.yours,
    this.yoursIcon,
  }) : assert(of >= 0, 'a tally\'s total is never below nothing');

  /// Its style, over [ComicComponentThemes.chartStyle].
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final ComicStyle? style;

  /// The question.
  final String? question;

  /// A quieter text below the question.
  final String? subtitle;

  /// A text about who hasn't answered yet.
  final String? waiting;

  /// The answer of the current user.
  final String? yours;

  /// How many could answer. A bar is full when all of them chose the answer.
  final int of;

  /// The answers.
  final List<ComicVote> options;

  /// The people who haven't answered yet.
  final List<ComicPerson> waitingPeople;

  /// An icon before [yours].
  final Widget? yoursIcon;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    return RawChartBounds(
      // The voters' column beside each bar, and something of the bar.
      minWidth: options.any((o) => o.people.isNotEmpty) ? 200 : 96,
      child: comicSized(
        look,
        ComicColumn(
          children: [
            if (question != null)
              Padding(
                padding: const EdgeInsets.only(bottom: ComicSpace.tight),
                child: ComicLetters(
                  question!,
                  style: comicDisplayFor(
                    question!,
                    t.type.question,
                    locale: Localizations.maybeLocaleOf(context),
                  ),
                ),
              ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(bottom: ComicSpace.near),
                child: Text(
                  subtitle!,
                  style: comicTextStyle(
                    t.type.text(
                      14,
                      1.35,
                      weight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                    look,
                  ),
                ),
              ),
            for (var i = 0; i < options.length; i++)
              ComicGrow(
                child: _Option(
                  options[i],
                  of,
                  first: i == 0 && (question != null || subtitle == null),
                  people: options.any((o) => o.people.isNotEmpty),
                ),
              ),
            if (waiting != null || yours != null)
              Container(
                padding: const EdgeInsets.only(top: ComicSpace.near),
                decoration: BoxDecoration(
                  border: Border(
                    top:
                        look.side ??
                        BorderSide(
                          color: look.sideColor ?? c.divider,
                          width: 2,
                        ),
                  ),
                ),
                // The note takes what the answer leaves it, and the answer stays whole on its line.
                child: ComicFitRow(
                  fill: waitingPeople.isEmpty ? 0 : 1,
                  gap: 10,
                  fillShare: .4,
                  children: [
                    if (waitingPeople.isNotEmpty)
                      ComicPeople(waitingPeople, max: 3),
                    Text(
                      waiting ?? '',
                      style: comicTextStyle(t.type.small, look),
                    ),
                    if (yours != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (yoursIcon != null) ...[
                            ComicGlyphBox(
                              yoursIcon!,
                              size: 14,
                              color: c.primaryText,
                              applyTextScaling: true,
                            ),
                            const SizedBox(width: ComicSpace.nib),
                          ],
                          Flexible(
                            child: Text(
                              upperCaseFor(
                                yours!,
                                Localizations.maybeLocaleOf(context),
                              ),
                              semanticsLabel: yours!,
                              style: comicTextStyle(
                                t.type.text(
                                  12,
                                  1.3,
                                  weight: FontWeight.w800,
                                  tracking: .05,
                                  color: c.primaryText,
                                ),
                                look,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('question', question, defaultValue: null))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(StringProperty('waiting', waiting, defaultValue: null))
      ..add(StringProperty('yours', yours, defaultValue: null))
      ..add(IntProperty('of', of))
      ..add(IterableProperty<ComicVote>('options', options))
      ..add(
        IterableProperty<ComicPerson>(
          'waitingPeople',
          waitingPeople,
          defaultValue: const [],
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>('yoursIcon', yoursIcon, defaultValue: null),
      );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.o, this.of, {required this.first, required this.people});
  final ComicVote o;
  final int of;
  final bool first, people;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final name = Text(o.label, style: t.type.title);
    final note = o.note == null
        ? null
        : Text(
            o.note!,
            style: t.type.small.copyWith(color: c.textSecondary, height: 1.5),
          );
    // A word of a note follows the name, whole. A longer one has a line of its own.
    final label = note == null
        ? name
        : o.note!.length <= 12
        ? Wrap(
            spacing: ComicSpace.tight,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [name, note],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [name, note],
          );
    // The count's plate is bigger than its row and stands out over the row's top and end, as a stamp would.
    final count = comicOwnSize(
      width: 36,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            top: -6,
            end: -4,
            width: 40,
            height: 34,
            child: o.isLeading
                ? OverflowBox(
                    maxWidth: 48,
                    maxHeight: 42,
                    child: ComicPop(
                      RawWidgetsLocalizations.of(context).formatFigure(o.count),
                      seed: 2,
                    ),
                  )
                : Center(
                    child: Text(
                      RawWidgetsLocalizations.of(context).formatFigure(o.count),
                      style: t.type.letter(
                        24,
                        lineHeight: 1,
                        tracking: .03,
                        color: c.text,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
    return Container(
      alignment: AlignmentDirectional.bottomStart,
      padding: const EdgeInsets.only(
        top: ComicSpace.close,
        bottom: ComicSpace.close,
      ),
      decoration: first
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: c.divider, width: 2)),
            ),
      child: ComicColumn(
        children: [
          Row(
            children: [
              Expanded(child: label),
              const SizedBox(width: ComicSpace.close),
              count,
            ],
          ),
          const SizedBox(height: ComicSpace.close),
          Row(
            children: [
              Expanded(
                child: ComicBar(
                  value: o.count,
                  of: of,
                  height: 28,
                  fill: o.isLeading ? ComicBarFill.leading : ComicBarFill.dots,
                  stamp: o.stamp,
                ),
              ),
              if (people) ...[
                const SizedBox(width: ComicSpace.close),
                // One width in every option: bars are only true to their counts if they're all the same length.
                SizedBox(
                  width: 134,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    heightFactor: 1,
                    child: ComicPeople(o.people, max: 5),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// An amount in a [ComicFlow].
class ComicFlowFrom {
  /// [amount] from [name].
  const ComicFlowFrom(
    this.name,
    this.amount, {
    this.figure,
    this.person,
    this.isCurrentUser = false,
  });

  /// The name of where it comes from.
  final String name;

  /// The amount.
  final num amount;

  /// The text of the amount; the number when null.
  final String? figure;

  /// A picture of the person it comes from.
  final ComicPerson? person;

  /// Whether it comes from the current user, which gives it the accent colour.
  final bool isCurrentUser;
}

class _FlowArt extends CustomPainter {
  _FlowArt({
    required this.rows,
    required this.stack,
    required this.fill,
    required this.you,
    required this.line,
    required this.mine,
    required this.rtl,
  });
  final List<(double, double)> rows; // (row height, ribbon height)
  final double stack;
  final Color fill, you, line;
  final List<bool> mine;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    double x(double v) => rtl ? w - v : v;
    final edge = comicStrokePaint(line, 1.8);
    final tall = rows.fold<double>(0, (a, r) => a + r.$1);
    var y = (s.height - tall) / 2;
    var at = (s.height - stack) / 2;
    for (var i = 0; i < rows.length; i++) {
      final (rh, b) = rows[i];
      final y0 = y + (rh - b) / 2, y1 = y0 + b;
      final s0 = at, s1 = at + b;
      final p = Path()
        ..moveTo(x(0), y0)
        ..cubicTo(x(w * .55), y0, x(w * .45), s0, x(w), s0)
        ..lineTo(x(w), s1)
        ..cubicTo(x(w * .45), s1, x(w * .55), y1, x(0), y1)
        ..close();
      canvas.drawPath(p, comicFillPaint(mine[i] ? you : fill));
      canvas.drawPath(p, edge);
      at = s1;
      y += rh;
    }
  }

  @override
  bool shouldRepaint(_FlowArt o) =>
      o.stack != stack ||
      o.fill != fill ||
      o.you != you ||
      o.line != line ||
      o.rtl != rtl ||
      !listEquals(o.rows, rows) ||
      !listEquals(o.mine, mine);
}

/// Several amounts that go into one, as bands whose widths show the amounts. It
/// can be money, hours or anything else.
///
/// ```dart
/// ComicFlow(into: 'Sam', intoPerson: const ComicPerson(initials: 'SD', size: 64), intoFigure: '+€317', from: const [ComicFlowFrom('You', 19, figure: '€19', isCurrentUser: true), ComicFlowFrom('Alex', 133, figure: '€133')])
/// ```
class ComicFlow extends StatelessWidget {
  /// A chart of [from] going into [into].
  const ComicFlow({
    super.key,
    this.style,
    required this.from,
    required this.into,
    this.intoFigure,
    this.intoPerson,
    this.perUnit,
  });

  /// Its style, over [ComicComponentThemes.chartStyle].
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final ComicStyle? style;

  /// The amounts, in order.
  final List<ComicFlowFrom> from;

  /// The name of what they go into.
  final String into;

  /// The total, as text.
  final String? intoFigure;

  /// A picture of the person they go to.
  final ComicPerson? intoPerson;

  /// The logical pixels for an amount of 1. When null, all the bands together
  /// are 165 high.
  final double? perUnit;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The words' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _flow(context),
  );

  Widget _flow(BuildContext context) {
    if (from.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    final total = from.fold<num>(0, (a, b) => a + b.amount).toDouble();
    final k = perUnit ?? (total <= 0 ? 1.0 : 165 / total);
    const gap = ComicSpace.gap;
    double textHeight(String words, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: words, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final nameStyle = comicTextStyle(
      t.type.text(14, 1.1, weight: FontWeight.w800),
      look,
    );
    final destinationStyle = comicTextStyle(
      t.type.text(14, 1.25, weight: FontWeight.w800),
      look,
    );
    final rows = [
      for (final f in from)
        (
          math.max(
            math.max(
              50.0,
              math.max(
                f.person?.sizeIn(context) ?? 0,
                textHeight(f.name, nameStyle) +
                    textHeight(
                      f.figure ??
                          RawWidgetsLocalizations.of(context)
                              .formatFigure(f.amount),
                      t.type.data,
                    ),
              ),
            ),
            f.amount * k + gap,
          ),
          f.amount * k,
        ),
    ];
    final rowsHeight = rows.fold<double>(0, (a, r) => a + r.$1);
    final stack = total * k;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final figureSize = t.desk ? 28.0 : 24.0;
    final popW = t.desk ? 136.0 : 118.0, popH = t.desk ? 84.0 : 76.0;
    final roundel = intoPerson?.sizeIn(context) ?? 0.0;
    final rightHeight =
        (intoPerson == null ? 0.0 : roundel + 4) +
        math.max(18, textHeight(into, destinationStyle)) +
        (intoFigure == null ? 0.0 : popH);
    final height = math.max(rowsHeight, rightHeight);
    return RawChartBounds(
      // The names at each side, and something of the ribbons.
      minWidth: t.desk ? 288 : 252,
      child: comicSized(
        look,
        _ThreeCells(
          leftWidth: t.desk ? 130 : 112,
          rightWidth: t.desk ? 110 : 92,
          height: height,
          left: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < from.length; i++)
                SizedBox(
                  height: rows[i].$1,
                  child: Row(
                    children: [
                      if (from[i].person != null) ...[
                        from[i].person!,
                        const SizedBox(width: ComicSpace.close),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              from[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: nameStyle,
                            ),
                            Text(
                              from[i].figure ??
                                  RawWidgetsLocalizations.of(context)
                                      .formatFigure(from[i].amount),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: comicTextStyle(
                                t.type.data.copyWith(
                                  color: from[i].isCurrentUser
                                      ? c.primaryText
                                      : c.text,
                                ),
                                look,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          middle: CustomPaint(
            painter: _FlowArt(
              rows: rows,
              stack: stack,
              fill: c.shade,
              you: c.primary,
              line: (look.sideColor ?? look.side?.color ?? c.darkModeLine),
              mine: [for (final f in from) f.isCurrentUser],
              rtl: rtl,
            ),
          ),
          right: Row(
            children: [
              // The ribbons' end stands on a bar on a desktop; a phone hasn't the room.
              if (t.desk) ...[
                Container(
                  width: 14,
                  height: math.max(stack, 1),
                  color: (look.sideColor ?? look.side?.color ?? c.darkModeLine),
                ),
                const SizedBox(width: ComicSpace.close),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (intoPerson != null) ...[
                      intoPerson!,
                      const SizedBox(height: ComicSpace.tight),
                    ],
                    Text(
                      into,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: destinationStyle,
                    ),
                    if (intoFigure != null)
                      SizedBox(
                        height: popH,
                        // The figure is wider than its column on purpose: the burst stands over the ribbons' end.
                        child: OverflowBox(
                          alignment: AlignmentDirectional.centerEnd,
                          maxWidth: popW,
                          maxHeight: popH,
                          child: ComicPop(
                            intoFigure!,
                            width: popW,
                            height: popH,
                            size: figureSize,
                            seed: 14,
                            plate: true,
                          ),
                        ),
                      ),
                  ],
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicFlowFrom>('from', from))
      ..add(StringProperty('into', into))
      ..add(StringProperty('intoFigure', intoFigure, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicPerson>(
          'intoPerson',
          intoPerson,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('perUnit', perUnit, defaultValue: null));
  }
}

class _ThreeCells extends StatelessWidget {
  const _ThreeCells({
    required this.leftWidth,
    required this.rightWidth,
    required this.height,
    required this.left,
    required this.middle,
    required this.right,
  });
  final double leftWidth, rightWidth, height;
  final Widget left, middle, right;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: leftWidth, child: left),
        Expanded(child: middle),
        SizedBox(width: rightWidth, child: right),
      ],
    ),
  );
}

/// The colour and the pattern of a [ComicShare].
enum ComicShareFill {
  /// The yellow of captions.
  lamp,

  /// Dots in the second colour.
  dots,

  /// Larger dots in the second colour.
  denseDots,

  /// Dots in [ComicColors.drama].
  dramaDots,

  /// The accent colour.
  primary,
}

/// A share of a [ComicShares].
class ComicShare {
  /// A share with [label] and [amount].
  const ComicShare(
    this.label,
    this.amount, {
    this.figure,
    this.note,
    this.fill,
  });

  /// {@macro comic.label}
  final String label;

  /// The amount.
  final num amount;

  /// The text of the amount; when null, [ComicShares.formatValue] writes it.
  final String? figure;

  /// A quieter text below the label.
  final String? note;

  /// The colour and the pattern. When null, the shares take them in turn.
  final ComicShareFill? fill;

  @override
  bool operator ==(Object other) =>
      other is ComicShare &&
      other.label == label &&
      other.amount == amount &&
      other.figure == figure &&
      other.note == note &&
      other.fill == fill;

  @override
  int get hashCode => Object.hash(label, amount, figure, note, fill);
}

ComicShareFill _shareInk(List<ComicShare> parts, int i) =>
    parts[i].fill ?? ComicShareFill.values[i % ComicShareFill.values.length];

// The strip and its parts, each from its start to its end of the whole. The picked part comes off the strip and stands on
// its print, as a slice comes out of a pie.
class _SharesPainter extends CustomPainter {
  _SharesPainter(
    this.parts,
    this.c,
    this.dpr,
    this.rtl,
    this.screen, {
    required this.places,
    required this.picked,
    required this.lift,
    required this.print,
  });
  final ComicScreen screen;
  final List<ComicShare> parts;
  final ComicColors c;
  final double dpr;
  final bool rtl;

  // Where each part starts and how much of the whole it takes, the free part last.
  final List<(double, double)> places;
  final int? picked;
  final Offset lift, print;

  @override
  void paint(Canvas canvas, Size s) {
    final inner = (Offset.zero & s).deflate(3);
    canvas.drawRect(inner, comicFillPaint(c.card));
    Rect placeOf(int i) {
      final (start, share) = places[i];
      final w = inner.width * share;
      final at = inner.width * start;
      final left = rtl ? inner.right - at - w : inner.left + at;
      return Rect.fromLTWH(left, inner.top, w, inner.height);
    }

    void fill(Rect r, int i) {
      if (i < parts.length) {
        _paintShareInk(canvas, r, _shareInk(parts, i), c, dpr, screen);
      } else {
        canvas.drawRect(r, comicFillPaint(c.card));
      }
    }

    for (var i = 0; i < places.length; i++) {
      if (places[i].$2 <= 0) continue;
      final r = placeOf(i);
      fill(r, i);
      if (i > 0) {
        final x = rtl ? r.right : r.left;
        canvas.drawLine(
          Offset(x, inner.top),
          Offset(x, inner.bottom),
          comicStrokePaint(c.darkModeLine, 2.5),
        );
      }
    }
    canvas.drawRect(
      (Offset.zero & s).deflate(1.5),
      comicStrokePaint(c.darkModeLine, 3),
    );
    if (picked case final at? when at < places.length && places[at].$2 > 0) {
      final r = placeOf(at).inflate(1.5);
      canvas.drawRect(
        r.inflate(1.5).shift(print),
        comicFillPaint(c.darkModeLine),
      );
      final up = r.shift(lift);
      fill(up, at);
      canvas.drawRect(up, comicStrokePaint(c.darkModeLine, 3));
    }
  }

  @override
  bool shouldRepaint(_SharesPainter o) =>
      !listEquals(o.parts, parts) ||
      !listEquals(o.places, places) ||
      o.picked != picked ||
      o.lift != lift ||
      o.print != print ||
      o.c != c ||
      o.dpr != dpr ||
      o.rtl != rtl ||
      o.screen != screen;
}

void _paintShareInk(
  Canvas canvas,
  Rect r,
  ComicShareFill ink,
  ComicColors c,
  double dpr,
  ComicScreen screen,
) {
  switch (ink) {
    case ComicShareFill.lamp:
      canvas.drawRect(r, comicFillPaint(c.caption));
    case ComicShareFill.dots:
      canvas.drawRect(r, comicFillPaint(c.card));
      screen.paint(canvas, r, c.shade, dpr: dpr, pitch: 7, radius: 1.6);
    case ComicShareFill.denseDots:
      canvas.drawRect(r, comicFillPaint(c.card));
      screen.paint(canvas, r, c.shade, dpr: dpr, pitch: 7, radius: 2.4);
    case ComicShareFill.dramaDots:
      canvas.drawRect(r, comicFillPaint(c.card));
      screen.paint(canvas, r, c.drama, dpr: dpr, pitch: 7, radius: 1.6);
    case ComicShareFill.primary:
      canvas.drawRect(r, comicFillPaint(c.primary));
  }
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.ink, this.c, this.dpr, this.screen);
  final ComicScreen screen;
  // Null: the free part, bare paper.
  final ComicShareFill? ink;
  final ComicColors c;
  final double dpr;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.save();
    canvas.clipRect(r);
    if (ink case final ink?) {
      _paintShareInk(canvas, r, ink, c, dpr, screen);
    } else {
      canvas.drawRect(r, comicFillPaint(c.card));
    }
    canvas.restore();
    canvas.drawRect(r.deflate(1), comicStrokePaint(c.darkModeLine, 2));
  }

  @override
  bool shouldRepaint(_SwatchPainter o) =>
      o.ink != ink || o.c != c || o.dpr != dpr || o.screen != screen;
}

/// A bar of shares that make a whole, such as a budget, with a legend below it.
///
/// The pointer, a touch or the arrow keys pick a share, and
/// [onActivePartChanged] is called with it.
///
/// ```dart
/// ComicShares(stamp: 'Paid', parts: const [ComicShare('Rent', 540, figure: '€540', fill: ComicShareFill.lamp), ComicShare('Food', 156, figure: '€156')])
/// ```
class ComicShares extends StatelessWidget {
  /// A bar of [parts].
  const ComicShares({
    super.key,
    this.style,
    required this.parts,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.onActivePartChanged,
    this.semanticLabel,
    this.stamp,
    this.scaleStart,
    this.scaleEnd,
    this.scaleNote,
  });

  /// Its style, over [ComicComponentThemes.chartStyle].
  ///
  /// Doesn't use `backgroundColor`, `sideColor`, `side`, `shape`,
  /// `borderRadius`, `corners` and `padding`.
  final ComicStyle? style;

  /// The shares, in order.
  final List<ComicShare> parts;

  /// The whole; the sum of [parts] when null. What is left over stays empty.
  final double? total;

  /// The name of what is left over, for the legend; null leaves it out.
  final String? freeLabel;

  /// Writes an amount whose part has no [ComicShare.figure]; as a plain number
  /// when null.
  final String Function(double value)? formatValue;

  /// Called with the index of the picked share, or null. What is left over
  /// comes after the last share.
  final ValueChanged<int?>? onActivePartChanged;

  /// The name for a screen reader; [stamp] and the texts of the scale when
  /// null.
  final String? semanticLabel;

  /// A short text on the first share.
  final String? stamp;

  /// The text below the start of the bar.
  final String? scaleStart;

  /// The text below the end of the bar.
  final String? scaleEnd;

  /// The text below the middle of the bar.
  final String? scaleNote;

  // An amount in the part's own figure, where it gives one.
  String _figure(BuildContext context, double v) {
    for (final part in parts) {
      if (part.amount.toDouble() == v && part.figure != null) {
        return part.figure!;
      }
    }
    return formatValue?.call(v) ??
        RawWidgetsLocalizations.of(context).formatFigure(v);
  }

  @override
  Widget build(BuildContext context) {
    if (parts.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final direction = Directionality.of(context);
    final lift = -t.print.step(comicFocusLift * t.depth, direction);
    final print = t.print.step(3 * t.depth, direction);
    final scaleStyle = comicTextStyle(
      t.type.text(
        12,
        1.2,
        weight: FontWeight.w800,
        color: c.textSecondary,
        tracking: .04,
      ),
      look,
    );
    Widget swatch(ComicShareFill? ink) =>
        CustomPaint(painter: _SwatchPainter(ink, c, dpr, t.screen));
    return RawChartBounds(
      minWidth: 96,
      child: comicSized(
        look,
        RawPartsMeter(
          parts: [
            for (final part in parts)
              RawMeterPart(
                part.note == null ? part.label : '${part.label}, ${part.note}',
                part.amount.toDouble(),
              ),
          ],
          total: total,
          freeLabel: freeLabel,
          formatValue: (value) => _figure(context, value),
          semanticLabel:
              semanticLabel ??
              [stamp, scaleStart, scaleNote, scaleEnd].nonNulls.join(', '),
          onActivePartChanged: onActivePartChanged,
          motion: RawMotion.timed(
            duration: t.motion.move,
            curve: t.motion.standard,
          ),
          builder: (context, details) => ComicColumn(
            children: [
              RawPartsMeterBar(
                child: SizedBox(
                  height: 54,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final share = details.parts.first.share;
                      return Stack(
                        clipBehavior: Clip.none,
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _SharesPainter(
                              parts,
                              c,
                              dpr,
                              direction == TextDirection.rtl,
                              t.screen,
                              places: [
                                for (final part in [
                                  ...details.parts,
                                  ?details.free,
                                ])
                                  (part.start, part.share),
                              ],
                              picked: details.active,
                              lift: lift,
                              print: print,
                            ),
                          ),
                          if (stamp != null)
                            PositionedDirectional(
                              start: 3,
                              width: math.max(0.0, (box.maxWidth - 6) * share),
                              top: 0,
                              bottom: 0,
                              child: Transform.translate(
                                offset: details.active == 0
                                    ? lift
                                    : Offset.zero,
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: ComicStamp(stamp!),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (scaleStart != null || scaleEnd != null || scaleNote != null)
                Padding(
                  padding: const EdgeInsets.only(top: ComicSpace.close),
                  // The scale's words grow at most 1.3 times with the reader's text. With no note between them, the start
                  // takes what the end leaves, never less than its longest word, so each wraps only between words.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: comicScaleLabelsMost,
                    child: scaleNote == null
                        ? ComicFitRow(
                            fill: 0,
                            children: [
                              Text(scaleStart ?? '', style: scaleStyle),
                              Text(
                                scaleEnd ?? '',
                                style: scaleStyle,
                                textAlign: TextAlign.end,
                              ),
                            ],
                          )
                        : ComicFitRow(
                            fill: 1,
                            fillShare: .34,
                            children: [
                              Text(scaleStart ?? '', style: scaleStyle),
                              Text(
                                scaleNote!,
                                style: scaleStyle,
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                scaleEnd ?? '',
                                style: scaleStyle,
                                textAlign: TextAlign.end,
                              ),
                            ],
                          ),
                  ),
                ),
              const SizedBox(height: ComicSpace.near),
              for (var i = 0; i < parts.length; i++)
                RawPartsMeterItem(
                  index: i,
                  child: _KeyRow(
                    parts[i].label,
                    parts[i].figure ?? details.parts[i].valueText,
                    note: parts[i].note,
                    first: i == 0,
                    picked: details.active == i,
                    swatch: swatch(_shareInk(parts, i)),
                  ),
                ),
              if (details.free case final free? when freeLabel != null)
                RawPartsMeterItem(
                  index: parts.length,
                  child: _KeyRow(
                    free.label,
                    free.valueText,
                    first: false,
                    picked: details.active == parts.length,
                    swatch: swatch(null),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicShare>('parts', parts))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('stamp', stamp, defaultValue: null))
      ..add(StringProperty('scaleStart', scaleStart, defaultValue: null))
      ..add(StringProperty('scaleEnd', scaleEnd, defaultValue: null))
      ..add(StringProperty('scaleNote', scaleNote, defaultValue: null));
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow(
    this.label,
    this.figure, {
    this.note,
    required this.first,
    required this.picked,
    required this.swatch,
  });
  final String label, figure;
  final String? note;
  final bool first, picked;
  final Widget swatch;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(top: BorderSide(color: c.divider, width: 2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ComicSpace.close),
        child: ComicHighlight(
          states: picked ? const {WidgetState.hovered} : const {},
          shape: t.shapes.small,
          ring: false,
          child: ComicFitRow(
            fill: 1,
            children: [
              SizedBox(width: 18, height: 18, child: swatch),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: t.type.text(14, 1.25, weight: FontWeight.w700),
                  ),
                  if (note case final note?)
                    Text(
                      note,
                      style: t.type.text(
                        12,
                        1.3,
                        weight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
              Text(figure, style: t.type.number(24)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A column of a [ComicUnits].
class ComicUnitColumn {
  /// A column with [label] and [count] boxes.
  const ComicUnitColumn(this.label, this.count, {this.now = false})
    : assert(count >= 0, 'a column\'s count is never below nothing');

  /// {@macro comic.label}
  final String label;

  /// The number of boxes.
  final int count;

  /// Whether it is the current one, such as this month. It is then highlighted.
  final bool now;
}

class _UnitPainter extends CustomPainter {
  _UnitPainter(this.fill, this.dot, this.line, this.dpr, this.screen);
  final ComicScreen screen;
  final Color fill, dot, line;
  final double dpr;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(r, comicFillPaint(fill));
    screen.paint(
      canvas,
      r.deflate(2).shift(const Offset(1, 1)),
      dot,
      dpr: dpr,
      pitch: 6,
      radius: 1.3,
      staggered: false,
      rowFactor: 1,
    );
    canvas.drawRect(r.deflate(1), comicStrokePaint(line, 2));
  }

  @override
  bool shouldRepaint(_UnitPainter o) =>
      o.fill != fill ||
      o.dot != dot ||
      o.line != line ||
      o.dpr != dpr ||
      o.screen != screen;
}

/// Columns of small boxes, one box for each thing, such as the books read in
/// each month.
///
/// On a phone there is space for about 14 columns.
///
/// ```dart
/// ComicUnits(const [ComicUnitColumn('Oct', 2), ComicUnitColumn('Nov', 3, now: true)])
/// ```
class ComicUnits extends StatelessWidget {
  /// A chart of [columns].
  const ComicUnits(this.columns, {super.key, this.style});

  /// Its style, over [ComicComponentThemes.chartStyle].
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final ComicStyle? style;

  /// The columns, in order.
  final List<ComicUnitColumn> columns;
  @override
  Widget build(BuildContext context) {
    if (columns.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    final tall = t.desk ? 162.0 : 118.0;
    final most = columns.map((e) => e.count).reduce(math.max);
    // Past the height, boxes shrink, then lose their gaps, then a box is a line: the tallest column always fits.
    final roomy = most <= 0 ? 26.0 : (tall - 3 * (most - 1)) / most;
    final gapBetween = roomy >= 4 ? 3.0 : 1.0;
    final unit = math.max(
      1.0,
      math.min(
        t.desk ? 36.0 : 26.0,
        most <= 0 ? 26.0 : (tall - gapBetween * (most - 1)) / most,
      ),
    );
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final label = comicTextStyle(
      t.type.text(
        11,
        1.2,
        weight: FontWeight.w800,
        color: c.textSecondary,
        tracking: .03,
      ),
      look,
    );
    return RawChartBounds(
      minWidth: columns.length * 16,
      child: comicSized(
        look,
        ComicEqualRow(
          flex: List.filled(columns.length, 1),
          gap: t.desk ? 8 : 4,
          children: [
            for (final col in columns)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: tall,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.bottomCenter,
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < col.count; i++) ...[
                              if (i > 0) SizedBox(height: gapBetween),
                              SizedBox(
                                height: unit,
                                child: CustomPaint(
                                  painter: _UnitPainter(
                                    col.now ? c.caption : c.shadeTint,
                                    col.now ? c.lampDot : c.shade,
                                    (look.sideColor ??
                                        look.side?.color ??
                                        c.darkModeLine),
                                    dpr,
                                    t.screen,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: ComicSpace.tight),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      upperCaseFor(
                        col.label,
                        Localizations.maybeLocaleOf(context),
                      ),
                      semanticsLabel: col.label,
                      maxLines: 1,
                      style: label,
                    ),
                  ),
                  Text(
                    RawWidgetsLocalizations.of(context).formatFigure(col.count),
                    textAlign: TextAlign.center,
                    style: comicTextStyle(t.type.data, look),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicUnitColumn>('columns', columns))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A slice of a [ComicPieChart].
class ComicSlice {
  /// A slice with [label] and [amount].
  const ComicSlice(this.label, this.amount, {this.figure, this.share});

  /// {@macro comic.label}
  final String label;

  /// The amount.
  final num amount;

  /// The text of the amount; the number when null.
  final String? figure;

  /// Its share as text, such as "25%".
  final String? share;

  @override
  bool operator ==(Object other) =>
      other is ComicSlice &&
      other.label == label &&
      other.amount == amount &&
      other.figure == figure &&
      other.share == share;

  @override
  int get hashCode => Object.hash(label, amount, figure, share);
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.slices, this.c, this.dpr, {this.angles, this.at, this.keys});
  final List<ComicSlice> slices;
  final ComicColors c;
  final double dpr;

  /// The start and the size of each slice; when null, they start at the top.
  final List<(double, double)>? angles;

  /// The index of the slice that is moved out; the first when null.
  final int? at;

  /// How a slice with the keyboard focus looks; null for none.
  final ComicKeysMark? keys;

  @override
  void paint(Canvas canvas, Size s) {
    // The ring's radius, and the room round it for the pulled slice (7) and the rim.
    const r = 82.0, room = 9.0, cx = r + room, cy = r + room;
    final k = s.width / (2 * (r + room));
    canvas.save();
    canvas.scale(k);
    final total = slices.fold<num>(0, (a, b) => a + b.amount);
    if (total <= 0) {
      canvas.drawCircle(const Offset(cx, cy), r, comicFillPaint(c.track));
      canvas.drawCircle(
        const Offset(cx, cy),
        r,
        comicStrokePaint(c.darkModeLine, 3.4),
      );
      canvas.restore();
      return;
    }
    final inks = c.series;
    final pulled = at ?? 0;
    Path slice(int i, double start, double sweep, Offset shift) {
      final mid = start + sweep / 2;
      final off = i == pulled ? 7.0 : 0.0;
      final o =
          Offset(cx + off * math.cos(mid), cy + off * math.sin(mid)) + shift;
      final box = Rect.fromCircle(center: o, radius: r);
      final p = Path();
      if (sweep.abs() >= 2 * math.pi - 1e-6) return p..addOval(box);
      return p
        ..moveTo(o.dx, o.dy)
        ..arcTo(box, start, sweep, false)
        ..close();
    }

    final arcs = <(double, double)>[];
    var a = -math.pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final given = angles != null && i < angles!.length ? angles![i] : null;
      final sweep = given?.$2 ?? 2 * math.pi * slices[i].amount / total;
      arcs.add((given?.$1 ?? a, sweep));
      a += sweep;
    }
    // The pulled slice is drawn last, over its neighbours' edges.
    for (final i in [
      for (var i = 0; i < slices.length; i++)
        if (i != pulled) i,
      if (pulled < slices.length) pulled,
    ]) {
      final (start, sweep) = arcs[i];
      final pop = i == pulled ? keys : null;
      if (pop != null && pop.ring == null) {
        // Under the keys it lifts off a hard print of its outline.
        canvas.drawPath(
          slice(i, start, sweep, pop.print / k),
          comicFillPaint(pop.ink),
        );
      }
      final p = slice(i, start, sweep, (pop?.lift ?? Offset.zero) / k);
      canvas.drawPath(p, comicFillPaint(inks[i % inks.length]));
      canvas.drawPath(
        p,
        comicStrokePaint(c.darkModeLine, 3.4)..strokeJoin = StrokeJoin.round,
      );
      final ring = pop?.ring;
      if (ring != null) {
        // A ring of the focus colour round it, over its outline.
        canvas.drawPath(
          p,
          comicStrokePaint(ring, 3.4 + 2 * pop!.width / k)
            ..strokeJoin = StrokeJoin.round,
        );
        canvas.drawPath(p, comicFillPaint(inks[i % inks.length]));
        canvas.drawPath(
          p,
          comicStrokePaint(c.darkModeLine, 3.4)..strokeJoin = StrokeJoin.round,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PiePainter o) =>
      !listEquals(o.slices, slices) ||
      o.c != c ||
      o.dpr != dpr ||
      !listEquals(o.angles, angles) ||
      o.at != at ||
      o.keys != keys;
}

/// A pie chart with a text in the middle and a legend.
///
/// The pointer, a touch or the arrow keys pick a slice and show its value in
/// the middle. Up to six slices have colours of their own.
///
/// ```dart
/// ComicPieChart(centre: '417', unit: 'kcal', slices: const [ComicSlice('Carbs', 200, figure: '200', share: '48%'), ComicSlice('Fat', 99, figure: '99', share: '24%')])
/// ```
class ComicPieChart extends StatelessWidget {
  /// A pie chart of [slices].
  const ComicPieChart({
    super.key,
    this.style,
    required this.slices,
    this.centre,
    this.unit,
    this.semanticLabel,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// Its style, over [ComicComponentThemes.chartStyle].
  final ComicStyle? style;

  /// The slices.
  final List<ComicSlice> slices;

  /// The text in the middle, such as the total.
  final String? centre;

  /// A smaller text below [centre], such as the unit.
  final String? unit;

  /// The name for a screen reader; [centre] and [unit] when null.
  final String? semanticLabel;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Category"; null for
  /// none.
  final String? labelHeader;

  String get _name =>
      semanticLabel ?? [centre, unit].whereType<String>().join(' ');

  List<RawPieSlice> get _raw => [
    for (final s in slices)
      RawPieSlice(label: s.label, value: s.amount.toDouble()),
  ];

  // A value in the slice's own figure, where it gives one.
  String Function(double)? _figure(BuildContext context) =>
      slices.any((s) => s.figure != null)
      ? (v) {
          for (final s in slices) {
            if (s.amount.toDouble() == v && s.figure != null) return s.figure!;
          }
          return RawWidgetsLocalizations.of(context).formatFigure(v);
        }
      : null;

  @override
  Widget build(BuildContext context) => ComicChartTableFrame(
    toggle: showTableToggle,
    table: () => RawChartTable.slices(
      slices: _raw,
      formatValue: _figure(context),
      xHeader: labelHeader ?? '',
      semanticLabel: _name,
      cellBuilder: comicChartTableCell,
    ),
    chart: (showTable) => ListenableBuilder(
      // The words' room is measured again when a font arrives.
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => _pie(context, showTable),
    ),
  );

  Widget _pie(BuildContext context, VoidCallback showTable) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    // The pie's box holds its ring, its rim and the first slice's pull and nothing more, so the ring starts on the
    // column's edge; the ring is drawn as large as before.
    final size = t.desk ? 146.0 : 128.0;
    final inks = c.series;
    // ui_core's pie picks the slice under a pointer or a finger, steps it
    // with the keys and reads each to a screen reader; the pick pulls out and
    // reads in the middle.
    final pie = comicOwnSize(
      width: size,
      height: size,
      alignment: AlignmentDirectional.center,
      child: RawPieChart(
        slices: _raw,
        semanticLabel: _name,
        formatValue: _figure(context),
        onShowTable: showTable,
        padding: EdgeInsets.all(9 * size / 182),
        builder: (context, d) {
          final keys = d.states.contains(WidgetState.focused);
          final at = d.active ?? (keys && slices.isNotEmpty ? 0 : null);
          final picked = at == null ? null : slices[at];
          final top = picked == null
              ? centre
              : picked.figure ??
                    RawWidgetsLocalizations.of(context)
                        .formatFigure(picked.amount);
          final under = picked == null ? unit : picked.label;
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _PiePainter(
                    slices,
                    c,
                    MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
                    angles: [
                      for (final s in d.slices) (s.startAngle, s.sweepAngle),
                    ],
                    at: at,
                    keys: keys ? ComicKeysMark.of(context) : null,
                  ),
                ),
              ),
              if (top != null)
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: look.backgroundColor ?? c.paper,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          (look.sideColor ??
                          look.side?.color ??
                          c.darkModeLine),
                      width: 3,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          const EdgeInsets.all(ComicSpace.tight),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            upperCaseFor(
                              top,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: top,
                            style: comicTextStyle(
                              t.type.letter(
                                24,
                                lineHeight: 1,
                                color: c.onPaper,
                                tracking: .02,
                              ),
                              look,
                            ),
                          ),
                          if (under != null)
                            Text(
                              upperCaseFor(
                                under,
                                Localizations.maybeLocaleOf(context),
                              ),
                              semanticsLabel: under,
                              style: comicTextStyle(
                                t.type.text(
                                  11,
                                  1,
                                  weight: FontWeight.w800,
                                  color: c.onPaper,
                                  tracking: .06,
                                ),
                                look,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    final labelStyle = comicTextStyle(
      t.type.text(14, 1.25, weight: FontWeight.w700),
      look,
    );
    final shareStyle = comicTextStyle(
      t.type.text(12, 1.2, weight: FontWeight.w700, color: c.textSecondary),
      look,
    );
    double textWidth(String words, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: words, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final shareWidth = slices.fold<double>(
      32,
      (width, slice) =>
          math.max(width, textWidth(slice.share ?? '', shareStyle)),
    );
    final legendWidth = slices.fold<double>(
      0,
      (width, slice) => math.max(
        width,
        16 +
            8 +
            textWidth(slice.label, labelStyle) +
            8 +
            textWidth(
              slice.figure ??
                  RawWidgetsLocalizations.of(context)
                      .formatFigure(slice.amount),
              t.type.data,
            ) +
            (slice.share == null ? 0 : 5 + shareWidth),
      ),
    );
    // The key is read once, as the chart's slices.
    final key = ExcludeSemantics(
      child: ComicColumn(
        children: [
          for (var i = 0; i < slices.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: ComicSpace.tight),
              child: ComicFitRow(
                fill: 1,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: ShapeDecoration(
                      color: inks[i % inks.length],
                      shape:
                          comicShapeOr(
                            look,
                            t.shapes.small,
                            t,
                            RawCorner.small,
                          ).copyWith(
                            side: BorderSide(
                              color:
                                  (look.sideColor ??
                                  look.side?.color ??
                                  c.darkModeLine),
                              width: 2,
                            ),
                          ),
                    ),
                  ),
                  Text(slices[i].label, style: labelStyle),
                  // The share drops under a figure it doesn't fit beside.
                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: ComicSpace.tight,
                    children: [
                      Text(
                        slices[i].figure ??
                            RawWidgetsLocalizations.of(context)
                                .formatFigure(slices[i].amount),
                        style: comicTextStyle(t.type.data, look),
                      ),
                      if (slices[i].share != null)
                        SizedBox(
                          width: shareWidth,
                          child: Text(
                            slices[i].share!,
                            textAlign: TextAlign.end,
                            style: shareStyle,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    return comicSized(
      look,
      LayoutBuilder(
        builder: (context, box) {
          final beside =
              t.desk &&
              (!box.hasBoundedWidth || box.maxWidth >= size + 14 + legendWidth);
          return beside
              ? Row(
                  children: [
                    pie,
                    const SizedBox(width: ComicSpace.gap),
                    Expanded(child: key),
                  ],
                )
              : ComicColumn(
                  gap: 12,
                  children: [
                    Center(heightFactor: 1, child: pie),
                    key,
                  ],
                );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicSlice>('slices', slices))
      ..add(StringProperty('centre', centre, defaultValue: null))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// Steps or times in a row, each as wide as its amount.
///
/// When a step has no space for its label, the label is below the bar.
///
/// ```dart
/// ComicSegments(const [8, 5, 2, 5, 45, 5], long: 4)
/// ```
class ComicSegments extends StatelessWidget {
  /// A bar with a step for each of [amounts].
  const ComicSegments(
    this.amounts, {
    super.key,
    this.style,
    this.long,
    this.labels,
    this.scaleStart,
    this.scaleEnd,
    this.scaleNote,
  });

  /// Its style, over [ComicComponentThemes.chartStyle].
  final ComicStyle? style;

  /// The amounts, in order.
  final List<num> amounts;

  /// The index of the step to highlight, usually the longest; null for none.
  final int? long;

  /// The labels of the steps; when null, their numbers, starting with 1.
  final List<String>? labels;

  /// The text below the start of the bar.
  final String? scaleStart;

  /// The text below the end of the bar.
  final String? scaleEnd;

  /// The text below the middle of the bar.
  final String? scaleNote;

  /// The space on each side of a label in the bar.
  static const double labelPadding = 4;

  /// The width of the line between two steps.
  static const double _rule = 2.5;

  String _label(BuildContext context, int i) =>
      labels != null && i < labels!.length
      ? labels![i]
      : RawWidgetsLocalizations.of(context).formatFigure(i + 1);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The words' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _segments(context),
  );

  Widget _segments(BuildContext context) {
    if (amounts.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final c = t.colors;
    final total = amounts.fold<num>(0, (a, b) => a + b);
    final flex = [
      for (final a in amounts)
        total <= 0 ? 1 : math.max(1, (1000 * a / total).round()),
    ];
    final flexSum = flex.fold<int>(0, (a, b) => a + b);
    final scale = comicTextStyle(
      t.type.text(
        12,
        1.2,
        weight: FontWeight.w800,
        color: c.textSecondary,
        tracking: .04,
      ),
      look,
    );
    TextStyle inBar(int i) => comicTextStyle(
      t.type.letter(
        16,
        lineHeight: 1,
        color: i == long ? c.onCaption : c.onPaper,
      ),
      look,
    );
    final under = comicTextStyle(
      t.type.letter(13, lineHeight: 1, color: c.text),
      look,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    double widthOf(String words, TextStyle style) {
      final p = TextPainter(
        text: TextSpan(text: words, style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    return RawChartBounds(
      minWidth: 96,
      child: comicSized(
        look,
        LayoutBuilder(
          builder: (context, box) {
            // The bar's border and padding take 3 + 3 each side; the blocks share the rest by their amounts, as the Row lays them.
            final inner = math.max(0.0, box.maxWidth - 12);
            final widths = [for (final f in flex) inner * f / flexSum];
            final fits = [
              for (var i = 0; i < amounts.length; i++)
                widths[i] - (i == 0 ? 0 : _rule) >=
                    widthOf(_label(context, i), inBar(i)) + 2 * labelPadding,
            ];
            // A number left out of the bar goes to the key under it, with the
            // block's own swatch and amount, so it is read in order rather than
            // found loose under a sliver.
            final left = [
              for (var i = 0; i < amounts.length; i++)
                if (!fits[i]) i,
            ];
            String amount(num a) =>
                RawWidgetsLocalizations.of(context).formatFigure(a);
            return ComicColumn(
              children: [
                Container(
                  margin: const EdgeInsets.only(
                    top: ComicSpace.tight,
                    bottom: ComicSpace.close,
                  ),
                  height: 30,
                  decoration: ShapeDecoration(
                    color: (look.backgroundColor ?? c.inactive),
                    shape:
                        comicShapeOr(
                          look,
                          ComicTheme.of(context).shapes.capsule,
                          ComicTheme.of(context),
                          RawCorner.extraSmall,
                        ).copyWith(
                          side: BorderSide(
                            color:
                                (look.sideColor ??
                                look.side?.color ??
                                c.darkModeLine),
                            width: 3,
                          ),
                        ),
                  ),
                  child: Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(ComicSpace.nib),
                    // The parts sit inside the track's own outline, concentric with it.
                    child: ClipPath(
                      clipper: ShapeBorderClipper(
                        shape: comicInsetShape(
                          comicShapeOr(
                            look,
                            ComicTheme.of(context).shapes.capsule,
                            ComicTheme.of(context),
                            RawCorner.extraSmall,
                          ),
                          6,
                        ),
                        textDirection: Directionality.of(context),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < amounts.length; i++)
                            Expanded(
                              flex: flex[i],
                              child: _Segment(
                                lit: i == long,
                                first: i == 0,
                                label: fits[i] ? _label(context, i) : null,
                                style: inBar(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (scaleStart != null || scaleEnd != null || scaleNote != null)
                  ComicFitRow(
                    fill: 1,
                    fillShare: .34,
                    children: [
                      Text(scaleStart ?? '', style: scale),
                      Text(
                        scaleNote ?? '',
                        style: scale,
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        scaleEnd ?? '',
                        style: scale,
                        textAlign: TextAlign.end,
                      ),
                    ],
                  ),
                // The key comes after the scale, which belongs to the bar's ends.
                if (left.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: ComicSpace.close),
                    child: Wrap(
                      spacing: ComicSpace.gap,
                      runSpacing: ComicSpace.close,
                      children: [
                        for (final i in left)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: ShapeDecoration(
                                  color: i == long
                                      ? c.caption
                                      : (look.backgroundColor ?? c.inactive),
                                  shape:
                                      comicShapeOr(
                                        look,
                                        t.shapes.small,
                                        t,
                                        RawCorner.small,
                                      ).copyWith(
                                        side: BorderSide(
                                          color:
                                              (look.sideColor ??
                                              look.side?.color ??
                                              c.darkModeLine),
                                          width: 1.5,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(width: ComicSpace.close),
                              Flexible(
                                child: Wrap(
                                  spacing: ComicSpace.close,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(_label(context, i), style: under),
                                    Text(amount(amounts[i]), style: scale),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<num>('amounts', amounts))
      ..add(IntProperty('long', long, defaultValue: null))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(StringProperty('scaleStart', scaleStart, defaultValue: null))
      ..add(StringProperty('scaleEnd', scaleEnd, defaultValue: null))
      ..add(StringProperty('scaleNote', scaleNote, defaultValue: null));
  }
}

/// A step of a [ComicSegments].
class _Segment extends StatelessWidget {
  const _Segment({
    required this.lit,
    required this.first,
    required this.label,
    required this.style,
  });
  final bool lit, first;
  final String? label;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final c = ComicTheme.of(context).colors;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: lit ? c.caption : c.inactive,
        border: first
            ? null
            : BorderDirectional(
                start: BorderSide(
                  color: c.darkModeLine,
                  width: ComicSegments._rule,
                ),
              ),
      ),
      child: label == null ? null : Text(label!, maxLines: 1, style: style),
    );
  }
}

class _CellPainter extends CustomPainter {
  _CellPainter(this.fill, this.dot, this.dpr, this.screen);
  final ComicScreen screen;
  final Color fill;
  final Color? dot;
  final double dpr;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(r, comicFillPaint(fill));
    if (dot != null) {
      screen.paint(
        canvas,
        r,
        dot!,
        dpr: dpr,
        pitch: 6,
        radius: 1.3,
        staggered: false,
        rowFactor: 1,
      );
    }
  }

  @override
  bool shouldRepaint(_CellPainter o) =>
      o.fill != fill || o.dot != dot || o.dpr != dpr || o.screen != screen;
}

/// Progress in steps, as a row of cells: [completed] cells are filled, and
/// [started] cells after them have a pattern.
///
/// It is best for 8 to 20 steps.
///
/// ```dart
/// ComicProgressCells(total: 8, completed: 4, started: 2)
/// ```
class ComicProgressCells extends StatelessWidget {
  /// A row with [total] cells.
  const ComicProgressCells({
    super.key,
    this.style,
    required this.total,
    required this.completed,
    this.started = 0,
  });

  /// Its style, over [ComicComponentThemes.progressStyle].
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final ComicStyle? style;

  /// The number of cells.
  final int total;

  /// The number of steps that are done.
  final int completed;

  /// The number of steps that are started but not done.
  final int started;
  @override
  Widget build(BuildContext context) {
    if (total <= 0) return const SizedBox.shrink();
    final c = ComicTheme.of(context).colors;
    final look = comicStyleOf([
      style,
      ComicTheme.of(context).components.progressStyle,
    ], const {});
    final cell = comicShapeOr(
      look,
      ComicTheme.of(context).shapes.small,
      ComicTheme.of(context),
      RawCorner.small,
    );
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return RawChartBounds(
      minWidth: total * 12,
      child: ComicEqualRow(
        flex: List.filled(total, 1),
        gap: 4,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              height: 16,
              decoration: ShapeDecoration(
                shape: cell.copyWith(
                  side:
                      look.side ??
                      BorderSide(
                        color: look.sideColor ?? c.darkModeLine,
                        width: 2,
                      ),
                ),
              ),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(ComicSpace.fine),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: comicInsetShape(cell, 4),
                    textDirection: Directionality.of(context),
                  ),
                  child: CustomPaint(
                    painter: _CellPainter(
                      i < completed
                          ? look.backgroundColor ?? c.caption
                          : i < completed + started
                          ? c.shadeTint
                          : c.inactive,
                      i >= completed && i < completed + started
                          ? c.shade
                          : null,
                      dpr,
                      ComicTheme.of(context).screen,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('total', total))
      ..add(IntProperty('completed', completed))
      ..add(IntProperty('started', started, defaultValue: 0));
  }
}

// Whether [text]'s first letter or digit with a direction of its own reads right to left (Hebrew, Arabic and its
// digits, Syriac, Thaana, N'Ko), as the bidi algorithm takes a paragraph's direction from it.
bool _startsRightToLeft(String text) => _rightToLeftStart.hasMatch(text);

final RegExp _rightToLeftStart = RegExp(
  '^[^A-Za-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02B8\u0300-\u0590\u0800-\u1FFF\u2C00-\uFB1C'
  '\uFDFE-\uFE6F\uFEFD-\uFFFF]*[\u0591-\u07FF\uFB1D-\uFDFD\uFE70-\uFEFC]',
);
