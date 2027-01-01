/// Charts whose lines, bars, axes and labels you draw.
library;

import 'dart:async';
import 'dart:collection' show ListBase;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'chart_scale.dart';
import 'date_field.dart' show RawTimeOfDay;
import 'drag_escape.dart';
import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/drags.dart';
import 'internal/key_owner.dart';
import 'internal/pinch.dart';
import 'internal/web_semantics.dart';
import 'internal/wheel_drag.dart';
import 'localizations.dart';
import 'motion.dart';
import 'value_handle.dart';
import 'value_semantics.dart';
import 'web_semantics_actions.dart';

part 'chart_overview.dart';
part 'chart_range.dart';
part 'parts_meter.dart';

/// A point of a [RawChartSeries]. With a null [y], or one that isn't a finite
/// number, it is a gap.
///
/// {@category Data display}
@immutable
class RawChartPoint {
  /// A point at [x], which is the place of the category on a
  /// [RawChartXAxis.band] axis.
  const RawChartPoint(this.x, double? y) : _y = y;

  /// A point at a time.
  RawChartPoint.time(DateTime x, double? y)
    : x = x.millisecondsSinceEpoch.toDouble(),
      _y = y;

  /// The place along the x axis; for a time, the milliseconds since the epoch.
  final double x;

  final double? _y;

  /// The value; null for a gap.
  double? get y => switch (_y) {
    final y? when y.isFinite && x.isFinite => y,
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is RawChartPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'RawChartPoint($x, $y)';
}

/// A line, an area or a set of bars in a chart: a name and its points.
///
/// {@category Data display}
@immutable
class RawChartSeries {
  /// A series with the name [label].
  const RawChartSeries({required this.label, required this.points});

  /// The name, for a legend and a screen reader.
  final String label;

  /// The points, in order of their x values.
  final List<RawChartPoint> points;

  @override
  bool operator ==(Object other) =>
      other is RawChartSeries &&
      other.label == label &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(label, Object.hashAll(points));

  @override
  String toString() => 'RawChartSeries($label, ${points.length} points)';
}

/// What the x values of a [RawChart] are.
///
/// {@category Data display}
enum RawChartXAxis {
  /// Numbers.
  linear,

  /// Times, in milliseconds since the epoch ([RawChartPoint.time]).
  time,

  /// Categories, by their place from 0, as for bars.
  band,
}

/// Which point of a [RawChart] the pointer selects.
///
/// {@category Data display}
enum RawChartPicking {
  /// The nearest one along the x axis. For lines, areas and bars.
  alongX,

  /// The nearest one in every direction, as for dots that aren't in a line. The
  /// axes also get space round the outer points.
  nearest,
}

/// Which touches select a point in a chart. A mouse over it, the keyboard and a
/// screen reader always can.
///
/// {@category Data display}
enum RawChartInteraction {
  /// A tap, and a drag along the x axis. A widget round the chart doesn't get
  /// either of them.
  tapAndDrag,

  /// A tap. A drag scrolls the page or list round the chart.
  tapOnly,

  /// A drag along the x axis. A tap goes to the widget round the chart, such as
  /// a card.
  dragOnly,

  /// None: every touch goes to the widget round the chart.
  hoverOnly,
}

/// A point in a chart, by its series and its place in it.
///
/// {@category Data display}
@immutable
class RawChartPointRef {
  /// The point [index] of the series [series].
  const RawChartPointRef(this.series, this.index);

  /// The place of the series in [RawChart.series].
  final int series;

  /// The place of the point in its series.
  final int index;

  @override
  bool operator ==(Object other) =>
      other is RawChartPointRef &&
      other.series == series &&
      other.index == index;

  @override
  int get hashCode => Object.hash(series, index);

  @override
  String toString() => 'RawChartPointRef($series, $index)';
}

/// What a [RawChart]'s builder gets to draw it.
///
/// {@category Data display}
@immutable
class RawChartDetails {
  /// Made by the chart.
  const RawChartDetails({
    required this.size,
    required this.plotArea,
    required this.x,
    required this.y,
    required this.xTicks,
    required this.yTicks,
    required this.series,
    required this.active,
    required this.activePosition,
    required this.activeBy,
    required this.states,
    this.textDirection = TextDirection.ltr,
    this.direction = Axis.horizontal,
    this.marked,
  });

  /// The size of the chart.
  final Size size;

  /// Where to draw the points: the chart without its padding and the space for
  /// the labels of the y axis.
  final Rect plotArea;

  /// The direction of the x axis ([RawChart.direction]).
  final Axis direction;

  /// The direction of the text. In right-to-left text the x axis starts at the
  /// right.
  final TextDirection textDirection;

  /// Turns an x value into a position in the chart.
  final RawScale x;

  /// Turns a y value into a position in the chart.
  final RawLinearScale y;

  /// The ticks of the x axis, with their labels.
  final List<RawScaleTick> xTicks;

  /// The ticks of the y axis, with their labels.
  final List<RawScaleTick> yTicks;

  /// The series to draw now. While the data changes, their values are between
  /// the old and the new ones.
  final List<RawChartSeries> series;

  /// The selected point, also where people select it in another chart with the
  /// same [RawChart.range]; null for none.
  final RawChartPointRef? active;

  /// The position of the [active] point, for a tooltip.
  final Offset? activePosition;

  /// What selected the [active] point, so that a tooltip can keep away from a
  /// finger. Null for the keyboard and a screen reader.
  final PointerDeviceKind? activeBy;

  /// The states: hovered, and focused (by the keyboard).
  final Set<WidgetState> states;

  /// The area that a mouse is marking to zoom to, across the whole [plotArea];
  /// null for none. Draw it over the plot, such as in a light tint.
  final Rect? marked;

  // From edge to edge of the plot, in x values.
  _Edges get _edges {
    final (from, to) = direction == Axis.horizontal
        ? (x.invert(plotArea.left), x.invert(plotArea.right))
        : (x.invert(plotArea.top), x.invert(plotArea.bottom));
    return from <= to ? (from, to) : (to, from);
  }

  /// The places of the first and the last point in view in [series]. The last
  /// one is before the first when none is.
  (int, int) inView(int series) => _inView(this.series[series].points, _edges);

  /// The lines to draw for [series]: one, or several where there are gaps.
  ///
  /// They go on to one point past each edge, so clip them to the [plotArea].
  /// Where there are more points than the eye can tell apart, they have only the
  /// lowest and the highest of every two pixels. [Canvas.drawPoints] draws them
  /// much faster than a path.
  List<List<Offset>> linesOf(int series) {
    final points = this.series[series].points;
    final edges = _edges;
    var (first, last) = _inView(points, edges);
    first = math.max(0, first - 1);
    last = math.min(points.length - 1, last + 1);
    final room = direction == Axis.horizontal
        ? plotArea.width
        : plotArea.height;
    final thins = last - first > room;
    // Counted in x values, so that a chart that moves keeps the same points.
    final step = (edges.$2 - edges.$1) / math.max(1, room / 2);
    final lines = <List<Offset>>[];
    var line = <Offset>[];
    int? low, high, here;
    void put(int i) => line.add(positionOf(RawChartPointRef(series, i)));
    void putBoth() {
      if (low == null) return;
      put(math.min(low!, high!));
      if (low != high) put(math.max(low!, high!));
      low = high = null;
    }

    for (var i = first; i <= last; i++) {
      final y = points[i].y;
      if (y == null) {
        putBoth();
        if (line.isNotEmpty) lines.add(line);
        line = [];
      } else if (!thins) {
        put(i);
      } else {
        final at = (points[i].x / step).floor();
        if (at != here) putBoth();
        here = at;
        if (low == null || y < points[low!].y!) low = i;
        if (high == null || y > points[high!].y!) high = i;
      }
    }
    putBoth();
    if (line.isNotEmpty) lines.add(line);
    return lines;
  }

  /// The position of [point] now. A gap is at the smallest y value.
  Offset positionOf(RawChartPointRef point) {
    final p = series[point.series].points[point.index];
    final along = x.map(p.x);
    final across = y.map(p.y ?? y.min);
    return direction == Axis.horizontal
        ? Offset(along, across)
        : Offset(across, along);
  }
}

// A number an app has none for (an average of nothing) is no value.
double? _finite(double? value) =>
    value != null && value.isFinite ? value : null;

double _sliceValue(RawPieSlice slice) => math.max(0, _finite(slice.value) ?? 0);

/// Builds a [RawChart].
///
/// {@category Data display}
typedef RawChartBuilder = Widget Function(
  BuildContext context,
  RawChartDetails details,
);

/// Writes a value as text.
///
/// {@category Data display}
typedef RawChartFormat = String Function(double value);

// The smallest step between neighbouring x values: how finely a time axis's
// points are told apart.
double _xGapOf(List<RawChartSeries> series) {
  var gap = double.infinity;
  for (final s in series) {
    for (var i = 1; i < s.points.length; i++) {
      final d = (s.points[i].x - s.points[i - 1].x).abs();
      if (d > 0) gap = math.min(gap, d);
    }
  }
  return gap;
}

// An x value in words: [format]'s, or the reader's number, a category's
// name, or a date as fine as [gap] needs.
String _xText(
  double x,
  RawWidgetsLocalizations l, {
  required RawChartXAxis axis,
  required List<String>? categories,
  required RawChartFormat? format,
  required double gap,
}) {
  if (format != null) return format(x);
  switch (axis) {
    case RawChartXAxis.linear:
      return l.formatFigure(x);
    case RawChartXAxis.band:
      final i = x.round();
      return categories != null && i >= 0 && i < categories.length
          ? categories[i]
          : l.formatFigure(i + 1);
    case RawChartXAxis.time:
      final at = DateTime.fromMillisecondsSinceEpoch(x.round());
      const day = 86400000;
      if (gap.isInfinite) return l.formatFullDate(at);
      if (gap >= 365 * day) return l.formatYear(at);
      if (gap >= 28 * day) return l.formatMonthYear(at);
      if (gap >= day) return l.formatFullDate(at);
      return '${l.formatShortMonthDay(at)}${l.listSeparator}'
          '${l.formatTimeOfDay(RawTimeOfDay.fromDateTime(at))}';
  }
}

/// A chart with lines, areas or bars, which [builder] draws. The chart gives it
/// the positions, ticks and labels, and moves the values when the data changes.
///
/// The user selects a point with the pointer, a finger or the arrow keys, for a
/// tooltip that you draw. Set [interaction] when the chart is in a card that
/// opens on a tap, or in a list.
///
/// With a [range] people can zoom in along the x axis. Put a [RawChartOverview]
/// below it, or buttons such as "Last 7 days", so that they find the way back.
///
/// A screen reader hears [semanticLabel] and a summary of the data.
///
/// ```dart
/// RawChart(
///   semanticLabel: 'Revenue',
///   series: const [
///     RawChartSeries(
///       label: 'Revenue',
///       points: [RawChartPoint(0, 820), RawChartPoint(1, 1240)],
///     ),
///   ],
///   builder: (context, chart) => CustomPaint(size: chart.size),
/// )
/// ```
///
/// {@category Data display}
class RawChart extends StatefulWidget {
  /// A chart of [series].
  const RawChart({
    super.key,
    required this.series,
    required this.builder,
    required this.semanticLabel,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.range,
    this.padding = EdgeInsets.zero,
    this.yIncludesZero = true,
    this.tickCount = 5,
    this.picking = RawChartPicking.alongX,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.direction = Axis.horizontal,
    this.formatX,
    this.formatY,
    this.valueFormat,
    this.yLabelGutter,
    this.yLabelsAtEnd = false,
    this.semanticSummary,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 400,
  }) : assert(
         range == null || picking == RawChartPicking.alongX,
         'a chart zooms along x only',
       );

