/// Clay's charts: lines and areas laid on a well, bars and slices moulded in
/// pastel clay, sparklines beside a figure, a gauge, a heatmap and a
/// scatter.
library;

import 'package:clay_ui/clay_ui.dart';

import '../kit.dart';

const _week = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

List<ClayChartPoint> _points(List<double> values) => [
  for (final (i, v) in values.indexed) ClayChartPoint(i.toDouble(), v),
];

/// The charts page.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: const [
    KitSection(
      title: 'Lines',
      note:
          'Each series a line of rolled clay; a pointer or the arrow keys '
          'pick a day and its readings rise beside it.',
      children: [_Lines()],
    ),
    KitSection(
      title: 'Areas',
      note: 'The same line with the clay under it filled to the floor.',
      children: [_Area()],
    ),
    KitSection(
      title: 'Bars',
      note:
          'Each bar a raised slab of clay; the picked day lifts and its band '
          'dents the well.',
      children: [_Bars()],
    ),
    KitSection(
      title: 'Slices',
      note: 'A ring of clay, a slice to each share, the total in its hole.',
      children: [_Slices()],
    ),
    KitSection(
      title: 'Sparklines',
      note: 'A week at a glance beside its figure.',
      children: [_Sparks()],
    ),
    KitSection(
      title: 'Gauge',
      note:
          'A reading on an arc: storage in use, fine to 60 GB, a warning to '
          '85 GB, full past it.',
      children: [_Gauges()],
    ),
    KitSection(
      title: 'Heatmap',
      note:
          'Commits by weekday and hour; a pointer, a finger or the arrow keys '
          'read a cell. Friday at 5 PM has no data.',
      children: [_Heat()],
    ),
    KitSection(
      title: 'Scatter',
      note:
          'Pets by age and weight, a mark to each series; the nearest point '
          'is picked.',
      children: [_Scatter()],
    ),
  ],
);

class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) => ClayCard(
    child: ClayLineChart(
      semanticLabel: 'Glasses of water a day, this week and last',
      xAxis: ClayChartXAxis.band,
      categories: _week,
      yIncludesZero: true,
      series: [
        ClayChartSeries(
          label: 'This week',
          points: _points(const [5, 7, 6, 8, 7, 8, 6]),
        ),
        ClayChartSeries(
          label: 'Last week',
          points: _points(const [4, 5, 5, 6, 4, 7, 5]),
        ),
      ],
    ),
  );
}

class _Area extends StatelessWidget {
  const _Area();

  @override
  Widget build(BuildContext context) => ClayCard(
    child: ClayAreaChart(
      semanticLabel: 'Minutes read a day',
      xAxis: ClayChartXAxis.band,
      categories: _week,
      formatY: (v) => '${v.round()} min',
      series: [
        ClayChartSeries(
          label: 'Minutes',
          points: _points(const [12, 20, 15, 25, 18, 30, 22]),
        ),
      ],
    ),
  );
}

class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) => ClayCard(
    child: ClayBarChart(
      semanticLabel: 'Glasses of water a day, morning and evening',
      categories: _week,
      series: [
        ClayChartSeries(
          label: 'Morning',
          points: _points(const [4, 3, 5, 4, 3, 2, 4]),
        ),
        ClayChartSeries(
          label: 'Evening',
          points: _points(const [3, 4, 3, 4, 4, 3, 3]),
        ),
      ],
    ),
  );
}

class _Slices extends StatelessWidget {
  const _Slices();

  @override
  Widget build(BuildContext context) => const ClayCard(
    child: ClayPieChart(
      semanticLabel: 'Minutes by habit this week',
      centerLabel: '5 h',
      centerCaption: 'this week',
      formatValue: _minutes,
      slices: [
        ClayPieSlice(label: 'Walk', value: 140),
        ClayPieSlice(label: 'Read', value: 95),
        ClayPieSlice(label: 'Stretch', value: 65),
        ClayPieSlice(label: 'Breathe', value: 30),
      ],
    ),
  );
}

