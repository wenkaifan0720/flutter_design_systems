part of '../stint_civic.dart';

extension _Report on _ServiceState {
  /// The figures of a weekly review over the two charts behind them, one
  /// under the other as the rest of the service's pages read.
  Widget _report() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 24,
    children: [
      _stats([..._weekStats(), ?_estimateStat()]),
      _hoursChart(),
      _estimateChart(),
    ],
  );

  Widget _stats(List<Widget> stats) => CivicCard(
    child: StintColumns(minWidth: 150, spacing: 24, children: stats),
  );

  List<CivicKeyFigure> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      CivicKeyFigure(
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
      CivicKeyFigure(
        label: Text(w.averageDay),
        value: Text(w.duration(average)),
        detail: Text(w.overDays(days)),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  CivicKeyFigure? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => CivicKeyFigure(
      label: Text(w.withinEstimate),
      value: Text(w.countOf(c.withinEstimate, all)),
      detail: Text(w.finishedTasks),
    ),
  };

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return CivicSummaryCard(
      title: Text(w.hoursWorked),
      child: _chart(
        CivicHeatmap(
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

  /// A chart's own space in its card, which keeps none above or below what
  /// it holds.
  Widget _chart(Widget chart) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: chart);

  Widget _estimateChart() => CivicSummaryCard(
    title: Text(w.estimateAndActual),
    child: _chart(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (c.measuredTasks.isEmpty)
            Text(w.noMeasuredTasks, style: context.civicText.bodySmall)
          else ...[
            Text(w.estimateAndActualHelp, style: context.civicText.bodySmall),
            CivicScatter(
              semanticLabel: w.estimateAndActual,
              height: 240,
              series: c.estimateSeries,
              formatX: (minutes) => w.duration(minutes.round()),
              valueFormat: w.minutesFormat,
              semanticSummary: c.estimateSpoken,
            ),
          ],
        ],
      ),
    ),
  );
}
