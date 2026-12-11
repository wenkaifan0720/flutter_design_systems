// Focus shows for the keyboard only: a rating or a chart reached by Tab
// lights its ring (a chart's on the mark the keys are on), keeps the focus but drops the ring once the pointer is
// taken up, and lights it again at the next key.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApplianceApp(
      builder: (context, app) => ApplianceHost(child: app!),
      home: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  );
  await tester.pumpAndSettle();
}

// The focus colour a rating's frame draws, transparent when it shows none.
Color _ratingRing(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(ApplianceRating),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return ((box.decoration as BoxDecoration).border! as Border).top.color;
}

// The focus a chart's window draws: none, the keys' focus is on the mark.
Color _windowRing(WidgetTester tester, Finder chart) => tester
    .widget<ApplianceSurface>(
      find.descendant(of: chart, matching: find.byType(ApplianceSurface)).first,
    )
    .decoration
    .focus;

// Whether the primary focus is in [part].
bool _holdsFocus(WidgetTester tester, Finder part) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final target = tester.element(part);
  var inside = focused == target;
  focused.visitAncestorElements((e) {
    if (e == target) inside = true;
    return !inside;
  });
  return inside;
}

void main() {
  testWidgets('a rating shows its focus while the keyboard is in use', (
    tester,
  ) async {
    var stars = 2.0;
    await _show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ApplianceRating(
              value: stars,
              onChanged: (n) => setState(() => stars = n),
            ),
          ],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      _holdsFocus(tester, find.byType(ApplianceRating)),
      isTrue,
      reason: 'Tab reached it',
    );
    expect(_ratingRing(tester).a, greaterThan(0), reason: 'reached by Tab');
    // The pointer taken up: the focus stays, its ring goes.
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(
      _holdsFocus(tester, find.byType(ApplianceRating)),
      isTrue,
      reason: 'a tap beside it keeps the focus',
    );
    expect(_ratingRing(tester).a, 0, reason: 'the pointer is in use');
    // Away and back by the keyboard.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pumpAndSettle();
    expect(_ratingRing(tester).a, greaterThan(0), reason: 'reached by Tab');
  });

  for (final donut in [false, true]) {
    final name = donut ? 'a donut chart' : 'a line chart';
    testWidgets('$name shows its focus while the keyboard is in use', (
      tester,
    ) async {
      final chart = donut
          ? const ApplianceDonutChart(
              slices: [('Tea', 3), ('Coffee', 2)],
              semanticLabel: 'Drinks',
            )
          : const ApplianceLineChart(
              labels: ['Mon', 'Tue', 'Wed'],
              series: [
                ApplianceChartSeries('Cups', [2, 3, 1]),
              ],
              semanticLabel: 'Cups this week',
            );
      await _show(tester, chart);
      final found = find.byWidget(chart);
      final focus = ApplianceTheme.of(tester.element(found)).colors.focus;
      // The keys' ring, round the reading or the slice they are on: a line
      // of the focus colour.
      final ring = paints
        ..something((method, arguments) {
          final paint = arguments.isEmpty ? null : arguments.last;
          return (method == #drawCircle || method == #drawPath) &&
              paint is Paint &&
              paint.color.toARGB32() == focus.toARGB32() &&
              paint.style == PaintingStyle.stroke;
        });
      RenderObject plot() => tester.renderObject(
        find.descendant(
          of: found,
          matching: find.byType(donut ? RawPieChart : RawChart),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_holdsFocus(tester, found), isTrue, reason: 'Tab reached it');
      expect(plot(), ring, reason: 'by Tab');
      expect(_windowRing(tester, found).a, 0, reason: 'not round the window');
      // The pointer taken up: the focus stays, its ring goes.
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(
        _holdsFocus(tester, found),
        isTrue,
        reason: 'a tap beside it keeps the focus',
      );
      expect(plot(), isNot(ring), reason: 'the pointer is in use');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pumpAndSettle();
      expect(plot(), ring, reason: 'reached by Tab');
      expect(_windowRing(tester, found).a, 0, reason: 'not round the window');
    });
  }
}
