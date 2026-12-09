/// A span along a ruled track, in Ledger's hand, over ui_core's
/// [RawRangeSlider].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/pointer_wash.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A span's two values, low and high: ui_core's [RawRangeValues].
typedef LedgerRangeValues = RawRangeValues;

/// A span between two values (an amount from and to, a range of dates in
/// light mode) set along the slider's ruled track: the dark rule between the two
/// knobs, the dot leader outside them, each knob a ring of the text colour holding
/// the paper, flat on the rule. Over it the [label] in the small capitals
/// and the span in the mono, its [unit] after it. Drag a knob, or tap the
/// track to bring the nearer one; the arrow keys step the focused knob,
/// which takes the accountant's double rule under it; a knob a pointer is
/// over darkens its paper, a held one sinks a pixel. The knobs keep
/// [minGap] apart; [divisions] snaps them and ticks the track. Each knob's
/// target is the minimum tap target; a screen reader hears each knob by its own
/// label and value. A null [onChanged] dims it.
///
/// ```dart
/// LedgerRangeSlider(label: Text('Amount'), values: const LedgerRangeValues(20, 180), max: 500, format: (v) => '\$${v.round()}', onChanged: (v) {})
/// ```
class LedgerRangeSlider extends StatelessWidget {
  /// A span at [values] between [min] and [max].
  const LedgerRangeSlider({
    required this.label,
    required this.values,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.format,
    this.unit,
    this.startLabel,
    this.endLabel,
    this.style,
    super.key,
  }) : assert(min < max),
       assert(divisions == null || divisions > 0),
       assert(minGap >= 0);

  /// What it sets: printed over the track and spoken.
  final Widget label;

  /// The span chosen.
  final LedgerRangeValues values;

  /// Called as a knob moves; null dims the slider.
  final ValueChanged<LedgerRangeValues>? onChanged;

  /// Called when a drag or a key press settles.
  final ValueChanged<LedgerRangeValues>? onChangeEnd;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps the range is cut into; null is continuous.
  final int? divisions;

  /// The least the two knobs keep apart.
  final double minGap;

  /// How a value's figure prints, in the line and to a screen reader.
  final String Function(double value)? format;

  /// The word after the span ("days").
  final String? unit;

  /// What a screen reader calls the lower knob; null: ui_core's word.
  final String? startLabel;

  /// What a screen reader calls the upper knob; null: ui_core's word.
  final String? endLabel;

  String _figure(double v) =>
      format?.call(v) ??
      (v == v.roundToDouble() || max - min >= 10
          ? '${v.round()}'
          : v.toStringAsFixed(1));

