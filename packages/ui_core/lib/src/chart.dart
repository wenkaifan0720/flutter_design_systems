/// Charts, headless: the scales, the picking of a point (a pointer, a
/// finger, the keyboard, a screen reader), the text a screen reader hears
/// and the spring a data change runs on. The design system draws every mark,
/// axis, grid line and readout from the details it is handed.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'chart_scale.dart';
import 'date_field.dart' show RawTimeOfDay;
import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/range_cursor.dart';
import 'localizations.dart';
import 'motion.dart';
import 'slider.dart' show RawSliderInteraction;
import 'web_semantics_actions.dart';

/// A point of a [RawChartSeries]: [x] and [y], or a gap where [y] is
/// null.
///
/// {@category Data display}
@immutable
class RawChartPoint {
  /// A point at [x] (a number, or on a band axis a category's index).
  const RawChartPoint(this.x, this.y);

  /// A point at a time: [x] holds its milliseconds since the epoch.
  RawChartPoint.time(DateTime x, this.y)
    : x = x.millisecondsSinceEpoch.toDouble();

  /// Where it stands along x.
  final double x;

  /// Its value; null, a gap.
  final double? y;

  @override
  bool operator ==(Object other) =>
      other is RawChartPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'RawChartPoint($x, $y)';
}

/// A named run of points, in order along x.
///
/// {@category Data display}
@immutable
class RawChartSeries {
  /// A series called [label].
  const RawChartSeries({required this.label, required this.points});

  /// Its name, as a legend and a screen reader say it ("Revenue").
  final String label;

  /// Its points, in order along x.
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

/// What a [RawChart]'s x values are.
///
/// {@category Data display}
enum RawChartXAxis {
  /// Numbers ([RawLinearScale]).
  linear,

  /// Times, as milliseconds since the epoch ([RawTimeScale]).
  time,

  /// Categories, by index ([RawBandScale]): bars.
  band,
}

/// How a [RawChart] picks a point under a pointer and moves between series.
///
/// {@category Data display}
enum RawChartPicking {
  /// Along x: the point nearest the pointer along x (bars: the band under
  /// it), its series the nearest by y; Up and Down go to the series above
  /// and below at the same x. Lines, areas and bars.
  alongX,

  /// The nearest point to the pointer in both directions; Up and Down go to
  /// the next and the previous series, at its point nearest along x, and
  /// the x scale is widened to round ticks. A scatter (a bubble chart).
  nearest,
}

/// Which touches and clicks pick on a [RawChart], a [RawPieChart] or a
/// [RawHeatmap], as [RawSliderInteraction] sets a slider's. A mouse's hover,
/// the keyboard and a screen reader's actions pick in each.
///
/// {@category Data display}
enum RawChartInteraction {
  /// A tap picks and holds its pick until a tap elsewhere, and a drag along
  /// x scrubs. Both stay with the chart: a card holding it hears neither.
  tapAndDrag,

  /// A tap picks and holds its pick; a drag goes on to what holds the chart
  /// (a list that scrolls, a page that swipes).
  tapOnly,

  /// A drag along x scrubs; a tap or a click goes on to what holds the
  /// chart (a card that opens on a tap).
  dragOnly,

  /// No touch or click picks: taps and drags go on to what holds the chart
  /// (a card that opens on a tap, a page that swipes). A mouse's hover still
  /// picks.
  hoverOnly,
}

/// A point of a chart: the [index]th point of the [series]th series.
///
/// {@category Data display}
@immutable
class RawChartPointRef {
  /// A reference to the [index]th point of the [series]th series.
  const RawChartPointRef(this.series, this.index);

  /// The series, by its place in [RawChart.series].
  final int series;

  /// The point, by its place in its series.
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

/// A [RawChart] as its [RawChart.builder] draws it.
///
/// {@category Data display}
@immutable
class RawChartDetails {
  /// The chart's details; the chart makes them.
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
  });

  /// The chart's whole size.
  final Size size;

  /// Where the marks go: the size, less [RawChart.padding] and, at the
  /// reading start, [RawChart.yLabelGutter]'s room for the y labels.
  final Rect plotArea;

  /// The way the x values run ([RawChart.direction]): across, or down (bars
  /// as rows, the values then running across from the reading start).
  final Axis direction;

  /// The reader's direction, which the chart is laid out in: the x scale
  /// runs from the right and the y labels' room is at the right when it is
  /// [TextDirection.rtl]. A builder sets its text and the y labels' side by
  /// it.
  final TextDirection textDirection;

  /// The x scale, ranged to [plotArea]'s width: right to left when the
  /// reader's direction is. Down [direction]: ranged to its height, top to
  /// bottom.
  final RawScale x;

