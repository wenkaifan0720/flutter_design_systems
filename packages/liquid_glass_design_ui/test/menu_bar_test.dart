import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;

// The numbers are Apple's, measured on the menu bar of a small Mac app on macOS 27.2: a
// strip 30 high, titles about 22 apart from 21 in, the open one in a capsule 24 high, its menu 17 before its words and 1 under the strip.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  GlassMenuItem act(
    String label, {
    MenuSerializableShortcut? keys,
    bool on = true,
  }) => GlassMenuItem(
    label: label,
    shortcut: keys,
    onPressed: on ? () => ran.add(label) : null,
  );
  List<GlassMenuItem> menus() => [
    GlassMenuItem.submenu(
      label: 'File',
      items: [
        act(
          'New Album',
          keys: const SingleActivator(LogicalKeyboardKey.keyN, control: true),
        ),
        act(
          'Open',
          keys: const SingleActivator(LogicalKeyboardKey.keyO, control: true),
        ),
        const GlassMenuItem.divider(),
        act('Close Window'),
      ],
    ),
    GlassMenuItem.submenu(
      label: 'Edit',
      items: [act('Undo'), act('Redo', on: false), act('Copy')],
    ),
    GlassMenuItem.submenu(
      label: 'View',
      items: [act('Show Grid'), act('Zoom In')],
    ),
    GlassMenuItem.submenu(label: 'Help', items: [act('Search')]),
  ];

  Future<void> show(
    WidgetTester t, {
    TargetPlatform platform = TargetPlatform.linux,
    Size screen = const Size(1440, 900),
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
          home: GlassMenuBar(
            appName: 'Photos',
            menus: menus(),
            child: const Focus(
              autofocus: true,
              child: ColoredBox(key: Key('page'), color: Color(0xFFF2F2F7)),
            ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  Rect words(WidgetTester t, String title) => t.getRect(
    find
        .descendant(of: find.byType(GlassMenuBar), matching: find.text(title))
        .first,
  );
  Finder panels() =>
      find.descendant(of: find.byType(DeskMenu), matching: find.byType(Glass));
  bool marked(WidgetTester t, String label) => find
      .descendant(
        of: find
            .ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == '_Row',
              ),
            )
            .first,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is ShapeDecoration &&
              (w.decoration as ShapeDecoration).color != null,
        ),
      )
      .evaluate()
      .isNotEmpty;
  Finder capsules() => find.descendant(
    of: find.byType(GlassMenuBar),
    matching: find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is ShapeDecoration &&
          (w.decoration as ShapeDecoration).shape is StadiumBorder,
    ),
  );

  Future<TestGesture> click(
    WidgetTester t,
    Offset at, [
    TestGesture? mouse,
  ]) async {
    mouse ??= await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.moveTo(at);
    await mouse.down(at);
    await mouse.up();
    await t.pump();
    return mouse;
  }

  for (final screen in [const Size(390, 844), const Size(1440, 900)]) {
    testWidgets(
      'at ${screen.width.toInt()} wide: a strip 30 high over the page, titles 22 apart from 21 in, 13-point words',
      (t) async {
        await show(t, screen: screen);
        final bar = t.getRect(find.byType(GlassMenuBar));
        expect(t.getRect(find.byKey(const Key('page'))).top, 30);
        expect(words(t, 'File').left, 21);
        expect(words(t, 'Edit').left - words(t, 'File').right, 22);
        expect(words(t, 'View').left - words(t, 'Edit').right, 22);
        expect(words(t, 'File').center.dy, moreOrLessEquals(15, epsilon: .5));
        expect(
          t
              .renderObject<RenderParagraph>(find.text('File'))
              .text
              .style
              ?.fontSize,
          13,
        );
        expect(bar.width, screen.width);
        expect(capsules(), findsNothing);
      },
    );
  }

  testWidgets(
    'a click opens the menu under its title, its words 17 in and 1 under the strip, in a capsule; another click closes it',
    (t) async {
      await show(t);
      final mouse = await click(t, words(t, 'File').center);
      expect(find.byType(DeskMenu), findsOneWidget);
      final p = t.getRect(panels().first);
      expect(p.left, words(t, 'File').left - 17);
      expect(p.top, 31);
      final capsule = t.getRect(capsules());
      expect(capsule.left, words(t, 'File').left - 15);
      expect(capsule.right, words(t, 'File').right + 15);
      expect(capsule.top, 3);
      expect(capsule.height, 24);
      await click(t, words(t, 'File').center, mouse);
      await t.pumpAndSettle();
      expect(find.byType(DeskMenu), findsNothing);
      expect(capsules(), findsNothing);
    },
  );

  testWidgets(
    'with a menu open the pointer going across the titles opens theirs; a click beside it closes it',
    (t) async {
      await show(t);
      final mouse = await click(t, words(t, 'File').center);
      expect(find.text('New Album'), findsOneWidget);
      await mouse.moveTo(words(t, 'Edit').center);
      await t.pump();
      await t.pump();
      expect(find.text('New Album'), findsNothing);
      expect(find.text('Undo'), findsOneWidget);
      expect(t.getRect(panels().first).left, words(t, 'Edit').left - 17);
      await click(t, const Offset(900, 700), mouse);
      await t.pumpAndSettle();
      expect(find.byType(DeskMenu), findsNothing);
    },
  );

  testWidgets('a row clicked runs; the keys go back to the page', (t) async {
    await show(t);
    final mouse = await click(t, words(t, 'Edit').center);
    await click(t, t.getCenter(find.text('Copy')), mouse);
    await t.pumpAndSettle();
    expect(ran, ['Copy']);
    expect(find.byType(DeskMenu), findsNothing);
    expect(
      Focus.of(t.element(find.byKey(const Key('page')))).hasPrimaryFocus,
      isTrue,
    );
  });

  testWidgets(
    'F10 takes the keys to the first title; across, into a menu, across menus, typed letters, Return and back',
    (t) async {
      await show(t);
      await t.sendKeyEvent(LogicalKeyboardKey.f10);
      await t.pump();
      expect(
        t.getRect(capsules()).left,
        words(t, 'File').left - 15,
        reason: 'the title the keys are on',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(t.getRect(capsules()).left, words(t, 'Edit').left - 15);
      await t.sendKeyEvent(LogicalKeyboardKey.keyH);
      await t.pump();
      expect(
        t.getRect(capsules()).left,
        words(t, 'Help').left - 15,
        reason: 'a typed letter',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(
        t.getRect(capsules()).left,
        words(t, 'File').left - 15,
        reason: 'it wraps',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
      await t.pump();
      expect(
        marked(t, 'New Album'),
        isTrue,
        reason: 'the keys open it at its first row',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      await t.pump();
      expect(
        find.text('Undo'),
        findsOneWidget,
        reason: 'the arrow across goes on to the next menu',
      );
      expect(marked(t, 'Undo'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
      expect(marked(t, 'Copy'), isTrue, reason: 'past Redo, which is off');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(ran, ['Copy']);
      expect(
        Focus.of(t.element(find.byKey(const Key('page')))).hasPrimaryFocus,
        isTrue,
      );
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.f2);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await t.pump();
      expect(capsules(), findsOneWidget, reason: 'Control+F2 as on a Mac');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pump();
      expect(capsules(), findsNothing);
      expect(
        Focus.of(t.element(find.byKey(const Key('page')))).hasPrimaryFocus,
        isTrue,
      );
    },
  );

  testWidgets(
    'Alt by itself takes the keys to the bar and back, on Windows and Linux',
    (t) async {
      const alt = LogicalKeyboardKey.altLeft;
      bool atPage() =>
          Focus.of(t.element(find.byKey(const Key('page')))).hasPrimaryFocus;
      for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
        await show(t, platform: platform);
        await t.sendKeyDownEvent(alt);
        await t.pump();
        expect(capsules(), findsNothing, reason: 'as it is let go');
        await t.sendKeyUpEvent(alt);
        await t.pump();
        expect(t.getRect(capsules()).left, words(t, 'File').left - 15);
        await t.sendKeyEvent(alt);
        await t.pump();
        expect(capsules(), findsNothing);
        expect(atPage(), isTrue);
      }
      // With another key, or round a click, it is no press of its own.
      await t.sendKeyDownEvent(alt);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.sendKeyUpEvent(alt);
      await t.pump();
      expect(capsules(), findsNothing);
      await t.sendKeyDownEvent(alt);
      await t.tapAt(const Offset(700, 500));
      await t.sendKeyUpEvent(alt);
      await t.pump();
      expect(capsules(), findsNothing);
      // In an open menu it shows what the rows do with it, and the menu stays.
      await t.sendKeyEvent(LogicalKeyboardKey.f10);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      await t.pump();
      await t.sendKeyEvent(alt);
      await t.pump();
      expect(find.byType(DeskMenu), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();

      await show(t, platform: TargetPlatform.iOS);
      await t.sendKeyEvent(alt);
      await t.pump();
      expect(capsules(), findsNothing);
    },
  );

  testWidgets('Escape in an open menu closes it', (t) async {
    await show(t);
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    await t.pump();
    expect(find.byType(DeskMenu), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(DeskMenu), findsNothing);
  });

  testWidgets(
    "a row's shortcut runs it while the page has the keys, the menu shut",
    (t) async {
      await show(t);
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyN);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await t.pump();
      expect(ran, ['New Album']);
      expect(find.byType(DeskMenu), findsNothing);
    },
  );

  testWidgets(
    "right to left: titles from the right, the menu's right side 17 after the words",
    (t) async {
      await show(t, way: TextDirection.rtl);
      expect(words(t, 'File').right, 1440 - 21);
      expect(words(t, 'File').left - words(t, 'Edit').right, 22);
      await click(t, words(t, 'File').center);
      expect(t.getRect(panels().first).right, words(t, 'File').right + 17);
    },
  );

  testWidgets(
    'a screen reader hears a menu bar of menu items, the open one expanded',
    (t) async {
      final reader = t.ensureSemantics();
      await show(t);
      expect(
        find.semantics.byPredicate((n) => n.role == SemanticsRole.menuBar),
        findsOneWidget,
      );
      expect(
        find.semantics.byPredicate(
          (n) => n.role == SemanticsRole.menuItem && n.label == 'File',
        ),
        findsOneWidget,
      );
      await click(t, words(t, 'File').center);
      expect(
        find.semantics.byPredicate(
          (n) =>
              n.role == SemanticsRole.menuItem &&
              n.label == 'File' &&
              n.flagsCollection.isExpanded == Tristate.isTrue,
        ),
        findsOneWidget,
      );
      reader.dispose();
    },
  );

  testWidgets(
    'on macOS the menus go to the system bar under an app menu, and nothing is drawn in the window',
    (t) async {
      final calls = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.menu,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.menu,
          null,
        ),
      );
      await show(t, platform: TargetPlatform.macOS);
      expect(find.byType(PlatformMenuBar), findsOneWidget);
      expect(find.text('File'), findsNothing);
      expect(t.getRect(find.byKey(const Key('page'))).top, 0);
      final sent = calls
          .where((c) => c.method == 'Menu.setMenus')
          .last
          .arguments
          .toString();
      for (final words in [
        'Photos',
        'File',
        'New Album',
        'Edit',
        'Undo',
        'View',
        'Help',
      ]) {
        expect(sent, contains(words));
      }
    },
  );
}
