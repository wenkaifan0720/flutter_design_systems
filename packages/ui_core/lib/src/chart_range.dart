part of 'chart.dart';

/// The part of its x axis that a chart shows, for a [RawChartRangeController].
///
/// ```dart
/// RawChartRange.time(DateTime(2026, 3), DateTime(2026, 4))
/// ```
///
/// {@category Data display}
@immutable
class RawChartRange {
  /// From the x value [start] to [end]. On a [RawChartXAxis.band] axis they are
  /// the first and the last category.
  const RawChartRange(double this.start, double this.end)
    : count = null,
      span = null,
      assert(start <= end, 'a range starts before it ends');

  /// From one time to another, on a [RawChartXAxis.time] axis.
  RawChartRange.time(DateTime start, DateTime end)
    : this(
        start.millisecondsSinceEpoch.toDouble(),
        end.millisecondsSinceEpoch.toDouble(),
      );

  /// The last [count] values. When new ones come, it goes along.
  const RawChartRange.last(int this.count)
    : start = null,
      end = null,
      span = null,
      assert(count > 0, 'at least one value');

  /// The last part of the x axis, [span] long. When new values come, it goes
  /// along.
  const RawChartRange.lastSpan(double this.span)
    : start = null,
      end = null,
      count = null,
      assert(span > 0, 'longer than nothing');

  /// The last [span] before the newest value, on a [RawChartXAxis.time] axis.
  RawChartRange.lastTime(Duration span)
    : this.lastSpan(span.inMilliseconds.toDouble());

  /// The first x value; null for one that is always the last part.
  final double? start;

  /// The last x value; null for one that is always the last part.
  final double? end;

  /// How many values, for [RawChartRange.last].
  final int? count;

  /// How long it is, for [RawChartRange.lastSpan].
  final double? span;

  @override
  bool operator ==(Object other) =>
      other is RawChartRange &&
      other.start == start &&
      other.end == end &&
      other.count == count &&
      other.span == span;

  @override
  int get hashCode => Object.hash(start, end, count, span);

  @override
  String toString() => switch (this) {
    RawChartRange(:final count?) => 'RawChartRange.last($count)',
    RawChartRange(:final span?) => 'RawChartRange.lastSpan($span)',
    _ => 'RawChartRange($start, $end)',
  };
}

/// Which part of the x axis is in view, for [RawChart.range]. Give the same
/// controller to several charts and they move together.
///
/// The [value] is null for everything. Set it from buttons of your own, such as
/// "Last 7 days". People change it with two fingers, by marking a stretch with the
/// mouse, with the keyboard or in a [RawChartOverview].
///
/// Dispose it when you no longer need it.
///
/// ```dart
/// final range = RawChartRangeController(const RawChartRange.last(7));
/// range.showAll();
/// ```
///
/// {@category Data display}
class RawChartRangeController extends ValueNotifier<RawChartRange?> {
  /// Shows [value] first; null is everything.
  RawChartRangeController([super.value]) {
    activeX.addListener(() {
      // A chart that goes away must leave the app's selection alone.
      if (!_fromChart) _activeIn = null;
    });
  }

  /// The x value of the selected point, or null for none. Where people point in
  /// one chart, the others with this controller mark the same place.
  ///
  /// Set it to select from elsewhere, such as from the row of a table. In a chart
  /// of bands it is the place of the band.
  final ValueNotifier<double?> activeX = ValueNotifier(null);

  // The chart that people point in.
  _Ranging? _activeIn;
  double? _chartX;
  bool get _fromChart => activeX.value == _chartX;

  final List<_Ranging> _charts = [];

  // Whether a hand is moving it. The charts follow it at once then, and glide
  // otherwise.
  final ValueNotifier<bool> _held = ValueNotifier(false);

  /// Shows half as much, round the selected point or the middle.
  void zoomIn() => _charts.firstOrNull?._zoomStep(2);

  /// Shows twice as much.
  void zoomOut() => _charts.firstOrNull?._zoomStep(1 / 2);

  /// Shows everything.
  void showAll() => value = null;

  bool _isDisposed = false;

  // A chart goes while a hand is on it. Not while the app builds.
  void _letGoLater() => scheduleMicrotask(() {
    if (!_isDisposed) _held.value = false;
  });

