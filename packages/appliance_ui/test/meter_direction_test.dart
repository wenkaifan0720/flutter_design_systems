// A meter in a form's column stands its legend and figure beside its window
// with direction horizontal, at the window's reading end, starting where the
// window starts: centred under the window they floated in the column's middle.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Axis direction,
  TextDirection text = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    ApplianceApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: text,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: 600,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ApplianceMeter(
                value: 0.74,
                label: const Text('Hours used'),
                valueText: '118h of 160h',
                direction: direction,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('horizontal: the words beside the window, at its end', (
    tester,
  ) async {
    await _pump(tester, direction: Axis.horizontal);
    final meter = tester.getRect(find.byType(ApplianceMeter));
    final legend = tester.getRect(find.text('Hours used'));
    final figure = tester.getRect(find.text('118h of 160h'));
    // The window is 160 wide and starts the meter; the words follow it.
    expect(legend.left, greaterThan(meter.left + 160));
    expect(figure.left, moreOrLessEquals(legend.left, epsilon: 0.5));
    expect(figure.top, greaterThanOrEqualTo(legend.bottom));
    expect(meter.left, moreOrLessEquals(0, epsilon: 0.5));
  });

  testWidgets('horizontal, right to left: the words at the window\'s left', (
    tester,
  ) async {
    await _pump(tester, direction: Axis.horizontal, text: TextDirection.rtl);
    final meter = tester.getRect(find.byType(ApplianceMeter));
    final legend = tester.getRect(find.text('Hours used'));
    expect(legend.right, lessThan(meter.right - 160));
  });

  testWidgets('vertical, the default: the words under the window', (
    tester,
  ) async {
    await _pump(tester, direction: Axis.vertical);
    final meter = tester.getRect(find.byType(ApplianceMeter));
    final legend = tester.getRect(find.text('Hours used'));
    expect(legend.top, greaterThan(meter.top + 160 * 0.58));
  });

  testWidgets('heard once either way: its legend, then the reading', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, direction: Axis.horizontal);
    expect(
      tester.getSemantics(find.byType(ApplianceMeter)),
      matchesSemantics(label: 'Hours used', value: '118h of 160h'),
    );
    semantics.dispose();
  });
}
