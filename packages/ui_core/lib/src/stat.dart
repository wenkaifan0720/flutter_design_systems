/// A number that matters, with its name and how it changed.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'chart_scale.dart' show RawChartValueFormat;
import 'localizations.dart';
import 'value_semantics.dart';

/// Whether a [RawStat] went up or down.
///
/// {@category Data display}
enum RawStatTrend {
  /// It went up.
  up,

  /// It went down.
  down,

  /// It stayed the same.
  flat,
}

/// Whether the change of a [RawStat] is good, such as for its colour.
///
/// {@category Data display}
enum RawStatSentiment {
  /// Good: more where more is better, or less where less is better.
  positive,

  /// Bad.
  negative,

  /// Neither, or there is no change.
  neutral,
}

/// A piece of a value, a number or a unit: "15h 45m" has four.
///
/// {@category Data display}
@immutable
class RawStatValuePart {
  /// A piece with [text].
  const RawStatValuePart(this.text, {this.isUnit = false});

  /// A unit, for you to draw smaller than the number.
  const RawStatValuePart.unit(this.text) : isUnit = true;

  /// The text.
  final String text;

  /// Whether it is a unit, such as "h" or "%".
  final bool isUnit;

  @override
  bool operator ==(Object other) =>
      other is RawStatValuePart && other.text == text && other.isUnit == isUnit;

  @override
  int get hashCode => Object.hash(text, isUnit);

  @override
  String toString() =>
      isUnit ? 'RawStatValuePart.unit($text)' : 'RawStatValuePart($text)';
}

// Unicode's LEFT-TO-RIGHT ISOLATE and POP DIRECTIONAL ISOLATE: a signed
// change keeps its sign before its figures in a right-to-left line.
const _ltrIsolate = '\u2066';
const _rtlIsolate = '\u2067';
const _popIsolate = '\u2069';

// A letter of a script written right to left; Arabic figures are not letters,
// and a number in them still reads left to right.
final RegExp _rtlLetter = RegExp(
  r'(?=\p{L})[\p{Script=Arabic}\p{Script=Hebrew}\p{Script=Syriac}'
  r'\p{Script=Thaana}\p{Script=Nko}]',
  unicode: true,
);

/// What a [RawStat]'s builder gets to draw it.
///
/// {@category Data display}
@immutable
class RawStatDetails {
  /// Made by the [RawStat].
  const RawStatDetails({
    required this.label,
    required this.value,
    required this.change,
    required this.trend,
    required this.sentiment,
    required this.comparison,
    required this.semanticsValue,
    this.valueParts = const [],
    this.footnote,
    this.history = const [],
  });

  /// The name, such as "Revenue".
  final String label;

  /// The value as text, such as "$12,400".
  final String value;

  /// The value in pieces, to draw the units smaller. It is one piece when
  /// [RawStat.valueParts] is null.
  final List<RawStatValuePart> valueParts;

  /// How much it changed, without a sign, such as "12%"; null for no change.
  final String? change;

  /// Whether it went up or down; null without a [change].
  final RawStatTrend? trend;

  /// Whether the change is good.
  final RawStatSentiment sentiment;

  /// What it is compared with, such as "vs last month"; null for none.
  final String? comparison;

  /// A line below the value, such as "Updated 5 min ago"; null for none.
  final String? footnote;

  /// The last values, oldest first, for a small chart; empty for none.
  final List<double> history;

  /// What a screen reader hears after the [label]. Use it when you put the stat
  /// in a button of your own.
  final String semanticsValue;

  /// The [change] with its sign, such as "+12%"; null without a [change]. The
  /// sign is on the right side of the number in every language.
  String? get signedChange => switch ((change, trend)) {
    (final c?, RawStatTrend.up) => _signed('+', c),
    (final c?, RawStatTrend.down) => _signed('−', c),
    (final c?, _) => c,
    _ => null,
  };

  static String _signed(String sign, String change) {
    final isolate = _rtlLetter.hasMatch(change) ? _rtlIsolate : _ltrIsolate;
    return '$isolate$sign$change$_popIsolate';
  }
}

/// Builds a [RawStat].
///
/// {@category Data display}
typedef RawStatBuilder = Widget Function(
  BuildContext context,
  RawStatDetails details,
);

