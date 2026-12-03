// What each floating surface does: the menu under a key, the context menu
// at the pointer, the popover, the hover card and the tooltip.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('a menu opens under its key and its item fires', (tester) async {
    var renamed = 0;
    await pumpCarbon(
      tester,
      CarbonMenu(
        items: [
          CarbonMenuItem(
            label: 'Rename',
            shortcut: '⌘R',
            onPressed: () => renamed++,
          ),
          const CarbonMenuItem(label: 'Archive', onPressed: null),
        ],
        builder: (context, toggle, open) =>
            CarbonButton(onPressed: toggle, child: const Text('More')),
      ),
    );
    expect(find.text('Rename'), findsNothing);
    await tester.tap(find.byType(CarbonButton));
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
    await pumpCarbon(
      tester,
      CarbonMenu(
        items: [CarbonMenuItem(label: 'Rename', onPressed: () {})],
        builder: (context, toggle, open) =>
            CarbonButton(onPressed: toggle, child: const Text('More')),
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
    await pumpCarbon(
      tester,
      CarbonContextMenu(
        items: [
          CarbonMenuItem(label: 'Mark as read', onPressed: () => marked++),
          CarbonMenuItem(
            label: 'Remove',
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
    await pumpCarbon(
      tester,
      CarbonPopover(
        builder: (context, toggle, open) =>
            CarbonButton(onPressed: toggle, child: const Text('Streak')),
        content: (context, close) => const Text('Twelve days running'),
      ),
    );
    await tester.tap(find.byType(CarbonButton));
    await tester.pumpAndSettle();
    expect(find.text('Twelve days running'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Twelve days running'), findsNothing);
  });

  testWidgets('a hover card floats while the pointer rests', (tester) async {
    await pumpCarbon(
      tester,
      CarbonHoverCard(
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
    await pumpCarbon(
      tester,
      const CarbonTooltip(message: 'Pages read today', child: Text('42')),
    );
    expect(find.text('Pages read today'), findsNothing);
    expect(tester.getSemantics(find.text('42')).tooltip, 'Pages read today');
    await tester.longPress(find.text('42'));
    await tester.pumpAndSettle();
    expect(find.text('Pages read today'), findsOneWidget);
  });

  testWidgets('an icon key under a tip of its own name is named once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCarbon(
      tester,
      CarbonTooltip(
        message: 'Share',
        child: CarbonIconButton(
          icon: const Icon(CarbonIcons.share),
          semanticLabel: 'Share',
          onPressed: () {},
        ),
      ),
    );
    final data = tester
        .getSemantics(
          find.descendant(
            of: find.byType(CarbonTooltip),
            matching: find.byType(MergeSemantics),
          ),
        )
        .getSemanticsData();
    expect(data.label, 'Share');
    expect(data.tooltip, isEmpty);
    handle.dispose();
  });

  testWidgets('a tip that says more than its key is heard with the key', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCarbon(
      tester,
      CarbonTooltip(
        message: 'Share the report',
        child: CarbonIconButton(
          icon: const Icon(CarbonIcons.share),
          semanticLabel: 'Share',
          onPressed: () {},
        ),
      ),
    );
    final data = tester
        .getSemantics(
          find.descendant(
            of: find.byType(CarbonTooltip),
            matching: find.byType(MergeSemantics),
          ),
        )
        .getSemanticsData();
    expect(data.label, 'Share');
    expect(data.tooltip, 'Share the report');
    handle.dispose();
  });
}
