// Records a page reads rather than works: a timeline of stops on an engraved line, a list of terms and their details,
// a meter in a groove, and a page's whole status (loading, failed, done) in one widget.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'chrome_metrics.dart';

import 'controls.dart';
import 'frames.dart';
import 'helpers/chart_relief.dart'
    show neumorphicAtLightness, neumorphicLightness;
import 'helpers/geometry.dart';
import 'helpers/panel.dart' show NeumorphicPanelRowRaise;
import 'helpers/part_layout.dart';
import 'localizations.dart';
import 'ornaments.dart';
import 'rows.dart';
import 'tell.dart';
import 'chrome.dart';
import 'theme.dart';
import 'helpers/relief.dart';
import 'helpers/slot.dart';
import 'component_themes.dart';
import 'helpers/moulded.dart';
import 'helpers/corners.dart';
import 'styled.dart';
import 'helpers/inner_shade.dart' show NeumorphicOutline;

/// An event in a [NeumorphicTimeline].
///
/// ```dart
/// NeumorphicTimelineStop(time: Text('19:45'), title: Text('Doors open'), state: NeumorphicStepStatus.live)
/// ```
@immutable
class NeumorphicTimelineStop {
  /// An event called [title].
  const NeumorphicTimelineStop({
    required this.title,
    this.time,
    this.body,
    this.state = NeumorphicStepStatus.past,
    this.mark,
  });

  /// The title.
  final Widget title;

  /// The time, usually a [Text].
  final Widget? time;

  /// A text below the title.
  final Widget? body;

  /// Whether it is over, going on or still to come.
  final NeumorphicStepStatus state;

  /// A small mark in place of the dot, such as a `NeumorphicWorkMark`.
  final Widget? mark;
}

/// Events in order along a line, each with a dot, which is filled if it has happened.
///
/// ```dart
/// NeumorphicTimeline(stops: [NeumorphicTimelineStop(time: Text('18:00'), title: Text('Booked')), NeumorphicTimelineStop(time: Text('19:45'), title: Text('Seated'), state: NeumorphicStepStatus.live)])
/// ```
class NeumorphicTimeline extends StatelessWidget {
  /// A timeline with [stops], the first at the top.
  const NeumorphicTimeline({
    super.key,
    this.style,
    required this.stops,
    this.semanticLabel,
  });

