import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:liquid_glass_design_ui/src/float.dart' show MenuChevron;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'solid.dart';

// The numbers are Apple's, measured on the Photo menu of a small Mac app on macOS 27.2:
// rows 24 high, 5 in, labels 13 points 17 in (31 with a check), shortcuts and chevrons ending 20.5 from the edge, a
// submenu's first row level with its row and its side 5.5 into the menu.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  GlassMenuItem act(
    String label, {
    bool on = true,
    bool? checked,
    MenuSerializableShortcut? keys,
  }) => GlassMenuItem(
    label: label,
    onSelected: on ? () => ran.add(label) : null,
    checked: checked,
    shortcut: keys,
  );
  // That app's Photo menu.
  List<GlassMenuItem> photo() => [
    act(
      'Rotate Left',
      keys: const SingleActivator(LogicalKeyboardKey.keyL, meta: true),
    ),
    act(
      'Rotate Right',
      keys: const SingleActivator(LogicalKeyboardKey.keyR, meta: true),
    ),
    const GlassMenuItem.divider(),
    act('Show Grid', checked: true),
    act('Show Labels', checked: false),
    GlassMenuItem.submenu(
      label: 'Adjust',
      items: [act('Light'), act('Colour'), act('Black and White')],
    ),
    const GlassMenuItem.divider(),
    act('Set as Wallpaper', on: false),
    act(
      'Duplicate',
      keys: const SingleActivator(LogicalKeyboardKey.keyD, meta: true),
    ),
    act(
      'Delete Photograph',
      keys: const SingleActivator(LogicalKeyboardKey.backspace, meta: true),
    ),
  ];

  Future<void> show(
    WidgetTester t, {
    TargetPlatform platform = TargetPlatform.macOS,
    Size screen = const Size(1440, 900),
    TextDirection way = TextDirection.ltr,
    List<GlassMenuItem>? entries,
    Widget? child,
    Offset tile = const Offset(100, 100),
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
          home: Stack(
            children: [
              Positioned(
                left: tile.dx,
                top: tile.dy,
                width: 180,
                height: 180,
                child:
                    child ??
                    GlassContextMenu(
                      items: entries ?? photo(),
                      semanticLabel: 'Photo',
                      child: const Focus(
                        child: ColoredBox(
                          key: Key('tile'),
                          color: Color(0xFFFF9F0A),
                        ),
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<TestGesture> rightClick(WidgetTester t, Offset at) async {
    final mouse = await t.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await mouse.addPointer(location: at);
    await mouse.down(at);
    await mouse.up();
    await t.pumpAndSettle();
    return mouse;
  }

  Finder panels() =>
      find.descendant(of: find.byType(DeskMenu), matching: find.byType(Glass));
  Rect panel(WidgetTester t, [int i = 0]) => t.getRect(panels().at(i));
  Finder rowOf(String label) => find
      .ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Row',
        ),
      )
      .first;
  Rect row(WidgetTester t, String label) => t.getRect(rowOf(label));
  bool marked(WidgetTester t, String label) => find
      .descendant(
        of: rowOf(label),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is ShapeDecoration &&
              (w.decoration as ShapeDecoration).color != null,
        ),
      )
      .evaluate()
      .isNotEmpty;

  testWidgets(
    'a click anywhere on the menu stays in it, between its rows and on its separators too',
    (t) async {
      await show(t);
      await rightClick(t, const Offset(150, 150));
      expectSolid(t, panels().first, radius: 12);
    },
  );

  group('desktop menu', () {
    testWidgets(
      'a right click on a Mac opens it at the pointer: rows 24 high, 5 in, 13-point words, the check column',
      (t) async {
        await show(t);
        await rightClick(t, const Offset(150, 150));
        expect(find.byType(DeskMenu), findsOneWidget);
        expect(find.byType(GlassRow), findsNothing, reason: 'not the iOS menu');
        final p = panel(t);
        expect(p.topLeft, const Offset(150, 150));
        expect(row(t, 'Rotate Left').top, p.top + 5);
        expect(row(t, 'Rotate Left').height, 24);
        expect(row(t, 'Rotate Right').top, p.top + 29);
        expect(
          row(t, 'Show Grid').top,
          p.top + 29 + 24 + 11,
          reason: 'a separator is 11 high',
        );
        expect(p.height, 5 + 8 * 24 + 2 * 11 + 5);
        expect(
          t.getRect(find.text('Rotate Left')).left,
          p.left + 31,
          reason: 'a row can be checked',
        );
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Rotate Left'))
              .text
              .style
              ?.fontSize,
          13,
        );
        expect(
          find.text('Light'),
          findsNothing,
          reason: 'the submenu waits for the pointer',
        );
      },
    );

    testWidgets(
      'a menu with no check starts its words 17 in, and is as wide as them',
      (t) async {
        await show(t, entries: [act('New Album'), act('Close')]);
        await rightClick(t, const Offset(150, 150));
        final p = panel(t), words = t.getRect(find.text('New Album'));
        expect(words.left, p.left + 17);
        expect(p.right, moreOrLessEquals(words.right + 20.5, epsilon: .01));
      },
    );

    testWidgets('shortcuts end 20.5 from the edge, in a column', (t) async {
      await show(t);
      await rightClick(t, const Offset(150, 150));
      final p = panel(t);
      expect(
        t.getRect(find.text('L')).left,
        t.getRect(find.text('R')).left,
        reason: 'the keys line up',
      );
      expect(t.getRect(find.text('D')).left, t.getRect(find.text('L')).left);
      expect(t.getRect(find.text('L')).left, lessThan(p.right - 20.5));
      expect(find.text('Backspace'), findsNothing, reason: 'a Mac draws ⌫');
    });

    testWidgets(
      'the pointer marks the row under it, but not an off one, and leaving marks none',
      (t) async {
        await show(t);
        final mouse = await rightClick(t, const Offset(150, 150));
        await mouse.moveTo(t.getCenter(find.text('Rotate Right')));
        await t.pump();
        expect(marked(t, 'Rotate Right'), isTrue);
        expect(marked(t, 'Rotate Left'), isFalse);
        await mouse.moveTo(t.getCenter(find.text('Set as Wallpaper')));
        await t.pump();
        expect(marked(t, 'Set as Wallpaper'), isFalse);
        expect(marked(t, 'Rotate Right'), isFalse);
        await mouse.moveTo(const Offset(1000, 800));
        await t.pump();
        expect([
          for (final l in ['Rotate Left', 'Rotate Right', 'Duplicate'])
            marked(t, l),
        ], everyElement(isFalse));
      },
    );

    testWidgets('a click chooses: the menu closes, then the row runs', (
      t,
    ) async {
      await show(t);
      final mouse = await rightClick(t, const Offset(150, 150));
      await mouse.moveTo(t.getCenter(find.text('Duplicate')));
      await t.pump();
      final click = await t.createGesture(kind: PointerDeviceKind.mouse);
      await click.down(t.getCenter(find.text('Duplicate')));
      await click.up();
      await t.pumpAndSettle();
      expect(ran, ['Duplicate']);
      expect(find.byType(DeskMenu), findsNothing);
    });

    testWidgets(
      'a click on an off row does nothing; a click beside the menu closes it',
      (t) async {
        await show(t);
        await rightClick(t, const Offset(150, 150));
        await t.tap(
          find.text('Set as Wallpaper'),
          kind: PointerDeviceKind.mouse,
        );
        await t.pumpAndSettle();
        expect(ran, isEmpty);
        expect(find.byType(DeskMenu), findsOneWidget);
        await t.tapAt(const Offset(1000, 800), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsNothing);
      },
    );

    testWidgets(
      'the arrows go through the rows past lines and off rows, wrap, Home and End go to the ends',
      (t) async {
        await show(t);
        await rightClick(t, const Offset(150, 150));
        String? at() => [
          for (final l in [
            'Rotate Left',
            'Rotate Right',
            'Show Grid',
            'Show Labels',
            'Adjust',
            'Set as Wallpaper',
            'Duplicate',
            'Delete Photograph',
          ])
            if (marked(t, l)) l,
        ].firstOrNull;
        expect(at(), isNull);
        Future<void> key(LogicalKeyboardKey k) async {
          await t.sendKeyEvent(k);
          await t.pump();
        }

        await key(LogicalKeyboardKey.arrowDown);
        expect(at(), 'Rotate Left');
        await key(LogicalKeyboardKey.arrowDown);
        await key(LogicalKeyboardKey.arrowDown);
        expect(at(), 'Show Grid');
        await key(LogicalKeyboardKey.arrowDown);
        await key(LogicalKeyboardKey.arrowDown);
        await key(LogicalKeyboardKey.arrowDown);
        expect(
          at(),
          'Duplicate',
          reason: 'past Set as Wallpaper, which is off',
        );
        await key(LogicalKeyboardKey.arrowDown);
        await key(LogicalKeyboardKey.arrowDown);
        expect(at(), 'Rotate Left', reason: 'it wraps');
        await key(LogicalKeyboardKey.end);
        expect(at(), 'Delete Photograph');
        await key(LogicalKeyboardKey.home);
        expect(at(), 'Rotate Left');
        await key(LogicalKeyboardKey.keyD);
        expect(at(), 'Duplicate', reason: 'a typed letter');
        await key(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(ran, ['Duplicate']);
        expect(find.byType(DeskMenu), findsNothing);
      },
    );

    testWidgets(
      'Shift+F10 opens it under the region with its first row marked; Escape closes it',
      (t) async {
        await show(t);
        Focus.of(t.element(find.byKey(const Key('tile')))).requestFocus();
        await t.pump();
        await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await t.sendKeyEvent(LogicalKeyboardKey.f10);
        await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsOneWidget);
        expect(panel(t).top, 280 + 8);
        expect(panel(t).left, 100 - 5);
        expect(marked(t, 'Rotate Left'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsNothing);
      },
    );

    testWidgets(
      'a submenu opens beside its row on hover, its first row level with it, 5.5 into the menu',
      (t) async {
        await show(t);
        final mouse = await rightClick(t, const Offset(150, 150));
        await mouse.moveTo(t.getCenter(find.text('Adjust')));
        await t.pumpAndSettle();
        expect(find.text('Light'), findsOneWidget);
        final menu = panel(t), sub = panel(t, 1);
        expect(sub.left, menu.right - 5.5);
        expect(row(t, 'Light').top, row(t, 'Adjust').top);
        expect(marked(t, 'Adjust'), isTrue);
        final chevron = find.descendant(
          of: rowOf('Adjust'),
          matching: find.byType(MenuChevron),
        );
        expect(chevron, findsOneWidget);
        // Leaving for the page keeps the submenu's row marked.
        await mouse.moveTo(const Offset(1000, 800));
        await t.pump();
        expect(marked(t, 'Adjust'), isTrue);
      },
    );

    testWidgets(
      'across other rows on its way into a submenu the pointer keeps it open; resting on one, that row wins',
      (t) async {
        await show(t);
        final mouse = await rightClick(t, const Offset(150, 150));
        final adjust = row(t, 'Adjust');
        await mouse.moveTo(Offset(adjust.right - 30, adjust.center.dy));
        await t.pumpAndSettle();
        final sub = panel(t, 1);
        // Down and right, towards the submenu's lower part, over Set as Wallpaper and Duplicate.
        final wallpaper = row(t, 'Set as Wallpaper'),
            duplicate = row(t, 'Duplicate');
        await mouse.moveTo(Offset(adjust.right - 10, wallpaper.top + 5));
        await t.pump(const Duration(milliseconds: 50));
        await mouse.moveTo(Offset(adjust.right - 7, duplicate.top + 3));
        await t.pump(const Duration(milliseconds: 50));
        expect(
          find.text('Light'),
          findsOneWidget,
          reason: 'on its way into the submenu',
        );
        expect(marked(t, 'Duplicate'), isFalse);
        await mouse.moveTo(Offset(sub.left + 10, sub.bottom - 6));
        await t.pump();
        expect(find.text('Light'), findsOneWidget);
        // Back on Duplicate, away from the submenu's way, resting: it wins.
        await mouse.moveTo(t.getCenter(find.text('Duplicate')));
        await t.pump(const Duration(milliseconds: 350));
        expect(marked(t, 'Duplicate'), isTrue);
        expect(find.text('Light'), findsNothing);
      },
    );

    testWidgets(
      'forward opens a submenu at its first row, back and Escape close only it',
      (t) async {
        await show(t);
        await rightClick(t, const Offset(150, 150));
        for (var i = 0; i < 4; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        }
        await t.pump();
        expect(marked(t, 'Show Labels'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        expect(marked(t, 'Light'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await t.pump();
        expect(find.text('Light'), findsNothing);
        expect(marked(t, 'Adjust'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pump();
        expect(find.text('Light'), findsNothing);
        expect(find.byType(DeskMenu), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(ran, ['Colour']);
      },
    );

    testWidgets(
      'right to left: its trailing corner at the pointer, checks on the right, a submenu to the left, the arrows mirrored',
      (t) async {
        await show(t, way: TextDirection.rtl, tile: const Offset(900, 100));
        final mouse = await rightClick(t, const Offset(1050, 150));
        final p = panel(t);
        expect(p.topRight, const Offset(1050, 150));
        expect(t.getRect(find.text('Rotate Left')).right, p.right - 31);
        expect(
          t.getRect(find.text('L')).left,
          greaterThan(p.left + 20.5 - 1),
          reason: 'shortcuts at the left end',
        );
        await mouse.moveTo(t.getCenter(find.text('Adjust')));
        await t.pumpAndSettle();
        expect(panel(t, 1).right, p.left + 5.5);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        expect(find.text('Light'), findsNothing, reason: 'right is back');
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await t.pump();
        expect(marked(t, 'Light'), isTrue, reason: 'left is forward');
      },
    );

    testWidgets('a screen reader hears a menu of items, checks and shortcuts', (
      t,
    ) async {
      final reader = t.ensureSemantics();
      await show(t);
      await rightClick(t, const Offset(150, 150));
      expect(
        t.getSemantics(find.text('Show Grid')),
        isSemantics(
          label: 'Show Grid',
          isChecked: true,
          hasCheckedState: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      expect(
        t.getSemantics(find.text('Rotate Right')),
        isSemantics(
          label: 'Rotate Right',
          hint: 'Command R',
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
        ),
      );
      expect(
        t.getSemantics(find.text('Set as Wallpaper')),
        isSemantics(
          label: 'Set as Wallpaper',
          isEnabled: false,
          hasEnabledState: true,
        ),
      );
      expect(
        t.getSemantics(find.text('Adjust')),
        isSemantics(
          label: 'Adjust',
          isExpanded: false,
          hasExpandedState: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
        ),
      );
      expect(
        find.semantics.byPredicate((n) => n.role == SemanticsRole.menu),
        findsOneWidget,
      );
      reader.dispose();
    });

    testWidgets(
      'on a phone-wide window by its right edge it opens to the left of the pointer, by the foot above it',
      (t) async {
        await show(
          t,
          screen: const Size(390, 844),
          tile: const Offset(200, 100),
          entries: [act('Copy'), act('Paste'), act('Select All')],
        );
        final first = await rightClick(t, const Offset(370, 150));
        final w = panel(t).width;
        expect(
          panel(t).topRight,
          const Offset(370, 150),
          reason: '$w wide does not fit after 370',
        );
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await first.removePointer();
        await t.pumpAndSettle();
        await show(
          t,
          screen: const Size(390, 844),
          tile: const Offset(100, 650),
        );
        await rightClick(t, const Offset(150, 800));
        expect(panel(t).bottom, 800);
      },
    );

    testWidgets(
      'a finger keeps the iOS menu on a Mac; a mouse keeps it on an iPhone',
      (t) async {
        await show(t);
        final g = await t.startGesture(
          t.getCenter(find.byKey(const Key('tile'))),
        );
        await t.pump(const Duration(milliseconds: 800));
        await g.up();
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsNothing);
        expect(find.byType(GlassRow), findsWidgets);
        await t.tapAt(const Offset(1000, 800));
        await t.pumpAndSettle();
        await show(t, platform: TargetPlatform.iOS);
        await rightClick(t, const Offset(150, 150));
        expect(find.byType(DeskMenu), findsNothing);
        expect(find.byType(GlassRow), findsWidgets);
      },
    );
  });

  group('desktop pop-up of GlassMenu', () {
    Widget menu() => GlassMenu(
      semanticLabel: 'Sort',
      items: [
        GlassMenuItem(
          label: 'Date',
          checked: true,
          onSelected: () => ran.add('Date'),
        ),
        GlassMenuItem(
          label: 'Name',
          checked: false,
          onSelected: () => ran.add('Name'),
        ),
        GlassMenuItem(
          label: 'Size',
          checked: false,
          onSelected: () => ran.add('Size'),
        ),
      ],
      child: const SizedBox(
        width: 72,
        height: 24,
        child: Center(child: Text('Sort')),
      ),
    );

    testWidgets(
      'a click opens it 8 under the button, its rows in line with the button',
      (t) async {
        await show(
          t,
          child: Align(alignment: Alignment.topLeft, child: menu()),
        );
        final button = t.getRect(find.byType(GlassMenu));
        await t.tap(find.byType(GlassMenu), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsOneWidget);
        expect(panel(t).top, button.bottom + 8);
        expect(row(t, 'Date').left + 5, button.left);
        expect(marked(t, 'Date'), isFalse, reason: 'a click marks nothing');
        await t.tap(find.text('Name'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(ran, ['Name']);
        expect(find.byType(DeskMenu), findsNothing);
      },
    );

    testWidgets(
      'Return on the focused button opens it at its first row; a finger unfolds the glass',
      (t) async {
        await show(
          t,
          child: Align(alignment: Alignment.topLeft, child: menu()),
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final button = FocusManager.instance.primaryFocus;
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(marked(t, 'Date'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        expect(marked(t, 'Name'), isTrue, reason: 'the keys are in the menu');
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsNothing);
        expect(
          FocusManager.instance.primaryFocus,
          button,
          reason: 'the keys go back to the button',
        );
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(ran, ['Size']);
        await t.tap(find.byType(GlassMenu));
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsNothing);
        expect(find.byType(GlassRow), findsWidgets);
      },
    );
  });
}
