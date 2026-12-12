part of '../stint_keycap.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.large,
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
                spacing: KeycapSpacing.large,
                children: [
                  _hoursChart(),
                  _estimateChart(height: max(220, half * 7 / 12 - 42)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) => StintColumns(
    minWidth: 150,
    spacing: KeycapSpacing.small,
    children: stats,
  );

  List<KeycapStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      KeycapStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        delta: change == 0 ? null : w.duration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      KeycapStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        detail: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  KeycapStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => KeycapStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      detail: w.finishedTasks,
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KeycapSectionHeader(Text(title)),
      KeycapCard(child: chart),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      KeycapHeatmap(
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
      spacing: KeycapSpacing.medium,
      children: [
        Text(w.estimateAndActualHelp, style: theme.textTheme.secondary),
        KeycapScatterChart(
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
