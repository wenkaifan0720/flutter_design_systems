import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'content.dart';

/// One label of a plot, placed in the plot's own units: its box's start at
/// [left] (or its end at [right] from the plot's end), its top at [top],
/// then moved by [shift] of its own size (CSS's `translate(-100%, -50%)` is
/// `Offset(-1, -.5)`). Plumbing of the engravings.
class LedgerPlotLabel {
  /// A label holding [child], placed at [left] or [right] and [top].
  const LedgerPlotLabel({
    required this.top,
    required this.child,
    this.left,
    this.right,
    this.shift = Offset.zero,
  }) : assert((left == null) != (right == null), 'left or right');

  /// Where the label's start stands, in the plot's units.
  final double? left;

  /// Where the label's end stands from the plot's end, when [left] is null.
  final double? right;

  /// Where the label's top stands, in the plot's units.
  final double top;

  /// How far the label moves by its own size (`Offset(-1, -.5)` is CSS's
  /// `translate(-100%, -50%)`).
  final Offset shift;

  /// The label's text.
  final Widget child;
}

/// A drawn plot: its engraving and the labels over it.
typedef LedgerPlotParts = ({
  CustomPainter painter,
  List<LedgerPlotLabel> labels,
});

/// A plot sized by its constraints: as wide as it may be, as tall as
/// [height] or Ledger's aspect for its width class ([phoneAspect] up to
/// 1024, [deskAspect] from it), its engraving drawn by [draw] at that size
/// in Ledger's own units (one unit a pixel), and its labels over it. In a
/// right-to-left page ([textDirection]) the engraving and its labels'
/// places are mirrored, time running from the right as the page reads;
/// each label's words keep their own order. Plumbing of the engravings.
class LedgerPlot extends StatelessWidget {
  /// A plot drawn by [draw], sized by [height] or its aspects.
  const LedgerPlot({
    required this.phoneAspect,
    required this.deskAspect,
    required this.draw,
    this.height,
    this.textDirection,
    super.key,
  });

  /// The way the plot reads: [TextDirection.rtl] mirrors the engraving
  /// [draw] gives (drawn left to right) and its labels' places. Null takes
  /// the page's.
  final TextDirection? textDirection;

  /// Height over width, as Ledger's phone and desktop plots stand.
  final double phoneAspect;

  /// Height over width from 1024.
  final double deskAspect;

  /// The plot's height; null takes the aspect's.
  final double? height;

