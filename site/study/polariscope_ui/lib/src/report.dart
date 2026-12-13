part of '../stint_polariscope.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them, on a
  /// page [width] wide.
  Widget _report(double width, {required bool wide}) {
    final estimate = _estimateStat();
    final hours = _hoursChart();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: wide
          ? [
              _stats([..._weekStats(), ?estimate]),
              const SizedBox(height: 16),
              StintColumns(
                minWidth: 300 * em,
                spacing: 16.0,
                children: [hours, _estimateChart(height: 264)],
              ),
            ]
          : [
              _stats(_weekStats()),
              const SizedBox(height: 16),
              hours,
              const SizedBox(height: 16),
              if (estimate != null) ...[estimate, const SizedBox(height: 16)],
              _estimateChart(height: 220),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150 * em, spacing: 16.0, children: stats);

  List<PolariscopeStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      PolariscopeStat(
        label: w.weekTotal,
        value: w.duration(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => PolariscopeStatTrend.up,
          _ => PolariscopeStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      PolariscopeStat(
        label: w.averageDay,
        value: w.duration(average),
        footnote: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  PolariscopeStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => PolariscopeStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      footnote: w.finishedTasks,
    ),
  };

  Widget _chartCard(String title, List<Widget> children) => PolariscopeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.label.copyWith(color: theme.colors.ink),
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  Widget _hoursChart() {
    final hours = c.hoursGrid;
    return _chartCard(w.hoursWorked, [
      PolariscopeHeatmap(
        semanticLabel: w.hoursWorked,
        semanticSummary: c.hoursSpoken,
        values: hours.minutes,
        min: 0,
        max: 60,
        rowLabels: hours.days,
        columnLabels: hours.hours,
        formatValue: (minutes) => w.duration(minutes.round()),
      ),
    ]);
  }

  Widget _estimateChart({required double height}) {
    final muted = theme.textTheme.caption.copyWith(color: theme.colors.inkSoft);
    return _chartCard(w.estimateAndActual, [
      if (c.measuredTasks.isEmpty)
        Text(w.noMeasuredTasks, style: muted)
      else ...[
        Text(w.estimateAndActualHelp, style: muted),
        const SizedBox(height: 8),
        PolariscopeScatterChart(
          semanticLabel: w.estimateAndActual,
          semanticSummary: c.estimateSpoken,
          formatX: (hours) => w.duration((hours * 60).round()),
          formatY: (hours) => w.duration((hours * 60).round()),
          height: height,
          series: [
            for (final s in c.estimateSeries)
              PolariscopeChartSeries(
                label: s.label,
                points: [
                  for (final p in s.points)
                    if (p.y case final y?)
                      PolariscopeChartPoint(p.x / 60, y / 60),
                ],
              ),
          ],
        ),
      ],
    ]);
  }
}
