import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;

// Icons side by side, headings, and rows that leave the menu open, in a menu with a Mac's sizes. How high they are is AppKit's, of macOS 27.3;
// how they look and what the keys do is ours.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  GlassMenuItem item(
    String label, {
    bool icon = false,
    bool? checked,
    bool closes = true,
    VoidCallback? act,
  }) => GlassMenuItem(
    label: label,
    icon: icon ? SizedBox.square(key: ValueKey(label), dimension: 16) : null,
    checked: checked,
    closeOnActivate: closes,
    onPressed: () {
      chosen.add(label);
      act?.call();
    },
  );
  List<GlassMenuItem> all({bool hidden = true, VoidCallback? toggle}) => [
    GlassMenuItem.icons([
      for (final label in ['Copy', 'Share', 'Print', 'Lock', 'Pin'])
        item(label, icon: true),
    ]),
    item('Rename'),
    item('Move'),
    const GlassMenuItem.heading('Show'),
    item('Hidden', checked: hidden, closes: false, act: toggle),
    item('Endings', checked: false, closes: false),
  ];

  Future<void> show(
    WidgetTester t,
    List<GlassMenuItem> Function(StateSetter set) items, {
    TextDirection way = TextDirection.ltr,
    bool key = false,
  }) async {
    t.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.macOS,
        child: GlassApp(
          home: Directionality(
            textDirection: way,
            child: Center(
              child: StatefulBuilder(
                builder: (context, set) => GlassMenu(
                  semanticLabel: 'More',
                  items: items(set),
                  child: const SizedBox.square(
                    key: Key('button'),
                    dimension: 28,
                    child: ColoredBox(color: Color(0xFF606060)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (key) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
    } else {
      await t.tap(
        find.byKey(const Key('button')),
        kind: PointerDeviceKind.mouse,
      );
    }
    await t.pumpAndSettle();
  }

  final menu = find.byType(DeskMenu);
  Rect panel(WidgetTester t) =>
      t.getRect(find.descendant(of: menu, matching: find.byType(Glass)).first);
  // A row by its label, an icon by its key.
  Finder part(String label) {
    final icon = find.byKey(ValueKey(label));
    return find
        .ancestor(
          of: icon.evaluate().isEmpty ? find.text(label) : icon,
          matching: find.byWidgetPredicate(
            (w) => const {'_Row', '_Icon'}.contains('${w.runtimeType}'),
          ),
        )
        .first;
  }

  Rect at(WidgetTester t, String label) =>
      t.getRect(part(label)).shift(-panel(t).topLeft);
  Color? under(WidgetTester t, String label) => t
      .widgetList<DecoratedBox>(
        find.descendant(of: part(label), matching: find.byType(DecoratedBox)),
      )
      .map((box) => box.decoration)
      .whereType<ShapeDecoration>()
      .first
      .color;
  String? marked(WidgetTester t) => [
    for (final label in [
      'Copy', 'Share', 'Print', 'Lock', 'Pin', 'Rename', 'Move', 'Hidden', //
      'Endings',
    ])
      if (under(t, label) != null) label,
  ].singleOrNull;

  testWidgets("it stands as a Mac's: all the icons in one line", (t) async {
    await show(t, (_) => all());
    expect(at(t, 'Copy'), const Rect.fromLTWH(5, 5, 33, 31));
    expect(at(t, 'Pin'), const Rect.fromLTWH(137, 5, 33, 31));
    expect(at(t, 'Rename').top, 47);
    // A line, 11, and the heading, a row high.
    expect(at(t, 'Hidden').top, 47 + 2 * 24 + 11 + 24);
    expect(panel(t).height, 47 + 2 * 24 + 11 + 3 * 24 + 5);
    expect(panel(t).width, greaterThanOrEqualTo(175));
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('a long heading makes the menu wide enough for it', (t) async {
    await show(
      t,
      (_) => [
        const GlassMenuItem.heading('Everything that was shared this week'),
        item('Move'),
      ],
    );
    final words = t.renderObject<RenderParagraph>(
      find.text('Everything that was shared this week'),
    );
    expect(words.didExceedMaxLines, isFalse);
    expect(
      words.getMaxIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(words.size.width),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('right to left the first icon is at the right', (t) async {
    await show(t, (_) => all(), way: TextDirection.rtl);
    expect(at(t, 'Copy').right, panel(t).width - 5);
    expect(at(t, 'Share').left, lessThan(at(t, 'Copy').left));
  });

  testWidgets('a pointer marks an icon and chooses it, and hears its name', (
    t,
  ) async {
    await show(t, (_) => all());
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.moveTo(t.getCenter(part('Print')));
    await t.pump();
    expect(marked(t), 'Print');
    await t.pump(GlassTooltip.wait + const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(find.text('Print'), findsOneWidget);
    await mouse.down(t.getCenter(part('Print')));
    await mouse.up();
    await t.pumpAndSettle();
    expect(chosen, ['Print']);
    expect(menu, findsNothing);
    expect(find.text('Print'), findsNothing);
  });

  for (final way in TextDirection.values) {
    testWidgets(
      'the arrows go along the icons and back to the same one, ${way.name}',
      (t) async {
        final on = way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft,
            back = way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight;
        await show(t, (_) => all(), way: way, key: true);
        Future<String?> press(LogicalKeyboardKey key) async {
          await t.sendKeyEvent(key);
          await t.pumpAndSettle();
          return marked(t);
        }

        expect(marked(t), 'Copy');
        expect(await press(on), 'Share');
        expect(await press(on), 'Print');
        expect(await press(back), 'Share');
        expect(await press(LogicalKeyboardKey.arrowDown), 'Rename');
        expect(await press(LogicalKeyboardKey.arrowUp), 'Share');
        expect(await press(LogicalKeyboardKey.arrowUp), 'Share');
        expect(await press(LogicalKeyboardKey.end), 'Endings');
        expect(await press(LogicalKeyboardKey.arrowUp), 'Hidden');
        // Over the heading.
        expect(await press(LogicalKeyboardKey.arrowUp), 'Move');
        expect(await press(LogicalKeyboardKey.arrowDown), 'Hidden');
        expect(await press(LogicalKeyboardKey.enter), 'Hidden');
        expect(chosen, ['Hidden']);
        // A typed letter finds an icon too.
        expect(await press(LogicalKeyboardKey.keyL), 'Lock');
      },
    );
  }

  testWidgets('a click on a heading leaves the menu', (t) async {
    await show(t, (_) => all());
    await t.tap(
      find.text('Show'),
      kind: PointerDeviceKind.mouse,
      warnIfMissed: false,
    );
    await t.pumpAndSettle();
    expect(menu, findsOneWidget);
    expect(chosen, isEmpty);
  });

  testWidgets('a row that says so leaves it open, with its new check', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    var hidden = true;
    await show(
      t,
      (set) => all(hidden: hidden, toggle: () => set(() => hidden = !hidden)),
    );
    CheckedState on() =>
        t.getSemantics(part('Hidden')).flagsCollection.isChecked;
    expect(on(), CheckedState.isTrue);
    await t.tap(part('Hidden'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(on(), CheckedState.isFalse);
    expect(marked(t), 'Hidden');
    await t.tap(part('Copy'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(chosen, ['Hidden', 'Copy']);
    expect(menu, findsNothing);
    semantics.dispose();
  });

  testWidgets('an open submenu goes on as its row stays', (t) async {
    var on = false;
    await show(
      t,
      (set) => [
        item('Rename'),
        GlassMenuItem.submenu(
          label: 'View',
          items: [
            item(
              on ? 'Grid is on' : 'Grid is off',
              closes: false,
              act: () => set(() => on = !on),
            ),
          ],
        ),
      ],
      key: true,
    );
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.enter,
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }
    expect(find.text('Grid is on'), findsOneWidget);
    expect(under(t, 'Grid is on'), isNotNull);
  });

  testWidgets('showGlassMenu asks its builder again after a row that stays', (
    t,
  ) async {
    var by = 'Name';
    t.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.macOS,
        child: GlassApp(
          home: Center(
            child: Builder(
              builder: (context) => GlassButton(
                onPressed: () => showGlassMenu(
                  context,
                  itemBuilder: (_) => [
                    const GlassMenuItem.heading('Sort by'),
                    for (final way in ['Name', 'Date', 'Size'])
                      item(
                        way,
                        checked: by == way,
                        closes: false,
                        act: () => by = way,
                      ),
                  ],
                ),
                child: const Text('Sort'),
              ),
            ),
          ),
        ),
      ),
    );
    final semantics = t.ensureSemantics();
    await t.tap(find.text('Sort'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    List<String> on() => [
      for (final way in ['Name', 'Date', 'Size'])
        if (t.getSemantics(part(way)).flagsCollection.isChecked ==
            CheckedState.isTrue)
          way,
    ];
    expect(on(), ['Name']);
    for (final way in ['Date', 'Size']) {
      await t.tap(part(way), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(on(), [way]);
    }
    semantics.dispose();
  });

  testWidgets("the system's own menu bar has them as rows", (t) async {
    await t.pumpWidget(
      GlassApp(
        home: GlassMenuBar(
          menus: [
            GlassMenuItem.submenu(
              label: 'File',
              items: [
                GlassMenuItem.icons([
                  item('Copy', icon: true),
                  item('Share', icon: true),
                ]),
                item('Rename'),
                const GlassMenuItem.heading('Show'),
                item('Hidden', checked: true),
              ],
            ),
          ],
          child: const SizedBox.expand(),
        ),
      ),
    );
    final file =
        t.widget<PlatformMenuBar>(find.byType(PlatformMenuBar)).menus.last
            as PlatformMenu;
    expect(
      [
        for (final group in file.menus)
          [
            for (final row in (group as PlatformMenuItemGroup).members)
              (row.label, row.onSelected != null),
          ],
      ],
      [
        [('Copy', true), ('Share', true)],
        [('Rename', true)],
        [('Show', false), ('Hidden', true)],
      ],
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
