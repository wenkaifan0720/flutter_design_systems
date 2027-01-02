import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:mac_os_x_ui/src/paint/ground.dart' show MacOsXStripes;
import 'package:mac_os_x_ui/src/parts/menu_surface.dart';
import 'package:ui_core/ui_core.dart' show RawMenuBar, rawKeySignsFamily;

import 'app.dart';

void main() {
  useWholePixels();

  late List<String> done;
  setUp(() => done = []);

  // Lets time pass as on a screen of 100 frames a second.
  Future<void> after(WidgetTester tester, int milliseconds) async {
    for (var passed = 0; passed < milliseconds; passed += 10) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<TestGesture> press(WidgetTester tester, Offset at) async {
    final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump();
    return mouse;
  }

  Future<void> click(WidgetTester tester, Offset at) async {
    await (await press(tester, at)).up();
    await after(tester, 600);
  }

  Future<void> keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
    for (final key in keys) {
      await tester.sendKeyEvent(key);
      await after(tester, 600);
    }
  }

  MacOsXMenuEntry command(String name, {String? shortcut}) => MacOsXMenuEntry(
    label: name,
    shortcut: shortcut,
    onPressed: () => done.add(name),
  );

  // Whether the row with [name] is blue.
  bool isLit(WidgetTester tester, String name) => find
      .ancestor(
        of: find.text(name),
        matching: find.descendant(
          of: find.byType(MacOsXMenuRow),
          matching: find.byType(MacOsXStripes),
        ),
      )
      .evaluate()
      .isNotEmpty;

  // Whether the name of a menu is blue.
  bool isNameLit(WidgetTester tester, String name) => find
      .ancestor(
        of: find.text(name),
        matching: find.descendant(
          of: find.byType(RawMenuBar),
          matching: find.byType(MacOsXStripes),
        ),
      )
      .evaluate()
      .isNotEmpty;

  final surface = find.byType(MacOsXMenuSurface);

  group('a menu bar', () {
    Widget bar() => MacOsXMenuBar(
      menus: [
        MacOsXMenuEntry(
          label: 'Notes',
          isAppMenu: true,
          children: [command('About Notes')],
        ),
        MacOsXMenuEntry(
          label: 'File',
          children: [
            command('New', shortcut: '⌘N'),
            const MacOsXMenuEntry(label: 'Print'),
            const MacOsXMenuEntry.divider(),
            MacOsXMenuEntry(label: 'Send to', children: [command('Mail')]),
          ],
        ),
        MacOsXMenuEntry(label: 'Edit', children: [command('Undo')]),
      ],
    );

    testWidgets('is 22 high, and the name of the app is bold', (tester) async {
      await tester.pumpWidget(app(bar()));
      expect(tester.getSize(find.byType(MacOsXMenuBar)).height, 22);
      FontWeight? weight(String name) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(name),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .fontWeight;
      expect(weight('Notes'), FontWeight.w700);
      expect(weight('File'), FontWeight.w400);
    }, variant: desktop);

    testWidgets('opens on a press, and letting go chooses, after a blink', (
      tester,
    ) async {
      await tester.pumpWidget(app(bar()));
      final mouse = await press(tester, tester.getCenter(find.text('File')));
      final menu = tester.getRect(surface);
      expect(menu.left, tester.getRect(find.text('File')).left - 10);
      expect(menu.top, 22);
      await after(tester, 400);
      await mouse.moveTo(tester.getCenter(find.text('New')));
      await after(tester, 50);
      expect(isLit(tester, 'New'), isTrue);
      expect(done, isEmpty);
      await mouse.up();
      var blinks = 0;
      var lit = true;
      for (var passed = 0; passed < 200 && done.isEmpty; passed += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        if (surface.evaluate().isEmpty) break;
        if (isLit(tester, 'New') != lit) {
          lit = !lit;
          if (!lit) blinks++;
        }
      }
      expect(blinks, 1);
      // It fades with the name and the command still blue.
      await after(tester, 60);
      expect(done, ['New']);
      expect(isLit(tester, 'New'), isTrue);
      expect(isNameLit(tester, 'File'), isTrue);
      await after(tester, 600);
      expect(isNameLit(tester, 'File'), isFalse);
      expect(done, ['New']);
      expect(surface, findsNothing);
    }, variant: desktop);

    testWidgets('a held mouse goes from menu to menu, and the last one is gone '
        'at once', (tester) async {
      await tester.pumpWidget(app(bar()));
      final mouse = await press(tester, tester.getCenter(find.text('File')));
      await after(tester, 400);
      await mouse.moveTo(tester.getCenter(find.text('Edit')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Undo'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 20));
      final gone = find.ancestor(
        of: find.text('New'),
        matching: find.byType(FadeTransition),
      );
      for (final fade in tester.widgetList<FadeTransition>(gone)) {
        expect(fade.opacity.value, 0);
      }
      await mouse.up();
      await after(tester, 400);
    }, variant: desktop);

    testWidgets('keeps a command that is switched off open', (tester) async {
      await tester.pumpWidget(app(bar()));
      await click(tester, tester.getCenter(find.text('File')));
      await click(tester, tester.getCenter(find.text('Print')));
      expect(find.text('Print'), findsOneWidget);
      expect(done, isEmpty);
    }, variant: desktop);

    testWidgets('has the first row of a submenu beside its name', (
      tester,
    ) async {
      await tester.pumpWidget(app(bar()));
      final mouse = await press(tester, tester.getCenter(find.text('File')));
      await mouse.up();
      await mouse.moveTo(tester.getCenter(find.text('Send to')));
      await after(tester, 300);
      expect(
        tester.getRect(find.text('Mail')).top,
        tester.getRect(find.text('Send to')).top,
      );
      expect(
        tester.getRect(surface.at(1)).left,
        tester.getRect(surface.at(0)).right,
      );
      await click(tester, tester.getCenter(find.text('Mail')));
      expect(done, ['Mail']);
      expect(surface, findsNothing);
    }, variant: desktop);

    testWidgets('has its submenus at the other side from right to left', (
      tester,
    ) async {
      await tester.pumpWidget(app(bar(), locale: const Locale('ar')));
      await click(tester, tester.getCenter(find.text('File')));
      await click(tester, tester.getCenter(find.text('Send to')));
      expect(
        tester.getRect(surface.at(1)).right,
        tester.getRect(surface.at(0)).left,
      );
    }, variant: desktop);

    testWidgets('fades away with Escape, and only then', (tester) async {
      await tester.pumpWidget(app(bar()));
      await click(tester, tester.getCenter(find.text('Edit')));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await after(tester, 100);
      expect(surface, findsOneWidget);
      await after(tester, 500);
      expect(surface, findsNothing);
    }, variant: desktop);

    testWidgets('chooses at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(app(bar(), reduceMotion: true));
      await tester.tap(find.text('Edit'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Undo'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(done, ['Undo']);
      await tester.pump();
      expect(surface, findsNothing);
    }, variant: desktop);

    testWidgets('has rows for a finger', (tester) async {
      await tester.pumpWidget(app(bar()));
      await tester.tap(find.text('File'));
      await after(tester, 400);
      final row = find.ancestor(
        of: find.text('New'),
        matching: find.byType(MacOsXMenuRow),
      );
      expect(tester.getSize(row).height, greaterThanOrEqualTo(40));
      await tester.tap(find.text('New'));
      await after(tester, 600);
      expect(done, ['New']);
    }, variant: phone);
  });

  group('the menu of a button', () {
    Widget more() => MacOsXMenu(
      entries: [
        command('Rename'),
        const MacOsXMenuEntry(label: 'Share'),
        const MacOsXMenuEntry.divider(),
        MacOsXMenuEntry(
          label: 'Move to',
          children: [command('Archive'), command('Trash')],
        ),
        command('Delete'),
      ],
      builder: (context, anchor) =>
          MacOsXButton(onPressed: anchor.toggle, child: const Text('More')),
    );

    testWidgets('opens below it on the press and chooses where the mouse is '
        'let go', (tester) async {
      await tester.pumpWidget(app(more()));
      final button = tester.getRect(find.byType(MacOsXButton));
      final mouse = await press(tester, button.center);
      final menu = tester.getRect(surface);
      expect(menu.left, button.left);
      expect(menu.top, greaterThanOrEqualTo(button.bottom));
      await after(tester, 400);
      await mouse.moveTo(tester.getCenter(find.text('Delete')));
      await after(tester, 50);
      await mouse.up();
      await after(tester, 600);
      expect(done, ['Delete']);
      expect(surface, findsNothing);
    }, variant: desktop);

    testWidgets('runs a command of a submenu once, and closes whole', (
      tester,
    ) async {
      await tester.pumpWidget(app(more()));
      await click(tester, tester.getCenter(find.text('More')));
      await click(tester, tester.getCenter(find.text('Move to')));
      await click(tester, tester.getCenter(find.text('Trash')));
      expect(done, ['Trash']);
      expect(surface, findsNothing);
    }, variant: desktop);

    testWidgets('chooses with the keys and gives the focus back', (
      tester,
    ) async {
      await tester.pumpWidget(app(more()));
      await keys(tester, [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.enter,
      ]);
      expect(done, ['Rename']);
      expect(surface, findsNothing);
      await keys(tester, [LogicalKeyboardKey.enter]);
      expect(surface, findsOneWidget);
      await keys(tester, [LogicalKeyboardKey.escape]);
      expect(surface, findsNothing);
    }, variant: desktop);
  });

  testWidgets('a context menu opens beside the mouse', (tester) async {
    await tester.pumpWidget(
      app(
        MacOsXContextMenu(
          entries: [command('Delete')],
          child: const SizedBox(width: 200, height: 100),
        ),
      ),
    );
    await tester.tapAt(
      const Offset(50, 40),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await after(tester, 300);
    final menu = tester.getRect(surface);
    expect(menu.left, closeTo(50, 1));
    expect(menu.top, closeTo(40, 1));
    await click(tester, tester.getCenter(find.text('Delete')));
    expect(done, ['Delete']);
  }, variant: desktop);

  testWidgets(
    'a context menu opens on the press and chooses where the mouse is '
    'let go, the innermost one alone',
    (tester) async {
      await tester.pumpWidget(
        app(
          MacOsXContextMenu(
            entries: [command('Close')],
            child: MacOsXContextMenu(
              entries: [
                command('Delete'),
                const MacOsXMenuEntry(label: 'Share'),
              ],
              child: const SizedBox(width: 200, height: 100),
            ),
          ),
        ),
      );
      for (final withControl in [false, true]) {
        done.clear();
        if (withControl) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        }
        final mouse = await tester.startGesture(
          const Offset(50, 40),
          buttons: withControl ? kPrimaryButton : kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await after(tester, 50);
        expect(tester.getTopLeft(surface).dx, closeTo(50, 1));
        expect(find.text('Close'), findsNothing);
        await mouse.moveTo(tester.getCenter(find.text('Delete')));
        await after(tester, 50);
        await mouse.up();
        await after(tester, 600);
        expect(done, ['Delete']);
        expect(surface, findsNothing);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }
      // Let go beside it, the menu closes; where it was pressed, it stays.
      for (final (to, stays) in const [
        (Offset(300, 300), false),
        (Offset(51, 40), true),
      ]) {
        final mouse = await tester.startGesture(
          const Offset(50, 40),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await after(tester, 50);
        await mouse.moveTo(to);
        await mouse.up();
        await after(tester, 600);
        expect(surface, stays ? findsOneWidget : findsNothing);
      }
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  testWidgets('a menu does not open from a button that is switched off', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        MacOsXMenu(
          entries: [command('Rename')],
          builder: (context, anchor) =>
              const MacOsXButton(onPressed: null, child: Text('More')),
        ),
      ),
    );
    await click(tester, tester.getCenter(find.text('More')));
    expect(surface, findsNothing);
  }, variant: desktop);

  testWidgets('a menu opens when a finger is let go', (tester) async {
    await tester.pumpWidget(
      app(
        MacOsXMenu(
          entries: [command('Rename')],
          builder: (context, anchor) =>
              MacOsXButton(onPressed: anchor.toggle, child: const Text('More')),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('More')),
    );
    await after(tester, 200);
    expect(surface, findsNothing);
    await finger.up();
    await after(tester, 300);
    expect(surface, findsOneWidget);
  }, variant: phone);

  testWidgets('the signs of a shortcut have their own font', (tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) =>
              Text('⌘', style: MacOsXTheme.of(context).textTheme.menu),
        ),
      ),
    );
    final style = tester.widget<Text>(find.text('⌘')).style!;
    expect(style.fontFamily, 'packages/mac_os_x_ui/MacOsX Sans');
    expect(style.fontFamilyFallback, [rawKeySignsFamily]);
  });

  testWidgets('the shortcuts of a menu stand in one column', (tester) async {
    await tester.pumpWidget(
      app(
        MacOsXMenu(
          entries: [
            command('New', shortcut: '⌘N'),
            command('New Window', shortcut: '⇧⌘W'),
          ],
          builder: (context, anchor) =>
              MacOsXButton(onPressed: anchor.toggle, child: const Text('More')),
        ),
      ),
    );
    await click(tester, tester.getCenter(find.text('More')));
    expect(
      tester.getTopLeft(find.text('N')).dx,
      tester.getTopLeft(find.text('W')).dx,
    );
    expect(
      tester.getTopRight(find.text('⌘')).dx,
      tester.getTopRight(find.text('⇧⌘')).dx,
    );
  }, variant: desktop);

  testWidgets('a menu fits with text twice as large, in a narrow window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    await tester.pumpWidget(
      app(
        MacOsXMenu(
          entries: [
            for (var i = 0; i < 20; i++)
              command('Open the picture number $i', shortcut: '⌘$i'),
          ],
          builder: (context, anchor) =>
              MacOsXButton(onPressed: anchor.toggle, child: const Text('More')),
        ),
        textScale: 2,
      ),
    );
    await click(tester, tester.getCenter(find.text('More')));
    final menu = tester.getRect(surface);
    expect(menu.width, lessThanOrEqualTo(320));
    expect(menu.bottom, lessThanOrEqualTo(480));
  }, variant: both);
}
