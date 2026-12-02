/// Shelf's reading log: the pages read each day this week, today's minutes
/// against the daily goal, and the month in numbers, every figure from
/// [shelfLog], as the Overview's.
library;

import 'package:sketch_ui/sketch_ui.dart';

import 'data.dart';
import 'messages.dart';
import 'shelf.dart';

/// The reading log.
class ShelfProgressPage extends StatelessWidget {
  /// The log.
  const ShelfProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = ShelfPrefs.of(context);
    final l10n = ShelfLocalizations.of(context);
    const log = shelfLog;
    final goal = prefs.goal;
    const gap = SizedBox(height: SketchSpacing.large);
    return ShelfPage(
      title: l10n.readingLog,
      maxWidth: 760,
      children: [
        SketchSectionHeader(Text(l10n.thisWeek)),
        const SizedBox(height: SketchSpacing.small),
        SketchBarChart(
          series: [
            SketchChartSeries(
              label: l10n.pagesSeries,
              points: [
                for (final (i, pages) in log.weekPages.indexed)
                  SketchChartPoint(i.toDouble(), pages.toDouble()),
              ],
            ),
          ],
          // The week so far: Monday to today.
          categories: [
            for (var i = 0; i < log.weekPages.length; i++)
              l10n.shortWeekday(DateTime.monday + i),
          ],
          semanticLabel: l10n.pagesEachDay,
          semanticSummary: l10n.weekSummary(log.weekTotal, log.busiestWeekday),
        ),
        gap,
        SketchSectionHeader(Text(l10n.today)),
        const SizedBox(height: SketchSpacing.small),
        SketchMeter(
          value: log.todayMinutes.toDouble(),
          max: goal,
          label: Text(l10n.dailyGoal),
          valueText: Text(l10n.goalSoFar(log.todayMinutes, goal.round())),
        ),
        gap,
        SketchSectionHeader(Text(l10n.month(shelfToday))),
        const SizedBox(height: SketchSpacing.small),
        SketchDescriptionList(
          entries: [
            SketchDescription(l10n.pagesRead, l10n.number(log.monthPages)),
            SketchDescription(
              l10n.booksFinished,
              l10n.number(log.monthFinished),
            ),
            SketchDescription(l10n.readingStreak, l10n.days(log.streakDays)),
          ],
        ),
      ],
    );
  }
}
