part of '../stint_studio.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them: side by
  /// side, each [half] wide, or one under the other when it is null.
  Widget _report({double? half}) {
    final estimate = _estimateStat();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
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
                spacing: 24,
                children: [
                  _hoursChart(),
                  _estimateChart(height: math.max(220, half * 7 / 12 - 48)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150, spacing: 12, children: stats);

  List<StudioStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      StudioStat(
        label: w.weekTotal,
        value: w.duration(total),
        valueParts: w.durationParts(total),
        delta: change == 0 ? null : w.duration(change.abs()),
        deltaUp: change > 0,
        detail: change == 0 ? null : w.weekBefore,
      ),
      StudioStat(
        label: w.averageDay,
        value: w.duration(average),
        valueParts: w.durationParts(average),
        detail: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  StudioStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => StudioStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      detail: w.finishedTasks,
    ),
  };

  Widget _chartPanel(String title, Widget chart) => StudioPanel(
    padding: const EdgeInsets.all(StudioSpacing.regular),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: StudioSpacing.medium,
      children: [
        // The legend alone, as the stat tiles above start: a section's
        // header keeps room over it for a page.
        Semantics(
          header: true,
          child: StudioLegend(Text(title), maxLines: null),
        ),
        chart,
      ],
    ),
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartPanel(
      w.hoursWorked,
      StudioHeatmap(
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

  Widget _estimateChart({required double height}) => _chartPanel(
    w.estimateAndActual,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          w.estimateAndActualHelp,
          style: rack.textTheme.body.copyWith(color: rack.colors.legendMuted),
        ),
        StudioScatterChart(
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