  /// The data. The points of each series are in order of their x values.
  final List<RawChartSeries> series;

  /// Builds the chart.
  final RawChartBuilder builder;

  /// The name for a screen reader, such as "Revenue by month".
  final String semanticLabel;

  /// What the x values are.
  final RawChartXAxis xAxis;

  /// The names of the categories, for [RawChartXAxis.band]; null uses numbers.
  final List<String>? categories;

  /// Which part of the x axis is in view, for a chart that people can zoom in.
  /// Several charts can share one. Null always shows everything.
  ///
  /// Zoomed in, a finger moves the chart, and reads it after a short hold. At
  /// its end the drag goes on to what scrolls round the chart. The y axis fits
  /// what is in view.
  final RawChartRangeController? range;

  /// The space round the points, for the axes and labels that you draw.
  final EdgeInsetsGeometry padding;

  /// Whether the y axis always includes 0, as it should for bars and areas.
  final bool yIncludesZero;

  /// About how many ticks each axis has.
  final int tickCount;

  /// Which point the pointer selects.
  final RawChartPicking picking;

  /// The direction of the x axis. Use [Axis.vertical] for horizontal bars;
  /// [yLabelGutter] has no effect then.
  final Axis direction;

  /// Which touches select a point.
  final RawChartInteraction interaction;

  /// Writes the x values; null writes numbers, dates or the [categories].
  final RawChartFormat? formatX;

  /// Writes the y values; null uses [valueFormat].
  final RawChartFormat? formatY;

  /// How the y values are written, such as with a unit; null writes plain
  /// numbers.
  final RawChartValueFormat? valueFormat;

  /// Returns the width to keep free for the labels of the y axis, such as from
  /// [RawScaleTick.widestLabel]; null keeps only the [padding] free.
  final double Function(List<RawScaleTick> yTicks)? yLabelGutter;

  /// Whether the labels of the y axis are at the end and not at the start.
  final bool yLabelsAtEnd;

  /// What a screen reader hears about the data; null makes a summary. Zoomed in,
  /// it hears a summary of what is in view.
  final String? semanticSummary;

  /// Called when another point is selected; null when none is.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Called when a screen reader user asks for the data as a table; show a
  /// [RawChartTable] then. Null doesn't offer it.
  final VoidCallback? onShowTable;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// How the values move when the data changes. Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 400)`, or the old
  /// [dampingRatio] and [stiffness]. With Reduce Motion they change at once.
  ///
  /// A timed motion runs as a spring of the same duration.
  final RawMotion? motion;

