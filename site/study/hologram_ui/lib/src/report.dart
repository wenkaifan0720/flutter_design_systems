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

  // The card reaches down to its row's height, so the cards of one row end
  // level; the chart keeps its own height at its top.
  Widget _chartCard(String title, Widget chart) => _FillDown(
    children: [
      HologramSectionHeader(Text(title), ruled: false),
      HologramCard(
        child: Align(alignment: Alignment.topCenter, child: chart),
      ),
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
          // In hours, so the scale steps by a half hour or an hour.
          HologramScatterChart(
            semanticLabel: w.estimateAndActual,
            height: height,
            series: [
              for (final s in c.estimateSeries)
                HologramScatterSeries(s.label, [
                  for (final p in s.points)
                    if (p.y case final y?) (p.x / 60, y / 60),
                ]),
            ],
            formatX: (hours) => w.duration((hours * 60).round()),
            valueFormat: w.hoursFormat,
            semanticSummary: c.estimateSpoken,
          ),
        ],
      ],
    ),
  );
}

/// [children] one under another, the last reaching down so that together
/// they are as tall as they are asked to be at least: a chart's card in a
/// row of panes as tall as the tallest. A [Column] can't: its height is
/// unbounded there, so it has no room to share out.
class _FillDown extends MultiChildRenderObjectWidget {
  const _FillDown({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillDown();
}

class _FillDownData extends ContainerBoxParentData<RenderBox> {}

class _RenderFillDown extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FillDownData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FillDownData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FillDownData) child.parentData = _FillDownData();
  }

  double _sum(double Function(RenderBox child) height) =>
      getChildrenAsList().fold(0, (sum, child) => sum + height(child));

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (widest, child) => max(widest, child.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (widest, child) => max(widest, child.getMaxIntrinsicWidth(height)),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sum((child) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _sum((child) => child.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final each = BoxConstraints.tightFor(width: constraints.maxWidth);
    return constraints.constrain(
      Size(
        constraints.maxWidth,
        _sum((child) => child.getDryLayout(each).height),
      ),
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final children = getChildrenAsList();
    var y = 0.0;
    for (final (i, child) in children.indexed) {
      final last = i == children.length - 1;
      child.layout(
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          minHeight: last ? max(0, constraints.minHeight - y) : 0,
        ),
        parentUsesSize: true,
      );
      (child.parentData! as _FillDownData).offset = Offset(0, y);
      y += child.size.height;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
