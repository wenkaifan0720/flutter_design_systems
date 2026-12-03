import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Line, bar and pie charts and the sparkline.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: const [_Lines(), _Bars(), _Pie()],
);

class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Line chart and sparkline',
    note: "Carbon Charts' line chart in its categorical palette, and a sparkline inline.",
    children: [
      CarbonLineChart(
        semanticLabel: 'Pages a day',
        series: [
          CarbonChartSeries(
            label: 'Pages',
            points: [
              CarbonChartPoint(0, 24),
              CarbonChartPoint(1, 38),
              CarbonChartPoint(2, 12),
              CarbonChartPoint(3, 45),
              CarbonChartPoint(4, 30),
              CarbonChartPoint(5, 9),
            ],
          ),
        ],
      ),
      CarbonSparkline(
        values: [24, 38, 12, 45, 30, 9],
        semanticLabel: 'Pages this week',
      ),
    ],
  );
}

class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Bar chart',
    children: [
      CarbonBarChart(
        semanticLabel: 'Books a month',
        categories: ['Aug', 'Sep', 'Oct', 'Nov'],
        series: [
          CarbonChartSeries(
            label: 'Books',
            points: [
              CarbonChartPoint(0, 2),
              CarbonChartPoint(1, 3),
              CarbonChartPoint(2, 5),
              CarbonChartPoint(3, 1),
            ],
          ),
        ],
      ),
    ],
  );
}

class _Pie extends StatelessWidget {
  const _Pie();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Pie chart',
    children: [
      CarbonPieChart(
        semanticLabel: 'Books by genre',
        slices: [
          CarbonPieSlice(label: 'Novels', value: 12),
          CarbonPieSlice(label: 'Poetry', value: 4),
          CarbonPieSlice(label: 'Essays', value: 3),
        ],
      ),
    ],
  );
}
