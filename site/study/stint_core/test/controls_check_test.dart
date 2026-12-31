import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controls.dart';

// The two questions about controls find what they are there for.
void main() {
  Widget key(String name, {bool? chosen}) => Semantics(
    container: true,
    button: true,
    selected: chosen,
    child: GestureDetector(
      onTap: () {},
      behavior: HitTestBehavior.opaque,
      child: SizedBox(width: 100, height: 40, child: Text(name)),
    ),
  );
  Future<List<String>> faults(WidgetTester tester, Widget page) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: page),
    );
    return controlFaults(tester).toList();
  }

  Widget over(Widget page) => Stack(
    children: [
      page,
      Positioned(
        left: 0,
        top: 0,
        width: 80,
        height: 40,
        child: Listener(behavior: HitTestBehavior.opaque),
      ),
    ],
  );

  testWidgets('a press that something else takes', (tester) async {
    final page = Align(alignment: Alignment.topLeft, child: key('Send'));
    expect(await faults(tester, page), isEmpty);
    expect(await faults(tester, over(page)), [
      startsWith('over the middle of "Send" lies '),
    ]);
  });

  testWidgets('a key that only a screen reader can press', (tester) async {
    final page = Align(
      alignment: Alignment.topLeft,
      child: Semantics(
        label: 'Send',
        onTap: () {},
        child: const SizedBox(width: 100, height: 40),
      ),
    );
    expect(await faults(tester, page), [
      'a press at the middle of "Send" is not heard',
    ]);
  });

  testWidgets('what can be pulled out from under a bar', (tester) async {
    final page = ListView(
      children: [
        Align(alignment: Alignment.topLeft, child: key('Send')),
        const SizedBox(height: 2000),
      ],
    );
    expect(await faults(tester, over(page)), isEmpty);
  });

  testWidgets('choices that are heard as one', (tester) async {
    Widget group({required bool merged}) {
      final row = Row(
        children: [key('Board', chosen: true), key('List', chosen: false)],
      );
      return merged ? MergeSemantics(child: row) : row;
    }

    expect(await faults(tester, group(merged: false)), isEmpty);
    expect(
      await faults(tester, group(merged: true)),
      contains('2 choices are heard as one: "Board, List"'),
    );
  });
}