  /// The events, in order.
  final List<NeumorphicTimelineStop> stops;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.listTileStyle]. Uses only `foregroundColor`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    final flat = NeumorphicFlatScope.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = neumorphicStyleOf([
      style,
      t.listTileStyle,
    ], NeumorphicStatesScope.of(context));
    // The line stands in the middle of the marks, and the words clear of them.
    final marked = stops.any((stop) => stop.mark != null)
        ? MediaQuery.textScalerOf(context).scale(20)
        : 0.0;
    final lineX = math.max(_TimelineRail.lineX, marked / 2);
    final gutter = math.max(_TimelineRail.gutter, marked + 12);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: neumorphicSized(
        look,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < stops.length; i++)
              Builder(
                builder: (context) {
                  final stop = stops[i];
                  final live = stop.state == NeumorphicStepStatus.live;
                  // The dot stands on the middle of the stop's first line at the reader's size, and grows with it as
                  // the look's glyphs do (to 1.5): at 17 it sat over a time set at twice the size.
                  final first = stop.time != null
                      ? t.textTheme.micro
                      : t.textTheme.body;
                  final scaler = MediaQuery.textScalerOf(context);
                  final fontSize = first.fontSize ?? 14;
                  final grown = scaler.scale(fontSize);
                  final spoken = switch (stop.state) {
                    NeumorphicStepStatus.past => words.done,
                    NeumorphicStepStatus.live => words.current,
                    NeumorphicStepStatus.next => words.upcoming,
                  };
                  final dotY = math.max(
                    8 + grown * (first.height ?? 1.2) / 2,
                    stop.mark == null ? 0.0 : marked / 2,
                  );
                  return MergeSemantics(
                    child: RawValueSemantics(
                      value: spoken,
                      child: CustomPaint(
                        painter: _TimelineRail(
                          x: lineX,
                          mark: stop.mark == null ? null : marked,
                          colors: c,
                          state: stop.state,
                          first: i == 0,
                          last: i == stops.length - 1,
                          flat: flat,
                          rtl: rtl,
                          dotY: dotY,
                          k: (grown / fontSize).clamp(1.0, 1.5),
                        ),
                        child: Stack(
                          children: [
                            if (stop.mark != null)
                              PositionedDirectional(
                                start: lineX - marked / 2,
                                top: dotY - marked / 2,
                                child: stop.mark!,
                              ),
                            Padding(
                              // The rail's gutter stays; a style's padding is the room round the stop's words.
                              padding: EdgeInsetsDirectional.only(start: gutter)
                                  .add(
                                    look.padding(Directionality.of(context)) ??
                                        EdgeInsetsDirectional.only(
                                          top: 8,
                                          bottom: i == stops.length - 1
                                              ? 0
                                              : 16,
                                        ),
                                  ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (stop.time != null)
                                    neumorphicText(
                                      stop.time!,
                                      style: t.textTheme.micro.tabular
                                          .copyWith(
                                            color: live
                                                ? c.pigmentText
                                                : c.textTertiary,
                                            fontWeight: FontWeight.w700,
                                          )
                                          .merge(look.textStyle)
                                          .copyWith(
                                            color: look.foregroundColor,
                                          ),
                                    ),
                                  neumorphicText(
                                    stop.title,
                                    style: t.textTheme.body
                                        .copyWith(
                                          color: switch (stop.state) {
                                            NeumorphicStepStatus.live =>
                                              c.pigmentText,
                                            NeumorphicStepStatus.past => c.text,
                                            NeumorphicStepStatus.next =>
                                              c.textSecondary,
                                          },
                                          fontWeight: live
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                        )
                                        .merge(look.textStyle)
                                        .copyWith(color: look.foregroundColor),
                                  ),
                                  if (stop.body != null) ...[
                                    const SizedBox(height: 2),
                                    neumorphicText(
                                      stop.body!,
                                      style: t.textTheme.caption
                                          .copyWith(color: c.textSecondary)
                                          .merge(look.textStyle)
                                          .copyWith(
                                            color: look.foregroundColor,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<NeumorphicTimelineStop>('stops', stops))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _TimelineRail extends CustomPainter {
  const _TimelineRail({
    required this.x,
    required this.mark,
    required this.colors,
    required this.state,
    required this.first,
    required this.last,
    required this.flat,
    required this.rtl,
    required this.dotY,
    required this.k,
  });

  /// The space before the text, for the line and its dots.
  static const gutter = 32.0;

  /// The place of the line, from the start.
  static const lineX = 11.0;

  /// The place of this line, which is further in beside a large mark.
  final double x;

  /// The height of the mark; null for a dot.
  final double? mark;

  final NeumorphicColors colors;
  final NeumorphicStepStatus state;
  final bool first, last, flat, rtl;

  /// The place of the dot from the top, in the middle of the first line of text.
  final double dotY;

  /// How much larger the dot is with the user's text size.
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    final x = rtl ? size.width - this.x : this.x;
    final gap = mark == null ? 8 * k : mark! / 2 + 2;
    final c = colors;
    // The engraved line: a crease and its lit edge, as the look's rules are, stood on end. The cut's far wall takes the
    // light: the lit edge stands past the crease, away from the light.
    final lit = c.lit(const Offset(1, 0)).dx;
    void line(double from, double to) {
      if (to <= from) return;
      canvas.drawRect(
        Rect.fromLTWH(lit > 0 ? x - 1 : x, from, 1, to - from),
        neumorphicFillPaint(flat ? c.quiet : c.crease),
      );
      if (!flat) {
        canvas.drawRect(
          Rect.fromLTWH(lit > 0 ? x : x - 1, from, 1, to - from),
          neumorphicFillPaint(c.innerHighlight),
        );
      }
    }

    if (!first) line(0, dotY - gap);
    if (!last) line(dotY + gap, size.height);
    if (mark != null) return;
    final mid = Offset(x, dotY);
    switch (state) {
      case NeumorphicStepStatus.past:
        canvas.drawCircle(mid, 5 * k, neumorphicFillPaint(c.textTertiary));
      case NeumorphicStepStatus.live:
        canvas.drawCircle(mid, 7 * k, neumorphicFillPaint(c.mark));
        canvas.drawCircle(mid, 2.5 * k, neumorphicFillPaint(c.onPigment));
      case NeumorphicStepStatus.next:
        canvas.drawCircle(
          mid,
          4.5 * k,
          neumorphicStrokePaint(c.textTertiary, 2),
        );
    }
  }

  @override
  bool shouldRepaint(_TimelineRail old) =>
      old.x != x ||
      old.mark != mark ||
      old.colors != colors ||
      old.state != state ||
      old.first != first ||
      old.last != last ||
      old.flat != flat ||
      old.rtl != rtl ||
      old.dotY != dotY ||
      old.k != k;
}

/// A term with its value in a [NeumorphicDescriptionList].
@immutable
class NeumorphicDescription {
  /// [term] with its [details].
  const NeumorphicDescription({
    required this.term,
    required this.details,
    this.live = false,
  });

  /// The term.
  final Widget term;

  /// The value, usually a [Text].
  final Widget details;

  /// Whether the value is for something that is on, so that it has the accent colour.
  final bool live;
}

// How wide a description list grows: a reading page's measure, so on such a page its details end where the page's
// words and its bar's keys end, and on a wider card they stay near their terms.
const double _descriptionMeasure = 760;

/// A list of terms with their values, such as for an order or a device. The values are at the end of the line, or below
/// the terms when there is too little space.
///
/// It is at most 760 wide.
///
/// ```dart
/// NeumorphicDescriptionList([NeumorphicDescription(term: Text('Table'), details: Text('12')), NeumorphicDescription(term: Text('Guests'), details: Text('4'))])
/// ```
class NeumorphicDescriptionList extends StatelessWidget {
  /// A list of [items].
  const NeumorphicDescriptionList(
    this.items, {
    super.key,
    this.style,
    this.semanticLabel,
  });

  /// The terms with their values, in order.
  final List<NeumorphicDescription> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.listTileStyle]. Uses only `foregroundColor`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.listTileStyle,
    ], NeumorphicStatesScope.of(context));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      // On a wide page it keeps to a reading measure at the start, so each detail stays near its term.
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: neumorphicSizeConstraints(
            look,
            const BoxConstraints(maxWidth: _descriptionMeasure),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++)
                MergeSemantics(
                  child: NeumorphicKvRow(
                    label: items[i].term,
                    value: items[i].details,
                    isFirst: i == 0,
                    live: items[i].live,
                    style: style,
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<NeumorphicDescription>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A meter: a bar that shows an amount, such as the charge of a battery. A value outside its good range has another
/// colour; see [low], [high] and [optimum].
///
/// For the progress of a task, use a [NeumorphicLinearProgressIndicator].
///
/// ```dart
/// NeumorphicMeter(label: Text('Storage'), value: 42, max: 50, high: 45, valueLabel: Text('42 of 50 GB'))
/// ```
class NeumorphicMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const NeumorphicMeter({
    super.key,
    this.style,
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.valueLabel,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       assert((low ?? double.negativeInfinity) <= (high ?? double.infinity)),
       assert(max > min);

  /// A meter with several [parts] of a whole, each in its own colour, with a row below for the name and the value of
  /// each. A mouse, a tap or the arrow keys pick one, and the others get paler.
  ///
  /// ```dart
  /// NeumorphicMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const NeumorphicMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.style,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueLabel,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null;

  /// What the whole consists of, with [NeumorphicMeter.parts]; null for a single value.
  final List<RawMeterPart>? parts;

  /// The whole that the [parts] belong to. If it is null or less than their sum, the sum is used.
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be picked too; null leaves it empty.
  final String? freeLabel;

  /// Writes the value of one of the [parts], such as "84.2 GB"; null writes the number in the user's language.
  final String Function(double value)? formatValue;

  /// Whether the rows with the names and values show below.
  final bool legend;

  /// Called with the index in [parts] of the one that is picked, with the length of [parts] for what is free, or with
  /// null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// What it measures, above the bar; usually a [Text].
  final Widget label;

  /// The value.
  final double value;

  /// The value of an empty bar and that of a full one.
  final double min, max;

  /// Values below this are low; null if none is.
  final double? low;

  /// Values above this are high; null if none is.
  final double? high;

  /// The best value, which decides which of the ranges is good; null is halfway between [low] and [high].
  final double? optimum;

  /// The text for the value; null shows a percentage, or nothing with [parts].
  final Widget? valueLabel;

  /// Whether [value] is outside the good range.
  bool get outOfRange {
    final lo = low ?? min, hi = high ?? max;
    final best = optimum ?? (lo + hi) / 2;
    final region = best < lo ? -1 : (best > hi ? 1 : 0);
    final at = value < lo ? -1 : (value > hi ? 1 : 0);
    return at != region;
  }

  /// The style; it overrides [NeumorphicThemeData.progressIndicatorStyle]. The [parts] have colours of their own.
  ///
  /// Doesn't use `sideColor`, `side`, `padding` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    double at(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);
    final reading = valueLabel ?? Text(words.formatPercent(at(value)));
    final off = outOfRange;
    final look = neumorphicStyleOf([
      style,
      t.progressIndicatorStyle,
    ], NeumorphicStatesScope.of(context));
    final groove = neumorphicSizeOf(look, const Size(double.infinity, 10));
    return RawValueSemantics(
      container: true,
      label: neumorphicStringOf(label),
      value: neumorphicStringOf(reading),
      hint: off ? words.outOfRange : null,
      child: ExcludeSemantics(
        child: NeumorphicColumn(
          gap: 8,
          children: [
            NeumorphicSplit(
              start: neumorphicText(
                label,
                style: t.textTheme.body
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
              end: neumorphicText(
                reading,
                style: t.textTheme.caption.tabular
                    .copyWith(
                      color: off ? c.text : c.textSecondary,
                      fontWeight: off ? FontWeight.w700 : FontWeight.w500,
                    )
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            ),
            SizedBox(
              height: groove.height,
              width: groove.width,
              child: CustomPaint(
                painter: _MeterPainter(
                  colors: c,
                  elevation: neumorphicElevation(t, look),
                  border: neumorphicCut(context, look, neumorphicTrack(t)),
                  tone: look.backgroundColor,
                  value: at(value),
                  marks: [
                    if (low != null) at(low!),
                    if (high != null) at(high!),
                  ],
                  off: off,
                  flat: NeumorphicFlatScope.of(context),
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(ObjectFlagProperty.has('formatValue', formatValue))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(ObjectFlagProperty.has('onActivePartChanged', onActivePartChanged))
      ..add(
        DiagnosticsProperty<Widget>(
          'valueLabel',
          valueLabel,
          defaultValue: null,
        ),
      );
  }
}

// The tones the parts of a meter lie in: the pigment's own first, and then steps of it as far apart as the wall leaves
// room for, no two that meet close to each other. The two steps nearest the pigment's own are slate, the text's, so that
// none of the five passes for another.
Color _partInk(NeumorphicColors c, int index) => _partInks(c)[index % 5];

final _partInksOf = Expando<List<Color>>();

List<Color> _partInks(NeumorphicColors c) => _partInksOf[c] ??= () {
  final wall = neumorphicLightness(c.background.computeLuminance());
  final (low, high) = c.dark ? (wall + 20, 94.0) : (16.0, wall - 14);
  final own = neumorphicLightness(c.mark.computeLuminance());
  final steps = [for (var i = 0; i < 5; i++) low + (high - low) * i / 4];
  // The pigment stands in for the step nearest it.
  double nearest(double a, double b) =>
      (a - own).abs() <= (b - own).abs() ? a : b;
  steps.remove(steps.reduce(nearest));
  final inks = [c.mark];
  var last = own;
  while (steps.isNotEmpty) {
    final next = steps.reduce(
      (a, b) => (a - last).abs() >= (b - last).abs() ? a : b,
    );
    steps.remove(next);
    inks.add(
      neumorphicAtLightness(inks.length < 3 ? c.mark : c.textSecondary, next),
    );
    last = next;
  }
  return inks;
}();

// A meter of several parts: its label and value, the parts in their groove, and a line for each.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final NeumorphicMeter meter;

  // How far a line of the legend reaches past the groove, so that its mark and value stand in line with the groove's
  // ends, and the gap between two lines side by side.
  static const double _past = 10, _between = 4;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      meter.style,
      t.progressIndicatorStyle,
    ], NeumorphicStatesScope.of(context));
    final groove = neumorphicSizeOf(look, const Size(double.infinity, 16));
    final motion = NeumorphicMotion.of(context);
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: neumorphicStringOf(meter.label) ?? '',
      motion: RawMotion.timed(duration: motion.travel, curve: motion.standard),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              neumorphicText(
                meter.label,
                style: t.textTheme.body
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
              if (meter.valueLabel case final said?)
                neumorphicText(said, style: _figures(t)),
            ],
          ),
          const SizedBox(height: 4),
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the groove itself.
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                width: groove.width.isFinite ? groove.width : null,
                height: groove.height,
                child: _floors(context, details, look, motion),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 6),
            _legend(context, details, look),
          ],
        ],
      ),
    );
  }

  TextStyle _figures(NeumorphicThemeData t) =>
      t.textTheme.caption.tabular.copyWith(color: t.colors.textSecondary);

  Color _colorOf(NeumorphicColors c, RawPartsMeterDetails details, int index) =>
      details.parts[index].color ?? _partInk(c, index);

  // The groove, and a floor of its own colour in it for each part.
  Widget _floors(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf look,
    NeumorphicMotion motion,
  ) {
    final t = NeumorphicTheme.of(context);
    Widget floor(Color? tone, double from, double to) => CustomPaint(
      painter: _FloorPainter(
        colors: t.colors,
        elevation: neumorphicElevation(t, look),
        border: neumorphicCut(context, look, neumorphicTrack(t)),
        tone: tone,
        from: from,
        to: to,
        flat: NeumorphicFlatScope.of(context),
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        floor(null, 0, 1),
        for (final (i, part) in details.parts.indexed)
          if (part.share > 0)
            // While one part is picked the others go to the groove's own grey, a shade of it, so that they still show
            // where they lie.
            TweenAnimationBuilder<double>(
              tween: Tween(
                end: details.active == null || details.active == i ? 0 : 1,
              ),
              duration: motion.state,
              builder: (context, away, _) => floor(
                Color.lerp(
                  _colorOf(t.colors, details, i),
                  Color.lerp(t.colors.background, t.colors.textSecondary, .14),
                  away,
                ),
                part.start,
                part.start + part.share,
              ),
            ),
      ],
    );
  }

  Widget _legend(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf look,
  ) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final elevation = neumorphicElevation(t, look);
    final band = t.shapes.corner(t.shapes.cap);
    final all = [...details.parts, ?details.free];
    final words = t.textTheme.body
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    Widget line(int i) => RawPartsMeterItem(
      index: i,
      // The part picked sinks a little, as a list's row does under the pointer.
      child: CustomPaint(
        painter: details.active == i
            ? NeumorphicPanelRowRaise(
                c,
                elevation,
                band,
                focus: details.states.contains(WidgetState.focused),
              )
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(
              36,
              NeumorphicChromeMetrics.targetOf(context).height - 4,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _past, vertical: 6),
            child: Row(
              children: [
                neumorphicOwnSize(
                  width: scaler.scale(12),
                  height: scaler.scale(12),
                  child: CustomPaint(
                    painter: _FloorPainter(
                      colors: c,
                      elevation: elevation,
                      border: t.shapes.corner(math.min(4, t.shapes.least)),
                      // What is free is a groove left empty, as in the meter.
                      tone: i == details.parts.length
                          ? null
                          : _colorOf(c, details, i),
                      from: 0,
                      to: 1,
                      flat: NeumorphicFlatScope.of(context),
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // The value goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(all[i].label, style: words),
                      Text(all[i].valueText, style: _figures(t)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + 2 * _past;
        final two = wide >= scaler.scale(210) * 2 + _between;
        final across = two ? (wide - _between) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: _between,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: line(i)),
            ],
          ),
        );
      },
    );
  }
}

// A stretch of a groove, its floor in [tone]: the wall's own when null. A crease of the groove shows between two.
class _FloorPainter extends CustomPainter {
  const _FloorPainter({
    required this.colors,
    required this.elevation,
    required this.border,
    required this.tone,
    required this.from,
    required this.to,
    required this.flat,
    required this.rtl,
  });

  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;
  final Color? tone;
  final double from, to;
  final bool flat, rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = border.neumorphicPath(box);
    final start = from * size.width + (from > 0 ? 1 : 0);
    // A part of next to nothing still shows.
    final end = math.max(
      start + 2,
      to * size.width - (tone != null && to < 1 ? 1 : 0),
    );
    canvas
      ..save()
      ..clipRect(
        rtl
            ? Rect.fromLTRB(
                size.width - end,
                0,
                size.width - start,
                size.height,
              )
            : Rect.fromLTRB(start, 0, end, size.height),
      );
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(1, 1), 2),
      tone: tone,
      surface: tone == null
          ? null
          : neumorphicLinearGradient(box, 90, [tone!, tone!]),
      flat: flat,
      elevation: elevation,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FloorPainter old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.border != border ||
      old.tone != tone ||
      old.from != from ||
      old.to != to ||
      old.flat != flat ||
      old.rtl != rtl;
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.colors,
    required this.elevation,
    required this.border,
    required this.value,
    required this.marks,
    required this.off,
    required this.flat,
    required this.rtl,
    this.tone,
  });
  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;

  /// The colour of the bar; null uses the accent colour.
  final Color? tone;
  final double value;
  final List<double> marks;
  final bool off, flat, rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = border.neumorphicPath(box.deflate(.75));
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(1, 1), 2),
      flat: flat,
      elevation: elevation,
    );
    // The fill ends round, as the groove it lies in does: a square end read as a cut stick. It is the groove's floor
    // where it reaches, under the groove's own shade in its colour's tones: laid over the groove, it would stand fuller
    // than the groove beside it. Painted before the mirror: the groove's light is already where the light stands.
    final reach = value * size.width;
    if (reach > 0) {
      final colour = off ? colors.text : tone ?? colors.mark;
      final span = Rect.fromLTWH(
        rtl ? size.width - reach : 0,
        0,
        reach,
        size.height,
      );
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          span,
          Radius.circular(math.min(size.height, reach) / 2),
        ),
      );
      neumorphicPaintPressed(
        canvas,
        shape,
        colors,
        light: (const Offset(-1, -1), 2),
        dark: (const Offset(1, 1), 2),
        tone: colour,
        surface: neumorphicLinearGradient(span, 90, [colour, colour]),
        flat: flat,
        elevation: elevation,
      );
      canvas.restore();
    }
    canvas.save();
    canvas.clipPath(shape);
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    // The notches: a crease across the groove, the lit edge after it.
    for (final m in marks) {
      final x = (m * size.width).roundToDouble();
      canvas.drawRect(
        Rect.fromLTWH(x - 1, 0, 1.5, size.height),
        neumorphicFillPaint(colors.background),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + .5, 0, 1, size.height),
        neumorphicFillPaint(flat ? colors.quiet : colors.crease),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.border != border ||
      old.tone != tone ||
      old.value != value ||
      old.off != off ||
      old.flat != flat ||
      old.rtl != rtl ||
      old.marks.length != marks.length ||
      [for (var i = 0; i < marks.length; i++) old.marks[i] != marks[i]]
          .any((d) => d);
}

/// What a [NeumorphicStatusView] shows.
enum NeumorphicStatusKind {
  /// Something is loading.
  loading,

  /// Something failed.
  error,

  /// Something is done.
  success,
}

/// What a page shows in place of its content: that it is loading, that something failed, or that something is done. A
/// page that needs only one of them can use a [NeumorphicLoadingState], a [NeumorphicErrorState] or a
/// [NeumorphicSuccessState].
///
/// ```dart
/// NeumorphicStatusView.error(title: Text('Could not load'), message: Text('Check your connection.'), onAction: retry)
/// ```
class NeumorphicStatusView extends StatelessWidget {
  /// A status view that shows [status].
  const NeumorphicStatusView({
    super.key,
    this.style,
    required this.status,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// A page that is loading.
  const NeumorphicStatusView.loading({
    super.key,
    this.style,
    this.title,
    this.message,
  }) : status = NeumorphicStatusKind.loading,
       actionLabel = null,
       onAction = null;

  /// A page that failed.
  const NeumorphicStatusView.error({
    super.key,
    this.style,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : status = NeumorphicStatusKind.error;

  /// A page that says that something is done.
  const NeumorphicStatusView.success({
    super.key,
    this.style,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : status = NeumorphicStatusKind.success;

  /// What it shows.
  final NeumorphicStatusKind status;

  /// The title, usually a [Text].
  final Widget? title;

  /// A text below the title, such as the reason or what to do.
  final Widget? message;

  /// The label of the button. Null says "Try again" for an error, and shows no button for a success.
  final Widget? actionLabel;

  /// Called by the button; null leaves the button out.
  final VoidCallback? onAction;

  /// The style; it overrides [NeumorphicThemeData.stateViewStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.stateViewStyle,
    ], NeumorphicStatesScope.of(context));
    switch (status) {
      case NeumorphicStatusKind.loading:
        if (title == null && message == null) {
          return NeumorphicLoadingState(style: style);
        }
        return Semantics(
          liveRegion: true,
          label: neumorphicStringOf(title) ?? words.loading,
          child: Center(
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: NeumorphicMark(
                      style: NeumorphicStyle.layered([style, t.stateViewStyle]),
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 16),
                    ExcludeSemantics(
                      child: neumorphicText(
                        title!,
                        textAlign: TextAlign.center,
                        style: t.textTheme.value
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                      ),
                    ),
                  ],
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    neumorphicText(
                      message!,
                      textAlign: TextAlign.center,
                      style: t.textTheme.caption
                          .merge(look.textStyle)
                          .copyWith(color: look.foregroundColor),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      case NeumorphicStatusKind.error:
        return NeumorphicErrorState(
          title: title ?? Text(words.error),
          message: message,
          onRetry: onAction,
          retryLabel: actionLabel,
          style: style,
        );
      case NeumorphicStatusKind.success:
        return NeumorphicSuccessState(
          style: style,
          title: title ?? Text(words.done),
          message: message,
          action: actionLabel == null || onAction == null
              ? null
              : Center(
                  widthFactor: 1,
                  child: NeumorphicButton(
                    onPressed: onAction,
                    child: actionLabel!,
                  ),
                ),
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<NeumorphicStatusKind>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction));
  }
}
