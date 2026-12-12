part of '../stint_terminal.dart';

extension _Report on _ConsoleState {
  /// The figures of a weekly review over the two charts behind them.
  Widget _report() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.termGrid.cellWidth,
    children: [
      StintColumns(
        minWidth: 160,
        spacing: context.termGrid.cellWidth,
        children: [..._weekStats(), ?_estimateStat()],
      ),
      StintColumns(
        minWidth: 320,
        spacing: context.termGrid.cellWidth,
        children: [_hoursChart(), _estimateChart()],
      ),
    ],
  );

  List<TermStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      TermStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        delta: change == 0 ? null : w.duration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      TermStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        detail: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  TermStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => TermStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      detail: w.finishedTasks,
    ),
  };

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return TermPane(
      title: Text(w.hoursWorked),
      child: TermHeatmap(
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

  Widget _estimateChart() => TermPane(
    title: Text(w.estimateAndActual),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(w.estimateAndActualHelp, style: ink.dimStyle),
        TermScatterChart(
          semanticLabel: w.estimateAndActual,
          height: 220,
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
