// Tab goes through one side of a frame or a split view before the other.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  // Three keys down a side, the first and the last at its end.
  Widget keys(String side) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      for (var i = 1; i <= 3; i++)
        Align(
          alignment: i == 2
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: StreamlineButton(onPressed: () {}, child: Text('$side $i')),
        ),
    ],
  );

  // The words on each part that [count] Tabs reach; a part without words (the
  // split view's grip) is left out.
  Future<List<String>> tabs(WidgetTester tester, int count) async {
    final reached = <String>[];
    for (var i = 0; i < count; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 300));
      final words = find.descendant(
        of: find.byElementPredicate(
          (e) => e == FocusManager.instance.primaryFocus!.context,
        ),
        matching: find.byType(Text),
      );
      if (words.evaluate().isEmpty) continue;
      reached.add(tester.widget<Text>(words.first).data!);
    }
    return reached;
  }

  testWidgets('a split view: the first pane, then the second', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 700,
          height: 400,
          child: StreamlineSplitView(
            semanticLabel: 'Panes',
            first: keys('A'),
            second: keys('B'),
          ),
        ),
      ),
    );
    expect(await tabs(tester, 7), ['A 1', 'A 2', 'A 3', 'B 1', 'B 2', 'B 3']);
  });

  testWidgets('a frame: its places\' side, then the page', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StreamlineApp(
        debugShowCheckedModeBanner: false,
        home: StreamlineScaffold(
          destinations: const [
            StreamlineDestination(
              icon: StreamlineIcon(StreamlineIcons.star),
              label: 'Home',
            ),
            StreamlineDestination(
              icon: StreamlineIcon(StreamlineIcons.clock),
              label: 'Time',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          action: StreamlineButton.primary(
            onPressed: () {},
            child: const Text('Add'),
          ),
          footer: StreamlineButton(
            onPressed: () {},
            child: const Text('Account'),
          ),
          body: keys('PAGE'),
        ),
      ),
    );
    expect(await tabs(tester, 6), [
      'ADD',
      'Home',
      'ACCOUNT',
      'PAGE 1',
      'PAGE 2',
      'PAGE 3',
    ]);
  });
}