  /// The y scale, ranged to [plotArea]'s height, its least value at the
  /// bottom. Down [direction]: ranged to its width, its least value at the
  /// reading start.
  final RawLinearScale y;

  /// The x axis's ticks, labelled.
  final List<RawScaleTick> xTicks;

  /// The y axis's ticks, labelled.
  final List<RawScaleTick> yTicks;

  /// The values as drawn now: between the old data and the new while a
  /// change springs.
  final List<RawChartSeries> series;

  /// The point a pointer, a finger or the keyboard picked; null, none.
  final RawChartPointRef? active;

  /// Where [active] stands: the readout's anchor.
  final Offset? activePosition;

  /// What picked [active]: a touch puts its readout clear of the finger;
  /// null, the keyboard or a screen reader.
  final PointerDeviceKind? activeBy;

  /// The chart's states: [WidgetState.focused] while its focus shows (after
  /// a key, not after a pointer's press), [WidgetState.hovered].
  final Set<WidgetState> states;

  /// Where [point] stands, as drawn (a gap at the y scale's least value).
  Offset positionOf(RawChartPointRef point) {
    final p = series[point.series].points[point.index];
    final along = x.map(p.x);
    final across = y.map(p.y ?? y.min);
    return direction == Axis.horizontal
        ? Offset(along, across)
        : Offset(across, along);
  }
}

/// Draws a chart from its details.
///
/// {@category Data display}
typedef RawChartBuilder = Widget Function(
  BuildContext context,
  RawChartDetails details,
);

/// Formats a value for labels, readouts and speech.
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
      return l.formatDecimal(x);
    case RawChartXAxis.band:
      final i = x.round();
      return categories != null && i >= 0 && i < categories.length
          ? categories[i]
          : l.formatDecimal(i + 1);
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

