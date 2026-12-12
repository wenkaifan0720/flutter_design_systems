part of '../stint_carbon.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing06,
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
                spacing: CarbonSpacing.spacing06,
                children: [
                  _hoursChart(),
                  _estimateChart(height: max(220, half * 7 / 12 - 43)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) => StintColumns(
    minWidth: 150,
    spacing: CarbonSpacing.spacing03,
    children: stats,
  );

  List<CarbonStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      CarbonStat(
        label: Text(w.weekTotal),
        value: Text(w.duration(total)),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => RawStatTrend.up,
          _ => RawStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      CarbonStat(
        label: Text(w.averageDay),
        value: Text(w.duration(average)),
        note: Text(w.overDays(days)),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  CarbonStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => CarbonStat(
      label: Text(w.withinEstimate),
      value: Text(w.countOf(c.withinEstimate, all)),
      note: Text(w.finishedTasks),
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CarbonSectionHeader(Text(title)),
      CarbonCard(child: chart),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      CarbonHeatmap(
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
      spacing: CarbonSpacing.spacing04,
      children: [
        if (c.measuredTasks.isEmpty)
          Text(w.noMeasuredTasks, style: theme.textTheme.bodyCompact01)
        else ...[
          Text(w.estimateAndActualHelp, style: theme.textTheme.bodyCompact01),
          CarbonScatter(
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