  void _activate(double? x, _Ranging chart) {
    if (x == null && _activeIn != chart) return;
    _activeIn = x == null ? null : chart;
    _chartX = x;
    activeX.value = x;
  }

  // The selected point of [chart] goes as the app builds.
  void _deactivateLater(_Ranging chart) => scheduleMicrotask(() {
    if (!_isDisposed) _activate(null, chart);
  });

  @override
  void dispose() {
    _isDisposed = true;
    _held.dispose();
    activeX.dispose();
    super.dispose();
  }
}

/// A part of the x axis, from edge to edge: half a band more at each side of the
/// first and the last of a band axis.
typedef _Edges = (double, double);

// What a chart asks of its points again and again. Kept until they change.
class _Points {
  _Points(this.series, {required this.axis, required this.bands});

  final List<RawChartSeries> series;
  final RawChartXAxis axis;
  final int bands;

  /// How far a band goes to each side of its value.
  double get half => axis == RawChartXAxis.band ? 0.5 : 0;

  /// The smallest step between two values.
  late final double gap = _xGapOf(series);

  /// Every x value once, in order.
  late final List<double> xs = _everyX();

  List<double> _everyX() {
    if (axis == RawChartXAxis.band) {
      return [for (var i = 0; i < bands; i++) i.toDouble()];
    }
    final all = [
      for (final s in series)
        for (final p in s.points)
          if (p.x.isFinite) p.x,
    ]..sort();
    return [
      for (final (i, x) in all.indexed)
        if (i == 0 || x != all[i - 1]) x,
    ];
  }

  _Edges get all => xs.isEmpty ? (0, 1) : (xs.first - half, xs.last + half);

  /// The narrowest part that people can choose: five values.
  double get _least =>
      axis == RawChartXAxis.band ? 5 : (gap.isFinite ? gap * 4 : 0);

  _Edges edgesOf(RawChartRange? range) {
    if (range == null || xs.isEmpty) return all;
    final (first, last) = all;
    return switch (range) {
      RawChartRange(:final count?) => (
        xs[math.max(0, xs.length - count)] - half,
        last,
      ),
      RawChartRange(:final span?) => (math.max(first, last - span), last),
      _ => (range.start! - half, range.end! + half),
    };
  }

  /// The range from edge to edge. One that [rests] at the newest value stays
  /// there when others come.
  RawChartRange? rangeOf(_Edges edges, {bool rests = false}) {
    final (from, to) = edges;
    final (first, last) = all;
    final near = (to - from) * 1e-6;
    if (from <= first + near && to >= last - near) return null;
    if (!rests || to < last - near) {
      return RawChartRange(from + half, to - half);
    }
    if (axis == RawChartXAxis.time) {
      return RawChartRange.lastSpan((to - from).roundToDouble());
    }
    final i = _firstAt(xs.length, (i) => xs[i] >= from + half - near);
    return xs[i] <= from + half + near
        ? RawChartRange.last(xs.length - i)
        : RawChartRange.lastSpan(to - from);
  }

  /// [edges] made [by] times closer. The value [at] stays in its place, or goes
  /// to a [share] of the way between the edges.
  _Edges zoomed(_Edges edges, double by, double at, {double? share}) {
    final (from, to) = edges;
    final width = math.max((to - from) / by, math.min(_least, to - from));
    share ??= (at - from) / (to - from);
    return _within((at - share * width, at + (1 - share) * width), edges);
  }

  _Edges moved(_Edges edges, double way) =>
      _within((edges.$1 + way, edges.$2 + way), edges);

  /// The edges round two values that someone marked, in any order.
  _Edges marked(double a, double b) {
    var from = math.min(a, b), to = math.max(a, b);
    if (axis == RawChartXAxis.band) {
      (from, to) = (from.round() - half, to.round() + half);
    }
    final short = math.max(0.0, _least - (to - from)) / 2;
    return _within((from - short, to + short), all);
  }

  /// Whether [edges] can go on to larger values, or to smaller ones.
  bool goes(_Edges edges, {required bool on}) {
    final near = (edges.$2 - edges.$1) * 1e-6;
    return on ? edges.$2 < all.$2 - near : edges.$1 > all.$1 + near;
  }

