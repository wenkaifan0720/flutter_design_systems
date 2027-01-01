part of 'chart.dart';

/// A part of a [RawChartOverview] that people take hold of.
///
/// {@category Data display}
enum RawChartOverviewPart {
  /// The start of the window.
  start,

  /// The window, which moves as a whole.
  window,

  /// The end of the window.
  end,
}

/// What the builder of a [RawChartOverview] gets to draw it.
///
/// {@category Data display}
@immutable
class RawChartOverviewDetails {
  /// Made by the overview.
  const RawChartOverviewDetails({required this.chart, required this.window});

  /// The chart of everything, as in [RawChart.builder]. It stays the same object
  /// while only the window moves, so a design can keep its lines.
  final RawChartDetails chart;

  /// What the other charts show, across the whole [RawChartDetails.plotArea].
  final Rect window;
}

/// Builds a [RawChartOverview].
///
/// {@category Data display}
typedef RawChartOverviewBuilder = Widget Function(
  BuildContext context,
  RawChartOverviewDetails details,
);

/// Builds a [RawChartOverviewPart].
///
/// {@category Data display}
typedef RawChartOverviewPartBuilder = Widget Function(
  BuildContext context,
  RawChartOverviewPart part,
  Set<WidgetState> states,
);

/// A small chart of everything, to put below a [RawChart] with the same
/// [range]. A window shows which part the charts show.
///
/// People drag the window or one of its two handles, or press beside it to bring
/// it there. The keyboard and a screen reader reach the start, the window and
/// the end. It fills the space it gets, and a height of about 40 is enough.
///
/// ```dart
/// RawChartOverview(
///   range: range,
///   series: series,
///   semanticLabel: 'Visits, overview',
///   builder: (context, overview) => CustomPaint(size: overview.chart.size),
///   partBuilder: (context, part, states) => const SizedBox.expand(),
/// )
/// ```
///
/// {@category Data display}
class RawChartOverview extends StatefulWidget {
  /// An overview of [series].
  const RawChartOverview({
    super.key,
    required this.range,
    required this.series,
    required this.builder,
    required this.partBuilder,
    required this.semanticLabel,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.padding = EdgeInsets.zero,
    this.yIncludesZero = true,
    this.handleWidth = 24,
    this.formatX,
    this.motion,
  }) : assert(handleWidth > 0);

  /// Which part the charts show.
  final RawChartRangeController range;

  /// The data. The points of each series are in order of their x values.
  final List<RawChartSeries> series;

  /// Draws the chart, and what is over it outside the window.
  final RawChartOverviewBuilder builder;

  /// Draws the handles and the window, each as large as it is. The states are
  /// hovered, focused (by the keyboard) and pressed.
  final RawChartOverviewPartBuilder partBuilder;

  /// The name for a screen reader, such as "Visits, overview".
  final String semanticLabel;

  /// What the x values are.
  final RawChartXAxis xAxis;

  /// The names of the categories, for [RawChartXAxis.band]; null uses numbers.
  final List<String>? categories;

  /// The space round the chart, such as for half a handle at each side.
  final EdgeInsetsGeometry padding;

  /// Whether the y axis always includes 0, as it should for bars and areas.
  final bool yIncludesZero;

  /// The width of a handle, over its edge of the window. A mouse takes it
  /// there, and a finger within 22 of the edge.
  final double handleWidth;

  /// Writes the x values; null writes numbers, dates or the [categories].
  final RawChartFormat? formatX;

  /// How the window goes to another part. Null is the motion of a [RawChart].
  final RawMotion? motion;

  @override
  State<RawChartOverview> createState() => _RawChartOverviewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawChartRangeController>('range', range))
      ..add(IntProperty('series', series.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<RawChartOverviewBuilder>.has('builder', builder))
      ..add(
        ObjectFlagProperty<RawChartOverviewPartBuilder>.has(
          'partBuilder',
          partBuilder,
        ),
      )
      ..add(EnumProperty<RawChartXAxis>('xAxis', xAxis))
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
      ..add(DoubleProperty('handleWidth', handleWidth, defaultValue: 24))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatX', formatX))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      );
  }
}

