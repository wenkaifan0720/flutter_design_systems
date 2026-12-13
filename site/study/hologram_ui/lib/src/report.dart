part of '../stint_hologram.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _section,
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
                spacing: _section,
                children: [
                  _hoursChart(),
                  _estimateChart(height: max(220, half * 7 / 12 - 52)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150, spacing: 8, children: stats);

  List<HologramStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      HologramStat(
        label: w.weekTotal,
        value: w.duration(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => HologramStatTrend.up,
          _ => HologramStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      HologramStat(
        label: w.averageDay,
        value: w.duration(average),
        footnote: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  HologramStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => HologramStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      footnote: w.finishedTasks,
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HologramSectionHeader(Text(title), ruled: false),
      HologramCard(child: chart),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      HologramHeatmap(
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
      spacing: _gap,
      children: [
        if (c.measuredTasks.isEmpty)
          Text(w.noMeasuredTasks, style: theme.textTheme.secondary)
        else ...[
          Text(w.estimateAndActualHelp, style: theme.textTheme.secondary),
          HologramScatterChart(
            semanticLabel: w.estimateAndActual,
            height: height,
            series: [
              for (final s in c.estimateSeries)
                HologramScatterSeries(s.label, [
                  for (final p in s.points)
                    if (p.y case final y?) (p.x, y),
                ]),
            ],
            formatX: (minutes) => w.duration(minutes.round()),
            valueFormat: w.minutesFormat,
            semanticSummary: c.estimateSpoken,
          ),
        ],
      ],
    ),
  );
}
