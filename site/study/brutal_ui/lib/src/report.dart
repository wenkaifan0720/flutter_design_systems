part of '../stint_brutal.dart';

extension _Report on _StudioState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: half == null
          ? [
              _stats(_weekStats()),
              _hoursChart(),
              ?estimate,
              _estimateChart(height: 220),
            ]
          : [
              _stats([..._weekStats(), ?estimate]),
              _Columns(
                first: _hoursChart(),
                second: _estimateChart(
                  height: math.max(220, half * 7 / 12 - 31),
                ),
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150, spacing: 12, children: stats);

  List<BrutalStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      BrutalStat(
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
      BrutalStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        footnote: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  BrutalStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => BrutalStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      footnote: w.finishedTasks,
    ),
  };

  Widget _chartBlock(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [BrutalSectionHeader(Text(title)), chart],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartBlock(
      w.hoursWorked,
      BrutalHeatmap(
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

  Widget _estimateChart({required double height}) => _chartBlock(
    w.estimateAndActual,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (c.measuredTasks.isEmpty)
          Text(
            w.noMeasuredTasks,
            style: context.brutalTheme.textTheme.secondary,
          )
        else ...[
          Text(
            w.estimateAndActualHelp,
            style: context.brutalTheme.textTheme.secondary,
          ),
          BrutalScatter(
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