  // Not past the ends of the data, or no further past them than [was].
  _Edges _within(_Edges to, _Edges was) {
    final first = math.min(all.$1, was.$1), last = math.max(all.$2, was.$2);
    final width = to.$2 - to.$1;
    if (width >= last - first) return (first, last);
    final from = to.$1.clamp(first, last - width);
    return (from, from + width);
  }

  /// The x values from edge to edge, as the places of the first and the last.
  (int, int) between(_Edges edges) => (
    _firstAt(xs.length, (i) => xs[i] >= edges.$1),
    _firstAt(xs.length, (i) => xs[i] > edges.$2) - 1,
  );
}

// The first of [length] places that [is] true from there on.
int _firstAt(int length, bool Function(int i) holds) {
  var low = 0, high = length;
  while (low < high) {
    final middle = (low + high) >> 1;
    holds(middle) ? high = middle : low = middle + 1;
  }
  return low;
}

// The places of the first and the last of [points] from edge to edge. The last
// is before the first where there are none.
(int, int) _inView(List<RawChartPoint> points, _Edges edges) => (
  _firstAt(points.length, (i) => points[i].x >= edges.$1),
  _firstAt(points.length, (i) => points[i].x > edges.$2) - 1,
);

// What a chart with a range shows now: the part of the x axis, and the heights
// that fit it. Both glide.
class _Sight {
  _Sight(
    TickerProvider vsync,
    VoidCallback onChange, {
    required _Edges edges,
    required this.goalHeights,
  }) : goal = edges,
       _edges = edges,
       _heights = goalHeights,
       _along = AnimationController.unbounded(vsync: vsync, value: 1),
       _up = AnimationController.unbounded(vsync: vsync, value: 1),
       run = AnimationController.unbounded(vsync: vsync) {
    _along.addListener(onChange);
    _up.addListener(onChange);
  }

  final AnimationController _along;
  final AnimationController _up;

  /// Runs on after a flick, in pixels.
  final AnimationController run;

  // Where they set off, and where they go.
  _Edges _edges;
  _Edges goal;
  (double, double) _heights;
  (double, double) goalHeights;

  _Edges get edges => _Domain._between(_edges, goal, _along.value);

  (double, double) get heights =>
      _Domain._between(_heights, goalHeights, _up.value);

  /// Goes to [to] on [spring], or at once.
  void look(_Edges to, SpringDescription? spring) {
    if (spring != null && to == goal) return;
    _edges = spring == null ? to : edges;
    goal = to;
    _start(_along, spring);
  }

  /// Makes room for the heights [to] on [spring], or at once.
  void fit((double, double) to, SpringDescription? spring) {
    if (to == goalHeights) return;
    _heights = spring == null ? to : heights;
    goalHeights = to;
    _start(_up, spring);
  }

  void _start(AnimationController motion, SpringDescription? spring) {
    motion.value = spring == null ? 1 : 0;
    if (spring != null) unawaited(motion.springTo(1, spring, velocity: 0));
  }

  void dispose() {
    _along.dispose();
    _up.dispose();
    run.dispose();
  }
}

enum _Hand { reads, moves, marks }

