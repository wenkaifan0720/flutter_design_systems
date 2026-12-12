part of '../stint_cyberdeck.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.large,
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
                spacing: CyberdeckSpacing.large,
                children: [
                  _hoursChart(),
                  _estimateChart(height: max(220, half * 7 / 12 - 52)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) => StintColumns(
    minWidth: 150,
    spacing: CyberdeckSpacing.small,
    children: stats,
  );

  List<CyberdeckStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      CyberdeckStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => RawStatTrend.up,
          _ => RawStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      CyberdeckStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        footnote: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  CyberdeckStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => CyberdeckStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      footnote: w.finishedTasks,
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CyberdeckSectionHeader(title: Text(title)),
      CyberdeckCard(child: chart),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      CyberdeckHeatmap(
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
      spacing: CyberdeckSpacing.medium,
      children: [
        if (c.measuredTasks.isEmpty)
          Text(w.noMeasuredTasks, style: theme.textTheme.secondary)
        else ...[
          Text(w.estimateAndActualHelp, style: theme.textTheme.secondary),
          CyberdeckScatter(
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
