// A carousel's dots are keys where the row under the slides holds each one at
// the platform's tap size, with one even gap round every dot; in a narrower
// row (five or six pages in a phone's dialog) they show the page only, and the
// arrows turn it, so the row never overflows.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Future<void> _pump(WidgetTester tester, double width, int count) =>
    tester.pumpWidget(
      ClayApp(
        home: Center(
          child: SizedBox(
            width: width,
            child: ClayCarousel(
              itemCount: count,
              itemBuilder: (_, i) => Center(child: Text('Slide ${i + 1}')),
            ),
          ),
        ),
      ),
    );

int _dotKeys() => find
    .descendant(of: find.byType(ClayPageDots), matching: find.byType(RawButton))
    .evaluate()
    .length;

void main() {
  testWidgets('six pages in a phone dialog: the dots show the page only', (
    tester,
  ) async {
    await _pump(tester, 294, 6);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_dotKeys(), 0);
    expect(find.byType(ClayIconButton), findsNWidgets(2));
  });

  testWidgets('room for every dot: each one is a key', (tester) async {
    await _pump(tester, 600, 6);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_dotKeys(), 6);
  });

  testWidgets('four pages in a phone dialog stay keys', (tester) async {
    await _pump(tester, 294, 4);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_dotKeys(), 4);
  });

  testWidgets('five pages in a phone dialog show the page only', (
    tester,
  ) async {
    await _pump(tester, 294, 5);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_dotKeys(), 0);
  });
}