/// A number that matters, such as the revenue on a dashboard, with its name and
/// how it changed.
///
/// [builder] draws it. [changeOf] writes the change between two numbers. Set
/// [increaseIsPositive] to false where less is better, such as for costs.
///
/// To line up the numbers of several stats in a [Row], put each in a
/// [RawStatValue] and use [CrossAxisAlignment.baseline].
///
/// ```dart
/// RawStat(
///   label: 'Revenue',
///   value: r'$12,400',
///   change: '12%',
///   trend: RawStatTrend.up,
///   builder: (context, details) => Text(details.value),
/// )
/// ```
///
/// {@category Data display}
class RawStat extends StatelessWidget {
  /// A stat with the name [label] and the [value].
  const RawStat({
    super.key,
    required this.label,
    required this.value,
    required this.builder,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.valueParts,
    this.footnote,
    this.history,
    this.historySummary,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// The name, such as "Revenue".
  final String label;

  /// The value as text, such as "$12,400". [RawChartValueFormat] can write it.
  final String value;

  /// Builds the stat.
  final RawStatBuilder builder;

  /// How much it changed, without a sign, such as "12%"; null for no change. It
  /// needs a [trend].
  final String? change;

  /// Whether it went up or down.
  final RawStatTrend? trend;

  /// Whether going up is good.
  final bool increaseIsPositive;

  /// What it is compared with, such as "vs last month"; null for none.
  final String? comparison;

  /// The [value] in pieces, for a builder that draws the units smaller; null
  /// uses the whole value. A screen reader reads [value].
  final List<RawStatValuePart>? valueParts;

  /// A line below the value, such as "Updated 5 min ago"; null for none.
  final String? footnote;

  /// The last values, oldest first, for a small chart that the builder draws;
  /// null for none. Describe it in [historySummary].
  final List<double>? history;

  /// The small chart as a short text for a screen reader, such as "rising for 6
  /// weeks"; null doesn't mention it.
  final String? historySummary;

  /// The change from [previous] to [current] as text, and whether it went up or
  /// down.
  ///
  /// It is a percentage, or with [asShare] false, or a [previous] of 0, the
  /// difference written by [format]. A change that rounds to 0 is
  /// [RawStatTrend.flat].
  static ({String change, RawStatTrend trend}) changeOf(
    double previous,
    double current,
    RawWidgetsLocalizations localizations, {
    bool asShare = true,
    int fractionDigits = 0,
    RawChartValueFormat format = const RawChartValueFormat(),
  }) {
    final delta = current - previous;
    final share = asShare && previous != 0;
    String write(double v) => share
        ? localizations.formatPercent(v, fractionDigits: fractionDigits)
        : format.format(v, localizations, fractionDigits: fractionDigits);
    final text = write(share ? (delta / previous).abs() : delta.abs());
    final trend = delta == 0 || text == write(0)
        ? RawStatTrend.flat
        : delta > 0
        ? RawStatTrend.up
        : RawStatTrend.down;
    return (change: text, trend: trend);
  }

  RawStatSentiment get _sentiment => switch (change == null ? null : trend) {
    RawStatTrend.up when increaseIsPositive => RawStatSentiment.positive,
    RawStatTrend.up => RawStatSentiment.negative,
    RawStatTrend.down when increaseIsPositive => RawStatSentiment.negative,
    RawStatTrend.down => RawStatSentiment.positive,
    _ => RawStatSentiment.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final c = change;
    final moved = c == null
        ? null
        : switch (trend!) {
            RawStatTrend.up => l.statIncreaseLabel(c),
            RawStatTrend.down => l.statDecreaseLabel(c),
            RawStatTrend.flat => l.statNoChangeLabel,
          };
    final heard = [
      value,
      ?moved,
      ?comparison,
      ?historySummary,
      ?footnote,
    ].join(l.listSeparator);
    final details = RawStatDetails(
      label: label,
      value: value,
      change: c,
      trend: c == null ? null : trend,
      sentiment: _sentiment,
      comparison: comparison,
      semanticsValue: heard,
      valueParts: valueParts ?? [RawStatValuePart(value)],
      footnote: footnote,
      history: history ?? const [],
    );
    return RawValueSemantics(
      container: true,
      label: label,
      value: heard,
      child: _StatBaseline(
        child: ExcludeSemantics(child: builder(context, details)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(ObjectFlagProperty<RawStatBuilder>.has('builder', builder))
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
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      );
  }
}

/// Draws the values of several stats in the same size.
///
/// It works on each [RawStatValue] in [child] that has [RawStatValue.fit]: when
/// one of them has to shrink, the others shrink as much.
///
/// ```dart
/// const RawStatGroup(
///   child: Row(
///     children: [
///       Expanded(child: RawStatValue(fit: true, child: Text('15h 45m'))),
///       Expanded(child: RawStatValue(fit: true, child: Text(r'$12,400'))),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawStatGroup extends SingleChildRenderObjectWidget {
  /// Draws the values in [child] in the same size.
  const RawStatGroup({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStatGroup();
}

class _RenderStatGroup extends RenderProxyBox implements RawPaintsNothing {
  final Set<_RenderStatValue> _values = {};

  // How far every figure is shrunk: as far as the one that needs it most.
  double _scale = 1;
  bool _again = false;

  // The room and the number of figures it was found for.
  double? _room;
  int _count = 0;

  // How much larger the figures have to come out before they grow.
  static const double _clearly = 1.125;

  @override
  void performLayout() {
    super.performLayout();
    final needed = _values.fold(1.0, (least, v) => math.min(least, v._needed));
    final same = constraints.maxWidth == _room && _values.length == _count;
    _room = constraints.maxWidth;
    _count = _values.length;
    if (needed == _scale) return;
    if (same && needed > _scale && needed < _scale * _clearly) return;
    // How far a figure has to shrink is known once all are laid out. Those that
    // shrank by another measure are laid out again.
    _scale = needed;
    _again = true;
    invokeLayoutCallback<BoxConstraints>((_) {
      for (final value in _values) {
        if (value._scale != needed) value.markNeedsLayout();
      }
    });
    _again = false;
    super.performLayout();
  }

  // What is marked in the middle of this layout is laid out by the end of it.
  @override
  void markNeedsLayout() {
    if (!_again) super.markNeedsLayout();
  }
}

/// The value of a [RawStat]. Put it round the number in your builder, so that a
/// [Row] with [CrossAxisAlignment.baseline] lines up the numbers of several
/// stats.
///
/// To shrink a number that is too long, set [fit]; in a [FittedBox] the numbers
/// would no longer line up.
///
/// ```dart
/// const RawStatValue(child: Text(r'$12,400'))
/// ```
///
/// {@category Data display}
class RawStatValue extends SingleChildRenderObjectWidget {
  /// Marks [child] as the value.
  const RawStatValue({
    super.key,
    this.fit = false,
    this.alignment = AlignmentDirectional.centerStart,
    required Widget super.child,
  });

  /// Whether the value shrinks when it is too large for the space.
  final bool fit;

  /// Where the value is in the space when it [fit]s.
  final AlignmentGeometry alignment;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStatValue(
    fit: fit,
    alignment: alignment,
    textDirection: Directionality.maybeOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderBox renderObject) {
    (renderObject as _RenderStatValue)
      ..fit = fit
      ..alignment = alignment
      ..textDirection = Directionality.maybeOf(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'fit',
          value: fit,
          ifTrue: 'shrinks to fit',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: AlignmentDirectional.centerStart,
        ),
      );
  }
}

class _RenderStatValue extends RenderProxyBox {
  _RenderStatValue({
    required this._fit,
    required this._alignment,
    this._textDirection,
  });

  bool get fit => _fit;
  bool _fit;
  set fit(bool value) {
    if (value == _fit) return;
    _fit = value;
    markNeedsLayout();
  }

  AlignmentGeometry get alignment => _alignment;
  AlignmentGeometry _alignment;
  set alignment(AlignmentGeometry value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  TextDirection? get textDirection => _textDirection;
  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // The child's alphabetic and ideographic baselines, as laid out and
  // drawn: shrunk and moved with it.
  double? _alphabetic;
  double? _ideographic;

  // How a figure that fits is drawn: shrunk by _scale, from _shift. Alone it
  // would be shrunk by _needed.
  double _scale = 1, _needed = 1;
  Offset _shift = Offset.zero;
  _RenderStatGroup? _group;
  final LayerHandle<TransformLayer> _layer = LayerHandle<TransformLayer>();

  bool get _fitting => _fit && child != null;

  Matrix4 get _transform =>
      Matrix4.translationValues(_shift.dx, _shift.dy, 0)
        ..scaleByDouble(_scale, _scale, 1, 1);

  double _neededBy(Size natural, BoxConstraints constraints) {
    var scale = 1.0;
    if (natural.width > constraints.maxWidth) {
      scale = math.min(scale, constraints.maxWidth / natural.width);
    }
    if (natural.height > constraints.maxHeight) {
      scale = math.min(scale, constraints.maxHeight / natural.height);
    }
    return scale;
  }

  // The size, the shrink and the shift of a child of [natural] size in
  // [constraints], as BoxFit.scaleDown places it, no larger than its group has
  // it.
  (Size, double, Offset) _place(Size natural, BoxConstraints constraints) {
    final scale = math.min(
      _neededBy(natural, constraints),
      _group?._scale ?? 1,
    );
    final drawn = natural * scale;
    final size = constraints.constrain(drawn);
    final shift = _alignment
        .resolve(_textDirection)
        .inscribe(drawn, Offset.zero & size)
        .topLeft;
    return (size, scale, shift);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    if (!_fitting) return super.computeDryLayout(constraints);
    return _place(child!.getDryLayout(const BoxConstraints()), constraints).$1;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    if (!_fitting) return super.computeDryBaseline(constraints, baseline);
    final own = child!.getDryBaseline(const BoxConstraints(), baseline);
    if (own == null) return null;
    final (_, scale, shift) = _place(
      child!.getDryLayout(const BoxConstraints()),
      constraints,
    );
    return shift.dy + own * scale;
  }

  _RenderStatGroup? _groupAbove() {
    for (RenderObject? up = parent; up != null; up = up.parent) {
      if (up is _RenderStatGroup) return up;
    }
    return null;
  }

  void _join(_RenderStatGroup? group) {
    if (group != _group) _group?._values.remove(this);
    _group = group?.._values.add(this);
  }

  // The figures beside it may change with it, though what lies between has a size
  // of its own.
  @override
  void markNeedsLayout() {
    super.markNeedsLayout();
    if (_group == null) return;
    for (var up = parent; up != null; up = up.parent) {
      up.markNeedsLayout();
      if (up == _group) break;
    }
  }

  @override
  void detach() {
    _group?.markNeedsLayout();
    _join(null);
    super.detach();
  }

  @override
  void performLayout() {
    final child = this.child;
    _join(_fitting ? _groupAbove() : null);
    if (_fitting) {
      child!.layout(const BoxConstraints(), parentUsesSize: true);
      _needed = _neededBy(child.size, constraints);
      final (size, scale, shift) = _place(child.size, constraints);
      this.size = size;
      _scale = scale;
      _shift = shift;
    } else {
      super.performLayout();
      _scale = 1;
      _shift = Offset.zero;
    }
    double? drawn(double? own) => own == null ? null : _shift.dy + own * _scale;
    _alphabetic = drawn(
      child?.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true),
    );
    _ideographic = drawn(
      child?.getDistanceToBaseline(TextBaseline.ideographic, onlyReal: true),
    );
    for (RenderObject? up = parent; up != null; up = up.parent) {
      if (up is _RenderStatBaseline) {
        up._value = this;
        break;
      }
    }
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    if (!_fitting) return super.computeDistanceToActualBaseline(baseline);
    return baseline == TextBaseline.alphabetic ? _alphabetic : _ideographic;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (!_fitting || _scale == 1) {
      _layer.layer = null;
      context.paintChild(child, offset + _shift);
      return;
    }
    _layer.layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: _layer.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!_fitting) {
      return super.hitTestChildren(result, position: position);
    }
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child!.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (!_fitting) return super.applyPaintTransform(child, transform);
    transform.multiply(_transform);
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

class _StatBaseline extends SingleChildRenderObjectWidget {
  const _StatBaseline({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStatBaseline();
}

class _RenderStatBaseline extends RenderProxyBox {
  _RenderStatValue? _value;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final value = _value;
    if (value == null || !value.attached || !value.hasSize || !_holds(value)) {
      return super.computeDistanceToActualBaseline(baseline);
    }
    final own = baseline == TextBaseline.alphabetic
        ? value._alphabetic
        : value._ideographic;
    if (own == null) return super.computeDistanceToActualBaseline(baseline);
    // Where the figure stands in the stat: the offsets down to it.
    var dy = 0.0;
    for (RenderObject? at = value; at != null && at != this; at = at.parent) {
      final data = at.parentData;
      if (data is BoxParentData) dy += data.offset.dy;
    }
    return dy + own;
  }

  // Whether [value] is still this stat's figure (a rebuilt builder may have
  // dropped it).
  bool _holds(RenderObject value) {
    for (RenderObject? up = value.parent; up != null; up = up.parent) {
      if (up is _RenderStatBaseline) return identical(up, this);
    }
    return false;
  }
}
