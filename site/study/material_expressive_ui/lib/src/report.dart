part of '../stint_material_expressive.dart';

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
              if (estimate != null) _stats([estimate]),
              _estimateChart(height: 220),
            ]
          : [
              _stats([..._weekStats(), ?estimate]),
              StintColumns(
                minWidth: 300,
                spacing: 16,
                children: [
                  _hoursChart(),
                  _estimateChart(height: math.max(220, half * 7 / 12 - 30)),
                ],
              ),
            ],
    );
  }

  Widget _stats(List<Widget> stats) => StintColumns(
    minWidth: 150,
    spacing: 8,
    children: [
      for (final stat in stats)
        ExpressiveCard(padding: const EdgeInsets.all(16), child: stat),
    ],
  );

  List<ExpressiveStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      ExpressiveStat(
        label: Text(w.weekTotal),
        value: total,
        format: (minutes) => w.duration(minutes.round()),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => ExpressiveTrend.up,
          _ => ExpressiveTrend.down,
        },
        // Under the change: beside it, the line is cut on a phone.
        footnote: change == 0 ? null : w.weekBefore,
      ),
      ExpressiveStat(
        label: Text(w.averageDay),
        value: average,
        format: (minutes) => w.duration(minutes.round()),
        footnote: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  ExpressiveStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => ExpressiveStat(
      label: Text(w.withinEstimate),
      value: c.withinEstimate,
      format: (kept) => w.countOf(kept.round(), all),
      footnote: w.finishedTasks,
    ),
  };

  Widget _chartCard(String title, Widget chart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      _Heading(title),
      ExpressiveCard(padding: const EdgeInsets.all(16), child: chart),
    ],
  );

  Widget _hoursChart() {
    final grid = c.hoursGrid;
    return _chartCard(
      w.hoursWorked,
      ExpressiveHeatmap(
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
      spacing: 12,
      children: [
        Text(
          w.estimateAndActualHelp,
          style: theme.type.bodyMedium.copyWith(
            color: theme.colors.onSurfaceVariant,
          ),
        ),
        ExpressiveScatterChart(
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