  /// The spring's damping ratio. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  @override
  State<RawChart> createState() => _RawChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawChartBuilder>.has('builder', builder))
      ..add(
        IterableProperty<String>('categories', categories, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawChartRangeController>(
          'range',
          range,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        FlagProperty(
          'yIncludesZero',
          value: yIncludesZero,
          ifFalse: 'y not from 0',
          defaultValue: true,
        ),
      )
      ..add(IntProperty('tickCount', tickCount, defaultValue: 5))
      ..add(
        EnumProperty<RawChartPicking>(
          'picking',
          picking,
          defaultValue: RawChartPicking.alongX,
        ),
      )
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      )
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatX', formatX))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatY', formatY))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<double Function(List<RawScaleTick>)>.has(
          'yLabelGutter',
          yLabelGutter,
        ),
      )
      ..add(
        FlagProperty(
          'yLabelsAtEnd',
          value: yLabelsAtEnd,
          ifTrue: 'y labels at the end',
        ),
      )
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawChartPointRef?>>.has(
          'onActivePointChanged',
          onActivePointChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 400))
      ..add(IntProperty('series', series.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(EnumProperty<RawChartXAxis>('xAxis', xAxis))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

// The data's extent: x, and y widened to nice ticks, which the ticks are
// read from; and how far past it the scales run (a scatter's do).
@immutable
class _Domain {
  const _Domain(
    this.xMin,
    this.xMax,
    this.yMin,
    this.yMax, {
    this.x = (0, 0),
    this.y = (0, 0),
  });

  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;

  /// The space before the first and after the last value.
  final (double, double) x;
  final (double, double) y;

  static (double, double) _between(
    (double, double) a,
    (double, double) b,
    double t,
  ) => (lerpDouble(a.$1, b.$1, t)!, lerpDouble(a.$2, b.$2, t)!);

  static _Domain lerp(_Domain a, _Domain b, double t) => _Domain(
    lerpDouble(a.xMin, b.xMin, t)!,
    lerpDouble(a.xMax, b.xMax, t)!,
    lerpDouble(a.yMin, b.yMin, t)!,
    lerpDouble(a.yMax, b.yMax, t)!,
    x: _between(a.x, b.x, t),
    y: _between(a.y, b.y, t),
  );
}

// The pointer, key and screen reader handling both charts share. A pick
// is a point (a cartesian chart) or a slice (a pie).
mixin _Picking<W extends StatefulWidget> on State<W> {
  FocusNode? _ownNode;
  bool _hovered = false;
  // A tap's pick, held until a tap elsewhere.
  bool _held = false;
  // A finger (or a mouse button) scrubbing.
  bool _dragging = false;
  PointerDeviceKind? _pointer;
  PointerDeviceKind? get _activeBy => _pointer;
  set _activeBy(PointerDeviceKind? value) {
    if ((_pointer == null) != (value == null)) {
      if (value == null) {
        FocusManager.instance.removeLateKeyEventHandler(_dismissPointerPick);
      } else {
        FocusManager.instance.addLateKeyEventHandler(_dismissPointerPick);
      }
    }
    _pointer = value;
  }

  // A focused control or a menu gets first use of Escape. A pointer pick
  // can then be dismissed without sending keyboard focus to the chart.
  KeyEventResult _dismissPointerPick(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        _activeBy == null ||
        !mounted) {
      return KeyEventResult.ignored;
    }
    for (var route = ModalRoute.of(context); route != null;) {
      if (!route.isCurrent) return KeyEventResult.ignored;
      final navigator = route.navigator;
      route = navigator == null ? null : ModalRoute.of(navigator.context);
    }
    clearPick();
    return KeyEventResult.handled;
  }

  FocusNode? get givenNode;
  FocusNode get _node => givenNode ?? (_ownNode ??= FocusNode());
  // The chart's focus, shown as a browser's :focus-visible shows it: after
  // a key, not after a pointer's press or a click that reaches the app as
  // the node's focus (the web with semantics on).
  bool _focusShown = false;
  late final RawFocusShown _focusWatch;

  bool get hasPick;

  void clearPick();

  /// Picks what is at [local], in the chart.
  void pickAt(Offset local, PointerDeviceKind kind);

  void _startReading(Offset at, PointerDeviceKind kind) {
    _held = false;
    _dragging = true;
    pickAt(at, kind);
  }

  void _goOnReading(Offset at) =>
      pickAt(at, _activeBy ?? PointerDeviceKind.touch);

  // A drag ends: a finger's pick goes with it, a mouse's stays as a hover.
  void _endReading() {
    if (!_dragging) return;
    _dragging = false;
    if (!(_hovered && _activeBy == PointerDeviceKind.mouse)) clearPick();
  }

  void _readTap(TapUpDetails details) {
    if (details.kind == PointerDeviceKind.mouse) return;
    pickAt(details.localPosition, details.kind);
    _held = hasPick;
  }

  /// Called when the focus begins or ends to show.
  void focusShownChanged() {}

  void initPicking() {
    _focusWatch = RawFocusShown((on) {
      if (!mounted || on == _focusShown) return;
      setState(() => _focusShown = on);
      focusShownChanged();
    });
    _node.addListener(_focusChanged);
    RawWebSemantics.ensure();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  // A font arrived (on the web, after the first frame): the builder, and the
  // y labels' gutter, measure their words again, as a Text does.
  void _fontsChanged() {
    if (mounted) setState(() {});
  }

  void updatePicking(FocusNode? oldNode) {
    if (oldNode == givenNode) return;
    (oldNode ?? _ownNode)?.removeListener(_focusChanged);
    _node.addListener(_focusChanged);
    _focusWatch.onFocusChange(_node.hasFocus);
  }

  void disposePicking() {
    _activeBy = null;
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    _node.removeListener(_focusChanged);
    _focusWatch.dispose();
    _ownNode?.dispose();
  }

  void _focusChanged() {
    if (!mounted) return;
    _focusWatch.onFocusChange(_node.hasFocus);
    // The keys' pick goes with the keys.
    if (!_node.hasFocus && hasPick && _activeBy == null) {
      clearPick();
    } else {
      setState(() {});
    }
  }

  Set<WidgetState> get pickingStates => {
    if (_focusShown) WidgetState.focused,
    if (_hovered) WidgetState.hovered,
  };

  Widget picking({
    required Widget child,
    required String label,
    required String value,
    required bool autofocus,
    required KeyEventResult Function(LogicalKeyboardKey key) onKey,
    required VoidCallback? onNext,
    required VoidCallback? onPrevious,
    required String? nextValue,
    required String? previousValue,
    required VoidCallback? onShowTable,
    required RawChartInteraction interaction,
    Axis dragAxis = Axis.horizontal,
    bool controlHome = false,
    Map<CustomSemanticsAction, VoidCallback> more = const {},
    Widget Function(Widget child)? hands,
  }) {
    final l = RawWidgetsLocalizations.of(context);
    final taps =
        interaction == RawChartInteraction.tapAndDrag ||
        interaction == RawChartInteraction.tapOnly;
    final drags =
        interaction == RawChartInteraction.tapAndDrag ||
        interaction == RawChartInteraction.dragOnly;
    final across = drags && dragAxis == Axis.horizontal;
    final down = drags && dragAxis == Axis.vertical;
    void dragStart(DragStartDetails details) => _startReading(
      details.localPosition,
      details.kind ?? PointerDeviceKind.touch,
    );
    void dragUpdate(DragUpdateDetails details) =>
        _goOnReading(details.localPosition);
    final actions = {
      ...more,
      CustomSemanticsAction(label: l.chartShowTableLabel): ?onShowTable,
    };
    final drawn = ExcludeSemantics(child: child);
    return RawWebSemanticsActions(
      actions: actions,
      child: RawValueSemantics(
        container: true,
        label: label,
        value: value,
        increasedValue: nextValue,
        decreasedValue: previousValue,
        onIncrease: onNext,
        onDecrease: onPrevious,
        customSemanticsActions: actions.isEmpty ? null : actions,
        child: Focus(
          focusNode: _node,
          autofocus: autofocus,
          onKeyEvent: (_, event) {
            final key = event.logicalKey;
            // Control+Home, where the chart has a use for it.
            final ends =
                controlHome &&
                (key == LogicalKeyboardKey.home ||
                    key == LogicalKeyboardKey.end);
            if (event is KeyUpEvent || (isShortcutHeld && !ends)) {
              return KeyEventResult.ignored;
            }
            return onKey(key);
          },
          child: TapRegion(
            onTapOutside: (_) {
              if (!_held) return;
              _held = false;
              clearPick();
            },
            child: MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onHover: (event) {
                // Not a finger's hover: the web sends one as a finger lifts, and no
                // exit follows it.
                if (event.kind == PointerDeviceKind.touch) return;
                if (_held) return;
                pickAt(event.localPosition, PointerDeviceKind.mouse);
              },
              onExit: (_) {
                setState(() => _hovered = false);
                if (_activeBy == PointerDeviceKind.mouse) clearPick();
              },
              child:
                  hands?.call(drawn) ??
                  GestureDetector(
                    supportedDevices: controlDragDevices,
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    // Left out, a tap or a drag goes on to what holds the chart.
                    onTapUp: taps ? _readTap : null,
                    onHorizontalDragStart: across ? dragStart : null,
                    onHorizontalDragUpdate: across ? dragUpdate : null,
                    onHorizontalDragEnd: across ? (_) => _endReading() : null,
                    onHorizontalDragCancel: across ? _endReading : null,
                    onVerticalDragStart: down ? dragStart : null,
                    onVerticalDragUpdate: down ? dragUpdate : null,
                    onVerticalDragEnd: down ? (_) => _endReading() : null,
                    onVerticalDragCancel: down ? _endReading : null,
                    child: drawn,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RawChartState extends State<RawChart>
    with TickerProviderStateMixin, _Picking<RawChart>, _Ranging {
  late final AnimationController _motion = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(() => setState(() {}));
  // What a change springs from: the series and the extent as drawn.
  List<RawChartSeries> _from = const [];
  _Domain? _fromDomain;
  @override
  RawChartPointRef? _active;
  // The last layout, for picking.
  @override
  RawChartDetails? _details;
  // What takes a walk through all points, kept from one build to the next.
  @override
  late _Points _points = _pointsOf(widget);
  _Domain? _domainNow;
  @override
  (RawWidgetsLocalizations, String)? _summaryNow;

  static _Points _pointsOf(RawChart w) =>
      _Points(w.series, axis: w.xAxis, bands: _bands(w));

  @override
  _Domain get _domain => _domainNow ??= _domainOf(widget);

  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  bool get hasPick => _active != null;

  @override
  void clearPick() => _setActive(null, null);

  @override
  void pickAt(Offset local, PointerDeviceKind kind) {
    _pointed = local;
    _setActive(_nearest(local), kind);
  }

  @override
  void initState() {
    super.initState();
    initPicking();
    _listen();
  }

  @override
  void didUpdateWidget(RawChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    updatePicking(oldWidget.focusNode);
    final same =
        listEquals(oldWidget.series, widget.series) &&
        oldWidget.xAxis == widget.xAxis &&
        oldWidget.yIncludesZero == widget.yIncludesZero &&
        oldWidget.tickCount == widget.tickCount &&
        oldWidget.picking == widget.picking;
    if (!same) {
      final t = _motion.value;
      _from = _drawn(t, oldWidget);
      _fromDomain = _drawnDomain(t);
    }
    _points = _pointsOf(widget);
    _domainNow = _summaryNow = null;
    if (oldWidget.range != widget.range) {
      _unlisten(oldWidget.range);
      _listen();
    } else if (_sight != null) {
      _look(glides: oldWidget.xAxis == widget.xAxis);
    }
    if (same) return;
    // A number along one kind of axis is no place on another, whose scale is
    // there at once: days 0 to 70 lay far past a band's 0 to 10. So along x
    // everything stands where it goes, and only the heights move.
    if (oldWidget.xAxis != widget.xAxis) {
      final from = _fromDomain!, to = _domain;
      _fromDomain = _Domain(
        to.xMin,
        to.xMax,
        from.yMin,
        from.yMax,
        x: to.x,
        y: from.y,
      );
      _from = [
        for (final (i, s) in _from.indexed)
          RawChartSeries(
            label: s.label,
            points: [
              for (final (j, p) in s.points.indexed)
                if (i < widget.series.length &&
                    j < widget.series[i].points.length)
                  RawChartPoint(widget.series[i].points[j].x, p.y),
            ],
          ),
      ];
    }
    // With less motion the new values are drawn at once.
    _motion.value = rawReduceMotionOf(context) ? 1 : 0;
    if (_motion.value < 1) {
      unawaited(
        _motion.springTo(
          1,
          RawMotionPolicy.of(context).springOf(widget._token),
        ),
      );
    }
    final a = _active;
    if (a != null && !_live(a)) {
      _active = null;
      _activeBy = null;
      _held = false;
      widget.range?._deactivateLater(this);
      // Not while the app builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _active == null) widget.onActivePointChanged?.call(null);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _summaryNow = null;
  }

  @override
  void dispose() {
    _unlisten(widget.range);
    _motion.dispose();
    disposePicking();
    super.dispose();
  }

  bool _live(RawChartPointRef ref) =>
      ref.series >= 0 &&
      ref.series < widget.series.length &&
      ref.index >= 0 &&
      ref.index < widget.series[ref.series].points.length &&
      widget.series[ref.series].points[ref.index].y != null;

  static int _bands(RawChart w) =>
      w.categories?.length ??
      w.series.fold(0, (n, s) => math.max(n, s.points.length));

  static _Domain _domainOf(RawChart w) {
    var xMin = double.infinity;
    var xMax = double.negativeInfinity;
    var yMin = double.infinity;
    var yMax = double.negativeInfinity;
    for (final s in w.series) {
      for (final p in s.points) {
        if (!p.x.isFinite) continue;
        xMin = math.min(xMin, p.x);
        xMax = math.max(xMax, p.x);
        final y = p.y;
        if (y == null) continue;
        yMin = math.min(yMin, y);
        yMax = math.max(yMax, y);
      }
    }
    if (w.xAxis == RawChartXAxis.band) {
      xMin = 0;
      xMax = math.max(0, _bands(w) - 1).toDouble();
    }
    if (xMin > xMax) {
      xMin = 0;
      xMax = 1;
    }
    if (yMin > yMax) {
      yMin = 0;
      yMax = 1;
    }
    final y = _niceY(w, yMin, yMax);
    if (w.picking != RawChartPicking.nearest) {
      return _Domain(xMin, xMax, y.min, y.max);
    }
    // A scatter's points keep clear of the plot's edges: round ticks, and
    // past them where a point lands on the last one.
    (double, double) past(double least, double most, double from, double to) {
      final room = (to - from) * 0.05;
      return (
        math.max(0, room - (least - from)),
        math.max(0, room - (to - most)),
      );
    }

    final across = past(yMin, yMax, y.min, y.max);
    if (w.xAxis != RawChartXAxis.linear) {
      return _Domain(
        xMin,
        xMax,
        y.min,
        y.max,
        x: w.xAxis == RawChartXAxis.band
            ? (0, 0)
            : past(xMin, xMax, xMin, xMax),
        y: across,
      );
    }
    final x = RawLinearScale.nice(
      min: xMin,
      max: xMax,
      start: 0,
      end: 1,
      tickCount: w.tickCount,
    );
    return _Domain(
      x.min,
      x.max,
      y.min,
      y.max,
      x: past(xMin, xMax, x.min, x.max),
      y: across,
    );
  }

  static RawLinearScale _niceY(RawChart w, double low, double high) =>
      RawLinearScale.nice(
        min: low,
        max: high,
        start: 0,
        end: 1,
        tickCount: w.tickCount,
        includeZero: w.yIncludesZero,
      );

  _Domain _drawnDomain(double t) {
    if (_sight case final sight?) {
      final (from, to) = sight.edges;
      final (low, high) = sight.heights;
      return _Domain(from, to, low, high);
    }
    final to = _domain;
    final from = _fromDomain;
    if (from == null || t >= 1) return to;
    return _Domain.lerp(from, to, t);
  }

  // The series as drawn at [t] of the spring towards [w]'s: each point from
  // where it was drawn; a new one, or one out of a gap, from the baseline.
  List<RawChartSeries> _drawn(double t, RawChart w) {
    if (t >= 1 || _from.isEmpty) return w.series;
    final domain = _domain;
    final baseline = 0.0.clamp(domain.yMin, domain.yMax);
    return [
      for (var i = 0; i < w.series.length; i++)
        RawChartSeries(
          label: w.series[i].label,
          points: [
            for (var j = 0; j < w.series[i].points.length; j++)
              if ((
                    i < _from.length && j < _from[i].points.length
                        ? _from[i].points[j]
                        : null,
                    w.series[i].points[j],
                  )
                  case (final from, final to))
                to.y == null
                    ? to
                    : RawChartPoint(
                        lerpDouble(from?.x ?? to.x, to.x, t)!,
                        lerpDouble(from?.y ?? baseline, to.y, t),
                      ),
          ],
        ),
    ];
  }

  // ---- Words.

  @override
  String _xLabel(double x, RawWidgetsLocalizations l) => _xText(
    x,
    l,
    axis: widget.xAxis,
    categories: widget.categories,
    format: widget.formatX,
    gap: _points.gap,
  );

  String _yLabel(double y, RawWidgetsLocalizations l) =>
      widget.formatY?.call(y) ??
      widget.valueFormat?.format(y, l) ??
      l.formatFigure(y);

  String _pointLabel(RawChartPointRef ref, RawWidgetsLocalizations l) {
    final s = widget.series[ref.series];
    final p = s.points[ref.index];
    return l.chartPointLabel(_xLabel(p.x, l), s.label, _yLabel(p.y!, l));
  }

  String _summary(RawWidgetsLocalizations l) {
    if (_summaryNow case (final of, final text) when of == l) return text;
    final text = _isZoomed
        ? _summaryInView(l)
        : widget.semanticSummary ?? _summaryOfAll(l);
    _summaryNow = (l, text);
    return text;
  }

  String _summaryInView(RawWidgetsLocalizations l) {
    var yMin = double.infinity;
    var yMax = double.negativeInfinity;
    for (final s in widget.series) {
      final (first, last) = _inView(s.points, _goal);
      for (var i = first; i <= last; i++) {
        final y = s.points[i].y;
        if (y == null) continue;
        yMin = math.min(yMin, y);
        yMax = math.max(yMax, y);
      }
    }
    return [
      _rangeWords(l),
      if (yMin <= yMax)
        l.chartExtremesLabel(_yLabel(yMin, l), _yLabel(yMax, l)),
    ].join(l.listSeparator);
  }

  String _summaryOfAll(RawWidgetsLocalizations l) {
    final xs = <double>{};
    var yMin = double.infinity;
    var yMax = double.negativeInfinity;
    for (final s in widget.series) {
      for (final p in s.points) {
        final y = p.y;
        if (y == null) continue;
        xs.add(p.x);
        yMin = math.min(yMin, y);
        yMax = math.max(yMax, y);
      }
    }
    final parts = [l.chartSeriesCountLabel(widget.series.length)];
    if (xs.isNotEmpty) {
      final sorted = xs.toList()..sort();
      parts.addAll([
        l.chartPointCountLabel(sorted.length),
        l.chartRangeLabel(_xLabel(sorted.first, l), _xLabel(sorted.last, l)),
        l.chartExtremesLabel(_yLabel(yMin, l), _yLabel(yMax, l)),
      ]);
    }
    return parts.join(l.listSeparator);
  }

  // ---- Picking.

  void _setActive(
    RawChartPointRef? ref,
    PointerDeviceKind? by, {
    bool say = false,
  }) {
    if (ref == null) _held = false;
    final changed = ref != _active;
    if (!changed && by == _activeBy) return;
    setState(() {
      _active = ref;
      _activeBy = ref == null ? null : by;
    });
    if (!changed) return;
    widget.range?._activate(
      ref == null ? null : widget.series[ref.series].points[ref.index].x,
      this,
    );
    widget.onActivePointChanged?.call(ref);
    if (say && ref != null) {
      _follow(widget.series[ref.series].points[ref.index].x);
      rawAnnounce(
        context,
        _pointLabel(ref, RawWidgetsLocalizations.of(context)),
      );
    }
  }

  RawChartPointRef? _nearest(Offset at) {
    final d = _details;
    if (d == null) return null;
    if (widget.picking == RawChartPicking.nearest) return _closest(d, at);
    // Along x and across it, as the chart runs.
    final vertical = d.direction == Axis.vertical;
    final along = vertical ? at.dy : at.dx;
    final across = vertical ? at.dx : at.dy;
    final x = d.x;
    final band = x is RawBandScale ? x.indexAt(along) : null;
    if (x is RawBandScale && band == null) return null;
    RawChartPointRef? best;
    var bestDx = double.infinity;
    var bestDy = double.infinity;
    for (var i = 0; i < widget.series.length; i++) {
      final points = d.series[i].points;
      final (first, last) = _sight == null
          ? (0, points.length - 1)
          : _inView(points, _sight!.edges);
      for (var j = first; j <= last; j++) {
        final y = points[j].y;
        if (y == null) continue;
        if (band != null && points[j].x.round() != band) continue;
        final dx = (x.map(points[j].x) - along).abs();
        final dy = (d.y.map(y) - across).abs();
        if (dx < bestDx - 0.5 || (dx <= bestDx + 0.5 && dy < bestDy)) {
          best = RawChartPointRef(i, j);
          bestDx = math.min(dx, bestDx);
          bestDy = dy;
        }
      }
    }
    return best;
  }

  // The point nearest [at] in both directions; ties by series order.
  RawChartPointRef? _closest(RawChartDetails d, Offset at) {
    RawChartPointRef? best;
    var bestDistance = double.infinity;
    for (var i = 0; i < widget.series.length; i++) {
      final points = d.series[i].points;
      for (var j = 0; j < points.length; j++) {
        final y = points[j].y;
        if (y == null) continue;
        final distance =
            (d.positionOf(RawChartPointRef(i, j)) - at).distanceSquared;
        if (distance < bestDistance) {
          best = RawChartPointRef(i, j);
          bestDistance = distance;
        }
      }
    }
    return best;
  }

  // The live point of the next (or previous, [way] -1) series that has
  // one, nearest [from] along x.
  RawChartPointRef? _nextSeries(RawChartPointRef from, int way) {
    final x0 = widget.series[from.series].points[from.index].x;
    for (
      var i = from.series + way;
      i >= 0 && i < widget.series.length;
      i += way
    ) {
      final points = widget.series[i].points;
      RawChartPointRef? best;
      var bestDx = double.infinity;
      for (var j = 0; j < points.length; j++) {
        if (points[j].y == null) continue;
        final dx = (points[j].x - x0).abs();
        if (dx < bestDx) {
          best = RawChartPointRef(i, j);
          bestDx = dx;
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  // The live point [way] (1 after, -1 before) [from] in its series; [from]'s
  // index may be one past either end.
  RawChartPointRef? _along(RawChartPointRef from, int way) {
    final points = widget.series[from.series].points;
    for (var j = from.index + way; j >= 0 && j < points.length; j += way) {
      if (points[j].y != null) return RawChartPointRef(from.series, j);
    }
    return null;
  }

  // The first (or last) live point of [series], or of the next series that
  // has one.
  RawChartPointRef? _end(int series, {required bool last}) {
    for (var i = series; i < widget.series.length; i++) {
      final length = widget.series[i].points.length;
      final found = _along(
        RawChartPointRef(i, last ? length : -1),
        last ? -1 : 1,
      );
      if (found != null) return found;
    }
    return null;
  }

  // Through every point, series after series: a screen reader's steps.
  RawChartPointRef? _stepThrough(int way) {
    final a = _active;
    final next = a == null ? null : _along(a, way);
    if (next != null) return next;
    final from = a == null ? (way > 0 ? -1 : widget.series.length) : a.series;
    for (var i = from + way; i >= 0 && i < widget.series.length; i += way) {
      final length = widget.series[i].points.length;
      final found = _along(RawChartPointRef(i, way > 0 ? -1 : length), way);
      if (found != null) return found;
    }
    return null;
  }

  // The series above (or below, [way] -1) [from] at its x: the nearest
  // greater (or lesser) value; ties by series order.
  RawChartPointRef? _across(RawChartPointRef from, int way) {
    final here = widget.series[from.series].points[from.index];
    final y0 = here.y!;
    RawChartPointRef? best;
    double? bestY;
    for (var i = 0; i < widget.series.length; i++) {
      if (i == from.series) continue;
      final points = widget.series[i].points;
      for (var j = 0; j < points.length; j++) {
        final y = points[j].y;
        if (y == null || points[j].x != here.x) continue;
        final beyond = way > 0
            ? (y > y0 || (y == y0 && i > from.series))
            : (y < y0 || (y == y0 && i < from.series));
        if (beyond && (bestY == null || (way > 0 ? y < bestY : y > bestY))) {
          best = RawChartPointRef(i, j);
          bestY = y;
        }
      }
    }
    return best;
  }

  KeyEventResult _onKey(LogicalKeyboardKey key) {
    if (_rangeKey(key)) return KeyEventResult.handled;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final vertical = widget.direction == Axis.vertical;
    final a = _active;
    // Right (Left right to left) and Up go on, to the next point or the
    // greater series; down the chart, Up and Down step the points (Down
    // on) and Left and Right the series.
    final sideways =
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowLeft;
    final upDown =
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown;
    final on =
        key == LogicalKeyboardKey.arrowUp ||
        (sideways && (key == LogicalKeyboardKey.arrowRight) != rtl);
    RawChartPointRef? to;
    if (key == LogicalKeyboardKey.escape) {
      if (a == null) return KeyEventResult.ignored;
      clearPick();
      return KeyEventResult.handled;
    } else if (vertical ? upDown : sideways) {
      final way = vertical
          ? (key == LogicalKeyboardKey.arrowDown ? 1 : -1)
          : (on ? 1 : -1);
      to = a == null ? _end(0, last: way < 0) : _along(a, way) ?? a;
    } else if (vertical ? sideways : upDown) {
      final way = on ? 1 : -1;
      to = a == null
          ? _end(0, last: false)
          : (widget.picking == RawChartPicking.nearest
                    ? _nextSeries(a, way)
                    : _across(a, way)) ??
                a;
    } else if (key == LogicalKeyboardKey.home ||
        key == LogicalKeyboardKey.end) {
      to = _end(a?.series ?? 0, last: key == LogicalKeyboardKey.end);
    } else {
      return KeyEventResult.ignored;
    }
    if (to != null) _setActive(to, null, say: true);
    return KeyEventResult.handled;
  }

  RawChartDetails _layout(Size size, RawWidgetsLocalizations l) {
    final t = _motion.value;
    final domain = _drawnDomain(t);
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    final vertical = widget.direction == Axis.vertical;
    var plot = widget.padding
        .resolve(direction)
        .deflateRect(Offset.zero & size);
    // Up the height; down the chart, across from the reading start.
    final y = RawLinearScale(
      min: domain.yMin - domain.y.$1,
      max: domain.yMax + domain.y.$2,
      start: !vertical
          ? plot.bottom
          : rtl
          ? plot.right
          : plot.left,
      end: !vertical
          ? plot.top
          : rtl
          ? plot.left
          : plot.right,
    );
    // The ticks of the extent alone, where the scale places them.
    List<RawScaleTick> ticksOf(RawLinearScale scale, double from, double to) =>
        (scale.min == from && scale.max == to
                ? scale
                : RawLinearScale(
                    min: from,
                    max: to,
                    start: scale.map(from),
                    end: scale.map(to),
                  ))
            .ticks(l, count: widget.tickCount);
    List<RawScaleTick> labelled(
      List<RawScaleTick> ticks,
      RawChartFormat? format,
    ) => format == null
        ? ticks
        : [
            for (final tick in ticks)
              RawScaleTick(
                value: tick.value,
                position: tick.position,
                label: format(tick.value),
                fractionDigits: tick.fractionDigits,
              ),
          ];
    final yRaw = ticksOf(y, domain.yMin, domain.yMax);
    final yTicks = widget.formatY != null
        ? labelled(yRaw, widget.formatY)
        : widget.valueFormat?.labelTicks(yRaw, l) ?? yRaw;
    // The y labels' room, at the reading start or end.
    final gutter = math.min(
      plot.width,
      math.max(0.0, widget.yLabelGutter?.call(yTicks) ?? 0),
    );
    if (gutter > 0 && !vertical) {
      plot = rtl != widget.yLabelsAtEnd
          ? Rect.fromLTRB(plot.left, plot.top, plot.right - gutter, plot.bottom)
          : Rect.fromLTRB(
              plot.left + gutter,
              plot.top,
              plot.right,
              plot.bottom,
            );
    }
    final xStart = vertical ? plot.top : (rtl ? plot.right : plot.left);
    final xEnd = vertical ? plot.bottom : (rtl ? plot.left : plot.right);
    final RawScale x = switch (widget.xAxis) {
      RawChartXAxis.linear => RawLinearScale(
        min: domain.xMin - domain.x.$1,
        max: domain.xMax + domain.x.$2,
        start: xStart,
        end: xEnd,
      ),
      RawChartXAxis.time => RawTimeScale(
        min: DateTime.fromMillisecondsSinceEpoch(
          (domain.xMin - domain.x.$1).round(),
        ),
        max: DateTime.fromMillisecondsSinceEpoch(
          (domain.xMax + domain.x.$2).round(),
        ),
        start: xStart,
        end: xEnd,
      ),
      RawChartXAxis.band when _sight != null => _bandsInView(
        domain,
        xStart,
        xEnd,
      ),
      RawChartXAxis.band => RawBandScale(
        count: _bands(widget),
        start: xStart,
        end: xEnd,
        labels: widget.categories,
      ),
    };
    final series = _drawn(t, widget);
    final a = _activeShown;
    final p = a == null ? null : series[a.series].points[a.index];
    return RawChartDetails(
      size: size,
      plotArea: plot,
      x: x,
      y: y,
      xTicks: switch (x) {
        RawBandScale() when _sight != null => _bandTicks(x, domain, l),
        RawLinearScale() => labelled(
          ticksOf(x, domain.xMin, domain.xMax),
          widget.formatX,
        ),
        _ => labelled(x.ticks(l, count: widget.tickCount), widget.formatX),
      },
      yTicks: yTicks,
      series: series,
      active: a,
      activePosition: p == null
          ? null
          : vertical
          ? Offset(y.map(p.y!), x.map(p.x))
          : Offset(x.map(p.x), y.map(p.y!)),
      activeBy: _activeBy,
      states: pickingStates,
      textDirection: direction,
      direction: widget.direction,
      marked: _markIn(plot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final a = _active;
    final next = _stepThrough(1);
    final previous = _stepThrough(-1);
    return picking(
      label: widget.semanticLabel,
      value: a == null ? _summary(l) : _pointLabel(a, l),
      autofocus: widget.autofocus,
      dragAxis: widget.direction,
      onKey: _onKey,
      onNext: next == null ? null : () => _setActive(next, null, say: true),
      onPrevious: previous == null
          ? null
          : () => _setActive(previous, null, say: true),
      nextValue: next == null ? null : _pointLabel(next, l),
      previousValue: previous == null ? null : _pointLabel(previous, l),
      onShowTable: widget.onShowTable,
      interaction: widget.interaction,
      more: _zoomActions(l),
      hands: widget.range == null ? null : _hands,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 300.0;
          final height = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : width / 2;
          final details = _details = _layout(Size(width, height), l);
          final drawn = widget.builder(context, details);
          return SizedBox.fromSize(
            size: details.size,
            child: widget.range == null ? drawn : _withGrip(details, drawn),
          );
        },
      ),
    );
  }
}

/// A slice of a [RawPieChart].
///
/// {@category Data display}
@immutable
class RawPieSlice {
  /// A slice with the name [label].
  const RawPieSlice({required this.label, required this.value});

  /// The name, such as "Rent".
  final String label;

  /// The value. A negative one counts as 0.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is RawPieSlice && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);

  @override
  String toString() => 'RawPieSlice($label, $value)';
}

/// What a [RawPieChart]'s builder gets to draw a slice.
///
/// {@category Data display}
@immutable
class RawPieSliceDetails {
  /// Made by the chart.
  const RawPieSliceDetails({
    required this.label,
    required this.value,
    required this.share,
    required this.startAngle,
    required this.sweepAngle,
  });

  /// The name.
  final String label;

  /// The value to draw now, which moves when the data changes.
  final double value;

  /// The share of the whole, from 0 to 1.
  final double share;

  /// Where the slice starts, in radians clockwise from the right, as in
  /// [Canvas.drawArc]. The first slice starts at the top.
  final double startAngle;

  /// How far the slice goes, in radians. Negative in right-to-left text, where
  /// the slices go anticlockwise.
  final double sweepAngle;

  /// The middle of the slice, in radians.
  double get midAngle => startAngle + sweepAngle / 2;
}

/// What a [RawPieChart]'s builder gets to draw it.
///
/// {@category Data display}
@immutable
class RawPieChartDetails {
  /// Made by the chart.
  const RawPieChartDetails({
    required this.size,
    required this.centre,
    required this.radius,
    required this.holeRadius,
    required this.slices,
    required this.active,
    required this.activePosition,
    required this.activeBy,
    required this.states,
  });

  /// The size of the chart.
  final Size size;

  /// The centre of the pie.
  final Offset centre;

  /// The radius of the pie, in pixels.
  final double radius;

  /// The radius of the hole, in pixels; 0 for none.
  final double holeRadius;

  /// The slices, in order.
  final List<RawPieSliceDetails> slices;

  /// The selected slice; null for none.
  final int? active;

  /// A point at the edge of the [active] slice, for a tooltip.
  final Offset? activePosition;

  /// What selected the [active] slice, so that a tooltip can keep away from a
  /// finger. Null for the keyboard and a screen reader.
  final PointerDeviceKind? activeBy;

  /// The states: hovered, and focused (by the keyboard).
  final Set<WidgetState> states;

  /// The shape of [slice]: with a [gap] to the slices beside it, and moved
  /// [out] from the centre, such as for the selected one.
  Path slicePath(RawPieSliceDetails slice, {double gap = 0, double out = 0}) {
    final half = gap / 2, sweep = slice.sweepAngle.abs();
    final outer = radius - half;
    if (sweep <= 0 || outer <= 0) return Path();
    final centre = this.centre + Offset.fromDirection(slice.midAngle, out);
    final whole = Rect.fromCircle(center: centre, radius: outer);
    final hole = holeRadius > 0 ? holeRadius + half : 0.0;
    if (hole >= outer) return Path();
    if (sweep > 2 * math.pi - 0.0001) {
      final ring = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(whole);
      if (hole > 0) {
        ring.addOval(Rect.fromCircle(center: centre, radius: hole));
      }
      return ring;
    }
    final from = math.min(
      slice.startAngle,
      slice.startAngle + slice.sweepAngle,
    );
    // The two sides, each [half] inside its own radius, which leaves a smaller
    // angle the nearer to the centre.
    double short(double radius) =>
        half >= radius ? math.pi : math.asin(half / radius);
    final o = short(outer);
    // Thinner than the gap: nothing of it is left.
    if (2 * o >= sweep) return Path();
    final path = Path()..arcTo(whole, from + o, sweep - 2 * o, true);
    final i = hole > 0 ? short(hole) : math.pi;
    if (2 * i < sweep) {
      path.arcTo(
        Rect.fromCircle(center: centre, radius: hole),
        from + sweep - i,
        2 * i - sweep,
        false,
      );
    } else {
      // The sides meet before they reach the hole.
      final corner = half / math.sin(sweep / 2);
      final tip = sweep > math.pi ? math.min(corner, gap) : corner;
      final at = centre + Offset.fromDirection(from + sweep / 2, tip);
      path.lineTo(at.dx, at.dy);
    }
    return path..close();
  }
}

/// Builds a [RawPieChart].
///
/// {@category Data display}
typedef RawPieChartBuilder = Widget Function(
  BuildContext context,
  RawPieChartDetails details,
);

/// A pie chart, or with a [holeRadius] a ring, which [builder] draws. The chart
/// gives it the angles, and moves them when the data changes.
///
/// The user selects a slice with the pointer, a finger or the arrow keys, for a
/// tooltip that you draw. The chart fills the width it gets.
///
/// A screen reader hears [semanticLabel] and a summary of the data, and can go
/// through the slices.
///
/// ```dart
/// RawPieChart(
///   semanticLabel: 'Spending',
///   slices: const [
///     RawPieSlice(label: 'Rent', value: 1200),
///     RawPieSlice(label: 'Food', value: 600),
///   ],
///   builder: (context, pie) => CustomPaint(size: pie.size),
/// )
/// ```
///
/// {@category Data display}
class RawPieChart extends StatefulWidget {
  /// A pie of [slices].
  const RawPieChart({
    super.key,
    required this.slices,
    required this.builder,
    required this.semanticLabel,
    this.padding = EdgeInsets.zero,
    this.holeRadius = 0,
    this.formatValue,
    this.valueFormat,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 400,
  }) : assert(holeRadius >= 0 && holeRadius < 1);

  /// The slices, clockwise from the top.
  final List<RawPieSlice> slices;

  /// Builds the chart.
  final RawPieChartBuilder builder;

  /// The name for a screen reader, such as "Spending".
  final String semanticLabel;

  /// The space round the pie, for the labels that you draw.
  final EdgeInsetsGeometry padding;

  /// The size of the hole as a share of the radius, from 0 to below 1.
  final double holeRadius;

  /// Writes the values; null uses [valueFormat].
  final RawChartFormat? formatValue;

  /// How the values are written, such as with a unit; null writes plain
  /// numbers.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader hears about the data; null makes a summary.
  final String? semanticSummary;

  /// Called when another slice is selected; null when none is.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Which touches select a slice.
  final RawChartInteraction interaction;

  /// Called when a screen reader user asks for the data as a table; show a
  /// [RawChartTable] then. Null doesn't offer it.
  final VoidCallback? onShowTable;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// How the slices move when the data changes. Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 400)`, or the old
  /// [dampingRatio] and [stiffness]. With Reduce Motion they change at once.
  ///
  /// A timed motion runs as a spring of the same duration.
  final RawMotion? motion;

  /// The spring's damping ratio. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  @override
  State<RawPieChart> createState() => _RawPieChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawPieChartBuilder>.has('builder', builder))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatValue', formatValue))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActiveSliceChanged',
          onActiveSliceChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 400))
      ..add(IntProperty('slices', slices.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('holeRadius', holeRadius, defaultValue: 0))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawPieChartState extends State<RawPieChart>
    with SingleTickerProviderStateMixin, _Picking<RawPieChart> {
  late final AnimationController _motion = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(() => setState(() {}));
  // The values a change springs from, as drawn.
  List<double> _from = const [];
  int? _active;
  RawPieChartDetails? _details;

  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  bool get hasPick => _active != null;

  @override
  void clearPick() => _setActive(null, null);

  @override
  void pickAt(Offset local, PointerDeviceKind kind) =>
      _setActive(_sliceAt(local), kind);

  @override
  void initState() {
    super.initState();
    initPicking();
  }

  @override
  void didUpdateWidget(RawPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    updatePicking(oldWidget.focusNode);
    if (listEquals(oldWidget.slices, widget.slices)) return;
    _from = _drawn(_motion.value, oldWidget);
    // With less motion the new values are drawn at once.
    _motion.value = rawReduceMotionOf(context) ? 1 : 0;
    if (_motion.value < 1) {
      unawaited(
        _motion.springTo(
          1,
          RawMotionPolicy.of(context).springOf(widget._token),
        ),
      );
    }
    final a = _active;
    if (a != null && !_live(a)) {
      _active = null;
      _activeBy = null;
      _held = false;
      // Not while the app builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _active == null) widget.onActiveSliceChanged?.call(null);
      });
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    disposePicking();
    super.dispose();
  }

  bool _live(int i) =>
      i >= 0 && i < widget.slices.length && _sliceValue(widget.slices[i]) > 0;

  // The values as drawn at [t] of the spring towards [w]'s; a new slice
  // grows from nothing.
  List<double> _drawn(double t, RawPieChart w) => [
    for (var i = 0; i < w.slices.length; i++)
      t >= 1
          ? _sliceValue(w.slices[i])
          : lerpDouble(
              i < _from.length ? _from[i] : 0,
              _sliceValue(w.slices[i]),
              t,
            )!,
  ];

  // ---- Words.

  String _valueLabel(double v, RawWidgetsLocalizations l) =>
      widget.formatValue?.call(v) ??
      widget.valueFormat?.format(v, l) ??
      l.formatFigure(v);

  String _sliceLabel(int i, RawWidgetsLocalizations l) {
    final total = widget.slices.fold(0.0, (sum, s) => sum + _sliceValue(s));
    final s = widget.slices[i];
    return l.chartPointLabel(
      l.formatPercent(total == 0 ? 0 : _sliceValue(s) / total),
      s.label,
      _valueLabel(_sliceValue(s), l),
    );
  }

  String _summary(RawWidgetsLocalizations l) {
    final given = widget.semanticSummary;
    if (given != null) return given;
    final parts = [l.chartSliceCountLabel(widget.slices.length)];
    if (widget.slices.isNotEmpty) {
      final values = widget.slices.map(_sliceValue);
      parts.add(
        l.chartExtremesLabel(
          _valueLabel(values.reduce(math.min), l),
          _valueLabel(values.reduce(math.max), l),
        ),
      );
    }
    return parts.join(l.listSeparator);
  }

  // ---- Picking.

  void _setActive(int? i, PointerDeviceKind? by, {bool say = false}) {
    if (i == null) _held = false;
    final changed = i != _active;
    if (!changed && by == _activeBy) return;
    setState(() {
      _active = i;
      _activeBy = i == null ? null : by;
    });
    if (!changed) return;
    widget.onActiveSliceChanged?.call(i);
    if (say && i != null) {
      rawAnnounce(context, _sliceLabel(i, RawWidgetsLocalizations.of(context)));
    }
  }

  int? _sliceAt(Offset at) {
    final d = _details;
    if (d == null) return null;
    final offset = at - d.centre;
    final distance = offset.distance;
    if (distance > d.radius || distance < d.holeRadius) return null;
    // Clockwise from twelve o'clock, 0 to 2π; mirrored right to left.
    var angle = math.atan2(offset.dx, -offset.dy);
    if (angle < 0) angle += 2 * math.pi;
    if (Directionality.of(context) == TextDirection.rtl) {
      angle = (2 * math.pi - angle) % (2 * math.pi);
    }
    var start = 0.0;
    for (var i = 0; i < d.slices.length; i++) {
      final end = start + d.slices[i].share * 2 * math.pi;
      if (d.slices[i].share > 0 && angle >= start && angle < end) return i;
      start = end;
    }
    return null;
  }

  // The live slice [way] (1 after, -1 before) [from]; [from] may be one past
  // either end.
  int? _step(int from, int way) {
    for (var i = from + way; i >= 0 && i < widget.slices.length; i += way) {
      if (_live(i)) return i;
    }
    return null;
  }

  KeyEventResult _onKey(LogicalKeyboardKey key) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final a = _active;
    final n = widget.slices.length;
    int? to;
    if (key == LogicalKeyboardKey.escape) {
      if (a == null) return KeyEventResult.ignored;
      clearPick();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown) {
      final forward =
          key == LogicalKeyboardKey.arrowDown ||
          (key == LogicalKeyboardKey.arrowRight) != rtl &&
              key != LogicalKeyboardKey.arrowUp;
      final way = forward ? 1 : -1;
      to = a == null ? _step(way > 0 ? -1 : n, way) : _step(a, way) ?? a;
    } else if (key == LogicalKeyboardKey.home) {
      to = _step(-1, 1);
    } else if (key == LogicalKeyboardKey.end) {
      to = _step(n, -1);
    } else {
      return KeyEventResult.ignored;
    }
    if (to != null) _setActive(to, null, say: true);
    return KeyEventResult.handled;
  }

  RawPieChartDetails _layout(Size size) {
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    final area = widget.padding
        .resolve(direction)
        .deflateRect(Offset.zero & size);
    final radius = math.max(0.0, math.min(area.width, area.height) / 2);
    final values = _drawn(_motion.value, widget);
    final total = values.fold(0.0, (sum, v) => sum + v);
    final slices = <RawPieSliceDetails>[];
    var done = 0.0;
    for (var i = 0; i < values.length; i++) {
      final share = total == 0 ? 0.0 : values[i] / total;
      final sign = rtl ? -1 : 1;
      slices.add(
        RawPieSliceDetails(
          label: widget.slices[i].label,
          value: values[i],
          share: share,
          startAngle: -math.pi / 2 + sign * done * 2 * math.pi,
          sweepAngle: sign * share * 2 * math.pi,
        ),
      );
      done += share;
    }
    final a = _active;
    final mid = a == null ? null : slices[a].midAngle;
    return RawPieChartDetails(
      size: size,
      centre: area.center,
      radius: radius,
      holeRadius: radius * widget.holeRadius,
      slices: slices,
      active: a,
      activePosition: mid == null
          ? null
          : area.center + Offset(math.cos(mid), math.sin(mid)) * radius,
      activeBy: _activeBy,
      states: pickingStates,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final a = _active;
    final n = widget.slices.length;
    final next = a == null ? _step(-1, 1) : _step(a, 1);
    final previous = a == null ? _step(n, -1) : _step(a, -1);
    return picking(
      label: widget.semanticLabel,
      value: a == null ? _summary(l) : _sliceLabel(a, l),
      autofocus: widget.autofocus,
      onKey: _onKey,
      onNext: next == null ? null : () => _setActive(next, null, say: true),
      onPrevious: previous == null
          ? null
          : () => _setActive(previous, null, say: true),
      nextValue: next == null ? null : _sliceLabel(next, l),
      previousValue: previous == null ? null : _sliceLabel(previous, l),
      onShowTable: widget.onShowTable,
      interaction: widget.interaction,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 300.0;
          final height = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : width;
          final details = _details = _layout(Size(width, height));
          return SizedBox.fromSize(
            size: details.size,
            child: widget.builder(context, details),
          );
        },
      ),
    );
  }
}

/// What a [RawChartTable]'s builder gets to draw a cell.
///
/// {@category Data display}
@immutable
class RawChartTableCellDetails {
  /// Made by the table.
  const RawChartTableCellDetails({
    required this.row,
    required this.column,
    required this.text,
    required this.isHeader,
  });

  /// The row; 0 for the headings.
  final int row;

  /// The column; 0 for the x values or the names of the slices.
  final int column;

  /// The text; empty where a series has no value.
  final String text;

  /// Whether it is the heading of a column.
  final bool isHeader;
}

/// Builds a cell of a [RawChartTable].
///
/// {@category Data display}
typedef RawChartTableCellBuilder = Widget Function(
  BuildContext context,
  RawChartTableCellDetails cell,
);

/// The data of a chart as a table, for those who can't see the chart.
///
/// It has a row for each x value and a column for each series, or with
/// [RawChartTable.slices] a row for each slice.
///
/// ```dart
/// RawChartTable(
///   xHeader: 'Month',
///   series: const [
///     RawChartSeries(label: 'Revenue', points: [RawChartPoint(0, 820)]),
///   ],
///   cellBuilder: (context, cell) => Text(cell.text),
/// )
/// ```
///
/// {@category Data display}
class RawChartTable extends StatelessWidget {
  /// A table of [series].
  const RawChartTable({
    super.key,
    required List<RawChartSeries> this.series,
    required this.cellBuilder,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.formatX,
    this.formatY,
    this.valueFormat,
    required this.xHeader,
    this.semanticLabel,
  }) : slices = null,
       valueHeader = null,
       shareHeader = null;

  /// A table of [slices], with their values and shares.
  const RawChartTable.slices({
    super.key,
    required List<RawPieSlice> this.slices,
    required this.cellBuilder,
    RawChartFormat? formatValue,
    this.valueFormat,
    required this.xHeader,
    this.valueHeader,
    this.shareHeader,
    this.semanticLabel,
  }) : series = null,
       xAxis = RawChartXAxis.linear,
       categories = null,
       formatX = null,
       formatY = formatValue;

  /// The series; null for [RawChartTable.slices].
  final List<RawChartSeries>? series;

  /// The slices; null for a table of series.
  final List<RawPieSlice>? slices;

  /// Builds a cell.
  final RawChartTableCellBuilder cellBuilder;

  /// What the x values are.
  final RawChartXAxis xAxis;

  /// The names of the categories, for [RawChartXAxis.band].
  final List<String>? categories;

  /// Writes the x values, as [RawChart.formatX].
  final RawChartFormat? formatX;

  /// Writes the values; null uses [valueFormat].
  final RawChartFormat? formatY;

  /// How the values are written, such as with a unit; null writes plain
  /// numbers.
  final RawChartValueFormat? valueFormat;

  /// The heading of the first column, such as "Month".
  final String xHeader;

  /// The heading for the values of slices; null uses
  /// [RawWidgetsLocalizations.chartValueHeader].
  final String? valueHeader;

  /// The heading for the shares of slices; null uses
  /// [RawWidgetsLocalizations.chartShareHeader].
  final String? shareHeader;

  /// The name for a screen reader; null for none.
  final String? semanticLabel;

  List<List<String>> _rows(RawWidgetsLocalizations l) {
    String y(double v) =>
        formatY?.call(v) ?? valueFormat?.format(v, l) ?? l.formatFigure(v);
    final slices = this.slices;
    if (slices != null) {
      final total = slices.fold(0.0, (sum, s) => sum + _sliceValue(s));
      return [
        [
          xHeader,
          valueHeader ?? l.chartValueHeader,
          shareHeader ?? l.chartShareHeader,
        ],
        for (final s in slices)
          [
            s.label,
            s.value.isFinite ? y(s.value) : '',
            l.formatPercent(total == 0 ? 0 : _sliceValue(s) / total),
          ],
      ];
    }
    final series = this.series!;
    final xs = {
      for (final s in series)
        for (final p in s.points)
          if (p.x.isFinite) p.x,
    }.toList()..sort();
    final gap = _xGapOf(series);
    // Each series' points by where they stand: a scatter has several at one x,
    // each in a row of its own.
    final byX = [
      for (final s in series)
        s.points.fold(<double, List<RawChartPoint>>{}, (all, p) {
          (all[p.x] ??= []).add(p);
          return all;
        }),
    ];
    return [
      [xHeader, for (final s in series) s.label],
      for (final x in xs)
        for (
          var i = 0;
          i < byX.fold(1, (n, points) => math.max(n, points[x]?.length ?? 0));
          i++
        )
          [
            _xText(
              x,
              l,
              axis: xAxis,
              categories: categories,
              format: formatX,
              gap: gap,
            ),
            for (final points in byX)
              switch (points[x]?.elementAtOrNull(i)?.y) {
                final double v => y(v),
                null => '',
              },
          ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final rows = _rows(l);
    Widget cell(int row, int column) {
      final text = rows[row][column];
      final header = row == 0;
      return Semantics(
        container: true,
        role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
        label: text.isEmpty && !header ? l.emptyValueLabel : text,
        child: ExcludeSemantics(
          child: cellBuilder(
            context,
            RawChartTableCellDetails(
              row: row,
              column: column,
              text: text,
              isHeader: header,
            ),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        children: [
          for (var r = 0; r < rows.length; r++)
            TableRow(
              children: [for (var c = 0; c < rows[r].length; c++) cell(r, c)],
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawChartTableCellBuilder>.has(
          'cellBuilder',
          cellBuilder,
        ),
      )
      ..add(
        EnumProperty<RawChartXAxis>(
          'xAxis',
          xAxis,
          defaultValue: RawChartXAxis.linear,
        ),
      )
      ..add(
        IterableProperty<String>('categories', categories, defaultValue: null),
      )
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatX', formatX))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatY', formatY))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('xHeader', xHeader))
      ..add(StringProperty('valueHeader', valueHeader, defaultValue: null))
      ..add(StringProperty('shareHeader', shareHeader, defaultValue: null))
      ..add(IntProperty('series', series?.length, defaultValue: null))
      ..add(IntProperty('slices', slices?.length, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A cell of a [RawHeatmap].
///
/// {@category Data display}
@immutable
class RawHeatmapCell {
  /// The cell in [row] and [column].
  const RawHeatmapCell(this.row, this.column);

  /// The row, from 0 at the top.
  final int row;

  /// The column, from 0 at the start.
  final int column;

  @override
  bool operator ==(Object other) =>
      other is RawHeatmapCell && other.row == row && other.column == column;

  @override
  int get hashCode => Object.hash(row, column);

  @override
  String toString() => 'RawHeatmapCell($row, $column)';
}

/// What a [RawHeatmap]'s builder gets to draw it.
///
/// {@category Data display}
@immutable
class RawHeatmapDetails {
  /// Made by the heatmap.
  const RawHeatmapDetails({
    required this.size,
    required this.grid,
    required this.values,
    required this.columns,
    required this.min,
    required this.max,
    required this.active,
    required this.activeBy,
    required this.states,
    this.textDirection = TextDirection.ltr,
  });

  /// The size of the heatmap.
  final Size size;

  /// Where the cells are: the heatmap without its padding.
  final Rect grid;

  /// The values of each row; null for a cell without one.
  final List<List<double?>> values;

  /// The number of columns.
  final int columns;

  /// The value for the first colour.
  final double min;

  /// The value for the last colour.
  final double max;

  /// The selected cell; null for none.
  final RawHeatmapCell? active;

  /// What selected the [active] cell, so that a tooltip can keep away from a
  /// finger. Null for the keyboard and a screen reader.
  final PointerDeviceKind? activeBy;

  /// The states: hovered, and focused (by the keyboard).
  final Set<WidgetState> states;

  /// The direction of the text. In right-to-left text the first column is at
  /// the right.
  final TextDirection textDirection;

  /// The number of rows.
  int get rows => values.length;

  /// The value of [cell]; null when it has none.
  double? valueAt(RawHeatmapCell cell) => cell.column < values[cell.row].length
      ? _finite(values[cell.row][cell.column])
      : null;

  /// Where [value] is between [min] and [max], from 0 to 1, to choose its
  /// colour.
  double fractionOf(double value) =>
      max <= min ? 0.5 : ((value - min) / (max - min)).clamp(0.0, 1.0);

  /// The position and size of [cell].
  Rect cellRect(RawHeatmapCell cell) {
    final width = columns == 0 ? 0.0 : grid.width / columns;
    final height = rows == 0 ? 0.0 : grid.height / rows;
    final column = textDirection == TextDirection.rtl
        ? columns - 1 - cell.column
        : cell.column;
    return Rect.fromLTWH(
      grid.left + column * width,
      grid.top + cell.row * height,
      width,
      height,
    );
  }

  /// The position and size of the [active] cell, for a tooltip; null for none.
  Rect? get activeRect {
    final a = active;
    return a == null ? null : cellRect(a);
  }
}

/// Builds a [RawHeatmap].
///
/// {@category Data display}
typedef RawHeatmapBuilder = Widget Function(
  BuildContext context,
  RawHeatmapDetails details,
);

/// A grid whose cells show their values as colours, such as activity for each
/// day and hour. [builder] draws the cells, the labels and a legend.
///
/// The user selects a cell with the pointer, a finger or the arrow keys, for a
/// tooltip that you draw with the value.
///
/// It fills the width it gets, and its cells are square when the height allows.
/// A screen reader hears [semanticLabel] and a summary of the data, and can go
/// through the cells.
///
/// ```dart
/// RawHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
///   builder: (context, heatmap) => CustomPaint(size: heatmap.size),
/// )
/// ```
///
/// {@category Data display}
class RawHeatmap extends StatefulWidget {
  /// A heatmap of [values].
  const RawHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.builder,
    required this.semanticLabel,
    this.min,
    this.max,
    this.padding = EdgeInsets.zero,
    this.valueFormat,
    this.formatValue,
    this.semanticSummary,
    this.onActiveCellChanged,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
  });

  /// The values of each row; null for a cell without one.
  final List<List<double?>> values;

  /// The names of the rows for a screen reader, such as "Mon".
  final List<String> rowLabels;

  /// The names of the columns for a screen reader, such as "9 AM".
  final List<String> columnLabels;

  /// Builds the heatmap.
  final RawHeatmapBuilder builder;

  /// The name for a screen reader, such as "Commits by hour".
  final String semanticLabel;

  /// The value for the first colour; null uses the smallest one in [values].
  final double? min;

  /// The value for the last colour; null uses the largest one in [values].
  final double? max;

  /// The space round the cells, for the labels that you draw.
  final EdgeInsetsGeometry padding;

  /// How the values are written, such as with a unit; null writes plain
  /// numbers.
  final RawChartValueFormat? valueFormat;

  /// Writes the values; null uses [valueFormat].
  final RawChartFormat? formatValue;

  /// What a screen reader hears about the data; null makes a summary.
  final String? semanticSummary;

  /// Called when another cell is selected; null when none is.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Which touches select a cell.
  final RawChartInteraction interaction;

  /// Called when a screen reader user asks for the data as a table; show a
  /// [RawChartTable] then. Null doesn't offer it.
  final VoidCallback? onShowTable;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The [values] as series for a [RawChartTable].
  ///
  /// Give the table `xAxis: RawChartXAxis.band` and the names of the rows as
  /// `categories`.
  static List<RawChartSeries> seriesOf(
    List<List<double?>> values,
    List<String> columnLabels,
  ) => [
    for (var c = 0; c < columnLabels.length; c++)
      RawChartSeries(
        label: columnLabels[c],
        points: [
          for (var r = 0; r < values.length; r++)
            RawChartPoint(
              r.toDouble(),
              c < values[r].length ? values[r][c] : null,
            ),
        ],
      ),
  ];

  @override
  State<RawHeatmap> createState() => _RawHeatmapState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<List<double?>>('values', values))
      ..add(IterableProperty<String>('rowLabels', rowLabels))
      ..add(IterableProperty<String>('columnLabels', columnLabels))
      ..add(ObjectFlagProperty<RawHeatmapBuilder>.has('builder', builder))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatValue', formatValue))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawHeatmapCell?>>.has(
          'onActiveCellChanged',
          onActiveCellChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawHeatmapState extends State<RawHeatmap> with _Picking<RawHeatmap> {
  RawHeatmapCell? _active;
  RawHeatmapDetails? _details;

  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  bool get hasPick => _active != null;

  @override
  void clearPick() => _setActive(null, null);

  @override
  void pickAt(Offset local, PointerDeviceKind kind) =>
      _setActive(_cellAt(local), kind);

  @override
  void initState() {
    super.initState();
    initPicking();
  }

  @override
  void didUpdateWidget(RawHeatmap oldWidget) {
    super.didUpdateWidget(oldWidget);
    updatePicking(oldWidget.focusNode);
    final a = _active;
    if (a != null && _value(a) == null) {
      _active = null;
      _activeBy = null;
      _held = false;
      // Not while the app builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _active == null) widget.onActiveCellChanged?.call(null);
      });
    }
  }

  @override
  void dispose() {
    disposePicking();
    super.dispose();
  }

  int get _columns =>
      widget.values.fold(0, (n, row) => math.max(n, row.length));

  double? _value(RawHeatmapCell c) =>
      c.row >= 0 &&
          c.row < widget.values.length &&
          c.column >= 0 &&
          c.column < widget.values[c.row].length
      ? _finite(widget.values[c.row][c.column])
      : null;

  String _valueText(double v, RawWidgetsLocalizations l) =>
      widget.formatValue?.call(v) ??
      widget.valueFormat?.format(v, l) ??
      l.formatFigure(v);

  String _label(List<String> labels, int i, RawWidgetsLocalizations l) =>
      i < labels.length ? labels[i] : l.formatFigure(i + 1);

  String _cellLabel(RawHeatmapCell c, RawWidgetsLocalizations l) =>
      l.chartPointLabel(
        _label(widget.rowLabels, c.row, l),
        _label(widget.columnLabels, c.column, l),
        _valueText(_value(c)!, l),
      );

  (double, double)? _extent() {
    var lo = double.infinity;
    var hi = double.negativeInfinity;
    for (final row in widget.values) {
      for (final v in row) {
        if (v == null || !v.isFinite) continue;
        lo = math.min(lo, v);
        hi = math.max(hi, v);
      }
    }
    return lo > hi ? null : (lo, hi);
  }

  String _summary(RawWidgetsLocalizations l) {
    final given = widget.semanticSummary;
    if (given != null) return given;
    final count = widget.values.fold(
      0,
      (n, row) => n + row.where((v) => _finite(v) != null).length,
    );
    final extent = _extent();
    return [
      l.chartPointCountLabel(count),
      if (extent case (final lo, final hi))
        l.chartExtremesLabel(_valueText(lo, l), _valueText(hi, l)),
    ].join(l.listSeparator);
  }

  void _setActive(
    RawHeatmapCell? cell,
    PointerDeviceKind? by, {
    bool say = false,
  }) {
    if (cell == null) _held = false;
    final changed = cell != _active;
    if (!changed && by == _activeBy) return;
    setState(() {
      _active = cell;
      _activeBy = cell == null ? null : by;
    });
    if (!changed) return;
    widget.onActiveCellChanged?.call(cell);
    if (say && cell != null) {
      rawAnnounce(
        context,
        _cellLabel(cell, RawWidgetsLocalizations.of(context)),
      );
    }
  }

  RawHeatmapCell? _cellAt(Offset at) {
    final d = _details;
    if (d == null || d.rows == 0 || d.columns == 0) return null;
    final grid = d.grid;
    if (!grid.contains(at)) return null;
    final row = ((at.dy - grid.top) / grid.height * d.rows).floor();
    var column = ((at.dx - grid.left) / grid.width * d.columns).floor();
    if (d.textDirection == TextDirection.rtl) column = d.columns - 1 - column;
    final cell = RawHeatmapCell(
      row.clamp(0, d.rows - 1),
      column.clamp(0, d.columns - 1),
    );
    return _value(cell) == null ? null : cell;
  }

  // The first live cell [way] (1 on, -1 back) from [from] along a row
  // ([across]) or down a column; null at the edge.
  RawHeatmapCell? _step(RawHeatmapCell from, int way, {required bool across}) {
    var r = from.row;
    var c = from.column;
    while (true) {
      if (across) {
        c += way;
      } else {
        r += way;
      }
      if (r < 0 || r >= widget.values.length || c < 0 || c >= _columns) {
        return null;
      }
      final cell = RawHeatmapCell(r, c);
      if (_value(cell) != null) return cell;
    }
  }

  // Every live cell, row by row.
  Iterable<RawHeatmapCell> get _cells sync* {
    for (var r = 0; r < widget.values.length; r++) {
      for (var c = 0; c < widget.values[r].length; c++) {
        if (widget.values[r][c] != null) yield RawHeatmapCell(r, c);
      }
    }
  }

  // The cell [way] (1 on, -1 back) from the picked one, row by row: a
  // screen reader's steps.
  RawHeatmapCell? _stepThrough(int way) {
    final cells = _cells.toList();
    if (cells.isEmpty) return null;
    final a = _active;
    if (a == null) return way > 0 ? cells.first : cells.last;
    final i = cells.indexOf(a) + way;
    return i >= 0 && i < cells.length ? cells[i] : null;
  }

  RawHeatmapCell? _rowEnd(int row, {required bool last}) {
    final cells = _cells.where((c) => c.row == row);
    return last ? cells.lastOrNull : cells.firstOrNull;
  }

  KeyEventResult _onKey(LogicalKeyboardKey key) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final a = _active;
    final first = _cells.firstOrNull;
    if (first == null && key != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    RawHeatmapCell? to;
    if (key == LogicalKeyboardKey.escape) {
      if (a == null) return KeyEventResult.ignored;
      clearPick();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowLeft) {
      final way = (key == LogicalKeyboardKey.arrowRight) != rtl ? 1 : -1;
      to = a == null ? first : _step(a, way, across: true) ?? a;
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown) {
      final way = key == LogicalKeyboardKey.arrowDown ? 1 : -1;
      to = a == null ? first : _step(a, way, across: false) ?? a;
    } else if (key == LogicalKeyboardKey.home ||
        key == LogicalKeyboardKey.end) {
      final last = key == LogicalKeyboardKey.end;
      final keyboard = HardwareKeyboard.instance;
      if (a == null || keyboard.isControlPressed || keyboard.isMetaPressed) {
        to = last ? _cells.last : first;
      } else {
        to = _rowEnd(a.row, last: last);
      }
    } else {
      return KeyEventResult.ignored;
    }
    if (to != null) _setActive(to, null, say: true);
    return KeyEventResult.handled;
  }

  RawHeatmapDetails _layout(Size size) {
    final direction = Directionality.of(context);
    final grid = widget.padding
        .resolve(direction)
        .deflateRect(Offset.zero & size);
    final extent = _extent() ?? (0.0, 1.0);
    return RawHeatmapDetails(
      size: size,
      grid: grid,
      values: [
        for (final row in widget.values)
          row.every((v) => v == null || v.isFinite)
              ? row
              : [for (final v in row) _finite(v)],
      ],
      columns: _columns,
      min: widget.min ?? extent.$1,
      max: widget.max ?? extent.$2,
      active: _active,
      activeBy: _activeBy,
      states: pickingStates,
      textDirection: direction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final a = _active;
    final next = _stepThrough(1);
    final previous = _stepThrough(-1);
    return picking(
      label: widget.semanticLabel,
      value: a == null ? _summary(l) : _cellLabel(a, l),
      autofocus: widget.autofocus,
      onKey: _onKey,
      onNext: next == null ? null : () => _setActive(next, null, say: true),
      onPrevious: previous == null
          ? null
          : () => _setActive(previous, null, say: true),
      nextValue: next == null ? null : _cellLabel(next, l),
      previousValue: previous == null ? null : _cellLabel(previous, l),
      onShowTable: widget.onShowTable,
      interaction: widget.interaction,
      controlHome: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 300.0;
          final padding = widget.padding.resolve(Directionality.of(context));
          final columns = math.max(1, _columns);
          final cell = math.max(0.0, width - padding.horizontal) / columns;
          // Square cells, within the height it is given.
          final height = (cell * widget.values.length + padding.vertical).clamp(
            constraints.minHeight,
            constraints.maxHeight,
          );
          final details = _details = _layout(Size(width, height));
          return SizedBox.fromSize(
            size: details.size,
            child: widget.builder(context, details),
          );
        },
      ),
    );
  }
}
