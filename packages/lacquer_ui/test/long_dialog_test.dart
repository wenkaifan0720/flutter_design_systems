import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  testWidgets('a long dialog stays in the window and its words scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      LacquerApp(
        home: Builder(
          builder: (context) => LacquerButton(
            onPressed: () => showLacquerDialog<void>(
              context: context,
              builder: (context) => LacquerDialog(
                title: const Text('Notes'),
                content: SingleChildScrollView(
                  child: Column(
                    children: [for (var i = 0; i < 80; i++) Text('line $i')],
                  ),
                ),
                actions: [
                  LacquerButton(onPressed: () {}, child: const Text('Close')),
                ],
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(LacquerButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final panel = tester.getRect(find.byType(LacquerDialog));
    expect(panel.top, greaterThanOrEqualTo(0));
    expect(panel.bottom, lessThanOrEqualTo(600));
    // The action (its words set in capitals) stands inside the window.
    final close = find.byType(LacquerButton).last;
    expect(tester.getRect(close).bottom, lessThanOrEqualTo(panel.bottom));
    await tester.drag(find.text('line 3'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('line 3')).top, lessThan(panel.top));
  });
}
