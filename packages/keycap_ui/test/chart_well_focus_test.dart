import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

Widget _app(Widget chart, {Brightness brightness = Brightness.light}) =>
    KeycapApp(
      brightness: brightness,
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(width: 420, child: chart),
        ),
      ),
    );

// The chart's well and what paints under it.
Finder _under() => find
    .ancestor(of: find.byType(KeycapWell), matching: find.byType(CustomPaint))
    .first;

CustomPainter? _light(WidgetTester tester) =>
    tester.widget<CustomPaint>(_under()).painter;

// Keycap's backlight for focus: the lighter of the focus and accent colours.
Color _focusLight(WidgetTester tester) {
  final c = KeycapTheme.of(tester.element(find.byType(KeycapWell))).colors;
  final accent = c.accent.top;
  final light = accent.computeLuminance() > c.focus.computeLuminance()
      ? accent
      : c.focus;
  return light.withValues(alpha: 0.75);
}

const _line = KeycapLineChart(
  labels: ['1', '2', '3', '4'],
  series: [
    KeycapChartSeries('Load', [90, 100, 94, 106]),
  ],
  semanticLabel: 'Load',
);

const _donut = KeycapDonutChart(
  slices: [('Rent', 40), ('Food', 25), ('Other', 35)],
  semanticLabel: 'Spending',
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a Tab onto a chart lights the well from under its foot, '
        'with no line round it (${brightness.name})', (tester) async {
      await tester.pumpWidget(_app(_line, brightness: brightness));
      await tester.pumpAndSettle();
      expect(_light(tester), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_light(tester), isNotNull);
      final light = _focusLight(tester);
      expect(
        tester.renderObject(_under()),
        paints
          // The look's one foot light (KeycapFootLight): a soft spill, then the
          // deeper light along the front.
          ..path(color: light.withValues(alpha: light.a * 0.4))
          ..path(color: light),
      );
      // The well keeps its own edge: no band lights inside it.
      expect(
        tester.widget<KeycapWell>(find.byType(KeycapWell)).borderColor,
        isNull,
      );

      // Tab on past the chart: the light goes with the focus.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(_light(tester), isNull);
    });
  }

  testWidgets("a press doesn't light the well; the next key does", (
    tester,
  ) async {
    await tester.pumpWidget(_app(_line));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(KeycapLineChart));
    await tester.pumpAndSettle();
    expect(_light(tester), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_light(tester), isNotNull);
  });

  testWidgets("a donut's well lights from under on a Tab too", (tester) async {
    await tester.pumpWidget(_app(_donut));
    await tester.pumpAndSettle();
    expect(_light(tester), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_light(tester), isNotNull);
    expect(
      tester.widget<KeycapWell>(find.byType(KeycapWell)).borderColor,
      isNull,
    );
  });
}
