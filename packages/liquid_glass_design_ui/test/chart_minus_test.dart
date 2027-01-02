import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawScaleTick;

import 'scene.dart';

// The words of the scale's ticks, which are painted.
List<String> _ticks(WidgetTester t, Type chart) {
  for (final paint in t.widgetList<CustomPaint>(
    find.descendant(of: find.byType(chart), matching: find.byType(CustomPaint)),
  )) {
    final painter = paint.painter as dynamic;
    try {
      // A painter of the package's own.
      // ignore: avoid_dynamic_calls
      final all = chart == GlassHeatmap ? painter.ticks : painter.yTicks;
      final ticks = all as List<RawScaleTick>;
      if (ticks.isNotEmpty) return [for (final tick in ticks) tick.label];
    } on NoSuchMethodError {
      continue;
    }
  }
  return const [];
}

void main() {
  SceneBinding.instance;

  // Measured on Apple's charts: a hyphen in English and German, the longer minus in Swedish.
  for (final (language, four, half) in [
    ('en', '-4', '-2.50'),
    ('de', '-4', '-2,50'),
    ('sv', '−4', '−2,50'),
  ]) {
    testWidgets(
      'a chart writes the minus of the language ($language) on its scale and in its callout, and leaves that of the app',
      (t) async {
        await ready(t);
        for (final (format, tick, said) in [
          (null, four, four),
          (
            const RawChartValueFormat(prefix: '- −', suffix: ' −C'),
            '- −$four −C',
            '- −$four −C',
          ),
          (
            RawChartValueFormat.custom((_, figure, _) => '${figure}k'),
            '${four}k',
            '${four}k',
          ),
          (const RawChartValueFormat(fractionDigits: 2), null, half),
        ]) {
          final value = tick == null ? -2.5 : -4.0;
          for (final (chart, type) in [
            (
              GlassBarChart(
                semanticLabel: 'Warmth',
                categories: const ['Night'],
                series: [
                  GlassChartSeries(label: 'Warmth', values: [value]),
                ],
                valueFormat: format,
              ),
              GlassBarChart,
            ),
            (
              GlassHeatmap(
                semanticLabel: 'Warmth',
                rowLabels: const ['Night'],
                columnLabels: const ['One', 'Two', 'Three'],
                values: [
                  [0, value, 0],
                ],
                valueFormat: format,
              ),
              GlassHeatmap,
            ),
          ]) {
            final why = '$type, $format';
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(
              Localizations(
                locale: Locale(language),
                delegates: const [
                  RawWidgetsLocalizations.delegate,
                  DefaultWidgetsLocalizations.delegate,
                ],
                child: stage(SizedBox(width: 400, height: 220, child: chart)),
              ),
            );
            await t.pumpAndSettle();
            if (tick != null) {
              expect(_ticks(t, type), contains(tick), reason: why);
            }
            final finger = await t.startGesture(t.getCenter(find.byType(type)));
            await t.pump(const Duration(milliseconds: 150));
            expect(
              [
                for (final words in t.renderObjectList<RenderParagraph>(
                  find.descendant(
                    of: find.byType(GlassChartCallout),
                    matching: find.byType(RichText),
                  ),
                ))
                  words.text.toPlainText(),
              ],
              contains(said),
              reason: why,
            );
            await finger.up();
            await t.pump();
          }
        }
      },
    );
  }
}
