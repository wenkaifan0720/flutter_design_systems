part of '../stint_ledger.dart';

extension _Report on _BookState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 32,
      children: half == null
          ? [
              _stats(_weekStats()),
              _hoursChart(),
              ?estimate,
              _estimateChart(height: 220),
            ]
          : [
              _stats([..._weekStats(), ?estimate]),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 40,
                children: [
                  Expanded(child: _hoursChart()),
                  Expanded(
                    child: _estimateChart(
                      height: math.max(220, half * 7 / 12 - 52),
                    ),
                  ),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150, spacing: 24, children: stats);

  List<LedgerStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      LedgerStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        delta: change == 0 ? null : w.duration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      LedgerStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        detail: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  LedgerStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => LedgerStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      detail: w.finishedTasks,
    ),
  };

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return LedgerSection(
      head: LedgerHead(Text(w.hoursWorked)),
      child: LedgerHeatmap(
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

  Widget _estimateChart({required double height}) => LedgerSection(
    head: LedgerHead(Text(w.estimateAndActual)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          w.estimateAndActualHelp,
          style: ink.bodySmall.colored(ink.textSecondary),
        ),
        LedgerScatterChart(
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
