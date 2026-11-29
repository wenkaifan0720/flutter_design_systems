/// Lacquer's charts: lines and areas in brass and the look's tones, bars
/// capped with brass, a donut and a sparkline.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import '../kit.dart';

/// The charts page.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts',
  sections: [
    KitSection(
      title: 'Line',
      note:
          'Hover, scrub or use the arrow keys: a brass hairline marks the day.',
      children: [
        LacquerLineChart(
          semanticLabel: 'Pages and minutes a day',
          xAxis: LacquerChartXAxis.band,
          categories: _days,
          series: const [
            LacquerChartSeries(
              label: 'Pages',
              points: [
                LacquerChartPoint(0, 12),
                LacquerChartPoint(1, 30),
                LacquerChartPoint(2, 18),
                LacquerChartPoint(3, 26),
                LacquerChartPoint(4, 40),
                LacquerChartPoint(5, 34),
                LacquerChartPoint(6, 22),
              ],
            ),
            LacquerChartSeries(
              label: 'Minutes',
              points: [
                LacquerChartPoint(0, 20),
                LacquerChartPoint(1, 25),
                LacquerChartPoint(2, 15),
                LacquerChartPoint(3, 35),
                LacquerChartPoint(4, 45),
                LacquerChartPoint(5, 30),
                LacquerChartPoint(6, 28),
              ],
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Area',
      children: [
        LacquerAreaChart(
          semanticLabel: 'Pages a day',
          xAxis: LacquerChartXAxis.band,
          categories: _days,
          series: [
            LacquerChartSeries(
              label: 'Pages',
              points: [
                LacquerChartPoint(0, 12),
                LacquerChartPoint(1, 30),
                LacquerChartPoint(2, 18),
                LacquerChartPoint(3, 26),
                LacquerChartPoint(4, 40),
                LacquerChartPoint(5, 34),
                LacquerChartPoint(6, 22),
              ],
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Bars',
      children: [
        LacquerBarChart(
          semanticLabel: 'Books finished and started',
          categories: ['Aug', 'Sep', 'Oct', 'Nov'],
          series: [
            LacquerChartSeries(
              label: 'Finished',
              points: [
                LacquerChartPoint(0, 2),
                LacquerChartPoint(1, 3),
                LacquerChartPoint(2, 5),
                LacquerChartPoint(3, 4),
              ],
            ),
            LacquerChartSeries(
              label: 'Started',
              points: [
                LacquerChartPoint(0, 3),
                LacquerChartPoint(1, 4),
                LacquerChartPoint(2, 4),
                LacquerChartPoint(3, 6),
              ],
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Donut and sparkline',
      children: [
        LacquerPieChart(
          semanticLabel: 'Reading by shelf',
          centerLabel: '42',
          centerCaption: 'books',
          slices: [
            LacquerPieSlice(label: 'Fiction', value: 24),
            LacquerPieSlice(label: 'Poetry', value: 10),
            LacquerPieSlice(label: 'Essays', value: 8),
          ],
        ),
        LacquerSparkline(
          values: [3, 5, 4, 8, 6, 9, 7],
          semanticLabel: 'Pages this week',
          width: 180,
        ),
      ],
    ),
  ],
);

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
