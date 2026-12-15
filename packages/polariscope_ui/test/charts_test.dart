import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

const _focus = PolariscopeChartSeries(
  label: 'Focus',
  points: [
    PolariscopeChartPoint(0, 3),
    PolariscopeChartPoint(1, 4.5),
    PolariscopeChartPoint(2, 0),
    PolariscopeChartPoint(3, null),
    PolariscopeChartPoint(4, 3.5),
  ],
);

const _meetings = PolariscopeChartSeries(
  label: 'Meetings',
  points: [
    PolariscopeChartPoint(0, 1),
    PolariscopeChartPoint(1, 2),
    PolariscopeChartPoint(2, 2.5),
    PolariscopeChartPoint(3, 1),
    PolariscopeChartPoint(4, 0.5),
  ],
);

void _size(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(900, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('a donut draws its slices right to left too', (tester) async {
    for (final rtl in [false, true]) {
      await tester.pumpWidget(
        host(
          const Center(
            child: PolariscopeDonutChart(
              semanticLabel: 'Hours',
              slices: [
                PolariscopePieSlice(label: 'Focus', value: 12),
                PolariscopePieSlice(label: 'Meetings', value: 8),
                PolariscopePieSlice(label: 'Admin', value: 4),
              ],
            ),
          ),
          rtl: rtl,
        ),
      );
      await tester.pumpAndSettle();
      final arcs = find.descendant(
        of: find.byType(PolariscopeDonutChart),
        matching: find.byWidgetPredicate(
          (w) =>
              w is CustomPaint && w.painter.runtimeType.toString() == '_Arcs',
        ),
      );
      expect(
        arcs,
        paints
          ..arc()
          ..arc()
          ..arc(),
        reason: rtl ? 'right to left' : 'left to right',
      );
    }
  });

  testWidgets('every chart lays out, at 100% and 200% text, both ways', (
    tester,
  ) async {
    _size(tester);
    for (final (scale, rtl) in [(1.0, false), (2.0, true)]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const PolariscopeLineChart(
                    semanticLabel: 'Hours',
                    categories: _days,
                    series: [_focus, _meetings],
                  ),
                  const PolariscopeAreaChart(
                    semanticLabel: 'Hours',
                    categories: _days,
                    series: [_focus],
                  ),
                  const PolariscopeBarChart(
                    semanticLabel: 'Hours',
                    categories: _days,
                    series: [_focus, _meetings],
                  ),
                  const PolariscopeScatterChart(
                    semanticLabel: 'Sessions',
                    series: [_meetings],
                  ),
                  const PolariscopeSparkline(
                    values: [3, 4, null, 5, 4, 6],
                    semanticLabel: 'Focus, rising',
                  ),
                  const PolariscopeDonutChart(
                    semanticLabel: 'Time by kind',
                    slices: [
                      PolariscopePieSlice(label: 'Focus', value: 14),
                      PolariscopePieSlice(label: 'Meetings', value: 7),
                      PolariscopePieSlice(label: 'Admin', value: 3),
                    ],
                    center: Text('24 h'),
                  ),
                  const PolariscopeGauge(
                    value: 0.72,
                    high: 0.8,
                    semanticLabel: 'Weekly goal',
                    label: Text('of goal'),
                  ),
                  // A small dial: its readout is set smaller to fit.
                  const PolariscopeGauge(
                    value: 31.5,
                    max: 40,
                    size: 64,
                    semanticLabel: 'Week',
                    label: Text('of 40 hours'),
                  ),
                  PolariscopeHeatmap(
                    semanticLabel: 'Focus by hour',
                    rowLabels: _days,
                    columnLabels: [for (var h = 8; h < 18; h++) '$h'],
                    values: [
                      for (var d = 0; d < 5; d++)
                        [
                          for (var h = 0; h < 10; h++)
                            h == 3 ? null : (d + h) % 6,
                        ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          textScale: scale,
          rtl: rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a hover picks a value: readout and a load on the plate', (
    tester,
  ) async {
    _size(tester);
    PolariscopeChartPointRef? picked;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 520,
          child: PolariscopeBarChart(
            semanticLabel: 'Hours',
            categories: _days,
            series: const [_focus],
            onActivePointChanged: (p) => picked = p,
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(PolariscopeBarChart));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(Offset(box.left + box.width * 0.36, box.center.dy));
    await tester.pumpAndSettle();
    expect(picked, isNotNull);
    expect(find.text('Focus'), findsOneWidget);
  });

  testWidgets('arrow keys move through a line chart', (tester) async {
    _size(tester);
    final seen = <int?>[];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 520,
          child: PolariscopeLineChart(
            semanticLabel: 'Hours',
            categories: _days,
            series: const [_focus],
            onActivePointChanged: (p) => seen.add(p?.index),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(seen.whereType<int>(), isNotEmpty);
  });

  testWidgets('a short plot at large text names fewer of its rules', (
    tester,
  ) async {
    _size(tester);
    final plot = find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Painter',
    );
    Future<int> words(double height) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 520,
            child: PolariscopeLineChart(
              semanticLabel: 'Hours',
              categories: _days,
              series: const [_focus],
              height: height,
            ),
          ),
          textScale: 2,
        ),
      );
      var n = 0;
      expect(
        plot,
        paints..everything((method, _) {
          if (method == #drawParagraph) n++;
          return true;
        }),
      );
      return n;
    }

    expect(await words(140), lessThan(await words(420)));
  });

  testWidgets('an empty chart says so in its plot', (tester) async {
    _size(tester);
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 520,
          child: PolariscopeLineChart(
            semanticLabel: 'Hours',
            series: [PolariscopeChartSeries(label: 'Focus', points: [])],
            emptyLabel: 'No sessions yet',
          ),
        ),
      ),
    );
    expect(find.text('No sessions yet'), findsOneWidget);
  });

  // A chart's focus shows from the first Tab, before the keys pick a value:
  // the analyser turns over its plate (a donut's ring).
  for (final (name, chart) in <(String, Widget)>[
    (
      'a line chart',
      const PolariscopeLineChart(
        semanticLabel: 'Hours',
        categories: _days,
        series: [_focus],
      ),
    ),
    (
      'a heatmap',
      PolariscopeHeatmap(
        semanticLabel: 'Focus by hour',
        rowLabels: _days,
        columnLabels: const ['8', '9', '10'],
        values: [
          for (var r = 0; r < _days.length; r++) [1.0, 2.0, 3.0],
        ],
      ),
    ),
    (
      'a donut',
      const PolariscopeDonutChart(
        semanticLabel: 'Hours',
        slices: [
          PolariscopePieSlice(label: 'Focus', value: 12),
          PolariscopePieSlice(label: 'Meetings', value: 8),
        ],
      ),
    ),
  ]) {
    testWidgets('$name shows the keyboard\'s focus before a value is picked', (
      tester,
    ) async {
      _size(tester);
      await tester.pumpWidget(host(SizedBox(width: 520, child: chart)));
      double tint() => tester
          .renderObjectList<RenderPolariscopeSurface>(
            find.descendant(
              of: find.byWidget(chart),
              matching: find.byType(PolariscopeSurface),
            ),
          )
          .map((s) => s.stress?.focus ?? 0)
          .fold(0.0, (a, b) => a > b ? a : b);
      expect(tint(), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(tint(), 1);
    });
  }
}
