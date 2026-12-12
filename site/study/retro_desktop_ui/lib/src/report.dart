part of '../stint_retro_desktop.dart';

extension _Report on _WorkspaceState {
  Widget _stats() {
    final (:total, :change, :average, :days) = c.weekReview;
    final measured = c.measuredTasks.length;
    return StintColumns(
      minWidth: 150,
      spacing: 8,
      children: [
        RetroDesktopStat(
          label: w.weekTotal,
          value: w.duration(total),
          valueParts: w.durationParts(total),
          delta: change == 0 ? null : w.duration(change.abs()),
          deltaUp: change > 0,
          detail: change == 0 ? null : w.weekBefore,
        ),
        RetroDesktopStat(
          label: w.averageDay,
          value: w.duration(average),
          valueParts: w.durationParts(average),
          detail: w.overDays(days),
        ),
        // Once there is a finished task to count.
        if (measured > 0)
          RetroDesktopStat(
            label: w.withinEstimate,
            value: w.countOf(c.withinEstimate, measured),
            detail: w.finishedTasks,
          ),
      ],
    );
  }

  Widget _hoursWindow() {
    final grid = c.hoursGrid;
    return RetroDesktopWindow(
      title: Text(w.hoursWorked),
      icon: const Icon(RetroDesktopGlyphs.calendarDays),
      child: data(
        () => RetroDesktopHeatmap(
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

  Widget _estimateWindow() => RetroDesktopWindow(
    title: Text(w.estimateAndActual),
    icon: const Icon(RetroDesktopGlyphs.listChecks),
    child: data(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(w.estimateAndActualHelp, style: desk.textTheme.meta),
          RetroDesktopScatterChart(
            semanticLabel: w.estimateAndActual,
            height: desk.desk ? 300 : 220,
            series: c.estimateSeries,
            formatX: (minutes) => w.duration(minutes.round()),
            valueFormat: w.minutesFormat,
            semanticSummary: c.estimateSpoken,
            emptyLabel: w.noMeasuredTasks,
          ),
        ],
      ),
    ),
  );
}
