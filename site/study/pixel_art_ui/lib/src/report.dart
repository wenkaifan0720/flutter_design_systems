part of '../stint_pixel_art.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them, on a
  /// page [width] art pixels wide.
  Widget _report(int width, {required bool wide}) {
    final estimate = _estimateStat();
    // Each chart's window, less the window's own sides.
    final plot = (wide ? (width - 8) ~/ 2 : width) - 16;
    final hours = _hoursChart(plot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: wide
          ? [
              _stats([..._weekStats(), ?estimate]),
              const PixelGapY(8),
              StintColumns(
                minWidth: 300 * em,
                spacing: grid.art(8),
                children: [hours, _estimateChart(height: 132)],
              ),
            ]
          : [
              _stats(_weekStats()),
              const PixelGapY(8),
              hours,
              const PixelGapY(8),
              if (estimate != null) ...[estimate, const PixelGapY(8)],
              _estimateChart(height: 110),
            ],
    );
  }

  Widget _stats(List<Widget> stats) =>
      StintColumns(minWidth: 150 * em, spacing: grid.art(8), children: stats);

  List<PixelStat> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      PixelStat(
        label: w.weekTotal,
        value: w.duration(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => PixelStatTrend.up,
          _ => PixelStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      PixelStat(
        label: w.averageDay,
        value: w.duration(average),
        footnote: w.overDays(days),
      ),
    ];
  }

  /// How many finished tasks held their estimate, once there is one to count.
  PixelStat? _estimateStat() => switch (c.measuredTasks.length) {
    0 => null,
    final all => PixelStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      footnote: w.finishedTasks,
    ),
  };

  Widget _chartCard(String title, List<Widget> children) => PixelCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: PixelText(
            title,
            style: theme.textTheme.label.copyWith(color: theme.colors.text),
          ),
        ),
        const PixelGapY(4),
        ...children,
      ],
    ),
  );

  Widget _hoursChart(int plot) {
    final hours = c.hoursGrid;
    return _chartCard(w.hoursWorked, [
      PixelHeatmap(
        semanticLabel: w.hoursWorked,
        semanticSummary: c.hoursSpoken,
        values: hours.minutes,
        min: 0,
        max: 60,
        // As large as fit beside the days' names: the chart makes the squares
        // smaller where they don't.
        cell: math.max(9, plot ~/ hours.hours.length),
        rowLabels: hours.days,
        columnLabels: hours.hours,
        valueFormat: w.minutesFormat,
      ),
    ]);
  }

  Widget _estimateChart({required int height}) {
    final muted = theme.textTheme.caption.copyWith(
      color: theme.colors.textMuted,
    );
    return _chartCard(w.estimateAndActual, [
      if (c.measuredTasks.isEmpty)
        PixelText(w.noMeasuredTasks, style: muted)
      else ...[
        PixelText(w.estimateAndActualHelp, style: muted),
        const PixelGapY(4),
        PixelScatterChart(
          semanticLabel: w.estimateAndActual,
          semanticSummary: c.estimateSpoken,
          formatX: (hours) => w.duration((hours * 60).round()),
          height: height,
          series: [
            for (final s in c.estimateSeries)
              PixelScatterSeries(s.label, [
                for (final p in s.points)
                  if (p.y case final y?) (p.x / 60, y / 60),
              ]),
          ],
          valueFormat: w.hoursFormat,
        ),
      ],
    ]);
  }
}
