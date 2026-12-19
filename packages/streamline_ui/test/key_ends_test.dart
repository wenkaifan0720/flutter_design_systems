// A key's ends narrow before its legend takes a second line.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  Future<Size> keyIn(WidgetTester tester, double? width) async {
    final key = StreamlineButton(
      onPressed: () {},
      child: const Text('Remove file'),
    );
    await tester.pumpWidget(
      StreamlineApp(
        home: Center(
          child: width == null ? key : SizedBox(width: width, child: key),
        ),
      ),
    );
    return tester.getSize(find.byType(StreamlineButton));
  }

  testWidgets('narrower by up to 12 an end, the legend keeps one line', (
    tester,
  ) async {
    final own = await keyIn(tester, null);
    final narrow = await keyIn(tester, own.width - 22);
    expect(narrow.height, own.height);
    // Past that, it takes two lines rather than lose a letter.
    final narrower = await keyIn(tester, own.width - 40);
    expect(narrower.height, greaterThan(own.height));
  });

  testWidgets('with room, its ends keep their 22', (tester) async {
    final own = await keyIn(tester, null);
    final wide = await keyIn(tester, own.width + 100);
    expect(wide.height, own.height);
    final legend = tester.getRect(
      find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText().toLowerCase() == 'remove file',
      ),
    );
    final key = tester.getRect(find.byType(StreamlineButton));
    expect(legend.center.dx, closeTo(key.center.dx, 1));
  });
}
