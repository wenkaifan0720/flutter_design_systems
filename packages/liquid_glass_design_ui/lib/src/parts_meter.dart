import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawChartFormat,
        RawMeterPart,
        RawMeterPartDetails,
        RawMotion,
        RawPartsMeter,
        RawPartsMeterBar,
        RawPartsMeterDetails,
        RawPartsMeterItem;

import 'charts.dart' show chartTones;
import 'faint.dart';
import 'fields.dart' show firstLetterWay;
import 'glass.dart';
import 'progress.dart' show GlassMeter;
import 'ring.dart';
import 'run.dart' show Eased, Moves;
import 'sizes.dart';
import 'squircle.dart';
import 'tones.dart';

/// What stands under the bar of a [GlassMeter.parts].
enum GlassMeterLegend {
  /// The parts' names beside a dot of their colour, as under an iPhone's storage.
  names,

  /// Their names and how much each takes.
  namesAndValues,

  /// Nothing: the page tells which colour is which.
  none,
}

// The iPhone's bar is 21 high with almost square corners and 1.5 between two parts, a Mac's (the Finder's, for a phone) 20 with corners of 4, a
// hairline round it and nothing between two. A name's dot is 7 across.
const double _high = 21, _macHigh = 20, _between = 1.5, _dot = 7;
// The callout: 39 high with corners of 14, its words 13 over 11, 14 in from its sides, its tail's tip at the bar.
const double _round = 14, _side = 14, _above = 5, _below = 6;

// The page's second ink.
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
// What is free: nearly the card's own white, or its dark.
const _free = Tones(
  Color(0x0D767680),
  Color(0x2E767680),
  Color(0x1F767680),
  Color(0x47767680),
);
// A Mac's: white, or its dark, in a hairline.
const _macFree = Tones(
  Color(0xFFFFFFFF),
  Color(0x0DFFFFFF),
  Color(0xFFFFFFFF),
  Color(0x0DFFFFFF),
);
const _macLine = Tones(
  Color(0x2E000000),
  Color(0x33FFFFFF),
  Color(0x66000000),
  Color(0x70FFFFFF),
);

// The parts' colours in turn, where the app gives none: red, orange, yellow and green as an iPhone's storage begins, then cyan, blue and purple.
Tones _colour(int i) => chartTones[const [4, 2, 6, 1, 5, 0, 3][i % 7]];

/// [GlassMeter.parts]. Not exported.
class PartsMeter extends GlassMeter {
  /// Creates it.
  const PartsMeter({
    super.key,
    required this.parts,
    required String super.semanticLabel,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = GlassMeterLegend.names,
    this.onActivePartChanged,
    this.focusNode,
    this.autofocus = false,
    super.label,
    super.valueLabel,
    super.caption,
    super.brightness,
  }) : super(value: 0);

  /// The parts, in order.
  final List<RawMeterPart> parts;

  /// The whole.
  final double? total;

  /// What is left, in words.
  final String? freeLabel;

  /// A value in words.
  final RawChartFormat? formatValue;

  /// What stands under the bar.
  final GlassMeterLegend legend;

  /// Hears the part picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<PartsMeter> createState() => _PartsMeterState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMeterPart>('parts', parts))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        EnumProperty('legend', legend, defaultValue: GlassMeterLegend.names),
      );
  }
}

class _PartsMeterState extends State<PartsMeter> {
  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) => RawPartsMeter(
      parts: widget.parts,
      total: widget.total,
      freeLabel: widget.freeLabel,
      formatValue: widget.formatValue,
      semanticLabel: widget.semanticLabel!,
      onActivePartChanged: widget.onActivePartChanged,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      ),
      builder: (context, details) => _draw(context, details, dark, strong),
    ),
  );

  Widget _draw(
    BuildContext context,
    RawPartsMeterDetails details,
    double dark,
    double strong,
  ) {
    final w = widget, sizes = Sizes.of(context);
    final ink = pageInk(context).at(dark, strong),
        second = _second.at(dark, strong);
    final colours = [
      for (final (i, part) in details.parts.indexed)
        part.color ?? _colour(i).at(dark, strong),
    ];
    TextStyle words(double size, Color color) => TextStyle(
      fontSize: size,
      height: 1.3,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.w400,
      color: color,
      decoration: TextDecoration.none,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (w.label != null || w.valueLabel != null)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            children: [
              if (w.label case final label?)
                DefaultTextStyle.merge(
                  style: words(sizes.body, ink),
                  child: label,
                ),
              if (w.valueLabel case final value?)
                DefaultTextStyle.merge(
                  style: words(sizes.body, second),
                  child: value,
                ),
            ],
          ),
        _Bar(
          details: details,
          colours: colours,
          brightness: w.brightness,
          dark: dark,
          strong: strong,
          ink: ink,
          second: second,
        ),
        if (w.legend != GlassMeterLegend.none)
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final (i, part) in details.parts.indexed)
                RawPartsMeterItem(
                  index: i,
                  child: _Lit(
                    lit: _isLit(context, details, i),
                    child: _Name(
                      part: part,
                      colour: colours[i],
                      value: w.legend == GlassMeterLegend.namesAndValues,
                      words: words(sizes.note, ink),
                      second: second,
                    ),
                  ),
                ),
            ],
          ),
        if (w.caption case final caption?)
          DefaultTextStyle.merge(
            style: words(sizes.note, second),
            child: caption,
          ),
      ],
    );
  }
}

