// A body that goes to the edges of the window: its scroll bar stands there,
// and the bar and the footer keep the space beside them.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  for (final width in const [390.0, 1280.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}, ${width.round()} wide', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(width, 800);
        addTearDown(tester.view.reset);

        Future<(Rect, Rect, Rect)> shown(EdgeInsets? padding) async {
          await tester.pumpWidget(
            LedgerApp(
              currency: 'USD',
              home: Directionality(
                textDirection: direction,
                child: LedgerScreen(
                  scrollable: false,
                  padding: padding,
                  topBar: const LedgerTopBar(title: Text('Guide')),
                  footer: LedgerButton.filled(
                    const Text('Next'),
                    onPressed: () {},
                  ),
                  body: ListView(children: const [Text('Text')]),
                ),
              ),
            ),
          );
          await tester.pump();
          return (
            tester.getRect(find.text('Guide').last),
            tester.getRect(find.byType(ListView)),
            tester.getRect(find.text('Next')),
          );
        }

        final usual = await shown(null);
        final edges = await shown(EdgeInsets.zero);
        expect(usual.$2.width, lessThan(width));
        expect(edges.$2.left, 0);
        expect(edges.$2.right, width);
        expect(edges.$1.left, usual.$1.left);
        expect(edges.$3.center.dx, usual.$3.center.dx);
      });
    }
  }
}
