import 'dart:math' show max, min;

import 'package:ui_core/ui_core.dart' show RawChartPoint, RawChartSeries;

import 'controller.dart';
import 'fixtures.dart';
import 'models.dart';

/// The open week as the Time page's parts read it: its figures, the values
/// its charts draw, and what a screen reader hears for each chart.
extension StintReport on StintController {
  /// The week's hours on a gauge that ends at the target. A week past its
  /// target fills the scale.
  ({double hours, double scale}) get weekProgress {
    final total = totalMinutes(week);
    return (hours: total / 60, scale: max(total, settings.weekTarget) / 60);
  }

  /// The week's minutes, how many more or fewer than the week before, and the
  /// average of the [days] worked.
  ({int total, int change, int average, int days}) get weekReview {
    final total = totalMinutes(week), days = daysWorked(week).length;
    return (
      total: total,
      change: total - totalMinutes(addDays(week, -7)),
      average: days == 0 ? 0 : (total / days).round(),
      days: days,
    );
  }

  /// The minutes worked, a row for each day and a column for each hour, with
  /// what each row and column is called.
  ({List<List<double>> minutes, List<String> days, List<String> hours})
  get hoursGrid {
    final worked = workedHours(week);
    return (
      minutes: [
        for (final day in worked.minutes)
          [for (final minutes in day) minutes.toDouble()],
      ],
      days: [for (var i = 0; i < 7; i++) words.weekdayShort(addDays(week, i))],
      hours: [
        for (var i = 0; i < worked.minutes.first.length; i++)
          words.clock((worked.firstHour + i) * 60),
      ],
    );
  }

  /// The hours worked as a screen reader says them: "Mon 2h 30m, Tue 3h".
  String get hoursSpoken {
    final daily = dailyMinutes(week), days = daysWorked(week);
    if (days.isEmpty) return words.duration(0);
    return [
      for (final day in days.reversed)
        '${words.weekday(day)} ${words.duration(daily[day.weekday - 1])}',
    ].join(', ');
  }

  /// The measured tasks, a series for each project: the estimate across, the
  /// time it took up. A gap at either end runs the estimates' axis a little
  /// past the shortest and longest of both, so no mark stands on the plot's
  /// edge and the two axes count the same hours.
  List<RawChartSeries> get estimateSeries {
    final measured = measuredTasks;
    if (measured.isEmpty) return const [];
    final minutes = [
      for (final t in measured) ...[t.estimate, data.tracked[t.id]!],
    ];
    final shown = projects.where((p) => measured.any((t) => t.project == p.id));
    return [
      for (final (i, p) in shown.indexed)
        RawChartSeries(
          label: words.text(p.name),
          points: [
            if (i == 0) RawChartPoint(minutes.reduce(min) - 5, null),
            for (final t in measured.where((t) => t.project == p.id))
              RawChartPoint(
                t.estimate.toDouble(),
                data.tracked[t.id]!.toDouble(),
              ),
            if (i == 0) RawChartPoint(minutes.reduce(max) + 5, null),
          ],
        ),
    ];
  }

  /// How the estimates held, as a screen reader says it.
  String get estimateSpoken =>
      '${words.withinEstimate}: '
      '${words.countOf(withinEstimate, measuredTasks.length)} '
      '${words.finishedTasks}';
}