class _RawChartOverviewState extends State<RawChartOverview>
    with TickerProviderStateMixin {
  late _Points _points = _pointsOf(widget);
  // Rings as the window moves, which the chart below it has no part in.
  final _Bell _moved = _Bell();
  late final _Sight _sight = _Sight(
    this,
    _moved.ring,
    edges: _points.edgesOf(widget.range.value),
    goalHeights: const (0, 1),
  );
  RawChartDetails? _details;
  Widget? _chart;
  RawChartOverviewPart? _dragged;

  static _Points _pointsOf(RawChartOverview w) => _Points(
    w.series,
    axis: w.xAxis,
    bands:
        w.categories?.length ??
        w.series.fold(0, (n, s) => math.max(n, s.points.length)),
  );

  @override
  void initState() {
    super.initState();
    widget.range.addListener(_look);
  }

  @override
  void didUpdateWidget(RawChartOverview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _points = _pointsOf(widget);
    _chart = null;
    if (oldWidget.range != widget.range) {
      oldWidget.range.removeListener(_look);
      widget.range.addListener(_look);
    }
    _look();
  }

  @override
  void dispose() {
    final range = widget.range;
    range.removeListener(_look);
    if (_dragged != null) range._letGoLater();
    _sight.dispose();
    _moved.dispose();
    super.dispose();
  }

  _Edges get _goal => _points.edgesOf(widget.range.value);

  void _look() {
    final atOnce = widget.range._held.value || rawReduceMotionOf(context);
    _sight.look(
      _goal,
      atOnce
          ? null
          : RawMotionPolicy.of(context).springOf(
              widget.motion ??
                  const RawMotion.spring(dampingRatio: 1, stiffness: 400),
            ),
    );
  }

  // ---- Places.

  // Where everything starts and ends, in pixels.
  (double, double) get _ends {
    final plot = _details?.plotArea ?? Rect.zero;
    return Directionality.of(context) == TextDirection.rtl
        ? (plot.right, plot.left)
        : (plot.left, plot.right);
  }

  double _placeOf(double edge) {
    final (start, end) = _ends;
    final (first, last) = _points.all;
    if (first == last) return start;
    return start + (edge - first) / (last - first) * (end - start);
  }

  double _valueAt(double position) {
    final (start, end) = _ends;
    final (first, last) = _points.all;
    if (start == end) return first;
    return first + (position - start) / (end - start) * (last - first);
  }

  // What is at [position]; null beside the window.
  RawChartOverviewPart? _partAt(double position, PointerDeviceKind? kind) {
    final (from, to) = _sight.edges;
    final a = _placeOf(from), b = _placeOf(to);
    final reach = kind == PointerDeviceKind.mouse ? widget.handleWidth / 2 : 22;
    // Inside a narrow window most is left for the window itself.
    final inside = math.min(reach, (b - a).abs() / 4);
    bool takes(double edge, double other) {
      final way = (position - edge) * (edge <= other ? 1 : -1);
      return way > -reach && way <= inside;
    }

    if (takes(a, b)) return RawChartOverviewPart.start;
    if (takes(b, a)) return RawChartOverviewPart.end;
    return position >= math.min(a, b) && position <= math.max(a, b)
        ? RawChartOverviewPart.window
        : null;
  }

  // ---- A hand on it.

  void _set(_Edges edges, {bool rests = true}) =>
      widget.range.value = _points.rangeOf(edges, rests: rests);

  void _dragStart(PointerDeviceKind? kind, Offset at) {
    final part = _partAt(at.dx, kind);
    final range = widget.range;
    setState(() => _dragged = part ?? RawChartOverviewPart.window);
    range._held.value = true;
    _set(_sight.edges, rests: false);
    // Beside the window it comes to the pointer.
    if (part == null) _bring(at.dx, rests: false);
  }

  void _bring(double position, {bool rests = true}) {
    final (from, to) = _goal;
    _set(
      _points.moved(_goal, _valueAt(position) - (from + to) / 2),
      rests: rests,
    );
  }

  double _last = 0;

  void _dragTo(double position) {
    final part = _dragged;
    if (part == null) return;
    final way = _valueAt(position) - _valueAt(_last);
    final (from, to) = _goal;
    switch (part) {
      case RawChartOverviewPart.window:
        _set(_points.moved(_goal, way), rests: false);
      case RawChartOverviewPart.start:
        _set((_start(_valueAt(position)), to), rests: false);
      case RawChartOverviewPart.end:
        _set((from, _end(_valueAt(position))), rests: false);
    }
    _last = position;
  }

  void _letGo() {
    if (_dragged == null) return;
    setState(() => _dragged = null);
    _set(_goal);
    widget.range._held.value = false;
    _say();
  }

  // The start and the end, as near to each other as they may be.
  double _start(double value) {
    final (from, to) = _goal;
    return value.clamp(
      math.min(_points.all.$1, from),
      to - math.min(_points._least, to - from),
    );
  }

  double _end(double value) {
    final (from, to) = _goal;
    return value.clamp(
      from + math.min(_points._least, to - from),
      math.max(_points.all.$2, to),
    );
  }

  // ---- Words.

  String _xLabel(double x) => _xText(
    x,
    RawWidgetsLocalizations.of(context),
    axis: widget.xAxis,
    categories: widget.categories,
    format: widget.formatX,
    gap: _points.gap,
  );

  String _words(_Edges edges) {
    final (first, last) = _points.between(edges);
    if (last < first) return '';
    final xs = _points.xs;
    return RawWidgetsLocalizations.of(context)
        .chartRangeLabel(_xLabel(xs[first]), _xLabel(xs[last]));
  }

  void _say() => rawAnnounce(context, _words(_goal));

  // ---- The three parts.

  Widget _part(RawChartOverviewPart part, Rect window) {
    final l = RawWidgetsLocalizations.of(context);
    final (from, to) = _goal;
    final (first, last) = _points.all;
    final step = widget.xAxis == RawChartXAxis.band || !_points.gap.isFinite
        ? 1.0
        : _points.gap;
    final isWindow = part == RawChartOverviewPart.window;
    final isStart = part == RawChartOverviewPart.start;
    final value = isWindow || isStart ? from : to;
    // An app may show a part that lies past the data.
    final min = math.min(isWindow || isStart ? first : _end(first), value);
    final max = math.max(
      isWindow
          ? last - (to - from)
          : isStart
          ? _start(last)
          : last,
      value,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final edge = isStart != rtl ? window.left : window.right;
    return Positioned.fromRect(
      key: ValueKey(part),
      rect: isWindow
          ? window
          : Rect.fromLTRB(
              edge - widget.handleWidth / 2,
              window.top,
              edge + widget.handleWidth / 2,
              window.bottom,
            ),
      child: RawValueHandle(
        value: value,
        min: min,
        max: max,
        step: step,
        pageStep: isWindow ? to - from : null,
        dragging: _dragged == part,
        mouseCursor: !isWindow
            ? SystemMouseCursors.resizeLeftRight
            : _dragged == part
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab,
        minimumSize: Size.zero,
        semanticLabel: switch (part) {
          RawChartOverviewPart.start => l.dragStartLabel,
          RawChartOverviewPart.window => widget.semanticLabel,
          RawChartOverviewPart.end => l.dragEndLabel,
        },
        semanticFormatterCallback: (value) {
          final half = _points.half;
          return switch (part) {
            RawChartOverviewPart.start => _xLabel(value + half),
            RawChartOverviewPart.window => _words((value, value + to - from)),
            RawChartOverviewPart.end => _xLabel(value - half),
          };
        },
        onChanged: (value) => _set(switch (part) {
          RawChartOverviewPart.start => (value, to),
          RawChartOverviewPart.window => (value, value + to - from),
          RawChartOverviewPart.end => (from, value),
        }),
        builder: (context, states) => widget.partBuilder(context, part, states),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chart = _chart ??= ExcludeSemantics(
      child: ExcludeFocus(
        child: IgnorePointer(
          child: RawChart(
            series: widget.series,
            semanticLabel: '',
            xAxis: widget.xAxis,
            categories: widget.categories,
            padding: widget.padding,
            yIncludesZero: widget.yIncludesZero,
            interaction: RawChartInteraction.hoverOnly,
            motion: widget.motion,
            builder: (context, details) {
              _details = details;
              return ListenableBuilder(
                listenable: _moved,
                builder: (context, _) => widget.builder(
                  context,
                  RawChartOverviewDetails(chart: details, window: _window),
                ),
              );
            },
          ),
        ),
      ),
    );
    return RawDragEscape<RawChartRange?>(
      value: widget.range.value,
      onEscape: (before) => widget.range.value = before,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                () => TapGestureRecognizer(debugOwner: this),
                (tap) => tap.onTapUp = (details) {
                  final at = details.localPosition.dx;
                  if (_partAt(at, details.kind) == null) _bring(at);
                },
              ),
          AlongPanRecognizer:
              GestureRecognizerFactoryWithHandlers<AlongPanRecognizer>(
                () => AlongPanRecognizer(
                  debugOwner: this,
                  supportedDevices: controlDragDevices,
                ),
                (drag) => drag
                  ..onStart = ((details) {
                    _last = drag.from.dx;
                    _dragStart(details.kind, drag.from);
                  })
                  ..onUpdate = ((details) => _dragTo(details.localPosition.dx))
                  ..onEnd = ((_) => _letGo())
                  ..onCancel = _letGo,
              ),
        },
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            chart,
            // The details are those of the chart's own layout.
            LayoutBuilder(
              builder: (context, _) => ListenableBuilder(
                listenable: _moved,
                builder: (context, _) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final part in const [
                      RawChartOverviewPart.window,
                      RawChartOverviewPart.start,
                      RawChartOverviewPart.end,
                    ])
                      _part(part, _window),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Rect get _window {
    final plot = _details?.plotArea ?? Rect.zero;
    final (from, to) = _sight.edges;
    final (start, end) = _ends;
    double inside(double at) =>
        at.clamp(math.min(start, end), math.max(start, end));
    final a = inside(_placeOf(from)), b = inside(_placeOf(to));
    return Rect.fromLTRB(math.min(a, b), plot.top, math.max(a, b), plot.bottom);
  }
}

class _Bell extends ChangeNotifier {
  void ring() => notifyListeners();
}
