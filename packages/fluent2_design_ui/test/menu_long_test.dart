// A menu taller than the window scrolls in the room it opens in, one bar
// beside its rows, and the keys bring the row they reach into view.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  testWidgets(
    'a long menu scrolls, and the keys keep the current row in view',
    (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Fluent2App(
          home: Fluent2Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: Builder(
                builder: (context) => Fluent2Button(
                  onPressed: () => Fluent2Menu.show<int>(
                    context,
                    items: [
                      for (var i = 0; i < 40; i++)
                        Fluent2MenuItem(i, 'Item $i'),
                    ],
                  ),
                  child: const Text('Sort'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final menu = find.byType(Fluent2Menu<int>);
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: menu, matching: find.byType(Scrollable)),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));
      expect(
        find.descendant(
          of: menu,
          matching: find.byWidgetPredicate((w) => w is RawScrollbar),
        ),
        findsOneWidget,
      );
      // End reaches the last row and brings it into view.
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      final last = tester.getRect(find.text('Item 39'));
      final shown = tester.getRect(
        find.descendant(of: menu, matching: find.byType(Scrollable)),
      );
      expect(shown.contains(last.center), isTrue);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}
