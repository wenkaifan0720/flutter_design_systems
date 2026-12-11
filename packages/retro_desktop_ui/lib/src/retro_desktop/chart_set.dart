// The chart rows' shared stems: a line, a bar, an area and a pie (the donut) chart, each the one plot
// (`RetroDesktopChart`) in its kind, so a developer reaches for the chart by the name every look gives it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'chart.dart';
import 'component_themes.dart';

/// Values over a run (days, months) as lines on paper, every gridline named at a round value; a press or the arrows
/// read a point.
///
/// ```dart
/// const RetroDesktopLineChart(semanticLabel: 'Visits', series: [RetroDesktopChartSeries('Visits', [9, 15, 22, 12])], labels: ['Mon', 'Tue', 'Wed', 'Thu'])
/// ```
class RetroDesktopLineChart extends StatelessWidget {
  /// Creates a [RetroDesktopLineChart].
  const RetroDesktopLineChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The chart's name, for a screen reader and its readout.
  final String semanticLabel;

  /// The lines, each a key entry.
  final List<RetroDesktopChartSeries> series;

  /// The run's names under the plot.
  final List<String> labels;

  /// The plot's height.
  final double height;

  /// A value's text; null uses the number.
  final String Function(double)? format;

  /// What the chart says, for a screen reader.
  final String? summary;

  /// Whether the values are still coming.
  final bool loading;

  /// Overrides this part's component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.line,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// Values side by side as bars, the series hatched apart, every gridline named at a round value.
///
/// ```dart
/// const RetroDesktopBarChart(semanticLabel: 'Files', series: [RetroDesktopChartSeries('Documents', [4, 8, 6, 12])], labels: ['Mon', 'Tue', 'Wed', 'Thu'])
/// ```
class RetroDesktopBarChart extends StatelessWidget {
  /// Creates a [RetroDesktopBarChart].
  const RetroDesktopBarChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The chart's name, for a screen reader and its readout.
  final String semanticLabel;

  /// The bars' series, each a key entry.
  final List<RetroDesktopChartSeries> series;

  /// The groups' names under the plot.
  final List<String> labels;

  /// The plot's height.
  final double height;

  /// A value's text; null uses the number.
  final String Function(double)? format;

  /// What the chart says, for a screen reader.
  final String? summary;

  /// Whether the values are still coming.
  final bool loading;

  /// Overrides this part's component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.bar,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A running amount as a line with the background under it tinted: storage used, a balance.
///
/// ```dart
/// const RetroDesktopAreaChart(semanticLabel: 'Disk used', series: [RetroDesktopChartSeries('Disk used', [12, 15, 21, 24, 30])], labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May'])
/// ```
class RetroDesktopAreaChart extends StatelessWidget {
  /// Creates a [RetroDesktopAreaChart].
  const RetroDesktopAreaChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The chart's name, for a screen reader and its readout.
  final String semanticLabel;

  /// The areas' series, each a key entry.
  final List<RetroDesktopChartSeries> series;

  /// The run's names under the plot.
  final List<String> labels;

  /// The plot's height.
  final double height;

  /// A value's text; null uses the number.
  final String Function(double)? format;

  /// What the chart says, for a screen reader.
  final String? summary;

  /// Whether the values are still coming.
  final bool loading;

  /// Overrides this part's component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.area,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// Shares of a whole as a ring, each share hatched apart, the total in its hole.
///
/// ```dart
/// const RetroDesktopPieChart(semanticLabel: 'Storage', series: [RetroDesktopChartSeries('Storage', [52, 28, 20])], labels: ['Documents', 'Pictures', 'Other'])
/// ```
class RetroDesktopPieChart extends StatelessWidget {
  /// Creates a [RetroDesktopPieChart].
  const RetroDesktopPieChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.height = 180,
    this.format,
    this.summary,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The chart's name, for a screen reader and its readout.
  final String semanticLabel;

  /// The shares: one series, a value per share.
  final List<RetroDesktopChartSeries> series;

  /// The shares' names.
  final List<String> labels;

  /// The ring's height.
  final double height;

  /// A value's text; null uses the number.
  final String Function(double)? format;

  /// What the chart says, for a screen reader.
  final String? summary;

  /// Whether the values are still coming.
  final bool loading;

  /// Overrides this part's component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => RetroDesktopChart(
    semanticLabel: semanticLabel,
    series: series,
    labels: labels,
    kind: RetroDesktopChartType.donut,
    height: height,
    format: format,
    summary: summary,
    loading: loading,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: const []))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}
