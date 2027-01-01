import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;

import 'scene.dart';

// A row of a desktop's menu that is another one while Option is held, as AppKit's alternates (NSMenuItem.isAlternate).
void main() {
  late List<String> did;
  setUp(() => did = []);

  final items = [
    GlassMenuItem(label: 'Open', onPressed: () => did.add('open')),
    GlassMenuItem(
      label: 'Close',
      shortcut: const SingleActivator(LogicalKeyboardKey.keyW, meta: true),
      onPressed: () => did.add('close'),
      alternate: GlassMenuItem(
        label: 'Close Every Window of This App',
        shortcut: const SingleActivator(
          LogicalKeyboardKey.keyW,
          meta: true,
          alt: true,
        ),
        onPressed: () => did.add('close all'),
      ),
    ),
    GlassMenuItem(
      label: 'Revert',
      onPressed: null,
      alternate: GlassMenuItem(
        label: 'Revert to Saved',
        onPressed: () => did.add('revert'),
      ),
    ),
  ];
  const plain = ['Open', 'Close', 'Revert'],
      held = ['Open', 'Close Every Window of This App', 'Revert to Saved'];

  Future<void> show(WidgetTester t, {bool desk = true, Widget? child}) async {
    await ready(t, size: const Size(700, 500));
    final button = Align(
      alignment: Alignment.topLeft,
      child: GlassMenu(
        semanticLabel: 'File',
        items: items,
        child: const SizedBox(width: 80, height: 28, child: Text('File')),
      ),
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => desk
              ? GlassSizes.desktop(child: child ?? button)
              : child ?? button,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> open(WidgetTester t) async {
    await t.tap(find.text('File'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
  }

  List<String> rows(WidgetTester t) => [
    for (final name in {...plain, ...held})
      if (find.text(name).evaluate().isNotEmpty) name,
  ];

  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('it is there while Option is held, and nothing moves', (t) async {
    await show(t);
    await open(t);
    expect(rows(t), unorderedEquals(plain));
    final panel = t.getSize(
          find.descendant(
            of: find.byType(DeskMenu),
            matching: find.byType(Glass),
          ),
        ),
        row = t.getRect(find.text('Close'));
    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await t.pump();
    expect(rows(t), unorderedEquals(held));
    expect(
      t.getSize(
        find.descendant(
          of: find.byType(DeskMenu),
          matching: find.byType(Glass),
        ),
      ),
      panel,
    );
    expect(t.getRect(find.text(held[1])).topLeft, row.topLeft);
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await t.pump();
    expect(rows(t), unorderedEquals(plain));
  }, variant: mac);

  testWidgets('with another such key held too, the rows stay as they are', (
    t,
  ) async {
    await show(t);
    await open(t);
    for (final other in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await t.sendKeyDownEvent(other);
      await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await t.pump();
      expect(rows(t), unorderedEquals(plain), reason: other.debugName);
      await t.sendKeyUpEvent(other);
      await t.pump();
      expect(rows(t), unorderedEquals(held), reason: other.debugName);
      await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await t.pump();
    }
  }, variant: mac);

  testWidgets(
    'a click and the keys choose the row that shows, and the one marked stays marked',
    (t) async {
      await show(t);
      // Held before the menu opens.
      await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await open(t);
      expect(rows(t), unorderedEquals(held));
      await t.tap(find.text(held[1]), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(did, ['close all']);
      await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);

      did.clear();
      await open(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await t.pump();
      // The next one is off but while Option is held.
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pump();
      await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(did, ['close']);
    },
    variant: mac,
  );

  testWidgets('a menu on its way out keeps the row that was chosen', (t) async {
    await show(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await open(t);
    await t.tap(find.text(held[1]), kind: PointerDeviceKind.mouse);
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect(find.text(held[1]), findsOne);
    expect(find.text('Close'), findsNothing);
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await t.pumpAndSettle();
  }, variant: mac);

  testWidgets('in a menu bar both shortcuts work', (t) async {
    await show(
      t,
      child: GlassMenuBar(
        menus: [GlassMenuItem.submenu(label: 'File', items: items)],
        child: const Focus(autofocus: true, child: SizedBox.expand()),
      ),
    );
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyW);
    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyW);
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(did, ['close', 'close all']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a phone has no such rows', (t) async {
    await show(t, desk: false);
    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await t.tap(find.text('File'));
    await t.pumpAndSettle();
    expect(rows(t), unorderedEquals(plain));
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
