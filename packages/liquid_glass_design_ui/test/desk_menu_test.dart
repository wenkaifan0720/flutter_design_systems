import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:liquid_glass_design_ui/src/float.dart' show MenuChevron;
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/laws.dart' show GlassLaws;
import 'package:liquid_glass_design_ui/src/tones.dart' show AccentTones;

import 'solid.dart';

// The numbers are Apple's, measured on the Photo menu of a small Mac app on macOS 27.2:
// rows 24 high, 5 in, labels 13 points 17 in (31 with a check), shortcuts and chevrons ending 20.5 from the edge, a
// submenu's first row level with its row and its side 5.5 into the menu.
void main() {
  late List<String> ran;
  // How long the pointer rests on a row before its submenu comes.
  const rests = Duration(milliseconds: 260);
  setUp(() => ran = []);

  GlassMenuItem act(
    String label, {
    bool on = true,
    bool? checked,
    MenuSerializableShortcut? keys,
  }) => GlassMenuItem(
    label: label,
    onPressed: on ? () => ran.add(label) : null,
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
    GlassAccent? accent,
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
            child: GlassScope(accent: accent, child: child!),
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

    GlassMenuItem key(String label, LogicalKeyboardKey k) =>
        act(label, keys: SingleActivator(k, meta: true));

    testWidgets('a wide sign or a letter stands in the middle of its column', (
      t,
    ) async {
      await show(
        t,
        entries: [
          key('Wide', LogicalKeyboardKey.keyW),
          key('Thin', LogicalKeyboardKey.keyI),
          key('Bin', LogicalKeyboardKey.backspace),
        ],
      );
      await rightClick(t, const Offset(150, 150));
      final middle = moreOrLessEquals(
        panel(t).right - 20.5 - 4.5,
        epsilon: .01,
      );
      expect(t.getCenter(find.text('W')).dx, middle);
      expect(t.getCenter(find.text('I')).dx, middle);
      final signs = t.renderObjectList<RenderCustomPaint>(
        find.descendant(of: rowOf('Bin'), matching: find.byType(CustomPaint)),
      );
      expect([
        for (final sign in signs)
          sign.localToGlobal(sign.size.center(Offset.zero)).dx,
      ], contains(middle));
    });

    testWidgets('a key with a name starts where the letters do', (t) async {
      await show(
        t,
        entries: [
          key('Wide', LogicalKeyboardKey.keyW),
          key('Look', LogicalKeyboardKey.f12),
        ],
      );
      await rightClick(t, const Offset(150, 150));
      final name = t.getRect(find.text('F12'));
      expect(
        name.left,
        moreOrLessEquals(t.getCenter(find.text('W')).dx - 4.5, epsilon: .01),
      );
      expect(name.right, moreOrLessEquals(panel(t).right - 20.5, epsilon: .01));
    });

    for (final light in Brightness.values) {
      testWidgets(
        "a shortcut is as pale as a Mac's, and as the words of a row that is off, ${light.name}",
        (t) async {
          t.platformDispatcher.platformBrightnessTestValue = light;
          addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
          await show(
            t,
            entries: [
              act('On', keys: const SingleActivator(LogicalKeyboardKey.keyL)),
              act(
                'Off',
                on: false,
                keys: const SingleActivator(LogicalKeyboardKey.keyR),
              ),
            ],
          );
          await rightClick(t, const Offset(150, 150));
          Color ink(String words) => t
              .renderObject<RenderParagraph>(find.text(words))
              .text
              .style!
              .color!;
          expect(ink('R'), ink('Off'));
          expect(ink('L').a, closeTo(.25, .001));
          expect(ink('L').r, light == Brightness.light ? 0 : 1);
        },
      );
    }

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
      'the arrows go through the rows past lines and off rows and stop at the last, Home and End go to the ends',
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
        expect(at(), 'Delete Photograph', reason: 'the last one');
        await key(LogicalKeyboardKey.home);
        expect(at(), 'Rotate Left');
        await key(LogicalKeyboardKey.end);
        expect(at(), 'Delete Photograph');
        await key(LogicalKeyboardKey.keyD);
        expect(at(), 'Duplicate', reason: 'a typed letter');
        await key(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(ran, ['Duplicate']);
        expect(find.byType(DeskMenu), findsNothing);
      },
    );

    testWidgets(
      "the row under the pointer is on the app's own accent, deeper",
      (t) async {
        final accent = GlassAccent.from(const Color(0xFF2E7D32));
        await show(t, accent: accent);
        final mouse = await rightClick(t, const Offset(150, 150));
        addTearDown(mouse.removePointer);
        await mouse.moveTo(t.getCenter(find.text('Rotate Left')));
        await t.pump();
        expect(marked(t, 'Rotate Left'), isTrue);
        expect(
          find.descendant(
            of: rowOf('Rotate Left'),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is ShapeDecoration &&
                  (w.decoration as ShapeDecoration).color ==
                      accent.chosenRow.light,
            ),
          ),
          findsOneWidget,
        );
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
        await t.pump(rests);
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
        await t.pump(rests);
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
      'forward opens a submenu at its first row, back closes it alone',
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
        expect(
          t.getRect(find.text('Rotate Left')).right,
          moreOrLessEquals(p.right - 31),
        );
        expect(
          t.getRect(find.text('L')).left,
          greaterThan(p.left + 20.5 - 1),
          reason: 'shortcuts at the left end',
        );
        await mouse.moveTo(t.getCenter(find.text('Adjust')));
        await t.pump(rests);
        expect(panel(t, 1).right, moreOrLessEquals(p.left + 5.5));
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
          onPressed: () => ran.add('Date'),
        ),
        GlassMenuItem(
          label: 'Name',
          checked: false,
          onPressed: () => ran.add('Name'),
        ),
        GlassMenuItem(
          label: 'Size',
          checked: false,
          onPressed: () => ran.add('Size'),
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
        await t.sendKeyEvent(LogicalKeyboardKey.end);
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

  group('desktop pop-up of GlassMenuPicker', () {
    const names = ['Play Tone', 'Speak Text', 'Do Nothing'];
    Widget picker({
      String value = 'Speak Text',
      List<String> options = names,
      bool glass = false,
      double? wide,
    }) {
      final it = GlassMenuPicker<String>(
        value: value,
        options: options,
        glass: glass,
        onChanged: ran.add,
        semanticLabel: 'Action',
      );
      return Align(
        alignment: AlignmentDirectional.topStart,
        child: GlassSizes.desktop(
          child: wide == null ? it : SizedBox(width: wide, child: it),
        ),
      );
    }

    Finder button() => find.byType(GlassMenuPicker<String>);
    // The button's own words, not the menu's.
    Rect words(WidgetTester t, String value) => t.getRect(
      find.descendant(of: button(), matching: find.text(value)).first,
    );
    Rect label(WidgetTester t, String name) => t.getRect(
      find.descendant(of: find.byType(DeskMenu), matching: find.text(name)),
    );
    Future<void> click(WidgetTester t) async {
      await t.tap(button(), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
    }

    for (final glass in [false, true]) {
      testWidgets(
        'the option chosen lies over the ${glass ? 'glass ' : ''}button, its words level with the button\'s and 6.5 further in',
        (t) async {
          await show(t, child: picker(glass: glass));
          final own = words(t, 'Speak Text');
          await click(t);
          expect(find.byType(DeskMenu), findsOneWidget);
          final over = label(t, 'Speak Text');
          expect(over.center.dy, moreOrLessEquals(own.center.dy, epsilon: .5));
          expect(over.left - own.left, moreOrLessEquals(6.5, epsilon: .01));
          expect(row(t, 'Play Tone').bottom, row(t, 'Speak Text').top);
          expect(ran, isEmpty, reason: 'the click that opens it chooses none');
        },
      );
    }

    testWidgets('it is never narrower than its button', (t) async {
      await show(t, child: picker(wide: 176));
      final own = t.getRect(find.byType(GlassMenu));
      await click(t);
      expect(panel(t).width, greaterThanOrEqualTo(own.width));
    });

    testWidgets('right to left it is mirrored', (t) async {
      await show(t, way: TextDirection.rtl, child: picker());
      final own = words(t, 'Speak Text');
      await click(t);
      expect(
        own.right - label(t, 'Speak Text').right,
        moreOrLessEquals(6.5, epsilon: .01),
      );
    });

    for (final (where, tile, value) in [
      ('the top', const Offset(100, 0), 'Do Nothing'),
      ('the foot', const Offset(100, 870), 'Play Tone'),
      ('the side', const Offset(0, 100), 'Play Tone'),
    ]) {
      testWidgets('by ${where} of the window it slides in', (t) async {
        await show(
          t,
          tile: tile,
          child: picker(value: value),
        );
        await click(t);
        final it = panel(t);
        expect(it.top, greaterThanOrEqualTo(0));
        expect(it.left, greaterThanOrEqualTo(0));
        expect(it.bottom, lessThanOrEqualTo(900));
        expect(row(t, 'Do Nothing').bottom, lessThanOrEqualTo(900));
      });
    }

    testWidgets(
      'pressed, moved to an option and let go, it gives that option',
      (t) async {
        await show(t, child: picker());
        final mouse = await t.startGesture(
          t.getCenter(button()),
          kind: PointerDeviceKind.mouse,
        );
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsOneWidget);
        await mouse.moveTo(row(t, 'Do Nothing').center);
        await t.pumpAndSettle();
        await mouse.up();
        await t.pumpAndSettle();
        expect(ran, ['Do Nothing']);
        expect(find.byType(DeskMenu), findsNothing);
      },
    );

    testWidgets('the keys start at the option chosen', (t) async {
      await show(t, child: picker());
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(marked(t, 'Speak Text'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(ran, ['Do Nothing']);
    });

    testWidgets(
      'opened with a click, the arrows go on from the option chosen',
      (t) async {
        for (final (key, to) in const [
          (LogicalKeyboardKey.arrowDown, 'Do Nothing'),
          (LogicalKeyboardKey.arrowUp, 'Play Tone'),
        ]) {
          ran.clear();
          await show(t, child: picker());
          final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
          await mouse.addPointer(location: t.getCenter(button()));
          await mouse.down(t.getCenter(button()));
          await mouse.up();
          // Off its rows, one of which would be marked under it.
          await mouse.moveTo(const Offset(1400, 880));
          await t.pumpAndSettle();
          expect(marked(t, 'Speak Text'), isFalse);
          await t.sendKeyEvent(key);
          await t.pumpAndSettle();
          expect(marked(t, to), isTrue);
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
          await t.pumpAndSettle();
          expect(ran, [to]);
          await mouse.removePointer();
        }
      },
    );

    testWidgets('taller than the window, it shows the option chosen', (
      t,
    ) async {
      final many = [for (var i = 0; i < 60; i++) 'Option ${i}'];
      await show(
        t,
        screen: const Size(1200, 500),
        child: picker(value: 'Option 50', options: many),
      );
      await click(t);
      final it = panel(t), chosen = row(t, 'Option 50');
      expect(it.height, lessThanOrEqualTo(500));
      expect(chosen.top, greaterThanOrEqualTo(it.top));
      expect(chosen.bottom, lessThanOrEqualTo(it.bottom));
    });
  });

  group('a menu taller than the window', () {
    List<GlassMenuItem> many({bool sub = false}) => [
      for (var i = 0; i < 60; i++) act('Option $i'),
      if (sub)
        GlassMenuItem.submenu(
          label: 'More',
          items: [for (var i = 0; i < 60; i++) act('Choice $i')],
        ),
    ];
    void inView(WidgetTester t, String label, {int menu = 0}) {
      final all = panel(t, menu), it = row(t, label);
      expect(marked(t, label), isTrue, reason: label);
      expect(it.top, greaterThanOrEqualTo(all.top + 5), reason: label);
      expect(it.bottom, lessThanOrEqualTo(all.bottom - 5), reason: label);
    }

    Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pump();
    }

    testWidgets('scrolls with the row the keys mark', (t) async {
      await show(t, screen: const Size(1200, 500), entries: many(sub: true));
      final mouse = await rightClick(t, const Offset(150, 150));
      await mouse.moveTo(const Offset(1000, 400));
      await t.pump();
      for (var i = 0; i < 40; i++) {
        await key(t, LogicalKeyboardKey.arrowDown);
        inView(t, 'Option $i');
      }
      // One row further at a time, and back over the rows in view without a move.
      final top = row(t, 'Option 0').top;
      await key(t, LogicalKeyboardKey.arrowUp);
      expect(row(t, 'Option 0').top, top);
      await key(t, LogicalKeyboardKey.home);
      inView(t, 'Option 0');
      expect(row(t, 'Option 0').top, panel(t).top + 5);
      // At the last row, whose submenu is as tall.
      await key(t, LogicalKeyboardKey.end);
      inView(t, 'More');
      expect(row(t, 'More').bottom, panel(t).bottom - 5);
      await key(t, LogicalKeyboardKey.arrowRight);
      inView(t, 'Choice 0', menu: 1);
      await key(t, LogicalKeyboardKey.end);
      inView(t, 'Choice 59', menu: 1);
      await key(t, LogicalKeyboardKey.enter);
      expect(ran, ['Choice 59']);
    });

    testWidgets('goes on by itself with the pointer at an edge', (t) async {
      await show(t, screen: const Size(1200, 500), entries: many());
      final mouse = await rightClick(t, const Offset(150, 150));
      await t.pump();
      final all = panel(t);
      bool signs(AxisDirection way) => t
          .widgetList<MenuChevron>(find.byType(MenuChevron))
          .any((sign) => sign.way == way);
      expect(signs(AxisDirection.down), isTrue);
      expect(signs(AxisDirection.up), isFalse);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.foregroundPainter is ScrollbarPainter,
        ),
        findsNothing,
      );
      final top = row(t, 'Option 0').top;
      await mouse.moveTo(Offset(all.center.dx, all.bottom - 8));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(top - row(t, 'Option 0').top, moreOrLessEquals(240, epsilon: 8));
      expect(signs(AxisDirection.up), isTrue);
      // The rows under the sign are neither marked nor pressed.
      expect(
        [for (var i = 0; i < 60; i++) i].any((i) => marked(t, 'Option $i')),
        isFalse,
      );
      await mouse.down(Offset(all.center.dx, all.bottom - 8));
      await mouse.up();
      await t.pump();
      expect(ran, isEmpty);
      // Off it, it stands.
      await mouse.moveTo(all.center);
      await t.pump();
      final now = row(t, 'Option 0').top;
      await t.pump(const Duration(seconds: 1));
      expect(row(t, 'Option 0').top, now);
      // At the end the sign goes, and the last row comes under the pointer.
      await mouse.moveTo(Offset(all.center.dx, all.bottom - 8));
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(signs(AxisDirection.down), isFalse);
      expect(row(t, 'Option 59').bottom, all.bottom - 5);
      await mouse.moveBy(const Offset(1, 0));
      await t.pump();
      expect(marked(t, 'Option 59'), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('scrolls to the row a letter goes to', (t) async {
      await show(
        t,
        screen: const Size(1200, 500),
        entries: [...many(), act('Zoom')],
      );
      await rightClick(t, const Offset(150, 150));
      await key(t, LogicalKeyboardKey.keyZ);
      inView(t, 'Zoom');
    });

    testWidgets('leaves the mark with the keys under a pointer that rests', (
      t,
    ) async {
      await show(t, screen: const Size(1200, 500), entries: many());
      final mouse = await rightClick(t, const Offset(150, 150));
      final at = panel(t).center;
      await mouse.moveTo(at);
      await t.pumpAndSettle();
      await key(t, LogicalKeyboardKey.end);
      await t.pumpAndSettle();
      inView(t, 'Option 59');
      // It takes the mark back as soon as it moves.
      await mouse.moveTo(at + const Offset(1, 0));
      await t.pumpAndSettle();
      expect(marked(t, 'Option 59'), isFalse);
    });
  });

  // A real menu of 181 by 141 points over a photograph (macOS 27.2), against the same window without it: fitted on its four sides to .001.
  testWidgets("it casts the shadow of a Mac's menu, a phone's glass its own", (
    t,
  ) async {
    await show(t);
    await rightClick(t, t.getCenter(find.byKey(const Key('tile'))));
    await t.pumpAndSettle();
    final look = t
        .widget<GlassPane>(
          find
              .ancestor(
                of: find.text('Rotate Left'),
                matching: find.byType(GlassPane),
              )
              .first,
        )
        .look;
    List<double> shadow({required bool dark, required bool menu}) => GlassLaws(
      size: const Size(181, 141),
      radius: 12,
      kind: look.kind,
      dark: dark,
      read: menu && look.read,
      rounded: true,
    ).shadow;
    expect(shadow(dark: false, menu: true), [.21, 17, 10]);
    expect(shadow(dark: true, menu: true), [.24, 17, 10]);
    expect(shadow(dark: false, menu: false).first, lessThan(.12));
  });
}
