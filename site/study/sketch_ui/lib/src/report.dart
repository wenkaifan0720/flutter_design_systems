part of '../stint_sketch.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.large,
      children: half == null
          ? [
              _stats(_weekStats()),
              _hoursChart(),
              ?estimate,
              _estimateChart(height: 220),
            ]
          : [
              _stats([..._weekStats(), ?estimate]),
              StintColumns(
                minWidth: 300,
                spacing: SketchSpacing.large,
                children: [
                  _hoursChart(),
                  _estimateChart(height: max(220, half * 7 / 12 - 46)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) => StintColumns(
    minWidth: 150,
    spacing: SketchSpacing.small,
    children: stats,
  );

  List<SketchStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      SketchStat(
        label: Text(w.weekTotal),
        value: Text(w.duration(total)),
        valueParts: w.durationParts(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => RawStatTrend.up,
          _ => RawStatTrend.down,
        },
        note: change == 0 ? null : Text(w.weekBefore),
      ),
      SketchStat(
        label: Text(w.averageDay),
        value: Text(w.duration(average)),
        valueParts: w.durationParts(average),
        note: Text(w.overDays(days)),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  SketchStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => SketchStat(
      label: Text(w.withinEstimate),
      value: Text(w.countOf(c.withinEstimate, all)),
      note: Text(w.finishedTasks),
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SketchSectionHeader(Text(title)),
      SketchCard(child: chart),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      SketchHeatmap(
        semanticLabel: w.hoursWorked,
        values: grid.minutes,
        min: 0,
        max: 60,
        rowLabels: grid.days,
        columnLabels: grid.hours,
        valueFormat: w.minutesFormat,
        semanticSummary: c.hoursSpoken,
      ),
    );
  }

  Widget _estimateChart({required double height}) => _chartCard(
    w.estimateAndActual,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.medium,
      children: [
        Text(w.estimateAndActualHelp, style: theme.textTheme.bodySmall),
        SketchScatterChart(
          semanticLabel: w.estimateAndActual,
          height: height,
          series: c.estimateSeries,
          formatX: (minutes) => w.duration(minutes.round()),
          valueFormat: w.minutesFormat,
          semanticSummary: c.estimateSpoken,
          emptyLabel: w.noMeasuredTasks,
        ),
      ],
    ),
  );
}