String _minutes(double v) => '${v.round()} min';

class _Sparks extends StatelessWidget {
  const _Sparks();

  static const _rows = [
    ('Water', '6.7 a day', <double>[5, 7, 6, 8, 7, 8, 6]),
    ('Sleep', '7 h 10', <double>[6.5, 7, 7.5, 6.8, 7.2, 8, 7.1]),
  ];

  static const double _sparkWidth = 140;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final labelStyle = theme.textTheme.secondary;
    final figureStyle = theme.textTheme.headline.copyWith(
      color: theme.colors.text,
    );
    // The widest of the rows' words, as they are drawn.
    double widest() {
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      );
      final base = DefaultTextStyle.of(context).style;
      var width = 0.0;
      for (final (label, figure, _) in _rows) {
        for (final (text, style) in [
          (label, labelStyle),
          (figure, figureStyle),
        ]) {
          painter
            ..text = TextSpan(text: text, style: base.merge(style))
            ..layout();
          width = width > painter.width ? width : painter.width;
        }
      }
      painter.dispose();
      return width;
    }

    return ClayCard(
      child: LayoutBuilder(
        builder: (context, box) {
          // Each week beside its figure; under it, every row alike, where a
          // figure would break beside it (large text on a phone).
          final beside =
              widest() + ClaySpacing.regular + _sparkWidth <= box.maxWidth;
          Widget row(String label, String figure, List<double> values) {
            final words = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                Text(figure, style: figureStyle),
              ],
            );
            final spark = ClaySparkline(
              semanticLabel: '$label this week',
              width: _sparkWidth,
              values: values,
            );
            return beside
                ? Row(
                    children: [
                      Expanded(child: words),
                      const SizedBox(width: ClaySpacing.regular),
                      spark,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      words,
                      const SizedBox(height: ClaySpacing.medium),
                      spark,
                    ],
                  );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (label, figure, values)) in _rows.indexed) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: ClaySpacing.regular,
                    ),
                    child: ClayGroove(),
                  ),
                row(label, figure, values),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Gauges extends StatelessWidget {
  const _Gauges();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      for (final used in const [40.0, 72.0, 92.0])
        ClayGauge(
          value: used,
          max: 100,
          low: 60,
          high: 85,
          optimum: 0,
          label: 'Storage',
          valueFormat: const RawChartValueFormat(suffix: ' GB'),
        ),
    ],
  );
}

class _Heat extends StatelessWidget {
  const _Heat();

  @override
  Widget build(BuildContext context) => const ClayHeatmap(
    semanticLabel: 'Commits',
    rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM'],
    values: [
      [4, 1, 2, 5, 3],
      [0, 3, 1, 6, 2],
      [2, 5, 3, 4, 1],
      [1, 2, 0, 5, 4],
      [3, 6, 2, 1, null],
    ],
  );
}

class _Scatter extends StatelessWidget {
  const _Scatter();

  @override
  Widget build(BuildContext context) => const ClayScatter(
    semanticLabel: 'Age and weight',
    series: [
      ClayChartSeries(
        label: 'Cats',
        points: [
          ClayChartPoint(1.2, 3.6),
          ClayChartPoint(2.6, 4.4),
          ClayChartPoint(4.1, 4.9),
          ClayChartPoint(6.5, 5.2),
          ClayChartPoint(9, 4.6),
        ],
      ),
      ClayChartSeries(
        label: 'Dogs',
        points: [
          ClayChartPoint(0.8, 8.5),
          ClayChartPoint(2, 21),
          ClayChartPoint(3.5, 18.4),
          ClayChartPoint(5.2, 27.3),
          ClayChartPoint(7.8, 24.1),
          ClayChartPoint(10.5, 19.6),
        ],
      ),
    ],
  );
}