// The hands of a chart with a range: what moves it and zooms it.
mixin _Ranging
    on State<RawChart>, TickerProviderStateMixin<RawChart>, _Picking<RawChart> {
  _Points get _points;
  _Domain get _domain;
  RawChartDetails? get _details;
  RawChartPointRef? get _active;
  set _summaryNow((RawWidgetsLocalizations, String)? value);
  String _xLabel(double x, RawWidgetsLocalizations l);

  // What is in view now; null for a chart without a range.
  _Sight? _sight;

  // Where the pointer last was.
  Offset _pointed = Offset.zero;
  bool _picksAgain = false;

  _Hand? _hand;
  bool _holds = false;
  // Where a mouse marks from and to, along the axis.
  (double, double)? _mark;
  // Two fingers: the place between them, and how far a trackpad's are apart.
  double _between = 0;
  double _pinched = 1;
  // A click that a second may follow, and a wheel that may go on.
  Timer? _click;
  Timer? _wheelRests;
  late final WheelDrag _wheel = WheelDrag(
    canStart: _goes,
    onStart: _take,
    onUpdate: _moveBy,
    onEnd: _letRun,
  );

  // What the controller shows, from edge to edge; the chart may still be on its
  // way there.
  _Edges get _goal => _points.edgesOf(widget.range?.value);

  bool get _isZoomed =>
      widget.range != null &&
      (_points.goes(_goal, on: true) || _points.goes(_goal, on: false));

  bool _isInSight(RawChartPointRef? ref) {
    final sight = _sight;
    if (sight == null || ref == null) return true;
    final x = widget.series[ref.series].points[ref.index].x;
    final (from, to) = sight.edges;
    final near = (to - from) * 1e-6;
    return x >= from - near && x <= to + near;
  }

  // The point to draw as selected: this chart's own, or the one where people
  // point in another chart with the same controller.
  RawChartPointRef? get _activeShown {
    if (_active case final own?) return _isInSight(own) ? own : null;
    final x = widget.range?.activeX.value;
    if (x == null) return null;
    final gap = _points.gap;
    final reach = gap.isFinite ? gap / 2 : 0;
    for (final (i, s) in widget.series.indexed) {
      final (first, last) = _inView(s.points, (x - reach, x + reach));
      int? nearest;
      for (var j = first; j <= last; j++) {
        if (s.points[j].y == null) continue;
        if (nearest == null ||
            (s.points[j].x - x).abs() < (s.points[nearest].x - x).abs()) {
          nearest = j;
        }
      }
      if (nearest == null) continue;
      final ref = RawChartPointRef(i, nearest);
      return _isInSight(ref) ? ref : null;
    }
    return null;
  }

  void _activeXMoved() {
    final range = widget.range!;
    if (range._activeIn == this) return;
    // A mouse in another chart leaves the keyboard's point in place.
    if (_active != null && (_activeBy != null || !range._fromChart)) {
      clearPick();
    } else {
      setState(() {});
    }
  }

  void _listen() {
    final range = widget.range;
    if (range == null) return;
    range.activeX.addListener(_activeXMoved);
    range._charts.add(this);
    range.addListener(_look);
    range._held.addListener(_fit);
    final edges = _goal;
    final sight = _sight = _Sight(
      this,
      () {
        setState(() {});
        _pickAgain();
      },
      edges: edges,
      goalHeights: _heights(edges) ?? (_domain.yMin, _domain.yMax),
    );
    var ran = 0.0;
    sight.run
      ..addListener(() {
        final way = sight.run.value - ran;
        ran = sight.run.value;
        if (way == 0 || !_holds) return;
        _shift(way);
        if (_goes(way)) return;
        sight.run.stop();
        _letGo();
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _letGo();
        if (status == AnimationStatus.forward) ran = 0;
      });
  }

  void _unlisten(RawChartRangeController? range) {
    _click?.cancel();
    _wheelRests?.cancel();
    if (range == null) return;
    _wheel.dispose();
    range.activeX.removeListener(_activeXMoved);
    if (range._activeIn == this) range._deactivateLater(this);
    range._charts.remove(this);
    range.removeListener(_look);
    range._held.removeListener(_fit);
    if (_holds) {
      _holds = false;
      range._letGoLater();
    }
    _sight?.dispose();
    _sight = null;
  }

  SpringDescription? get _spring => rawReduceMotionOf(context)
      ? null
      : RawMotionPolicy.of(context).springOf(widget._token);

  // Goes where the controller is: at once under a hand, and gliding otherwise.
  void _look({bool glides = true}) {
    final atOnce = !glides || widget.range!._held.value;
    _sight!.look(_goal, atOnce ? null : _spring);
    _fit();
  }

  // Makes the heights fit what is in view. Under a hand they only grow, so that
  // the plot doesn't pump while it slides.
  void _fit() {
    final sight = _sight!;
    final held = widget.range!._held.value;
    if (!held) _summaryNow = null;
    final heights = _heights(_goal);
    if (heights == null) return;
    if (!held) return sight.fit(heights, _spring);
    final (low, high) = sight.goalHeights;
    final y = _RawChartState._niceY(
      widget,
      math.min(low, heights.$1),
      math.max(high, heights.$2),
    );
    sight.fit((y.min, y.max), rawReduceMotionOf(context) ? null : _growth);
  }

  static final _growth = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 120),
  );

  // The heights that fit what is in view; null where there is nothing.
  (double, double)? _heights(_Edges edges) {
    var low = double.infinity, high = double.negativeInfinity;
    void see(double? y) {
      if (y == null) return;
      low = math.min(low, y);
      high = math.max(high, y);
    }

    for (final s in widget.series) {
      final points = s.points;
      final (first, last) = _inView(points, edges);
      for (var i = first; i <= last; i++) {
        see(points[i].y);
      }
      if (widget.xAxis == RawChartXAxis.band) continue;
      // A line also comes in at the edges.
      for (final (edge, i) in [(edges.$1, first), (edges.$2, last + 1)]) {
        if (i < 1 || i >= points.length) continue;
        final a = points[i - 1], b = points[i];
        if (a.y == null || b.y == null || a.x == b.x) continue;
        see(lerpDouble(a.y, b.y, (edge - a.x) / (b.x - a.x)));
      }
    }
    if (low > high) return null;
    final y = _RawChartState._niceY(widget, low, high);
    return (y.min, y.max);
  }

  // What is under a mouse that rests changes as the chart moves.
  void _pickAgain() {
    if (_picksAgain || _activeBy != PointerDeviceKind.mouse) return;
    _picksAgain = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _picksAgain = false;
      if (mounted && _activeBy == PointerDeviceKind.mouse) {
        pickAt(_pointed, PointerDeviceKind.mouse);
      }
    });
  }

  // ---- Along the axis.

  double _place(Offset at) =>
      widget.direction == Axis.horizontal ? at.dx : at.dy;

  // Where the axis starts and ends, in the chart.
  (double, double) get _ends {
    final plot = _details?.plotArea ?? Rect.zero;
    if (widget.direction == Axis.vertical) return (plot.top, plot.bottom);
    return Directionality.of(context) == TextDirection.rtl
        ? (plot.right, plot.left)
        : (plot.left, plot.right);
  }

  double _valueAt(double position) {
    final (start, end) = _ends;
    final (from, to) = _goal;
    if (start == end) return from;
    return from + (position - start) / (end - start) * (to - from);
  }

  // How far a hand that goes [pixels] moves the axis, in x values.
  double _wayOf(double pixels) => _valueAt(0) - _valueAt(pixels);

  bool _goes(double pixels) => _points.goes(_goal, on: _wayOf(pixels) > 0);

  void _shift(double pixels) => widget.range!.value = _points.rangeOf(
    _points.moved(_goal, _wayOf(pixels)),
  );

  // ---- A hand on the chart.

  // Takes the chart where it is now.
  void _hold() {
    final sight = _sight!;
    sight.run.stop();
    if (_holds) return;
    _holds = true;
    final range = widget.range!;
    range._held.value = true;
    range.value = _points.rangeOf(sight.edges);
  }

  void _letGo() {
    if (!_holds) return;
    _holds = false;
    final range = widget.range!;
    range.value = _points.rangeOf(_goal, rests: true);
    range._held.value = false;
    _sayRange();
  }

  void _take() {
    _hold();
    if (_activeBy != PointerDeviceKind.mouse) clearPick();
  }

  void _moveBy(double pixels) {
    _hold();
    _shift(pixels);
  }

  // Runs on at [speed], in pixels a second.
  void _letRun(double speed) {
    if (speed.abs() < 50 || rawReduceMotionOf(context)) return _letGo();
    _hold();
    _sight!.run.animateWith(
      FrictionSimulation(
        0.135,
        0,
        speed,
        tolerance: const Tolerance(velocity: 10),
      ),
    );
  }

  // What was at [from], or is at [position], goes to [position].
  void _zoomAt(double by, double position, {double? from}) {
    _take();
    final (start, end) = _ends;
    if (start == end) return;
    widget.range!.value = _points.rangeOf(
      _points.zoomed(
        _goal,
        by,
        _valueAt(from ?? position),
        share: (position - start) / (end - start),
      ),
    );
  }

  // One step of a key, a button or a screen reader, round the selected point.
  void _zoomStep(double by) {
    final (from, to) = _goal;
    final a = _active;
    final x = a == null ? null : widget.series[a.series].points[a.index].x;
    final at = x != null && x >= from && x <= to ? x : (from + to) / 2;
    _goTo(_points.zoomed(_goal, by, at));
  }

  void _goTo(_Edges edges) {
    widget.range!.value = _points.rangeOf(edges, rests: true);
    _sayRange();
  }

  // Keeps the point at [x], which the keyboard goes to, in view.
  void _follow(double x) {
    if (!_isZoomed) return;
    final (from, to) = _goal;
    final margin = (to - from) / 10;
    final way = x < from + _points.half
        ? x - margin - from
        : x > to - _points.half
        ? x + margin - to
        : 0.0;
    if (way == 0) return;
    widget.range!.value = _points.rangeOf(
      _points.moved(_goal, way),
      rests: true,
    );
  }

  // ---- Fingers, mouse and wheel.

  Widget _hands(Widget child) {
    final interaction = widget.interaction;
    final taps =
        interaction == RawChartInteraction.tapAndDrag ||
        interaction == RawChartInteraction.tapOnly;
    return RawDragEscape<RawChartRange?>(
      value: widget.range!.value,
      onEscape: _undo,
      child: Listener(
        onPointerSignal: _signal,
        onPointerPanZoomStart: (_) => _pinched = 1,
        onPointerPanZoomUpdate: (event) {
          if (event.scale == _pinched) return;
          _zoomAt(event.scale / _pinched, _place(event.localPosition));
          _pinched = event.scale;
        },
        onPointerPanZoomEnd: (_) {
          if (_pinched != 1) _letGo();
        },
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {
            if (taps)
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    () => TapGestureRecognizer(debugOwner: this),
                    (tap) => tap.onTapUp = _tapped,
                  ),
            if (interaction != RawChartInteraction.hoverOnly) ...{
              PinchRecognizer:
                  GestureRecognizerFactoryWithHandlers<PinchRecognizer>(
                    () => PinchRecognizer(debugOwner: this),
                    (pinch) => pinch
                      ..onStart = ((between) {
                        _between = _placeOn(between);
                        _take();
                      })
                      ..onUpdate = _pinch
                      ..onEnd = _letGo,
                  ),
              AlongPanRecognizer:
                  GestureRecognizerFactoryWithHandlers<AlongPanRecognizer>(
                    () => AlongPanRecognizer(debugOwner: this),
                    (drag) => drag
                      ..axis = widget.direction
                      ..canStart = _canDrag
                      ..onStart = ((details) =>
                          _dragStart(details.kind, drag.from))
                      ..onUpdate = _dragUpdate
                      ..onEnd = ((details) =>
                          _dragEnd(_place(details.velocity.pixelsPerSecond)))
                      ..onCancel = (() => _dragEnd(0)),
                  ),
            },
            if (_drags && _isZoomed)
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(
                      debugOwner: this,
                      duration: const Duration(milliseconds: 300),
                      supportedDevices: const {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.stylus,
                      },
                    ),
                    (hold) => hold
                      ..onLongPressStart = ((details) => _startReading(
                        details.localPosition,
                        PointerDeviceKind.touch,
                      ))
                      ..onLongPressMoveUpdate = ((details) =>
                          _goOnReading(details.localPosition))
                      ..onLongPressEnd = ((_) => _endReading()),
                  ),
          },
          child: child,
        ),
      ),
    );
  }

  bool get _drags =>
      widget.interaction == RawChartInteraction.tapAndDrag ||
      widget.interaction == RawChartInteraction.dragOnly;

  // Everything in view, a finger reads. Zoomed in it moves the chart, as long as
  // that goes this way; a mouse marks a part.
  bool _canDrag(double way, PointerDeviceKind kind) => switch (kind) {
    PointerDeviceKind.mouse => true,
    // Two fingers up and down scroll the page.
    PointerDeviceKind.trackpad =>
      widget.direction == Axis.horizontal && _goes(way),
    _ => _drags && (!_isZoomed || _goes(way)),
  };

  void _dragStart(PointerDeviceKind? by, Offset at) {
    final kind = by ?? PointerDeviceKind.touch;
    if (kind == PointerDeviceKind.mouse && !(_isZoomed && _isOnLabels(at))) {
      _hand = _Hand.marks;
      setState(() => _mark = (_place(at), _place(at)));
    } else if (_isZoomed) {
      setState(() => _hand = _Hand.moves);
      _take();
    } else {
      _hand = _Hand.reads;
      _startReading(at, kind);
    }
  }

  void _dragUpdate(DragUpdateDetails details) {
    final at = details.localPosition;
    switch (_hand) {
      case _Hand.moves:
        _moveBy(_place(details.delta));
      case _Hand.reads:
        _goOnReading(at);
      case _Hand.marks:
        setState(() => _mark = (_mark!.$1, _place(at)));
        pickAt(at, PointerDeviceKind.mouse);
      case null:
    }
  }

  void _dragEnd(double speed) {
    final hand = _hand, mark = _mark;
    if (hand == null) return;
    setState(() => _hand = _mark = null);
    switch (hand) {
      case _Hand.moves:
        _letRun(speed);
      case _Hand.reads:
        _endReading();
      case _Hand.marks:
        final (a, b) = mark!;
        // A click that slipped marks nothing.
        if ((a - b).abs() < 8) return;
        _goTo(_points.marked(_valueAt(_onAxis(a)), _valueAt(_onAxis(b))));
    }
  }

  // Escape takes back what a hand has done since it came down.
  void _undo(RawChartRange? before) {
    final hand = _hand;
    setState(() => _hand = _mark = null);
    if (hand != _Hand.moves) return;
    widget.range!.value = before;
    _letGo();
  }

  double _onAxis(double position) {
    final (start, end) = _ends;
    return position.clamp(math.min(start, end), math.max(start, end));
  }

  // The marked part in the plot; null for none.
  Rect? _markIn(Rect plot) {
    final mark = _mark;
    if (mark == null) return null;
    final (a, b) = (_onAxis(mark.$1), _onAxis(mark.$2));
    return widget.direction == Axis.horizontal
        ? Rect.fromLTRB(math.min(a, b), plot.top, math.max(a, b), plot.bottom)
        : Rect.fromLTRB(plot.left, math.min(a, b), plot.right, math.max(a, b));
  }

  // On the labels along the axis, where a mouse moves the chart.
  bool _isOnLabels(Offset at) =>
      _details != null && _labelsOf(_details!).contains(at);

  Rect _labelsOf(RawChartDetails details) {
    final plot = details.plotArea, size = details.size;
    if (details.direction == Axis.horizontal) {
      return Rect.fromLTRB(plot.left, plot.bottom, plot.right, size.height);
    }
    return details.textDirection == TextDirection.rtl
        ? Rect.fromLTRB(plot.right, plot.top, size.width, plot.bottom)
        : Rect.fromLTRB(0, plot.top, plot.left, plot.bottom);
  }

  // [drawn], where the pointer is a hand over the labels.
  Widget _withGrip(RawChartDetails details, Widget drawn) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      drawn,
      if (_isZoomed)
        Positioned.fromRect(
          rect: _hand == _Hand.moves
              ? Offset.zero & details.size
              : _labelsOf(details),
          child: MouseRegion(
            opaque: false,
            hitTestBehavior: HitTestBehavior.translucent,
            cursor: _hand == _Hand.moves
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
          ),
        ),
    ],
  );

  void _pinch(double by, Offset between) {
    final at = _placeOn(between);
    _zoomAt(by, at, from: _between);
    _between = at;
  }

  double _placeOn(Offset global) =>
      _place((context.findRenderObject()! as RenderBox).globalToLocal(global));

  void _tapped(TapUpDetails details) {
    if (details.kind != PointerDeviceKind.mouse) return _readTap(details);
    if (!(_click?.isActive ?? false)) {
      _click = Timer(kDoubleTapTimeout, () {});
      return;
    }
    _click!.cancel();
    _showAll();
  }

  void _showAll() {
    if (!_isZoomed) return;
    widget.range!.showAll();
    _sayRange();
  }

  void _signal(PointerSignalEvent event) {
    final keys = HardwareKeyboard.instance;
    final by = switch (event) {
      PointerScaleEvent(:final scale) => scale,
      PointerScrollEvent(:final scrollDelta)
          when keys.isControlPressed || keys.isMetaPressed =>
        math.exp(-scrollDelta.dy / 400),
      _ => null,
    };
    if (by == null) {
      if (widget.direction == Axis.horizontal) _wheel.handle(event);
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      _zoomAt(by, _place(event.localPosition));
      _wheelRests?.cancel();
      _wheelRests = Timer(const Duration(milliseconds: 200), _letGo);
    });
  }

  // ---- Keys and words.

  bool _rangeKey(LogicalKeyboardKey key) {
    if (widget.range == null) return false;
    final vertical = widget.direction == Axis.vertical;
    final (on, back) = vertical
        ? (LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp)
        : Directionality.of(context) == TextDirection.rtl
        ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
        : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);
    if (key == LogicalKeyboardKey.add ||
        key == LogicalKeyboardKey.equal ||
        key == LogicalKeyboardKey.numpadAdd) {
      _zoomStep(2);
    } else if (key == LogicalKeyboardKey.minus ||
        key == LogicalKeyboardKey.numpadSubtract) {
      _zoomStep(1 / 2);
    } else if (key == LogicalKeyboardKey.digit0 ||
        key == LogicalKeyboardKey.numpad0) {
      _showAll();
    } else if ((key == on || key == back) &&
        HardwareKeyboard.instance.isShiftPressed) {
      final (from, to) = _goal;
      _goTo(_points.moved(_goal, (to - from) / (key == on ? 4 : -4)));
    } else {
      return false;
    }
    return true;
  }

  Map<CustomSemanticsAction, VoidCallback> _zoomActions(
    RawWidgetsLocalizations l,
  ) => {
    if (widget.range != null && _points.zoomed(_goal, 2, _goal.$1) != _goal)
      CustomSemanticsAction(label: l.zoomInTooltip): () => _zoomStep(2),
    if (_isZoomed) ...{
      CustomSemanticsAction(label: l.zoomOutTooltip): () => _zoomStep(1 / 2),
      CustomSemanticsAction(label: l.tableMenuShowAllLabel): _showAll,
    },
  };

  void _sayRange() {
    final words = _rangeWords(RawWidgetsLocalizations.of(context));
    if (words.isNotEmpty) rawAnnounce(context, words);
  }

  // From the first to the last value in view.
  String _rangeWords(RawWidgetsLocalizations l) {
    final (first, last) = _points.between(_goal);
    if (last < first) return '';
    final xs = _points.xs;
    final from = _xLabel(xs[first], l);
    return last == first ? from : l.chartRangeLabel(from, _xLabel(xs[last], l));
  }

  // The bands, as far apart as what is in view needs, before and after the plot
  // too.
  RawBandScale _bandsInView(_Domain domain, double start, double end) {
    final step = (end - start) / (domain.xMax - domain.xMin);
    final first = start - (domain.xMin + _points.half) * step;
    return RawBandScale(
      count: _points.bands,
      start: first,
      end: first + step * _points.bands,
      labels: widget.categories,
    );
  }

  List<RawScaleTick> _bandTicks(
    RawBandScale scale,
    _Domain domain,
    RawWidgetsLocalizations l,
  ) {
    final (first, last) = _points.between((domain.xMin, domain.xMax));
    return _LazyTicks(last - first + 1, (i) {
      final value = (first + i).toDouble();
      return RawScaleTick(
        value: value,
        position: scale.map(value),
        label: _xLabel(value, l),
      );
    });
  }
}

// Writes a tick when it is read: a design shows few of a thousand bars' names.
class _LazyTicks extends ListBase<RawScaleTick> {
  _LazyTicks(this._length, this._tickAt);

  final int _length;
  final RawScaleTick Function(int index) _tickAt;

  @override
  int get length => _length;

  @override
  set length(int value) => throw UnsupportedError('the ticks are read only');

  @override
  RawScaleTick operator [](int index) =>
      _tickAt(RangeError.checkValidIndex(index, this, null, _length));

  @override
  void operator []=(int index, RawScaleTick value) =>
      throw UnsupportedError('the ticks are read only');
}
