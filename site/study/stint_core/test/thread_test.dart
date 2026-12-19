// A task's thread opens where it stands: the page that holds it stays put
// (the tabs above it stay in view), and a comment that joins the end is
// brought into view.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  group('a thread', () {
    late StintController c;
    setUp(
      () => c = StintController(
        StintRepository(clock: () => studyMorning, latency: Duration.zero),
      ),
    );
    tearDown(() => c.dispose());

    Future<ScrollController> page(WidgetTester tester) async {
      await tester.runAsync(c.refresh);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget build() => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 600)),
          child: ListenableBuilder(
            listenable: c,
            builder: (context, _) => ListView(
              controller: scroll,
              children: [
                // The page's head and its tabs.
                const SizedBox(height: 400),
                TaskThread(
                  model: c,
                  task: 'ST-101',
                  day: (_, name) => Text(name),
                  bubble: (_, item) =>
                      SizedBox(height: 120, child: Text(item.comment.text.$1)),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();
      return scroll;
    }

    testWidgets('opens without moving the page', (tester) async {
      final scroll = await page(tester);
      expect(scroll.offset, 0);
    });

    testWidgets('brings a comment that joins the end into view', (
      tester,
    ) async {
      final scroll = await page(tester);
      await tester.runAsync(() => c.comment('ST-101', 'On my way.'));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(find.text('On my way.'), findsOneWidget);
      final bottom = tester.getBottomLeft(find.text('On my way.')).dy;
      expect(bottom, lessThanOrEqualTo(600));
    });
  });
}
