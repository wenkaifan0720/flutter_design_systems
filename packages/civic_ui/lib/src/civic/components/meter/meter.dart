import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/chart_look.dart';
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A bar that shows how much of something is used, such as "38 of 60 days".
///
/// Above [high] it turns red and shows [highLabel]. For a task that is running,
/// use a [CivicProgressBar].
///
/// [CivicMeter.parts] shows several amounts in one bar.
///
/// ```dart
/// CivicMeter(
///   label: Text('Visitor days used this year'),
///   value: 38,
///   max: 60,
///   high: 50,
///   valueLabel: '38 of 60 days used',
/// )
/// ```
class CivicMeter extends StatelessWidget {
  /// A bar for [value].
  const CivicMeter({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    this.min = 0,
    this.high,
    this.valueLabel,
    this.highLabel,
    this.style,
  }) : assert(max > min),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       semanticLabel = null;

  /// A bar with several [parts], and their names and amounts below it.
  ///
  /// A pointer, a finger or the arrow keys pick one.
  ///
  /// ```dart
  /// CivicMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const CivicMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueLabel,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       high = null,
       highLabel = null;

  /// The parts, in order; null for a bar with one value.
  final List<RawMeterPart>? parts;

  /// What the whole bar stands for; the sum of the [parts] when it is null or
  /// smaller than that.
  final double? total;

  /// The name of what is left of [total], such as "Free". It is then listed
  /// like one of the [parts]; null doesn't list it.
  final String? freeLabel;

  /// Writes the value of one of the [parts], such as "84.2 GB"; a number in the
  /// app's language when null.
  final String Function(double value)? formatValue;

  /// Whether the names and values of the [parts] are shown below the bar.
  final bool legend;

  /// Called with the index of the picked part, with the length of [parts] for
  /// what is left, and with null when none is picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// The name for a screen reader of a bar with [parts]; the text of [label]
  /// when null.
  final String? semanticLabel;

  /// The label.
  final Widget label;

  /// The value.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The value above which it is too high, marked on the bar; null for no such
  /// value.
  final double? high;

  /// The text for the value under the bar; when null, such as "38 of 60", and
  /// nothing with [parts].
  final String? valueLabel;

  /// A text that is added when the value is above [high], such as "You have 6
  /// days left".
  final String? highLabel;

