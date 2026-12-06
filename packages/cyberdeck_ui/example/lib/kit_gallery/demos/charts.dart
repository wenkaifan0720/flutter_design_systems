// Charts and feedback: line, bar, area, donut, sparkline, banners, spinners,
// skeletons, empty states, and status views.
import 'package:ui_core/ui_core.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The charts and feedback demo page.
Widget kitChartsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Charts and feedback',
  sections: const [
    KitSection(
      title: 'Charts',
      children: [
        CyberdeckFieldLabel(Text('Books read per quarter (2026)')),
        CyberdeckLineChart(
          semanticLabel: 'Books read per quarter',
          height: 128,
          categories: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            RawChartSeries(
              label: '2026',
              points: [
                RawChartPoint(0, 2),
                RawChartPoint(1, 5),
                RawChartPoint(2, 4),
                RawChartPoint(3, 7),
              ],
            ),
          ],
        ),
        CyberdeckFieldLabel(Text('Pages per quarter')),
        CyberdeckBarChart(
          semanticLabel: 'Pages per quarter',
          height: 128,
          categories: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            RawChartSeries(
              label: 'Pages',
              points: [
                RawChartPoint(0, 420),
                RawChartPoint(1, 610),
                RawChartPoint(2, 530),
                RawChartPoint(3, 780),
              ],
            ),
          ],
        ),
        CyberdeckFieldLabel(Text('Reading hours per quarter')),
        CyberdeckAreaChart(
          semanticLabel: 'Reading hours',
          height: 128,
          categories: ['Q1', 'Q2', 'Q3', 'Q4'],
          series: [
            RawChartSeries(
              label: 'Hours',
              points: [
                RawChartPoint(0, 4),
                RawChartPoint(1, 8),
                RawChartPoint(2, 6),
                RawChartPoint(3, 11),
              ],
            ),
          ],
        ),
        CyberdeckCard(
          child: KitRow(
            children: [
              CyberdeckDonutChart(
                semanticLabel: 'Shelf breakdown',
                size: 132,
                slices: [
                  RawPieSlice(label: 'Finished', value: 12),
                  RawPieSlice(label: 'Reading', value: 5),
                  RawPieSlice(label: 'Queued', value: 7),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CyberdeckFieldLabel(Text('Weekly pace')),
                  CyberdeckSparkline(
                    semanticLabel: 'Weekly activity',
                    values: [2, 5, 3, 7, 6, 9],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Feedback',
      children: [
        CyberdeckBanner(
          title: Text('Sync paused'),
          message: Text('Offline mode active. Showing local records.'),
          tone: CyberdeckTagTone.warning,
        ),
        KitRow(
          children: [
            CyberdeckSpinner(),
            CyberdeckSkeleton(width: 180, height: 18),
          ],
        ),
        CyberdeckMeter(
          label: Text('Reading goal'),
          value: 0.71,
          valueText: '17/24',
        ),
        CyberdeckStatusView(
          kind: CyberdeckStatusKind.success,
          title: Text('Shelf synced'),
          message: Text('All six books are current.'),
        ),
        CyberdeckEmptyState(
          title: Text('No books match'),
          message: Text('Clear your filter to see all books.'),
        ),
      ],
    ),
  ],
);
