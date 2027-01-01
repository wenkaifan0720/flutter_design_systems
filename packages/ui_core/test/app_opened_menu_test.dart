// A menu that the app opens with a controller. After a press no item has the focus, as in a menu that its own button opened:
// Down goes to the first item and Up to the last. After a key, a screen reader's action or nothing at all the first item
// has it.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final controller = MenuController();
  final nodes = [
    for (final name in ['Done', 'Move', 'Delete']) FocusNode(debugLabel: name),
  ];
  tearDownAll(() {
    for (final node in nodes) {
      node.dispose();
    }
  });

  String? focused() => nodes
      .where((node) => node.hasPrimaryFocus)
      .map((node) => node.debugLabel)
      .firstOrNull;

  // A row with a menu that a second click opens where it was, and a key beside it that opens the same.
  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Column(
        children: [
          GestureDetector(
            onSecondaryTapUp: (details) =>
                controller.open(position: details.localPosition),
            child: RawPopover(
              controller: controller,
              arrowKeyNavigation: true,
              anchorBuilder: (context, anchor) =>
                  const SizedBox(width: 400, height: 48, child: Text('A row')),
              overlayBuilder: (context, info) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final node in nodes)
                    RawMenuRow(
                      focusNode: node,
                      onPressed: () {},
                      builder: (context, states) => SizedBox(
                        width: 160,
                        height: 40,
                        child: Text(node.debugLabel!),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // The menu stands over this, and not under the pointer.
          const SizedBox(height: 200),
          GestureDetector(
            onTap: controller.open,
            child: const SizedBox(width: 400, height: 48, child: Text('More')),
          ),
        ],
      ),
    ),
  );

  for (final (key, item) in [
    (LogicalKeyboardKey.arrowDown, 'Done'),
    (LogicalKeyboardKey.arrowUp, 'Delete'),
  ]) {
    testWidgets('after a second click, ${key.debugName} goes to $item', (
      tester,
    ) async {
      await show(tester);
      await tester.tap(
        find.text('A row'),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Move'), findsOneWidget);
      expect(focused(), isNull);
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(focused(), item);
    });
  }

  testWidgets('after a press on another control, Down goes to the first', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('More'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(focused(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focused(), 'Done');
  });

  testWidgets('a screen reader gets the first item, also after a press', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    await tester.tapAt(const Offset(700, 500));
    tester.binding.platformDispatcher.onSemanticsActionEvent!(
      SemanticsActionEvent(
        type: SemanticsAction.tap,
        viewId: tester.view.viewId,
        nodeId: tester.getSemantics(find.text('More')).id,
      ),
    );
    await tester.pumpAndSettle();
    expect(focused(), 'Done');
    semantics.dispose();
  });

  testWidgets('the app alone, and after a key: the first item', (tester) async {
    await show(tester);
    controller.open();
    await tester.pumpAndSettle();
    expect(focused(), 'Done');
    controller.close();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(700, 500));
    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    controller.open();
    await tester.pumpAndSettle();
    expect(focused(), 'Done');
  });
}
