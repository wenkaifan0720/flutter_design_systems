part of '../stint_fluent2_design.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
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
                spacing: 18,
                children: [
                  _hoursChart(),
                  _estimateChart(height: max(220, half * 7 / 12 - 36)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150, spacing: 8, children: stats);

  List<Fluent2Stat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      Fluent2Stat(
        label: Text(w.weekTotal),
        value: Text(w.duration(total)),
        delta: change == 0
            ? null
            : Fluent2StatDelta(w.duration(change.abs()), up: change > 0),
        caption: change == 0 ? null : Text(w.weekBefore),
      ),
      Fluent2Stat(
        label: Text(w.averageDay),
        value: Text(w.duration(average)),
        caption: Text(w.overDays(days)),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  Fluent2Stat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => Fluent2Stat(
      label: Text(w.withinEstimate),
      value: Text(w.countOf(c.withinEstimate, all)),
      caption: Text(w.finishedTasks),
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Fluent2SectionHeader(Text(title)),
      Fluent2Card(children: [chart]),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      Fluent2Heatmap(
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
      spacing: 12,
      children: [
        if (c.measuredTasks.isEmpty)
          Text(w.noMeasuredTasks, style: theme.caption1.c(theme.textSecondary))
        else ...[
          Text(
            w.estimateAndActualHelp,
            style: theme.caption1.c(theme.textSecondary),
          ),
          Fluent2Scatter(
            semanticLabel: w.estimateAndActual,
            height: height,
            series: c.estimateSeries,
            formatX: (minutes) => w.duration(minutes.round()),
            valueFormat: w.minutesFormat,
            semanticSummary: c.estimateSpoken,
          ),
        ],
      ],
    ),
  );
}