  /// Its look, over `components.slider`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('format', format));
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(DiagnosticsProperty<LedgerRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<LedgerRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<LedgerRangeValues>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(StringProperty('startLabel', startLabel, defaultValue: null))
      ..add(StringProperty('endLabel', endLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final live = onChanged != null;
    final so = LedgerStyleOf(
      [style, t.components.slider],
      {if (!live) WidgetState.disabled},
    );
    final floor = so.tapTargetSize ?? RawTapTargets.of(context).sizeOn();
    final side = floor.height;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Opacity(
      opacity: live ? 1 : _off,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: ledgerText(
                    label,
                    upper: true,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: so.textStyleOver(t.label.colored(t.textSecondary)),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Text.rich(
                  TextSpan(
                    // The span reads low to high in either direction.
                    text:
                        '${_figure(values.start)} – '
                        '${_figure(values.end)}',
                    style: so.textStyleIn(
                      t.amount,
                      so.foregroundColor ?? t.textPrimary,
                    ),
                    children: [
                      if (unit != null)
                        TextSpan(
                          text: ' $unit',
                          style: so.textStyleOver(
                            t.bodySmall.colored(t.textSecondary),
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
          Semantics(
            label: ledgerTextOf(label),
            container: true,
            child: RawRangeSlider(
              values: values,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
              min: min,
              max: max,
              divisions: divisions,
              minGap: minGap,
              startLabel: startLabel,
              endLabel: endLabel,
              semanticFormatterCallback: (v) =>
                  unit == null ? _figure(v) : '${_figure(v)} $unit',
              thumbSize: Size(side, side),
              trackBuilder: (context, track) => ConstrainedBox(
                constraints: so.sized(BoxConstraints.tightFor(height: side)),
                child: CustomPaint(
                  painter: _Span(
                    start: track.start,
                    end: track.end,
                    rtl: rtl,
                    divisions: divisions,
                    rule: so.foregroundColor ?? t.textPrimary,
                    dots: so.sideColor ?? t.textTertiary,
                    tick: so.side?.color ?? t.borderStrong,
                  ),
                ),
              ),
              thumbBuilder: (context, index, states) =>
                  _Knob(states: states, style: style),
            ),
          ),
        ],
      ),
    );
  }

  static const double _off = .45;
}

/// A knob: the paper in a ring of the text colour, 22 across; darker paper under a
/// pointer, its text colour a shade deeper while held ([LedgerImpression]), the
/// double rule under it with focus.
class _Knob extends StatelessWidget {
  const _Knob({required this.states, this.style});

  final Set<WidgetState> states;

  // The slider's style, over `components.slider`: the knob's paper, rule
  // and outline.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final hovered = states.contains(WidgetState.hovered);
    final pressed =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    final focused = states.contains(WidgetState.focused);
    return Center(
      child: LedgerEase(
        value: pressed ? LedgerImpression.pressed : 0,
        builder: (context, depth, child) =>
            LedgerImpression(color: t.textPrimary, depth: depth, child: child),
        child: LedgerSurface(
          style: LedgerStyleOf([style, t.components.slider], states).dress(
            LedgerSurfaceStyle(
              foregroundColor: t.textPrimary,
              decoration: BoxDecoration(
                // Under a pointer the knob's paper goes toward the ink, as a
                // row's does.
                color: pressed
                    ? t.selectedFill
                    : hovered
                    ? Color.lerp(
                        t.surface,
                        t.textPrimary,
                        LedgerPointerWash.depth,
                      )
                    : t.surface,
                shape: BoxShape.circle,
                border: Border.all(color: t.textPrimary, width: 1.5),
              ),
            ),
          ),
          builder: (context, s, _) => SizedBox(
            width: _knob,
            height: _knob + 2 * _ruleRoom,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                SizedBox(
                  width: _knob,
                  height: _knob,
                  child: DecoratedBox(decoration: s.decoration),
                ),
                // The accountant's double rule under the knob with focus.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LedgerEase(
                    value: focused ? 1 : 0,
                    builder: (context, shown, _) => Opacity(
                      opacity: shown.clamp(0.0, 1.0),
                      child: Column(
                        spacing: LedgerChromeMetrics.focusGap,
                        children: [
                          for (var i = 0; i < 2; i++)
                            SizedBox(
                              height: LedgerChromeMetrics.focusRing,
                              width: _knob,
                              child: ColoredBox(color: t.textPrimary),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const double _knob = 22;
  static const double _ruleRoom =
      2 * LedgerChromeMetrics.focusGap + 2 * LedgerChromeMetrics.focusRing + 2;
}

/// The track: the dark rule between the knobs, the leader outside them and
/// the ticks of a stepped one.
class _Span extends CustomPainter {
  _Span({
    required this.start,
    required this.end,
    required this.rtl,
    required this.divisions,
    required this.rule,
    required this.dots,
    required this.tick,
  });

  final double start;
  final double end;
  final bool rtl;
  final int? divisions;
  final Color rule;
  final Color dots;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    double at(double f) => (rtl ? 1 - f : f) * size.width;
    final a = at(start);
    final b = at(end);
    canvas.drawLine(
      Offset(a, y),
      Offset(b, y),
      Paint()
        ..color = rule
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final dot = Paint()..color = dots;
    const pitch = LedgerChromeMetrics.leaderPitch;
    final lo = a < b ? a : b;
    final hi = a < b ? b : a;
    for (var d = lo - _clear; d >= -_knob; d -= pitch) {
      canvas.drawCircle(Offset(d, y), .9, dot);
    }
    for (var d = hi + _clear; d <= size.width + _knob; d += pitch) {
      canvas.drawCircle(Offset(d, y), .9, dot);
    }
    final n = divisions;
    if (n != null && n <= 20) {
      final ticks = Paint()
        ..color = tick
        ..strokeWidth = 1;
      for (var i = 0; i <= n; i++) {
        final tx = at(i / n);
        canvas.drawLine(Offset(tx, y + 15), Offset(tx, y + 19), ticks);
      }
    }
  }

  // The leader starts clear of a knob's ring, and runs under the track's
  // ends to where a knob at the end would stand.
  static const double _clear = 16;
  static const double _knob = 11;

  @override
  bool shouldRepaint(_Span old) =>
      old.start != start ||
      old.end != end ||
      old.rtl != rtl ||
      old.divisions != divisions ||
      old.rule != rule ||
      old.dots != dots ||
      old.tick != tick;
}
