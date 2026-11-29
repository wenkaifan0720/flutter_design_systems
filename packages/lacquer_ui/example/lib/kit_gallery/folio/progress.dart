/// Folio's reading progress: the week in pages, the months in books, the
/// shelves in a donut and the year's goal.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'folio.dart';

const _pages = [18.0, 32.0, 24.0, 40.0, 22.0, 36.0, 24.0];

/// The reader's progress: pages this week, books a month, the shelves and
/// the year's goal.
class FolioProgressPage extends StatelessWidget {
  /// The progress page.
  const FolioProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final c = theme.colors;
    final w = FolioWords.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final total = _pages.fold<double>(0, (a, b) => a + b).round();
    final week = LacquerCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.caps(w.thisWeek),
                  semanticsLabel: w.thisWeek,
                  style: theme.textTheme.label.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: LacquerSpacing.small),
                Text(w.pagesCount(total), style: theme.textTheme.figure),
                const SizedBox(height: LacquerSpacing.tight),
                Text(
                  w.aDay((total / 7).round(), 22),
                  style: theme.textTheme.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: LacquerSpacing.regular),
          LacquerSparkline(
            values: _pages,
            semanticLabel: w.pagesThisWeek,
            width: 96,
          ),
        ],
      ),
    );
    final months = LacquerBarChart(
      semanticLabel: w.booksAMonthSpoken,
      categories: w.months,
      height: 200,
      series: [
        LacquerChartSeries(
          label: w.finished,
          points: const [
            LacquerChartPoint(0, 2),
            LacquerChartPoint(1, 3),
            LacquerChartPoint(2, 4),
            LacquerChartPoint(3, 5),
            LacquerChartPoint(4, 3),
          ],
        ),
        LacquerChartSeries(
          label: w.startedSeries,
          points: const [
            LacquerChartPoint(0, 3),
            LacquerChartPoint(1, 3),
            LacquerChartPoint(2, 5),
            LacquerChartPoint(3, 4),
            LacquerChartPoint(4, 4),
          ],
        ),
      ],
    );
    final shelves = LacquerPieChart(
      semanticLabel: w.byKindSpoken,
      centerLabel: w.n(17),
      centerCaption: w.books,
      size: 180,
      slices: [
        for (final (i, v) in const [9.0, 4.0, 3.0, 1.0].indexed)
          LacquerPieSlice(label: w.kinds[i], value: v),
      ],
    );
    return FolioPage(
      title: w.yourReading,
      children: [
        week,
        folioGroupGap,
        LacquerSectionHeader(w.pagesADay),
        LacquerAreaChart(
          semanticLabel: w.pagesThisWeek,
          xAxis: LacquerChartXAxis.band,
          categories: w.days,
          height: 200,
          series: [
            LacquerChartSeries(
              label: w.pagesWord,
              points: [
                for (var i = 0; i < 7; i++)
                  LacquerChartPoint(i.toDouble(), _pages[i]),
              ],
            ),
          ],
        ),
        folioGroupGap,
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [LacquerSectionHeader(w.booksAMonth), months],
                ),
              ),
              const SizedBox(width: LacquerSpacing.large),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [LacquerSectionHeader(w.byKind), shelves],
                ),
              ),
            ],
          )
        else ...[
          LacquerSectionHeader(w.booksAMonth),
          months,
          folioGroupGap,
          LacquerSectionHeader(w.byKind),
          shelves,
        ],
        folioGroupGap,
        LacquerSectionHeader(w.theYear),
        LacquerMeter(
          value: 17,
          max: 24,
          label: w.booksToward(24),
          valueText: w.ofGoal(17, 24),
        ),
      ],
    );
  }
}
