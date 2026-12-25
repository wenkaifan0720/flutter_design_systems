part of '../stint_minimal.dart';

extension _Report on _WorkspaceState {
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
          StintColumns(
            minWidth: 300,
            spacing: 20,
            children: [
              _hoursChart(),
              // The week's squares are seven high and twelve across its card:
              // beside them the chart stands as tall, and the two cards end on
              // one line.
              _estimateChart(height: max(220, half * 7 / 12 - 44)),
            ],
          ),
        ]);

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: children,
  );

  List<MinimalStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      MinimalStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.monoDurationParts(total),
        delta: change == 0 ? null : w.monoDuration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      MinimalStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.monoDurationParts(average),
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
    final grid = c.hoursGrid;
    return MinimalSection(
      title: w.hoursWorked,
      child: MinimalCard(
        child: MinimalHeatmap.grid(
          semanticLabel: w.hoursWorked,
          values: grid.minutes,
          min: 0,
          max: 60,
          rowLabels: grid.days,
          columnLabels: grid.hours,
          valueFormat: w.minutesFormat,
          semanticSummary: c.hoursSpoken,
        ),
      ),
    );
  }

  Widget _estimateChart({required double height}) {
    final t = context.minimalTheme;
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
              series: c.estimateSeries,
              formatX: (minutes) => w.monoDuration(minutes.round()),
              valueFormat: RawChartValueFormat.custom(
                (minutes, _, _) => w.monoDuration(minutes.round()),
              ),
              semanticSummary: c.estimateSpoken,
              emptyLabel: w.noMeasuredTasks,
            ),
          ],
        ),
      ),
    );
  }
}
