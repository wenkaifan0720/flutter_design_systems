// Polariscope's own figures, in a language with digits of its own.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/program.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  // The colours are a shader's: without it nothing is lit.
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await warmUpPolariscope();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });
  testFigures(
    app: (child, {required brightness, required locale}) => PolariscopeApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: polariscopeLoadFonts,
    parts: {
      'one-time code': () => const PolariscopeOtpField(semanticLabel: 'Code'),
      'line chart': () => const PolariscopeLineChart(
        series: [
          RawChartSeries(
            label: 'Photos',
            points: [
              RawChartPoint(0, 1),
              RawChartPoint(1, 3),
              RawChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const PolariscopeAreaChart(
        series: [
          RawChartSeries(
            label: 'Photos',
            points: [
              RawChartPoint(0, 1),
              RawChartPoint(1, 3),
              RawChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const PolariscopeBarChart(
        series: [
          RawChartSeries(
            label: 'Photos',
            points: [
              RawChartPoint(0, 1),
              RawChartPoint(1, 3),
              RawChartPoint(2, 2),
            ],
          ),
        ],
        categories: ['Mon', 'Tue', 'Wed'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const PolariscopeScatterChart(
        series: [
          RawChartSeries(
            label: 'Photos',
            points: [
              RawChartPoint(0, 1),
              RawChartPoint(1, 3),
              RawChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const PolariscopeDonutChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const PolariscopeGauge(value: .4),
      'heatmap': () => const PolariscopeHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'avatar group': () => const PolariscopeAvatarGroup(
        max: 3,
        children: [
          PolariscopeAvatar(initials: 'AD'),
          PolariscopeAvatar(initials: 'BL'),
          PolariscopeAvatar(initials: 'CM'),
          PolariscopeAvatar(initials: 'DR'),
          PolariscopeAvatar(initials: 'EY'),
          PolariscopeAvatar(initials: 'FB'),
        ],
      ),
      'meter': () =>
          const PolariscopeMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const PolariscopeMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () =>
          PolariscopeNumberField(value: 12, onChanged: (_) {}),
      'rating': () => PolariscopeRating(value: 3, onChanged: (_) {}),
      'range slider': () => PolariscopeRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'pagination': () =>
          PolariscopePagination(page: 2, count: 12, onChanged: (_) {}),
      'step progress': () => const PolariscopeStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        current: 1,
      ),
      'slider': () => PolariscopeSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'counter': () => const PolariscopeCounter(value: 1284),
    },
  );
}
