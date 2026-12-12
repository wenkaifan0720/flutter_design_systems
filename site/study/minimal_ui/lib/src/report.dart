part of '../stint_minimal.dart';

extension _Report on _WorkspaceState {
  /// Hours on a scale, written as Stint writes time: "15h 45m".
  RawChartValueFormat get _hours => RawChartValueFormat.custom(
    (hours, _, _) => w.duration((hours * 60).round()),
  );

  /// Minutes on a scale, written the same way.
  RawChartValueFormat get _minutes => RawChartValueFormat.custom(
    (minutes, _, _) => w.duration(minutes.round()),
  );

  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) => half == null
      ? _column([
          MinimalStatRow(children: _weekStats()),
          _hoursChart(),
          ?_estimateStat(),
          _estimateChart(height: 220),
        ])
      : _column([
          MinimalStatRow(children: [..._weekStats(), ?_estimateStat()]),
          _halves(
            _hoursChart(),
            // The week's squares are seven high and twelve across its card:
            // beside them the chart stands as tall, and the two cards end on
            // one line.
            _estimateChart(height: max(220, half * 7 / 12 - 44)),
            wide: true,
          ),
        ]);

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: children,
  );

  List<MinimalStat> _weekStats() {
    final week = c.week, days = c.daysWorked(week).length;
    final total = c.totalMinutes(week);
    final change = total - c.totalMinutes(addDays(week, -7));
    final average = days == 0 ? 0 : (total / days).round();
    return [
      MinimalStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        delta: change == 0 ? null : w.duration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      MinimalStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        detail: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  MinimalStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => MinimalStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      detail: w.finishedTasks,
    ),
  };

  Widget _hoursChart() {
    final week = c.week, daily = c.dailyMinutes(week);
    final days = c.daysWorked(week), worked = c.workedHours(week);
    return MinimalSection(
      title: w.hoursWorked,
      child: MinimalCard(
        child: MinimalHeatmap.grid(
          semanticLabel: w.hoursWorked,
          values: [
            for (final day in worked.minutes)
              [for (final minutes in day) minutes.toDouble()],
          ],
          min: 0,
          max: 60,
          rowLabels: [
            for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
          ],
          columnLabels: [
            for (var i = 0; i < worked.minutes.first.length; i++)
              w.clock((worked.firstHour + i) * 60),
          ],
          valueFormat: _minutes,
          semanticSummary: days.isEmpty
              ? w.duration(0)
              : [
                  for (final day in days.reversed)
                    '${w.weekday(day)} ${w.duration(daily[day.weekday - 1])}',
                ].join(', '),
        ),
      ),
    );
  }

  Widget _estimateChart({required double height}) {
    final t = context.minimalTheme;
    final measured = c.measuredTasks;
    return MinimalSection(
      title: w.estimateAndActual,
      child: MinimalCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              w.estimateAndActualHelp,
              style: t.bodySmall.copyWith(color: t.mutedForeground),
            ),
            MinimalScatterChart(
              semanticLabel: w.estimateAndActual,
              height: height,
              series: [
                for (final p in projects)
                  if (measured.where((task) => task.project == p.id)
                      case final tasks when tasks.isNotEmpty)
                    RawChartSeries(
                      label: w.text(p.name),
                      points: [
                        for (final task in tasks)
                          RawChartPoint(
                            task.estimate.toDouble(),
                            c.data.tracked[task.id]!.toDouble(),
                          ),
                      ],
                    ),
              ],
              formatX: (minutes) => w.duration(minutes.round()),
              valueFormat: _minutes,
              semanticSummary:
                  '${w.withinEstimate}: ${w.countOf(c.withinEstimate, measured.length)} ${w.finishedTasks}',
              emptyLabel: w.noMeasuredTasks,
            ),
          ],
        ),
      ),
    );
  }
}
