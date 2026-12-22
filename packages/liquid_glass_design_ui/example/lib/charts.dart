import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// The charts on one page, as an app shows them in cards: a week of steps to pick from, cups stacked by kind, two cities'
/// temperatures, rows with sparklines, a month of steps that scrolls, spending as a donut, height and stride as points, and busy hours as a
/// heatmap.
class ChartsPage extends StatefulWidget {
  const ChartsPage({
    super.key,
    required this.brightness,
    required this.kind,
    required this.onClose,
  });

  final Brightness brightness;
  final GlassKind kind;
  final VoidCallback onClose;

  @override
  State<ChartsPage> createState() => _ChartsPageState();
}

class _ChartsPageState extends State<ChartsPage> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _weeks = <List<double>>[
    [5200, 8400, 6100, 9800, 7300, 11200, 4300],
    [7600, 6900, 10400, 5800, 8800, 9300, 6600],
  ];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _cups = <(String, List<double>)>[
    ('Coffee', [42, 38, 45, 51, 48, 55]),
    ('Tea', [20, 24, 22, 19, 25, 28]),
    ('Juice', [8, 10, 14, 18, 22, 26]),
  ];
  static const _temps = <(String, List<double>)>[
    ('Kyoto', [5, 6, 10, 15, 20, 24, 28, 29, 25, 19, 13, 8]),
    ('Lisbon', [11, 12, 14, 16, 18, 21, 23, 24, 22, 19, 15, 12]),
  ];
  static const _sparks = <(String, List<double>)>[
    ('Rising', [12, 13, 12.5, 14, 15, 14.6, 16, 17, 16.4, 18, 19, 20]),
    (
      'Falling',
      [20, 19.5, 19.8, 18, 17.2, 17.6, 16, 15.1, 15.5, 14, 13.2, 12.5],
    ),
    (
      'Flat',
      [15, 15.4, 14.8, 15.2, 15, 15.3, 14.9, 15.1, 15.2, 14.8, 15, 15.1],
    ),
  ];
  static final _month = [
    for (var i = 0; i < 30; i++)
      (4000 + 6000 * (.5 + .5 * math.sin(i * .7))).roundToDouble(),
  ];
  static const _spend = [
    GlassPieSlice(label: 'Rent', value: 1200),
    GlassPieSlice(label: 'Food', value: 600),
    GlassPieSlice(label: 'Travel', value: 400),
    GlassPieSlice(label: 'Books', value: 150),
    GlassPieSlice(label: 'Other', value: 250),
  ];
  static final _walkers = [
    for (var i = 0; i < 24; i++)
      (
        150.0 + (i * 37) % 45,
        ((150 + (i * 37) % 45) * .41 + (i * 13) % 11 - 5).roundToDouble(),
      ),
  ];
  static final _runners = [
    for (var i = 0; i < 24; i++)
      (
        155.0 + (i * 29) % 42,
        ((155 + (i * 29) % 42) * .62 + (i * 17) % 15 - 7).roundToDouble(),
      ),
  ];
  static final _hours = [for (var h = 8; h <= 19; h++) '$h'];
  static final _busy = [
    for (var d = 0; d < 7; d++)
      [
        for (var h = 0; h < 12; h++)
          ((d * 7 + h * 5 + (d * h) % 4) % 10).toDouble(),
      ],
  ];

  int _week = 0;
  int? _day;
  int? _slice;

  bool get _dark => widget.brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final second = _dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43);
    final card = _dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final inset = MediaQuery.paddingOf(context);
    final steps = _weeks[_week];

    Widget label(String words) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 28, 16, 8),
      child: Text(
        words.toUpperCase(),
        style: TextStyle(fontSize: 13, color: second, letterSpacing: .2),
      ),
    );

    // A chart in a card: it lies on the card, not on glass, as Apple's charts do.
    Widget group(Widget child, {double height = 260, bool grows = false}) =>
        DecoratedBox(
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
            child: grows
                ? ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height),
                    child: child,
                  )
                : SizedBox(height: height, child: child),
          ),
        );

    return DefaultTextStyle(
      style: TextStyle(
        fontFamily: 'Plex',
        fontSize: 17,
        height: 1.3,
        color: ink,
      ),
      child: GlassScope(
        child: Overlay.wrap(
          child: ColoredBox(
            color: _dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
            child: Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    inset.top + 72,
                    16,
                    inset.bottom + 40,
                  ),
                  children: [
                    Text(
                      'Charts',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    label('Steps: touch or drag'),
                    group(
                      GlassBarChart(
                        semanticLabel: 'Steps this week',
                        categories: _days,
                        series: [
                          GlassChartSeries(label: 'Steps', values: steps),
                        ],
                        brightness: widget.brightness,
                        onSelected: (i) => setState(() => _day = i),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _day == null
                                  ? 'Total ${steps.reduce((a, b) => a + b).toInt()}'
                                  : '${_days[_day!]} picked',
                              style: TextStyle(color: second),
                            ),
                          ),
                          GlassButton(
                            onPressed: () => setState(() => _week = 1 - _week),
                            kind: widget.kind,
                            brightness: widget.brightness,
                            child: Text(_week == 0 ? 'Last week' : 'This week'),
                          ),
                        ],
                      ),
                    ),
                    label('Cups by kind'),
                    group(
                      GlassBarChart(
                        semanticLabel: 'Cups by kind',
                        categories: _months.sublist(0, 6),
                        series: [
                          for (final (kind, cups) in _cups)
                            GlassChartSeries(label: kind, values: cups),
                        ],
                        brightness: widget.brightness,
                      ),
                      height: 300,
                    ),
                    label('Temperature'),
                    group(
                      GlassLineChart(
                        semanticLabel: 'Temperature by month',
                        categories: _months,
                        showSymbols: true,
                        valueFormat: const RawChartValueFormat(suffix: '°'),
                        series: [
                          for (final (city, temps) in _temps)
                            GlassChartSeries(label: city, values: temps),
                        ],
                        brightness: widget.brightness,
                      ),
                      height: 280,
                    ),
                    label('Prices'),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Column(
                        children: [
                          for (final (name, values) in _sparks)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(child: Text(name)),
                                  SizedBox(
                                    width: 120,
                                    height: 36,
                                    child: GlassSparkline(
                                      semanticLabel: name,
                                      values: values,
                                      brightness: widget.brightness,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  SizedBox(
                                    width: 52,
                                    child: Text(
                                      values.last.toStringAsFixed(1),
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    label('A month: swipe'),
                    group(
                      GlassBarChart(
                        semanticLabel: 'Steps this month',
                        categories: [for (var i = 1; i <= 30; i++) '$i'],
                        series: [
                          GlassChartSeries(label: 'Steps', values: _month),
                        ],
                        visibleCount: 7,
                        brightness: widget.brightness,
                      ),
                    ),
                    label('Spending: touch and hold'),
                    group(
                      GlassPieChart(
                        semanticLabel: 'Spending this month',
                        innerRadius: .618,
                        angularInset: 1.5,
                        cornerRadius: 5,
                        slices: _spend,
                        valueFormat: const RawChartValueFormat(prefix: r'$'),
                        brightness: widget.brightness,
                        onSelected: (i) => setState(() => _slice = i),
                        // The picked slice's name and amount in the hole.
                        centerBuilder: (context, i) {
                          final total = _spend.fold(
                            0.0,
                            (sum, s) => sum + s.value,
                          );
                          final (name, value) = i == null
                              ? ('Total', total)
                              : (_spend[i].label, _spend[i].value);
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: TextStyle(fontSize: 13, color: second),
                              ),
                              Text(
                                '\$${value.toInt()}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      height: 300,
                    ),
                    if (_slice != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: Text(
                          '${_spend[_slice!].label} picked',
                          style: TextStyle(color: second),
                        ),
                      ),
                    label('Height and stride'),
                    group(
                      GlassScatterChart(
                        semanticLabel: 'Height and stride',
                        includesZero: false,
                        valueFormat: const RawChartValueFormat(suffix: ' cm'),
                        series: [
                          GlassChartSeries(
                            label: 'Walkers',
                            x: [for (final p in _walkers) p.$1],
                            values: [for (final p in _walkers) p.$2],
                          ),
                          GlassChartSeries(
                            label: 'Runners',
                            x: [for (final p in _runners) p.$1],
                            values: [for (final p in _runners) p.$2],
                          ),
                        ],
                        brightness: widget.brightness,
                      ),
                      height: 320,
                    ),
                    label('Busy hours'),
                    group(
                      GlassHeatmap(
                        semanticLabel: 'Busy hours by day',
                        rowLabels: _days,
                        columnLabels: _hours,
                        values: _busy,
                        brightness: widget.brightness,
                      ),
                      height: 320,
                      // At large text the rows grow to their names' height.
                      grows: true,
                    ),
                  ],
                ),
                PositionedDirectional(
                  start: 16,
                  top: inset.top + 12,
                  child: GlassButton.round(
                    onPressed: widget.onClose,
                    diameter: 48,
                    kind: widget.kind,
                    brightness: widget.brightness,
                    semanticLabel: 'Back',
                    icon: SizedBox.square(
                      dimension: 48,
                      child: CustomPaint(painter: _Back(ink)),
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
}

/// The menu's mark for the charts: three bars.
class ChartsIcon extends StatelessWidget {
  const ChartsIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CustomPaint(
      painter: _Bars(
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000),
      ),
    ),
  );
}

class _Bars extends CustomPainter {
  const _Bars(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide, fill = Paint()..color = color;
    for (final (i, h) in [(0, .45), (1, .8), (2, .6)]) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          s * (.14 + i * .27),
          s * (.9 - h),
          s * (.32 + i * .27),
          s * .9,
          Radius.circular(s * .04),
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.color != color;
}

class _Back extends CustomPainter {
  const _Back(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 3, c.dy - 8)
        ..lineTo(c.dx - 5, c.dy)
        ..lineTo(c.dx + 3, c.dy + 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Back old) => old.color != color;
}