// Whether part [i] is as strong as ever: the others stand back while one is picked. On a Mac the callout alone tells, as in the Finder.
bool _isLit(BuildContext context, RawPartsMeterDetails details, int i) =>
    details.active == null ||
    details.active == i ||
    GlassSizes.isDesktopOf(context);

class _Lit extends StatelessWidget {
  const _Lit({required this.lit, required this.child});

  final bool lit;
  final Widget child;

  @override
  Widget build(BuildContext context) => Eased(
    to: lit ? 1 : .35,
    seconds: Moves.of(context) == Moves.none ? 0 : .15,
    curve: Curves.linear,
    builder: (context, share, child) => Strength(strength: share, child: child),
    child: child,
  );
}

class _Name extends StatelessWidget {
  const _Name({
    required this.part,
    required this.colour,
    required this.value,
    required this.words,
    required this.second,
  });

  final RawMeterPartDetails part;
  final Color colour;
  final bool value;
  final TextStyle words;
  final Color second;

  @override
  Widget build(BuildContext context) => Padding(
    // Room for a finger, which the row of names keeps to itself.
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        SizedBox.square(
          dimension: _dot,
          child: DecoratedBox(
            decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
          ),
        ),
        Flexible(
          child: !value
              ? Text(part.label, style: words)
              : Wrap(
                  spacing: 6,
                  children: [
                    Text(part.label, style: words),
                    Text(
                      part.valueText,
                      textDirection: firstLetterWay(part.valueText),
                      style: words.copyWith(color: second),
                    ),
                  ],
                ),
        ),
      ],
    ),
  );
}

class _Bar extends StatefulWidget {
  const _Bar({
    required this.details,
    required this.colours,
    required this.brightness,
    required this.dark,
    required this.strong,
    required this.ink,
    required this.second,
  });

  final RawPartsMeterDetails details;
  final List<Color> colours;
  final Brightness? brightness;
  final double dark, strong;
  final Color ink, second;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  // Where the callout's tail is, set as it is laid out.
  final _tail = ValueNotifier<GlassTail?>(null);

