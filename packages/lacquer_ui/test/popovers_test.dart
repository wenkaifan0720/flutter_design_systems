// What each floating surface does: the menu under a key, the context menu
// at the pointer, the popover, the hover card and the tooltip.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('a menu opens under its key and its item fires', (tester) async {
    var renamed = 0;
    await pumpLacquer(
      tester,
      LacquerMenu(
        items: [
          LacquerMenuItem(
            label: const Text('Rename'),
            shortcut: '⌘R',
            onPressed: () => renamed++,
          ),
          const LacquerMenuItem(label: Text('Archive'), onPressed: null),
        ],
        builder: (context, toggle, open) =>
            LacquerButton(onPressed: toggle, child: const Text('More')),
      ),
    );
    expect(find.text('Rename'), findsNothing);
    await tester.tap(find.byType(LacquerButton));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('⌘R'), findsOneWidget);
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(renamed, 1);
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('a menu opens with Down and closes with Escape', (tester) async {
    await pumpLacquer(
      tester,
      LacquerMenu(
        items: [LacquerMenuItem(label: const Text('Rename'), onPressed: () {})],
        builder: (context, toggle, open) =>
            LacquerButton(onPressed: toggle, child: const Text('More')),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('a context menu opens at a right click', (tester) async {
    var marked = 0;
    await pumpLacquer(
      tester,
      LacquerContextMenu(
        items: [
          LacquerMenuItem(
            label: const Text('Mark as read'),
            onPressed: () => marked++,
          ),
          LacquerMenuItem(
            label: const Text('Remove'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        child: const SizedBox(
          width: 200,
          height: 60,
          child: Text('Mrs Dalloway'),
        ),
      ),
    );
    await tester.tap(find.text('Mrs Dalloway'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.text('Remove'), findsOneWidget);
    await tester.tap(find.text('Mark as read'));
    await tester.pumpAndSettle();
    expect(marked, 1);
    expect(find.text('Remove'), findsNothing);
  });

  testWidgets('a popover opens beside its key and closes with Escape', (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      LacquerPopover(
        builder: (context, toggle, open) =>
            LacquerButton(onPressed: toggle, child: const Text('Streak')),
        content: (context, close) => const Text('Twelve days running'),
      ),
    );
    await tester.tap(find.byType(LacquerButton));
    await tester.pumpAndSettle();
    expect(find.text('Twelve days running'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Twelve days running'), findsNothing);
  });

  testWidgets('a hover card floats while the pointer rests', (tester) async {
    await pumpLacquer(
      tester,
      LacquerHoverCard(
        content: (context) => const Text('Virginia Woolf, 1882–1941'),
        child: const Text('Woolf'),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Woolf')));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('Virginia Woolf, 1882–1941'), findsOneWidget);
  });

  testWidgets('a tooltip shows on a long press and names its control', (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      const LacquerTooltip(message: 'Pages read today', child: Text('42')),
    );
    expect(find.text('Pages read today'), findsNothing);
    expect(tester.getSemantics(find.text('42')).tooltip, 'Pages read today');
    await tester.longPress(find.text('42'));
    await tester.pumpAndSettle();
    expect(find.text('Pages read today'), findsOneWidget);
  });
}
