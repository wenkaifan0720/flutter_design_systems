part of '../stint_neumorphism.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return NeumorphicSections(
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
                spacing: _columnGap,
                children: [
                  _hoursChart(),
                  _estimateChart(height: math.max(220, half * 7 / 12 - 50)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150, spacing: 16, children: stats);

  List<NeumorphicStatTile> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      NeumorphicStatTile(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        delta: change == 0 ? null : w.duration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      NeumorphicStatTile(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        detail: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  NeumorphicStatTile? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => NeumorphicStatTile(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      detail: w.finishedTasks,
    ),
  };

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return NeumorphicCard(
      title: Text(w.hoursWorked),
      children: [
        NeumorphicHeatmap(
          semanticLabel: w.hoursWorked,
          values: grid.minutes,
          min: 0,
          max: 60,
          rowLabels: grid.days,
          columnLabels: grid.hours,
          valueFormat: w.minutesFormat,
          semanticSummary: c.hoursSpoken,
        ),
      ],
    );
  }

  Widget _estimateChart({required double height}) => NeumorphicCard(
    title: Text(w.estimateAndActual),
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(w.estimateAndActualHelp, style: plaster.textTheme.caption),
          NeumorphicScatterChart(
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
    ],
  );
}
