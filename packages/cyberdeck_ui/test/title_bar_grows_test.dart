// The bar before the title of a page is as tall as its letters. With the reader's text at twice its size it was half as tall.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, width) in [('a phone', 402.0), ('a window', 1280.0)]) {
    testWidgets('on $name', (tester) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // How tall the bar is, and its distance from the words.
      Future<(double, double)> at(double scale) async {
        await tester.pumpWidget(
          CyberdeckApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: const Align(
                  alignment: Alignment.topLeft,
                  child: CyberdeckAppBar(title: Text('Tasks')),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final words = tester.getRect(find.text('TASKS'));
        final bar = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(CyberdeckAppBar),
                matching: find.byType(CustomPaint),
              ),
            )
            .where((paint) => paint.child == null)
            .map((paint) => tester.getRect(find.byWidget(paint)))
            .first;
        expect(bar.center.dy, moreOrLessEquals(words.center.dy, epsilon: 2));
        return (bar.height, words.left - bar.right);
      }

      final (height, gap) = await at(1);
      final (tall, wide) = await at(2);
      expect(tall, moreOrLessEquals(2 * height));
      expect(wide, moreOrLessEquals(2 * gap));
    });
  }
}