  /// Its style, over [CivicThemeData.meterStyle].
  ///
  /// Doesn't use `padding`, `iconSize` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.meterStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    final span = max - min;
    double share(double v) => ((v - min) / span).clamp(0.0, 1.0);
    final mark = high;
    final over = mark != null && value > mark;
    final amount =
        valueLabel ??
        (value == value.roundToDouble() && max == max.roundToDouble()
            ? l.positionLabel(value.round(), max.round())
            : '${l.formatFigure(value)} / ${l.formatFigure(max)}');
    final warning = over ? highLabel : null;
    // An app's size asks the gauge's height and the meter's width.
    final gauge = civicAsksSize(so)
        ? civicAskedSize(so, const Size(0, 16)).height
        : 16.0;
    return civicWidthOf(
      so,
      RawValueSemantics(
        container: true,
        label: civicTextOf(label),
        value: warning == null ? amount : '$amount${l.listSeparator}$warning',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            civicText(
              label,
              text.label.copyWith(color: t.textPrimary).merge(so.textStyle),
            ),
            const SizedBox(height: CivicSpacing.s8),
            CivicSpringValue(
              value: share(value),
              role: CivicMotionRole.state,
              builder: (context, at, _) => CivicSpringValue(
                value: over ? 1 : 0,
                role: CivicMotionRole.state,
                effects: true,
                builder: (context, warn, _) => SizedBox(
                  height: gauge,
                  child: CustomPaint(
                    painter: _Gauge(
                      at: at.clamp(0.0, 1.0),
                      high: mark == null ? null : share(mark),
                      track: so.backgroundColor ?? t.secondaryFill,
                      bar: Color.lerp(
                        so.foregroundColor ?? t.action,
                        t.danger,
                        warn,
                      )!,
                      mark: so.sideColor ?? t.textPrimary,
                      rule: so.side ?? BorderSide(color: t.rule),
                      outline: civicShape(t, so, RawCorner.extraSmall),
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: CivicSpacing.s8),
            Text(amount, style: text.body.copyWith(color: t.textSecondary)),
            if (warning != null)
              Text(
                warning,
                style: text.body.copyWith(
                  color: t.danger,
                  fontWeight: text.label.fontWeight,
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(StringProperty('highLabel', highLabel, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _Gauge extends CustomPainter {
  _Gauge({
    required this.at,
    required this.high,
    required this.track,
    required this.bar,
    required this.mark,
    required this.rule,
    required this.outline,
    required this.rtl,
  });

  final double at;
  final double? high;
  final Color track;
  final Color bar;
  final Color mark;
  final BorderSide rule;
  final OutlinedBorder outline;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // The bar is 10 tall in the middle of 16 (as much of an app's height);
    // the high mark stands over it.
    final thick = size.height * 10 / 16;
    final top = (size.height - thick) / 2;
    final whole = Rect.fromLTWH(0, top, size.width, thick);
    double x(double share) =>
        rtl ? size.width * (1 - share) : size.width * share;
    final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
    canvas
      ..save()
      ..clipPath(outline.getOuterPath(whole, textDirection: direction))
      ..drawRect(whole, Paint()..color = track)
      ..drawRect(
        Rect.fromLTRB(
          rtl ? x(at) : 0,
          top,
          rtl ? size.width : x(at),
          top + thick,
        ),
        Paint()..color = bar,
      )
      ..restore();
    outline.copyWith(side: rule).paint(canvas, whole, textDirection: direction);
    final h = high;
    if (h != null) {
      final at = x(h).clamp(1.0, size.width - 1);
      canvas.drawRect(
        Rect.fromLTWH(at - 1, 0, 2, size.height),
        Paint()..color = mark,
      );
    }
  }

  @override
  bool shouldRepaint(_Gauge old) =>
      old.at != at ||
      old.high != high ||
      old.track != track ||
      old.bar != bar ||
      old.mark != mark ||
      old.rule != rule ||
      old.outline != outline ||
      old.rtl != rtl;
}

// Several amounts in one bar, told apart by their hatching as well as their
// colour, with a gap of the page between them.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final CivicMeter meter;

  // Between two parts, and the least a part is drawn at.
  static const double _gap = 2, _least = 4;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([meter.style, t.meterStyle], const {});
    final height = civicAsksSize(so)
        ? civicAskedSize(so, const Size(0, _height)).height
        : _height;
    return civicWidthOf(
      so,
      RawPartsMeter(
        parts: meter.parts!,
        total: meter.total,
        freeLabel: meter.freeLabel,
        formatValue: meter.formatValue,
        onActivePartChanged: meter.onActivePartChanged,
        semanticLabel: meter.semanticLabel ?? civicTextOf(meter.label) ?? '',
        motion: t.motion.state,
        builder: (context, details) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            civicText(
              meter.label,
              text.label.copyWith(color: t.textPrimary).merge(so.textStyle),
            ),
            if (meter.valueLabel case final said?)
              Text(said, style: text.body.copyWith(color: t.textSecondary)),
            RawPartsMeterBar(
              child: Padding(
                // More to point at than the bar itself.
                padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
                child: SizedBox(
                  height: height,
                  child: _bar(context, details, so),
                ),
              ),
            ),
            if (meter.legend)
              Wrap(
                spacing: CivicSpacing.s8,
                children: [
                  for (var i = 0; i < details.parts.length; i++)
                    _entry(context, details, i),
                  if (details.free != null)
                    _entry(context, details, details.parts.length),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static const double _height = 20;

  static CivicSeriesLook _lookOf(
    CivicThemeData t,
    RawPartsMeterDetails details,
    int i,
  ) {
    final own = CivicSeriesLook.of(t, i);
    return CivicSeriesLook(
      color: details.parts[i].color ?? own.color,
      dash: own.dash,
      mark: own.mark,
      // From the fifth on a colour comes again, with another hatching.
      hatch: own.hatch,
    );
  }

  Widget _bar(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf so,
  ) {
    final t = context.civicTheme;
    final active = details.active;
    final track = so.backgroundColor ?? t.secondaryFill;
    final shape = civicShape(t, so, RawCorner.extraSmall);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final pieces = <Widget>[];
        void add(int? index, double start, double end, Widget child) =>
            pieces.add(
              PositionedDirectional(
                start: start,
                width: math.max(0, end - start),
                top: 0,
                bottom: 0,
                child: CivicSpringValue(
                  value: active == null || active == index ? 1 : .3,
                  effects: true,
                  child: child,
                  builder: (context, shown, child) =>
                      Opacity(opacity: shown.clamp(0.0, 1.0), child: child),
                ),
              ),
            );
        var from = 0.0;
        for (final (i, part) in details.parts.indexed) {
          if (part.share <= 0) continue;
          final start = math.max(from, part.start * width);
          final end = math.max(
            start + _least,
            math.min((part.start + part.share) * width - _gap, width),
          );
          from = end + _gap;
          add(
            i,
            start,
            end,
            CustomPaint(
              painter: _PartFill(_lookOf(t, details, i), t.background),
            ),
          );
        }
        // What is free, or only empty, is the track after them.
        if (from < width) {
          add(
            details.free == null ? null : details.parts.length,
            from,
            width,
            DecoratedBox(
              decoration: BoxDecoration(
                color: track,
                border: Border.fromBorderSide(
                  so.side ?? BorderSide(color: t.rule),
                ),
              ),
            ),
          );
        }
        return ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          child: Stack(children: pieces),
        );
      },
    );
  }

  Widget _entry(BuildContext context, RawPartsMeterDetails details, int i) {
    final t = context.civicTheme;
    final text = context.civicText;
    final free = i == details.parts.length;
    final part = free ? details.free! : details.parts[i];
    final picked = details.active == i;
    return RawPartsMeterItem(
      index: i,
      child: CivicSpringValue(
        value: picked && details.states.contains(WidgetState.focused) ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        // The keyboard's part lies on the yellow plate, as a link does.
        builder: (context, focus, _) => CustomPaint(
          painter: CivicSurfacePainter(
            fill: t.focus.withValues(alpha: 0),
            edgeColor: t.onFocus,
            edgeHeight: 0,
            press: 0,
            focus: focus,
            focusColor: t.focus,
            barColor: t.focusBar,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: RawTapTargets.of(context).sizeOn().height,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CivicSpacing.s4,
                vertical: CivicSpacing.s4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CivicSpacing.s8,
                children: [
                  if (free)
                    Container(
                      width: _sample(context),
                      height: _sample(context),
                      decoration: BoxDecoration(
                        color: t.secondaryFill,
                        border: Border.all(color: t.textSecondary),
                      ),
                    )
                  else
                    SizedBox.square(
                      dimension: _sample(context),
                      child: CustomPaint(
                        painter: _PartFill(
                          _lookOf(t, details, i),
                          t.background,
                        ),
                      ),
                    ),
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: text.bodySmall.copyWith(
                        color: Color.lerp(t.textPrimary, t.onFocus, focus),
                      ),
                      child: Wrap(
                        spacing: CivicSpacing.s8,
                        children: [
                          Text(part.label),
                          Text(
                            part.valueText,
                            style: TextStyle(
                              fontWeight: picked ? FontWeight.w700 : null,
                              color: Color.lerp(
                                picked ? t.textPrimary : t.textSecondary,
                                t.onFocus,
                                focus,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static double _sample(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16);
}

// A part's fill, in the bar or as its sample.
class _PartFill extends CustomPainter {
  const _PartFill(this.look, this.background);

  final CivicSeriesLook look;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) => civicFillHatched(
    canvas,
    Path()..addRect(Offset.zero & size),
    look.color,
    look.hatch,
    background,
  );

  @override
  bool shouldRepaint(_PartFill old) =>
      old.look.color != look.color ||
      old.look.hatch != look.hatch ||
      old.background != background;
}