  /// Draws the engraving and its labels at the plot's size.
  final LedgerPlotParts Function(Size size, bool wide) draw;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('phoneAspect', phoneAspect))
      ..add(DoubleProperty('deskAspect', deskAspect))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final wide = LedgerLayout.isWide(context);
    final mirror =
        (textDirection ?? Directionality.of(context)) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth.isFinite ? box.maxWidth : _fallbackWidth;
        final h = height ?? w * (wide ? deskAspect : phoneAspect);
        final size = Size(w, h);
        final parts = draw(size, wide);
        return SizedBox(
          width: w,
          height: h,
          // Drawn left to right and mirrored as a whole in a right-to-left
          // page, its labels with it: each stands beside the point it
          // names, and a figure's sign and a date's words keep their order.
          child: Stack(
            clipBehavior: Clip.none,
            textDirection: TextDirection.ltr,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: mirror ? _Mirrored(parts.painter) : parts.painter,
                ),
              ),
              if (parts.labels.isNotEmpty)
                Positioned.fill(
                  // Each label's room and leader on the side the plot
                  // draws them, mirrored with it; its words set by it.
                  child: Directionality(
                    textDirection: mirror
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: labelTextScale,
                      child: CustomMultiChildLayout(
                        delegate: _LabelLayout(parts.labels, mirror: mirror),
                        children: [
                          for (var i = 0; i < parts.labels.length; i++)
                            LayoutId(id: i, child: parts.labels[i].child),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// The most a label in the plot grows with the reader's text (130%): it
  /// stands where the engraving puts it, and past this it would lie over the
  /// line and its neighbours. The chart's keys and rulers grow to the page's
  /// 200%, and a screen reader reads the chart whole.
  static const double labelTextScale = 1.3;

  static const double _fallbackWidth = 342;
}

/// [painter]'s engraving mirrored across the plot's middle.
class _Mirrored extends CustomPainter {
  _Mirrored(this.painter);

  final CustomPainter painter;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width, 0)
      ..scale(-1, 1);
    painter.paint(canvas, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Mirrored old) => painter.shouldRepaint(old.painter);
}

class _LabelLayout extends MultiChildLayoutDelegate {
  _LabelLayout(this.labels, {this.mirror = false});

  final List<LedgerPlotLabel> labels;

  /// Whether each label's box stands mirrored across the plot's middle.
  final bool mirror;

  @override
  void performLayout(Size size) {
    for (var i = 0; i < labels.length; i++) {
      final l = labels[i];
      final s = layoutChild(i, const BoxConstraints());
      final x = l.left != null
          ? l.left! + l.shift.dx * s.width
          : size.width - l.right! - s.width + l.shift.dx * s.width;
      positionChild(
        i,
        Offset(
          mirror ? size.width - x - s.width : x,
          // A name over the topmost line stays inside the plot, its paper
          // breaking the line.
          math.max(0, l.top + l.shift.dy * s.height),
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_LabelLayout old) => true;
}

/// The labels' type, as Ledger sets each kind over its plots. Plumbing
/// of the engravings.
extension LedgerPlotType on LedgerThemeData {
  /// `.ylab`: 400 10 on 12 in the mono, the tertiary text colour (11 from 1024).
  TextStyle plotScale(bool wide) =>
      meta.sized(wide ? 11 : 10).line(12).tracked(0).colored(textTertiary);

  /// `.ptlab`: 500 11 on 14, green.
  TextStyle get plotPoint =>
      meta.medium.sized(11).line(14).tracked(0).colored(pace);

  /// `.mark`: 500 10 on 12, green.
  TextStyle get plotMark =>
      meta.medium.sized(11).line(12).tracked(0).colored(pace);

  /// `.anno`: 400 11 on 13, the secondary text colour.
  TextStyle get plotNote =>
      meta.sized(11).line(13).tracked(0).colored(textSecondary);

  /// A plot's caption: 11 on 12, the secondary text colour.
  TextStyle get plotCaption =>
      meta.sized(11).line(12).tracked(0).colored(textSecondary);
}

/// [text] with its `**strong**` runs at 500 in the text colour, as a plot's labels
/// set their `<b>`: a Text's text so marked, under its own style over
/// [style]; any other widget laid out as given under [style]. Plumbing of
/// the engravings.
Widget ledgerPlotText(
  Widget text,
  TextStyle style,
  Color strong, {
  TextAlign? align,
}) {
  final data = text is Text ? text.data : null;
  if (data == null) {
    return ledgerText(text, style: style, textAlign: align, softWrap: false);
  }
  if ((text as Text).style case final own?) style = style.merge(own);
  final parts = data.split('**');
  return Text.rich(
    TextSpan(
      children: [
        for (var i = 0; i < parts.length; i++)
          if (parts[i].isNotEmpty)
            TextSpan(
              text: parts[i],
              style: i.isOdd
                  ? TextStyle(fontWeight: FontWeight.w500, color: strong)
                  : null,
            ),
      ],
    ),
    style: style,
    textAlign: align,
    softWrap: false,
  );
}

/// One label of a day ruler under a month's plot: its text, the
/// x it stands centred on, and whether it is the first (set from the
/// start, unshifted) or today's (in the text colour, medium).
typedef LedgerRulerMark = ({String text, double x, bool first, bool today});

/// The day ruler under a month's plot: 4 under it, 14 tall,
/// each label centred on its day. Plumbing of the engravings.
class LedgerDayRulerLabels extends StatelessWidget {
  /// The day ruler's [marks] across [width].
  const LedgerDayRulerLabels({
    required this.marks,
    required this.width,
    super.key,
  });

  /// The days labelled, in order.
  final List<LedgerRulerMark> marks;

  /// The plot's width the days are spread over.
  final double width;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerRulerMark>('marks', marks))
      ..add(DoubleProperty('width', width));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final base = t.plotScale(wide);
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle style(LedgerRulerMark m) =>
        m.today ? base.medium.colored(t.textPrimary) : base;
    final (shown, secondLine) = _uncrowded(
      scaler,
      style,
      base.fontSize ?? _fallbackSize,
    );
    final lineHeight = scaler.scale(_height);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.only(top: _top),
      child: SizedBox(
        height: lineHeight * (secondLine == null ? 1 : 2),
        width: width,
        // Under its plot, mirrored with it in a right-to-left page.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CustomMultiChildLayout(
            delegate: _LabelLayout(mirror: rtl, [
              for (final m in shown)
                LedgerPlotLabel(
                  left: m.x,
                  top: m == secondLine ? lineHeight : 0,
                  shift: m.first ? Offset.zero : const Offset(-.5, 0),
                  child: const SizedBox.shrink(),
                ),
            ]),
            children: [
              for (var i = 0; i < shown.length; i++)
                LayoutId(
                  id: i,
                  child: Text(
                    shown[i].text,
                    softWrap: false,
                    style: style(shown[i]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // The marks that stand at least a letter's width (the type's size) clear
  // of each other: the month's first and today always, then each other in
  // order. At a large text size a day that would close up on its
  // neighbour gives way ("Oct 1 8" would read as the 18th).
  (List<LedgerRulerMark>, LedgerRulerMark?) _uncrowded(
    TextScaler scaler,
    TextStyle Function(LedgerRulerMark) style,
    double size,
  ) {
    final gap = scaler.scale(size);
    final spans = <int, (double, double)>{};
    LedgerRulerMark? secondLine;
    bool fixed(LedgerRulerMark m) => m.first || m.today;
    for (final i in [
      for (var i = 0; i < marks.length; i++)
        if (fixed(marks[i])) i,
      for (var i = 0; i < marks.length; i++)
        if (!fixed(marks[i])) i,
    ]) {
      final m = marks[i];
      final painter = TextPainter(
        text: TextSpan(text: m.text, style: style(m)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      final left = m.first ? m.x : m.x - w / 2;
      final right = left + w;
      final crowded = spans.values.any(
        (s) => left < s.$2 + gap && right > s.$1 - gap,
      );
      if (crowded) {
        if (!fixed(m)) continue;
        secondLine = m;
      }
      spans[i] = (left, right);
    }
    return (
      [
        for (var i = 0; i < marks.length; i++)
          if (spans.containsKey(i)) marks[i],
      ],
      secondLine,
    );
  }

  static const double _top = 4;
  static const double _height = 14;
  static const double _fallbackSize = 10;
}

/// The keys under a plot of months: 8 under it, one per month
/// centred in its column, a [gutter] at the end left empty (the scale's
/// column); the [now] month green, the [end] month in the text colour. Plumbing of
/// the engravings.
class LedgerMonthKeys extends StatelessWidget {
  /// The month [keys] under a plot.
  const LedgerMonthKeys({
    required this.keys,
    this.gutter = 0,
    this.now,
    this.end,
    super.key,
  });

  /// One key per month, in order.
  final List<String> keys;

  /// The space left empty at the end (the scale's column).
  final double gutter;

  /// The index of the key that is now, in the green.
  final int? now;

  /// The index of the key that ends the plot, in the text colour.
  final int? end;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(DoubleProperty('gutter', gutter))
      ..add(IntProperty('now', now, defaultValue: null))
      ..add(IntProperty('end', end, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final base = t.plotScale(wide);
    return Padding(
      padding: const EdgeInsets.only(top: _top),
      // Under its plot, in the page's direction as the plot is: each month
      // stands under its own point. A month's letter stands centred on its
      // column, so it grows as the plot's labels do
      // ([LedgerPlot.labelTextScale]): past that, a run of them would close
      // up into one word.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: LedgerPlot.labelTextScale,
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: gutter),
          child: _FootNames(
            names: keys,
            styleOf: (i) => i == now
                ? base.medium.colored(t.pace)
                : i == end
                ? base.medium.colored(t.textPrimary)
                : base,
            measure: base.medium,
            keep: now ?? end ?? 0,
          ),
        ),
      ),
    );
  }

  static const double _top = 8;
}

/// The names under a plot, each centred in its column on one line: every one,
/// or every second, third... when they are wider than their columns, held
/// inside the row's sides, so none is cut or runs into the next.
class _FootNames extends StatelessWidget {
  const _FootNames({
    required this.names,
    required this.styleOf,
    required this.measure,
    this.keep = 0,
  });

  final List<String> names;
  final TextStyle Function(int index) styleOf;

  /// The widest of the names' styles, which sets how many stand.
  final TextStyle measure;

  /// The space between two names, and at a lone name's sides.
  static const double gap = LedgerSpacing.s4;

  /// The name that always stands: the thinning counts from it.
  final int keep;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The names are measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => LayoutBuilder(builder: _names),
  );

  Widget _names(BuildContext context, BoxConstraints box) {
    final column = box.maxWidth / math.max(1, names.length);
    var height = 0.0;
    final widths = <double>[];
    for (final name in names) {
      final text = TextPainter(
        text: TextSpan(text: name, style: measure),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widths.add(text.width);
      height = math.max(height, text.height);
      text.dispose();
    }
    Text text(int i) => Text(
      names[i],
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      style: styleOf(i),
    );
    if (widths.every((w) => w + gap <= column)) {
      return Row(
        children: [
          for (var i = 0; i < names.length; i++) Expanded(child: text(i)),
        ],
      );
    }
    final starts = [
      for (final (i, w) in widths.indexed)
        ((i + 0.5) * column - w / 2)
            .clamp(0.0, math.max(0.0, box.maxWidth - w))
            .toDouble(),
    ];
    // A month with no key takes no turn.
    final named = [
      for (final (i, name) in names.indexed)
        if (name.isNotEmpty) i,
    ];
    final from = math.max(0, named.indexOf(keep));
    List<int> every(int step) => [
      for (var j = from % step; j < named.length; j += step) named[j],
    ];
    bool clear(List<int> shown) {
      for (var j = 1; j < shown.length; j++) {
        final (a, b) = (shown[j - 1], shown[j]);
        if (starts[a] + widths[a] + gap > starts[b]) return false;
      }
      return true;
    }

    var step = 1;
    while (step < named.length && !clear(every(step))) {
      step++;
    }
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final i in every(step))
            PositionedDirectional(start: starts[i], top: 0, child: text(i)),
        ],
      ),
    );
  }
}