/// A cartesian chart (line, area, bars, a sparkline): [builder] draws
/// [series] from the scales and ticks in the details it is given; the chart
/// picks points, says them, and springs from one set of data to the next.
///
/// Picking: a mouse shows the point nearest it along x (bars: the band under
/// it), its series the nearest by y (a scatter's, [RawChartPicking.nearest]:
/// the nearest point), and leaving clears it; a finger scrubs
/// with a horizontal drag (a list still scrolls vertically) and lifting clears
/// it; a tap holds the point until a tap elsewhere. The keyboard (a single tab
/// stop): Left and Right the previous and next point along x as drawn (mirrored
/// right to left), Up and Down the series above and below at that x, Home and
/// End the first and last, Escape lets go; leaving the chart lets go too.
///
/// Bars as rows ([direction] [Axis.vertical]): x runs down, the values across
/// from the reading start. Picking goes by the pointer's height, a vertical
/// drag scrubs (in a list that scrolls, [RawChartInteraction.tapOnly] leaves
/// it the drag), Up and Down step the points, and Left and Right the series
/// greater and less at that x (mirrored right to left).
///
/// A screen reader hears [semanticLabel], then the data in a sentence ("2
/// series, 12 points, Jan 2026 to Dec 2026, lowest 820, highest 1,640";
/// [semanticSummary] overrides it), or the picked point ("Mar 2026,
/// Revenue: 1,240"); increase and decrease step through the points, series
/// after series, each said, and "Show data table" ([onShowTable]) offers a
/// [RawChartTable].
///
/// The chart fills the width it is given (300 when unbounded) and the
/// height (half its width when unbounded).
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
  });

  /// The data, each series in order along x.
  final List<RawChartSeries> series;

  /// Draws the chart.
  final RawChartBuilder builder;

  /// The chart's name, said first ("Revenue by month").
  final String semanticLabel;

  /// What the x values are. Defaults to numbers.
  final RawChartXAxis xAxis;

  /// A band axis's category names, by index; null: their numbers.
  final List<String>? categories;

  /// The room kept round the plot for the axes and labels [builder] draws;
  /// start and end follow the reader's direction.
  final EdgeInsetsGeometry padding;

  /// Whether the y scale reaches 0. Defaults to true (bars and areas
  /// stand on it).
  final bool yIncludesZero;

  /// About how many ticks each axis has.
  final int tickCount;

  /// How a pointer picks a point and the arrow keys move between series:
  /// [RawChartPicking.alongX] (the default) for lines, areas and bars,
  /// [RawChartPicking.nearest] for a scatter, whose series hold points in
  /// order along x but share no x values.
  final RawChartPicking picking;

  /// The way the x values run: [Axis.horizontal] (the default), along the
  /// width, from the reading start; or [Axis.vertical], down the height, top
  /// to bottom, the y values then running across from the reading start
  /// (bars as rows). Then Up and Down step the points and Left and Right
  /// the series, a vertical drag scrubs, and [yLabelGutter] is not taken:
  /// [padding] keeps the labels' room.
  final Axis direction;

  /// Which touches and clicks pick a point: a tap and a drag
  /// ([RawChartInteraction.tapAndDrag], the default), a drag alone, leaving
  /// a tap to what holds it ([RawChartInteraction.dragOnly]: a card that opens
  /// on a tap), or neither ([RawChartInteraction.hoverOnly]). A mouse's hover,
  /// the keyboard and a screen reader pick in each.
  final RawChartInteraction interaction;

  /// The x values' labels, readout and speech; null: the scale's own (the
  /// reader's numbers, dates, or [categories]).
  final RawChartFormat? formatX;

  /// The y values' labels, readout and speech, in place of [valueFormat];
  /// null: [valueFormat]'s.
  final RawChartFormat? formatY;

  /// How the y values are written on the axis, in the readout and what a
  /// screen reader hears, with their unit (`RawChartValueFormat(suffix:
  /// ' h')`): in the reader's digits, each tick at its scale's decimals.
  /// Null: the reader's numbers alone.
  final RawChartValueFormat? valueFormat;

  /// The room the y labels take beside the plot, at the reading start (the
  /// left, or the right when the reader's direction is right to left),
  /// within [padding]: given the y ticks as labelled, it gives the width of
  /// the widest as the design system sets it ([RawScaleTick.widestLabel]) and
  /// any gap. Null: none, [padding] alone.
  final double Function(List<RawScaleTick> yTicks)? yLabelGutter;

  /// What a screen reader hears of the data; null: a sentence built from
  /// it.
  final String? semanticSummary;

  /// Called as the picked point changes (null: none), for a readout
  /// elsewhere or a linked chart.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Shows the data as a table: offered to a screen reader as "Show data
  /// table", on the web by a button after the chart. Null: not offered.
  final VoidCallback? onShowTable;

  /// The chart's focus; null: its own. A node given is never disposed
  /// here.
  final FocusNode? focusNode;

  /// Whether the chart takes focus when it first shows.
  final bool autofocus;

  /// How a change of data moves: a spring ([RawMotion.spring]); a timed token
  /// or [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it. Null:
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 400)`, or the deprecated
  /// [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// The damping of the spring a data change runs on (critically damped,
  /// 1, under Reduce Motion). Defaults to 1.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The stiffness of that spring. Defaults to 400.
  /// Deprecated: [motion] holds it.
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

  /// How far the scales run before the extent and after it.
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

  void initPicking() {
    _focusWatch = RawFocusShown((on) {
      if (mounted && on != _focusShown) setState(() => _focusShown = on);
    });
    _node.addListener(_focusChanged);
    RawRangeCursor.ensure();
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
    required void Function(Offset local, PointerDeviceKind kind) pick,
    required KeyEventResult Function(LogicalKeyboardKey key) onKey,
    required VoidCallback? onNext,
    required VoidCallback? onPrevious,
    required String? nextValue,
    required String? previousValue,
    required VoidCallback? onShowTable,
    required RawChartInteraction interaction,
    Axis dragAxis = Axis.horizontal,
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
    void dragStart(DragStartDetails details) {
      _held = false;
      _dragging = true;
      pick(details.localPosition, details.kind ?? PointerDeviceKind.touch);
    }

    void dragUpdate(DragUpdateDetails details) =>
        pick(details.localPosition, _activeBy ?? PointerDeviceKind.touch);
    // A drag ends: a finger's pick goes with it, a mouse's stays as a hover.
    void letGo() {
      if (!_dragging) return;
      _dragging = false;
      if (!(_hovered && _activeBy == PointerDeviceKind.mouse)) clearPick();
    }

    final actions = {
      CustomSemanticsAction(label: l.chartShowTableLabel): ?onShowTable,
    };
    return RawWebSemanticsActions(
      actions: actions,
      child: Semantics(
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
          onKeyEvent: (_, event) =>
              event is KeyDownEvent || event is KeyRepeatEvent
              ? onKey(event.logicalKey)
              : KeyEventResult.ignored,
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
                if (!_held) pick(event.localPosition, PointerDeviceKind.mouse);
              },
              onExit: (_) {
                setState(() => _hovered = false);
                if (_activeBy == PointerDeviceKind.mouse) clearPick();
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                // Left out, a tap or a drag goes on to what holds the chart.
                onTapUp: !taps
                    ? null
                    : (details) {
                        if (details.kind == PointerDeviceKind.mouse) return;
                        pick(details.localPosition, details.kind);
                        _held = hasPick;
                      },
                onHorizontalDragStart: across ? dragStart : null,
                onHorizontalDragUpdate: across ? dragUpdate : null,
                onHorizontalDragEnd: across ? (_) => letGo() : null,
                onHorizontalDragCancel: across ? letGo : null,
                onVerticalDragStart: down ? dragStart : null,
                onVerticalDragUpdate: down ? dragUpdate : null,
                onVerticalDragEnd: down ? (_) => letGo() : null,
                onVerticalDragCancel: down ? letGo : null,
                child: ExcludeSemantics(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RawChartState extends State<RawChart>
    with SingleTickerProviderStateMixin, _Picking<RawChart> {
  late final AnimationController _motion = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(() => setState(() {}));
  // What a change springs from: the series and the extent as drawn.
  List<RawChartSeries> _from = const [];
  _Domain? _fromDomain;
  RawChartPointRef? _active;
  // The last layout, for picking.
  RawChartDetails? _details;

  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  bool get hasPick => _active != null;

  @override
  void clearPick() => _setActive(null, null);

  @override
  void initState() {
    super.initState();
    initPicking();
  }

  @override
  void didUpdateWidget(RawChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    updatePicking(oldWidget.focusNode);
    if (listEquals(oldWidget.series, widget.series) &&
        oldWidget.xAxis == widget.xAxis &&
        oldWidget.yIncludesZero == widget.yIncludesZero &&
        oldWidget.tickCount == widget.tickCount &&
        oldWidget.picking == widget.picking) {
      return;
    }
    final t = _motion.value;
    _from = _drawn(t, oldWidget);
    _fromDomain = _drawnDomain(t, oldWidget);
    // A number along one kind of axis is no place on another, whose scale is
    // there at once: days 0 to 70 lay far past a band's 0 to 10. So along x
    // everything stands where it goes, and only the heights move.
    if (oldWidget.xAxis != widget.xAxis) {
      final from = _fromDomain!, to = _domainOf(widget);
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
    _motion.value = 0;
    unawaited(
      _motion.springTo(1, RawMotionPolicy.of(context).springOf(widget._token)),
    );
    final a = _active;
    if (a != null && !_live(a)) {
      _active = null;
      _activeBy = null;
      _held = false;
      widget.onActivePointChanged?.call(null);
    }
  }

  @override
  void dispose() {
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
    final y = RawLinearScale.nice(
      min: yMin,
      max: yMax,
      start: 0,
      end: 1,
      tickCount: w.tickCount,
      includeZero: w.yIncludesZero,
    );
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

  _Domain _drawnDomain(double t, RawChart w) {
    final to = _domainOf(w);
    final from = _fromDomain;
    if (from == null || t >= 1) return to;
    return _Domain.lerp(from, to, t);
  }

  // The series as drawn at [t] of the spring towards [w]'s: each point from
  // where it was drawn; a new one, or one out of a gap, from the baseline.
  List<RawChartSeries> _drawn(double t, RawChart w) {
    if (t >= 1 || _from.isEmpty) return w.series;
    final domain = _domainOf(w);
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

  String _xLabel(double x, RawWidgetsLocalizations l) => _xText(
    x,
    l,
    axis: widget.xAxis,
    categories: widget.categories,
    format: widget.formatX,
    gap: _xGapOf(widget.series),
  );

  String _yLabel(double y, RawWidgetsLocalizations l) =>
      widget.formatY?.call(y) ??
      widget.valueFormat?.format(y, l) ??
      l.formatDecimal(y);

  String _pointLabel(RawChartPointRef ref, RawWidgetsLocalizations l) {
    final s = widget.series[ref.series];
    final p = s.points[ref.index];
    return l.chartPointLabel(_xLabel(p.x, l), s.label, _yLabel(p.y!, l));
  }

  String _summary(RawWidgetsLocalizations l) {
    final given = widget.semanticSummary;
    if (given != null) return given;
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
    widget.onActivePointChanged?.call(ref);
    if (say && ref != null) {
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
      for (var j = 0; j < points.length; j++) {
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
    final domain = _drawnDomain(t, widget);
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
    // The y labels' room, at the reading start.
    final gutter = math.min(
      plot.width,
      math.max(0.0, widget.yLabelGutter?.call(yTicks) ?? 0),
    );
    if (gutter > 0 && !vertical) {
      plot = rtl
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
      RawChartXAxis.band => RawBandScale(
        count: _bands(widget),
        start: xStart,
        end: xEnd,
        labels: widget.categories,
      ),
    };
    final series = _drawn(t, widget);
    final a = _active;
    final p = a == null ? null : series[a.series].points[a.index];
    return RawChartDetails(
      size: size,
      plotArea: plot,
      x: x,
      y: y,
      xTicks: labelled(
        x is RawLinearScale
            ? ticksOf(x, domain.xMin, domain.xMax)
            : x.ticks(l, count: widget.tickCount),
        widget.formatX,
      ),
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
      pick: (at, kind) => _setActive(_nearest(at), kind),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 300.0;
          final height = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : width / 2;
          final details = _details = _layout(Size(width, height), l);
          return SizedBox.fromSize(
            size: details.size,
            child: widget.builder(context, details),
          );
        },
      ),
    );
  }
}

/// A slice of a [RawPieChart]: a [label] and its [value].
///
/// {@category Data display}
@immutable
class RawPieSlice {
  /// A slice of [value] called [label].
  const RawPieSlice({required this.label, required this.value});

  /// Its name ("Rent").
  final String label;

  /// Its value, 0 or more; its share is its part of all of them.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is RawPieSlice && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);

  @override
  String toString() => 'RawPieSlice($label, $value)';
}

/// A slice as drawn.
///
/// {@category Data display}
@immutable
class RawPieSliceDetails {
  /// A slice's details; the pie makes them.
  const RawPieSliceDetails({
    required this.label,
    required this.value,
    required this.share,
    required this.startAngle,
    required this.sweepAngle,
  });

  /// Its name ([RawPieSlice.label]).
  final String label;

  /// Its value as drawn now (springing).
  final double value;

  /// Its part of the whole, 0 to 1.
  final double share;

  /// Where it starts, in [Canvas.drawArc]'s radians (0 at three o'clock,
  /// clockwise): the first slice at twelve o'clock.
  final double startAngle;

  /// How far it runs: clockwise, or counter-clockwise (negative) right to
  /// left.
  final double sweepAngle;

  /// Its middle, in the same radians.
  double get midAngle => startAngle + sweepAngle / 2;
}

/// A [RawPieChart] as its [RawPieChart.builder] draws it.
///
/// {@category Data display}
@immutable
class RawPieChartDetails {
  /// The pie's details; the pie makes them.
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

  /// The chart's whole size.
  final Size size;

  /// The pie's centre.
  final Offset centre;

  /// Its radius.
  final double radius;

  /// The hole's radius (a donut's), in the same units; 0, none.
  final double holeRadius;

  /// The slices, in order.
  final List<RawPieSliceDetails> slices;

  /// The slice a pointer, a finger or the keyboard picked; null, none.
  final int? active;

  /// The middle of [active]'s rim: the readout's anchor.
  final Offset? activePosition;

  /// What picked [active]: a touch puts its readout clear of the finger;
  /// null, the keyboard or a screen reader.
  final PointerDeviceKind? activeBy;

  /// The chart's states: [WidgetState.focused] while its focus shows (after
  /// a key, not after a pointer's press), [WidgetState.hovered].
  final Set<WidgetState> states;
}

/// Draws a pie chart from its details.
///
/// {@category Data display}
typedef RawPieChartBuilder = Widget Function(
  BuildContext context,
  RawPieChartDetails details,
);

/// A pie or donut: [builder] draws [slices] from the angles in the details
/// it is given; the chart picks a slice, says it, and springs from one set of
/// values to the next.
///
/// A pointer or a finger picks the slice under it (by angle, inside the
/// radius and outside the hole), as [RawChart] picks a point. The keyboard
/// (one tab stop): Right and Down the next slice, Left and Up the previous
/// (Left and Right mirrored right to left), Home and End the first and
/// last, Escape lets go. A screen reader hears [semanticLabel], then "4
/// slices, lowest 120, highest 1,200" ([semanticSummary] overrides it) or
/// the picked slice ("40%, Rent: 1,200"), and steps through the slices.
///
/// The pie fills the width it is given (300 when unbounded) and the
/// height (as tall as wide when unbounded).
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

  /// The slices, clockwise from twelve o'clock (counter-clockwise right to
  /// left).
  final List<RawPieSlice> slices;

  /// Draws the pie.
  final RawPieChartBuilder builder;

  /// The chart's name, said first ("Spending").
  final String semanticLabel;

  /// The room kept round the pie for the labels [builder] draws.
  final EdgeInsetsGeometry padding;

  /// A donut's hole, as a fraction of the radius: a pointer in it picks
  /// nothing. Defaults to 0, a pie.
  final double holeRadius;

  /// The values' readout and speech, in place of [valueFormat]; null:
  /// [valueFormat]'s.
  final RawChartFormat? formatValue;

  /// How the values are written in the readout and what a screen reader
  /// hears, with their unit, in the reader's digits; null: the reader's
  /// numbers alone.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader hears of the data; null: a sentence built from
  /// it.
  final String? semanticSummary;

  /// Called as the picked slice changes (null: none).
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Which touches and clicks pick a slice: a tap and a drag
  /// ([RawChartInteraction.tapAndDrag], the default), a drag alone, leaving
  /// a tap to what holds it ([RawChartInteraction.dragOnly]: a card that opens
  /// on a tap), or neither ([RawChartInteraction.hoverOnly]). A mouse's hover,
  /// the keyboard and a screen reader pick in each.
  final RawChartInteraction interaction;

  /// Shows the data as a table: offered to a screen reader as "Show data
  /// table", on the web by a button after the chart. Null: not offered.
  final VoidCallback? onShowTable;

  /// The chart's focus; null: its own. A node given is never disposed
  /// here.
  final FocusNode? focusNode;

  /// Whether the chart takes focus when it first shows.
  final bool autofocus;

  /// How a change of data moves: a spring ([RawMotion.spring]); a timed token
  /// or [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it. Null:
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 400)`, or the deprecated
  /// [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// The damping of the spring a data change runs on (critically damped,
  /// 1, under Reduce Motion). Defaults to 1.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The stiffness of that spring. Defaults to 400.
  /// Deprecated: [motion] holds it.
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
    _motion.value = 0;
    unawaited(
      _motion.springTo(1, RawMotionPolicy.of(context).springOf(widget._token)),
    );
    final a = _active;
    if (a != null && !_live(a)) {
      _active = null;
      _activeBy = null;
      _held = false;
      widget.onActiveSliceChanged?.call(null);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    disposePicking();
    super.dispose();
  }

  static double _value(RawPieSlice s) => math.max(0, s.value);

  bool _live(int i) =>
      i >= 0 && i < widget.slices.length && _value(widget.slices[i]) > 0;

  // The values as drawn at [t] of the spring towards [w]'s; a new slice
  // grows from nothing.
  List<double> _drawn(double t, RawPieChart w) => [
    for (var i = 0; i < w.slices.length; i++)
      t >= 1
          ? _value(w.slices[i])
          : lerpDouble(
              i < _from.length ? _from[i] : 0,
              _value(w.slices[i]),
              t,
            )!,
  ];

  // ---- Words.

  String _valueLabel(double v, RawWidgetsLocalizations l) =>
      widget.formatValue?.call(v) ??
      widget.valueFormat?.format(v, l) ??
      l.formatDecimal(v);

  String _sliceLabel(int i, RawWidgetsLocalizations l) {
    final total = widget.slices.fold(0.0, (sum, s) => sum + _value(s));
    final s = widget.slices[i];
    return l.chartPointLabel(
      l.formatPercent(total == 0 ? 0 : _value(s) / total),
      s.label,
      _valueLabel(_value(s), l),
    );
  }

  String _summary(RawWidgetsLocalizations l) {
    final given = widget.semanticSummary;
    if (given != null) return given;
    final parts = [l.chartSliceCountLabel(widget.slices.length)];
    if (widget.slices.isNotEmpty) {
      final values = widget.slices.map(_value);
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
      pick: (at, kind) => _setActive(_sliceAt(at), kind),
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

/// A cell of a [RawChartTable].
///
/// {@category Data display}
@immutable
class RawChartTableCellDetails {
  /// A cell's details; the table makes them.
  const RawChartTableCellDetails({
    required this.row,
    required this.column,
    required this.text,
    required this.isHeader,
  });

  /// Its row: 0 the headers, the data from 1.
  final int row;

  /// Its column: 0 the x values (or the slices' names).
  final int column;

  /// What it says; empty where a series has no value at that x.
  final String text;

  /// Whether it heads a column.
  final bool isHeader;
}

/// Paints a cell of a [RawChartTable].
///
/// {@category Data display}
typedef RawChartTableCellBuilder = Widget Function(
  BuildContext context,
  RawChartTableCellDetails cell,
);

/// A chart's data as a table, the alternative an app shows instead of the
/// chart (a screen reader's "Show data table"): a row per x value, a
/// column per series ([RawChartTable.new]), or a row per slice with its
/// value and share ([RawChartTable.slices]). A screen reader reads a
/// table, its column headers and cells, a missing value as "Empty";
/// [cellBuilder] paints each cell, and the columns are as wide as their
/// widest cell.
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
  /// A table of [series]: x values down, series across.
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

  /// A table of [slices]: name, value and share.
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

  /// The series, for [RawChartTable.new].
  final List<RawChartSeries>? series;

  /// The slices, for [RawChartTable.slices].
  final List<RawPieSlice>? slices;

  /// Paints each cell.
  final RawChartTableCellBuilder cellBuilder;

  /// What the x values are, as [RawChart.xAxis].
  final RawChartXAxis xAxis;

  /// A band axis's category names, as [RawChart.categories].
  final List<String>? categories;

  /// The text for the x values, as [RawChart.formatX].
  final RawChartFormat? formatX;

  /// The text for the values, as [RawChart.formatY] (a slice's value, as
  /// [RawPieChart.formatValue]).
  final RawChartFormat? formatY;

  /// How the values are written, as [RawChart.valueFormat].
  final RawChartValueFormat? valueFormat;

  /// The first column's header: what the rows are ("Month", "Category").
  final String xHeader;

  /// A slices table's value column header; null:
  /// [RawWidgetsLocalizations.chartValueHeader].
  final String? valueHeader;

  /// A slices table's share column header; null:
  /// [RawWidgetsLocalizations.chartShareHeader].
  final String? shareHeader;

  /// The table's name, said first; null: none.
  final String? semanticLabel;

  List<List<String>> _rows(RawWidgetsLocalizations l) {
    String y(double v) =>
        formatY?.call(v) ?? valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final slices = this.slices;
    if (slices != null) {
      final total = slices.fold(0.0, (sum, s) => sum + math.max(0, s.value));
      return [
        [
          xHeader,
          valueHeader ?? l.chartValueHeader,
          shareHeader ?? l.chartShareHeader,
        ],
        for (final s in slices)
          [
            s.label,
            y(s.value),
            l.formatPercent(total == 0 ? 0 : math.max(0, s.value) / total),
          ],
      ];
    }
    final series = this.series!;
    final xs = {
      for (final s in series)
        for (final p in s.points) p.x,
    }.toList()..sort();
    final gap = _xGapOf(series);
    return [
      [xHeader, for (final s in series) s.label],
      for (final x in xs)
        [
          _xText(
            x,
            l,
            axis: xAxis,
            categories: categories,
            format: formatX,
            gap: gap,
          ),
          for (final s in series)
            switch (s.points.where((p) => p.x == x).firstOrNull?.y) {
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

/// A cell of a [RawHeatmap]: its [row] and [column].
///
/// {@category Data display}
@immutable
class RawHeatmapCell {
  /// The cell in [row] and [column].
  const RawHeatmapCell(this.row, this.column);

  /// Its row, from the top.
  final int row;

  /// Its column, from the reading start.
  final int column;

  @override
  bool operator ==(Object other) =>
      other is RawHeatmapCell && other.row == row && other.column == column;

  @override
  int get hashCode => Object.hash(row, column);

  @override
  String toString() => 'RawHeatmapCell($row, $column)';
}

/// A [RawHeatmap] as its builder draws it.
///
/// {@category Data display}
@immutable
class RawHeatmapDetails {
  /// The heatmap's details; the heatmap makes them.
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

  /// The heatmap's whole size.
  final Size size;

  /// Where the cells go: the size less [RawHeatmap.padding].
  final Rect grid;

  /// The values, a list per row; null, a cell with no value (drawn empty or
  /// not at all).
  final List<List<double?>> values;

  /// How many columns: the longest row's length.
  final int columns;

  /// The scale's least value: the coolest colour.
  final double min;

  /// The scale's greatest value: the hottest colour.
  final double max;

  /// The cell a pointer, a finger or the keyboard picked; null, none.
  final RawHeatmapCell? active;

  /// What picked [active]: a touch puts its readout clear of the finger;
  /// null, the keyboard or a screen reader.
  final PointerDeviceKind? activeBy;

  /// Its states: [WidgetState.focused] while its focus shows,
  /// [WidgetState.hovered].
  final Set<WidgetState> states;

  /// The reader's direction: the first column is at the right when it is
  /// [TextDirection.rtl].
  final TextDirection textDirection;

  /// How many rows.
  int get rows => values.length;

  /// The value of [cell]; null when it has none.
  double? valueAt(RawHeatmapCell cell) => cell.column < values[cell.row].length
      ? values[cell.row][cell.column]
      : null;

  /// Where [value] stands between [min] and [max], 0 to 1: the colour
  /// scale's place.
  double fractionOf(double value) =>
      max <= min ? 1 : ((value - min) / (max - min)).clamp(0.0, 1.0);

  /// Where [cell] stands: its column counted from the reading start.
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

  /// Where [active] stands: the readout's anchor.
  Rect? get activeRect {
    final a = active;
    return a == null ? null : cellRect(a);
  }
}

/// Draws a [RawHeatmap] from its details.
///
/// {@category Data display}
typedef RawHeatmapBuilder = Widget Function(
  BuildContext context,
  RawHeatmapDetails details,
);

/// A grid of values shown as colour: hours by weekdays, days by weeks (a
/// contribution calendar), a correlation matrix. [builder] paints every
/// cell from the details' [RawHeatmapDetails.cellRect] and
/// [RawHeatmapDetails.fractionOf], the labels and a legend; the heatmap
/// picks cells and says them.
///
/// Picking: a mouse shows the cell under it and leaving clears it; a tap
/// holds a cell until a tap elsewhere; a finger scrubs along a row. The
/// keyboard (a single tab stop): the arrows move a cell at a time (Left
/// and Right as drawn, mirrored right to left), passing over cells with no
/// value; Home and End the row's first and last cell, with Control (or
/// Command) the grid's; Escape lets go.
///
/// A screen reader hears [semanticLabel], then the data in a sentence ("168
/// points, lowest 0, highest 12"; [semanticSummary] overrides it), or the
/// picked cell ("Mon, 9 AM: 4"); increase and decrease step through the
/// cells row by row, each said, and "Show data table" ([onShowTable])
/// offers a [RawChartTable] of [seriesOf].
///
/// Colour is never the only way to tell values apart: a design system that
/// colours cells also shows the value in the readout and in the table.
/// The keyboard and the table follow WAI-ARIA's grid; the cells are Carbon's and
/// Fluent's heatmap charts'.
///
/// The heatmap fills the width it is given (300 when unbounded) and is as
/// tall as square cells make it, within the height it is given.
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
  /// A heatmap of [values], a list per row.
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

  /// The values, a list per row, each in column order; null, a cell with
  /// no value.
  final List<List<double?>> values;

  /// Each row's name, as a screen reader says it ("Mon").
  final List<String> rowLabels;

  /// Each column's name ("9 AM").
  final List<String> columnLabels;

  /// Draws the heatmap.
  final RawHeatmapBuilder builder;

  /// Its name, said first ("Commits by hour").
  final String semanticLabel;

  /// The colour scale's least value; null: the least value given.
  final double? min;

  /// The colour scale's greatest value; null: the greatest value given.
  final double? max;

  /// The room kept round the grid for the labels [builder] draws; start
  /// and end follow the reader's direction.
  final EdgeInsetsGeometry padding;

  /// How a value is written in the readout and what a screen reader hears,
  /// as [RawChart.valueFormat]; null: the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// A value's text, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// What a screen reader hears of the data; null: a sentence built from
  /// it.
  final String? semanticSummary;

  /// Called as the picked cell changes (null: none).
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Which touches and clicks pick a cell: a tap and a drag
  /// ([RawChartInteraction.tapAndDrag], the default), a drag alone, leaving
  /// a tap to what holds it ([RawChartInteraction.dragOnly]: a card that opens
  /// on a tap), or neither ([RawChartInteraction.hoverOnly]). A mouse's hover,
  /// the keyboard and a screen reader pick in each.
  final RawChartInteraction interaction;

  /// Shows the data as a table: offered to a screen reader as "Show data
  /// table", on the web by a button after the chart. Null: not offered.
  final VoidCallback? onShowTable;

  /// Its focus; null: its own. A node given is never disposed here.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// [values] as series for a [RawChartTable] (a column per series, named
  /// by [columnLabels]); the table's rows are the heatmap's, given as
  /// `xAxis: RawChartXAxis.band` with `categories:` the row labels.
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
      widget.onActiveCellChanged?.call(null);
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
      ? widget.values[c.row][c.column]
      : null;

  String _valueText(double v, RawWidgetsLocalizations l) =>
      widget.formatValue?.call(v) ??
      widget.valueFormat?.format(v, l) ??
      l.formatDecimal(v);

  String _label(List<String> labels, int i, RawWidgetsLocalizations l) =>
      i < labels.length ? labels[i] : l.formatDecimal(i + 1);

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
        if (v == null) continue;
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
      (n, row) => n + row.where((v) => v != null).length,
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
      values: widget.values,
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
      pick: (at, kind) => _setActive(_cellAt(at), kind),
      onKey: _onKey,
      onNext: next == null ? null : () => _setActive(next, null, say: true),
      onPrevious: previous == null
          ? null
          : () => _setActive(previous, null, say: true),
      nextValue: next == null ? null : _cellLabel(next, l),
      previousValue: previous == null ? null : _cellLabel(previous, l),
      onShowTable: widget.onShowTable,
      interaction: widget.interaction,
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
