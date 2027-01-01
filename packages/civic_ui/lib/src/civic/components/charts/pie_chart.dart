import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/chart_look.dart';
import '../../parts/content.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A slice of a [CivicPieChart].
@immutable
class CivicPieSlice {
  /// A slice with [label] and [value].
  const CivicPieSlice(this.label, this.value);

  /// The name.
  final String label;

  /// The value; below 0 it counts as 0.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is CivicPieSlice && other.label == label && other.value == value;

  @override
  int get hashCode => Object.hash(label, value);
}

/// A pie chart, with the name, value and percentage of each slice beside it, or
/// below it in a narrow space.
///
/// Use it for a few slices; the colours repeat after four. For more, use a
/// [CivicBarChart] or a table.
///
/// A "Show data table" button under the chart shows the values as a table.
///
/// ```dart
/// CivicPieChart(
///   title: Text('Permits by kind'),
///   slices: const [
///     CivicPieSlice('Resident', 1240),
///     CivicPieSlice('Visitor', 610),
///     CivicPieSlice('Business', 150),
///   ],
/// )
/// ```
class CivicPieChart extends StatefulWidget {
  /// A pie chart with [slices].
  const CivicPieChart({
    super.key,
    required this.title,
    required this.slices,
    this.summary,
    this.valueLabel,
    this.labelHeader,
    this.valueHeader,
    this.shareHeader,
    this.size = 200,
    this.focusNode,
    this.style,
  });

  /// The title, also for a screen reader.
  final Widget title;

  /// A sentence below the title about what the chart shows.
  final Widget? summary;

  /// The slices, in order from the top.
  final List<CivicPieSlice> slices;

  /// Writes a value, such as "€1,240"; a number in the app's language when
  /// null.
  final String Function(double value)? valueLabel;

  /// The heading of the table's first column, such as "Month".
  final String? labelHeader;

  /// The heading of the table's column with the values.
  final String? valueHeader;

  /// The heading of the table's column with the percentages.
  final String? shareHeader;

  /// The width and height of the pie. It grows with the user's text size, up to
  /// 1.5 times.
  final double size;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [CivicThemeData.pieChartStyle].
  ///
  /// Uses only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  State<CivicPieChart> createState() => _CivicPieChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('summary', summary, defaultValue: null))
      ..add(IntProperty('slices', slices.length))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null))
      ..add(StringProperty('valueHeader', valueHeader, defaultValue: null))
      ..add(StringProperty('shareHeader', shareHeader, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 200))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicPieChartState extends State<CivicPieChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final CivicPieChart(
      :title,
      :summary,
      :slices,
      :valueLabel,
      :labelHeader,
      :valueHeader,
      :shareHeader,
      :size,
      :focusNode,
      :style,
    ) = widget;
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.pieChartStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    String say(double v) => valueLabel?.call(v) ?? l.formatFigure(v);
    final total = slices.fold(0.0, (sum, s) => sum + math.max(0, s.value));
    String share(double v) =>
        l.formatPercent(total == 0 ? 0 : math.max(0, v) / total);
    final looks = [
      for (var i = 0; i < slices.length; i++) CivicSeriesLook.of(t, i),
    ];
    final data = [
      for (final s in slices) RawPieSlice(label: s.label, value: s.value),
    ];
    // An app's size asks the pie's square.
    final across = civicAsksSize(so)
        ? civicAskedSize(so, Size.square(size)).shortestSide
        : size * scaler.scale(1).clamp(1.0, 1.5);
    Widget pie(VoidCallback showTable) => SizedBox.square(
      dimension: across,
      child: RawPieChart(
        slices: data,
        semanticLabel: civicTextOf(title) ?? '',
        formatValue: say,
        focusNode: focusNode,
        onShowTable: showTable,
        onActiveSliceChanged: (i) {
          if (mounted && i != _active) setState(() => _active = i);
        },
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.all(CivicSpacing.s8),
        builder: (context, pie) => CustomPaint(
          size: pie.size,
          painter: _PiePainter(pie: pie, looks: looks, t: t),
        ),
      ),
    );
    final words = text.body
        .merge(so.textStyle)
        .copyWith(
          color: so.foregroundColor ?? t.textPrimary,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        );
    final firstLine = scaler.scale(words.fontSize!) * (words.height ?? 1.2);
    final key = ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s12,
        children: [
          for (final (i, s) in slices.indexed)
            _KeyRow(
              marked: _active == i,
              children: [
                // Centred on the words' first line, at any text size.
                SizedBox(
                  height: firstLine,
                  child: Center(
                    widthFactor: 1,
                    child: CivicSeriesSample(look: looks[i], line: false),
                  ),
                ),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: s.label,
                          style: TextStyle(fontWeight: text.label.fontWeight),
                        ),
                        TextSpan(
                          text:
                              '${l.listSeparator}${say(s.value)}'
                              '${l.listSeparator}${share(s.value)}',
                        ),
                      ],
                    ),
                    style: words,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
    return CivicChartFrame(
      title: title,
      summary: summary,
      chart: (showTable) => LayoutBuilder(
        builder: (context, box) => box.maxWidth < 480
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CivicSpacing.s16,
                children: [
                  Center(child: pie(showTable)),
                  key,
                ],
              )
            : Row(
                spacing: CivicSpacing.s32,
                children: [
                  pie(showTable),
                  Flexible(child: key),
                ],
              ),
      ),
      table: CivicChartTableView(
        label: civicTextOf(title) ?? '',
        headers: [labelHeader ?? '', valueHeader ?? '', shareHeader ?? ''],
        rows: [
          for (final s in slices) [s.label, say(s.value), share(s.value)],
        ],
        missing: l.emptyValueLabel,
      ),
    );
  }
}

/// A row of the legend, marked while its slice is picked.
class _KeyRow extends StatelessWidget {
  const _KeyRow({required this.marked, required this.children});

  final bool marked;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: marked ? 1 : 0,
      role: CivicMotionRole.state,
      effects: true,
      builder: (context, on, _) {
        final a = on.clamp(0.0, 1.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(
              t.secondaryFill.withValues(alpha: 0),
              t.secondaryFill,
              a,
            ),
            border: BorderDirectional(
              start: BorderSide(
                color: t.action.withValues(alpha: a),
                width: CivicMetrics.bar,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              CivicSpacing.s8,
              CivicSpacing.s4,
              CivicSpacing.s8,
              CivicSpacing.s4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CivicSpacing.s12,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({required this.pie, required this.looks, required this.t});

  final RawPieChartDetails pie;
  final List<CivicSeriesLook> looks;
  final CivicThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    // The keys' place before their first arrow is the first slice.
    final focused = pie.states.contains(WidgetState.focused);
    final picked = pie.active ?? (focused ? 0 : null);
    Path? ringed;
    for (final (i, s) in pie.slices.indexed) {
      if (s.sweepAngle.abs() < 0.0001) continue;
      // The picked slice stands out from the rest along its middle.
      final out = picked == i ? 6.0 : 0.0;
      // The gaps between the slices, and the stripes, show what the chart stands on.
      civicFillHatched(
        canvas,
        pie.slicePath(s, gap: 2, out: out),
        looks[i].color,
        looks[i].hatch,
      );
      if (focused && picked == i) ringed = pie.slicePath(s, out: out);
    }
    // The keys' focus on the slice they are on: the ink edge and the yellow
    // ring outside it.
    if (ringed != null) civicChartFocusRing(canvas, t, ringed);
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.pie != pie || old.t != t;
}