  @override
  void dispose() {
    _tail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget,
        details = w.details,
        desk = GlassSizes.isDesktopOf(context),
        high = desk ? _macHigh : _high,
        rtl = Directionality.of(context) == TextDirection.rtl,
        free = details.free;
    final active = details.activePart;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth;
        final bar = RawPartsMeterBar(
          child: SizedBox(
            height: high,
            width: wide,
            child: Ring(
              shown: details.states.contains(WidgetState.focused),
              shape: GlassShape.rounded(desk ? 4 : 3),
              out: Ring.within,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _BarPainter(
                      parts: [
                        for (final (i, part) in details.parts.indexed)
                          (
                            part.start,
                            part.share,
                            w.colours[i],
                            _isLit(context, details, i),
                          ),
                      ],
                      free: (desk ? _macFree : _free).at(w.dark, w.strong),
                      line: desk ? _macLine.at(w.dark, w.strong) : null,
                      between: desk ? 0 : _between,
                      round: desk ? 4 : 3,
                      rtl: rtl,
                    ),
                  ),
                  if (!desk && free != null)
                    _FreeWords(free, wide: wide, ink: w.ink),
                ],
              ),
            ),
          ),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            bar,
            if (active != null && active.share > 0)
              _callout(context, active, wide, rtl: rtl),
          ],
        );
      },
    );
  }

  // The part's name over what it takes, on glass whose tail points at the middle of the part: the Finder's.
  Widget _callout(
    BuildContext context,
    RawMeterPartDetails part,
    double wide, {
    required bool rtl,
  }) {
    final w = widget, base = DefaultTextStyle.of(context).style;
    final name = base.merge(
          TextStyle(
            fontSize: 13,
            height: macLineHeight,
            leadingDistribution: TextLeadingDistribution.even,
            fontWeight: FontWeight.w400,
            color: fullInk.at(w.dark, w.strong),
            decoration: TextDecoration.none,
          ),
        ),
        amount = name.copyWith(
          fontSize: 11,
          height: 14 / 11,
          leadingDistribution: TextLeadingDistribution.even,
          color: w.second,
        );
    // As wide as its words, so that where its tail goes is known as it is laid out.
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final wide = painter.width;
      painter.dispose();
      return wide;
    }

    final across = math.min(
          wide,
          math
                  .max(
                    measure(part.label, name),
                    measure(part.valueText, amount),
                  )
                  .ceilToDouble() +
              2 * _side,
        ),
        share = part.start + part.share / 2,
        at = wide * (rtl ? 1 - share : share),
        left = (at - across / 2).clamp(0.0, wide - across),
        most = math.max(0.0, across / 2 - _round - GlassTail.height);
    final tail = GlassTail(
      AxisDirection.down,
      (at - left - across / 2).clamp(-most, most),
    );
    if (_tail.value != tail) _tail.value = tail;
    return Positioned(
      left: left,
      width: across,
      bottom:
          (GlassSizes.isDesktopOf(context) ? _macHigh : _high) +
          GlassTail.height +
          1,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Glass(
            shape: const GlassShape.rounded(_round),
            brightness: w.brightness,
            tail: _tail,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_side, _above, _side, _below),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    part.label,
                    style: name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    part.valueText,
                    // "47 GB" reads the same way round on every page.
                    textDirection: firstLetterWay(part.valueText),
                    style: amount,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// How much is free, in the middle of what is free, where there is room for it.
class _FreeWords extends StatelessWidget {
  const _FreeWords(this.free, {required this.wide, required this.ink});

  final RawMeterPartDetails free;
  final double wide;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(
      TextStyle(
        fontSize: 13,
        height: 1,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: FontWeight.w400,
        color: ink,
        decoration: TextDecoration.none,
      ),
    );
    final painter = TextPainter(
      text: TextSpan(text: free.valueText, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final fits =
        painter.width + 12 <= free.share * wide && painter.height <= _high;
    painter.dispose();
    if (!fits) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: Align(
        alignment: AlignmentDirectional(2 * free.start + free.share - 1, 0),
        child: SizedBox(
          width: 0,
          child: OverflowBox(
            maxWidth: free.share * wide,
            child: Text(
              free.valueText,
              textDirection: firstLetterWay(free.valueText),
              style: style,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.parts,
    required this.free,
    required this.line,
    required this.between,
    required this.round,
    required this.rtl,
  });

  // Where each starts, its share, its colour and whether it is lit.
  final List<(double, double, Color, bool)> parts;
  final Color free;
  final Color? line;
  final double between, round;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(round),
    );
    canvas
      ..save()
      ..clipRRect(Squircle.edge(whole));
    // The free part lies beside the others, not under them: the page shows between two.
    var end = 0.0;
    for (final (start, share, colour, lit) in parts) {
      if (share <= 0) continue;
      final from = start * size.width;
      end = math.max(end, from + share * size.width);
      // One too small to see is a point wide.
      final to = math.max(from + share * size.width - between, from + 1);
      canvas.drawRect(
        _across(size, from, to),
        Paint()
          ..color = lit ? colour : colour.withValues(alpha: .35 * colour.a),
      );
    }
    if (end < size.width) {
      canvas.drawRect(_across(size, end, size.width), Paint()..color = free);
    }
    canvas.restore();
    if (line case final line?) {
      canvas.drawRRect(
        whole.deflate(.25),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .5
          ..color = line,
      );
    }
  }

  Rect _across(Size size, double from, double to) => rtl
      ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
      : Rect.fromLTRB(from, 0, to, size.height);

  @override
  bool shouldRepaint(_BarPainter old) =>
      !listEquals(old.parts, parts) ||
      old.free != free ||
      old.line != line ||
      old.between != between ||
      old.round != round ||
      old.rtl != rtl;
}
