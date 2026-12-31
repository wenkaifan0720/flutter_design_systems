import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:liquid_glass_design_ui/src/unfold.dart' show UnfoldWords;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// A tab view's sidebar, against a SwiftUI TabView with .sidebarAdaptable on the iPadOS 27.2 simulator, an iPad Pro 13-inch
// in landscape (1376 by 1032 points).
void main() {
  const size = Size(1376, 1032);
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> pad(
    WidgetTester t,
    Widget home, {
    TextDirection way = TextDirection.ltr,
    double text = 1,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  // A page with a bar and a button the keyboard reaches.
  Widget page() => Stack(
    children: [
      const Positioned.fill(child: ColoredBox(color: Color(0xFFF2F2F7))),
      // A key at the top of the page, higher than the places: Tab still comes to the sidebar first.
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        child: GlassNavigationBar(
          title: const Text('Page'),
          trailing: [
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const SizedBox.square(dimension: 24),
                  semanticLabel: 'Help',
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
      Center(
        child: GlassButton(onPressed: () {}, child: const Text('On the page')),
      ),
    ],
  );

  Widget app({
    GlassSplitColumns columns = GlassSplitColumns.all,
    ValueChanged<GlassSplitColumns>? onColumns,
    String hideLabel = 'Hide Sidebar',
    List<int>? chosen,
    List<Widget> buttons = const [],
  }) {
    var value = 0;
    return StatefulBuilder(
      builder: (context, setState) => GlassSplitView.tabs(
        columns: columns,
        onColumnsChanged: onColumns,
        hideSidebarLabel: hideLabel,
        sidebar: GlassSidebar<int>.tabs(
          value: value,
          buttons: buttons,
          onChanged: (v) {
            chosen?.add(v);
            setState(() => value = v);
          },
          sections: [
            GlassSidebarSection(
              items: [
                for (final (i, name) in names.indexed)
                  GlassSidebarItem(
                    value: i,
                    icon: const SizedBox.square(dimension: 24),
                    label: Text(name),
                  ),
              ],
            ),
          ],
        ),
        detail: page(),
      ),
    );
  }

  Finder row(String name) => find
      .ancestor(of: find.text(name), matching: find.byType(GestureDetector))
      .first;
  bool accent(String name) => find
      .ancestor(of: find.text(name), matching: find.byType(BackdropFilter))
      .evaluate()
      .isNotEmpty;
  String? focused() {
    final node = FocusManager.instance.primaryFocus;
    for (final name in names) {
      if (find
          .ancestor(
            of: find.text(name),
            matching: find.byWidgetPredicate(
              (w) => w is Focus && w.focusNode == node,
            ),
          )
          .evaluate()
          .isNotEmpty) {
        return name;
      }
    }
    return null;
  }

  testWidgets(
    'it is 280 wide, its places 44 apart from 73, each 20 in, the icon\'s middle 30 into it and the words 55; Hide Sidebar a circle of 44, 10 from the top without a status bar and 10 from the end',
    (t) async {
      await pad(t, app());
      expect(t.getSize(find.byType(GlassSidebar<int>)).width, 280);
      for (final (i, name) in names.indexed) {
        final r = t.getRect(row(name));
        expect(r.top, 73 + 44.0 * i, reason: name);
        expect(r.height, 44, reason: name);
        expect(t.getTopLeft(find.text(name)).dx, 75, reason: name);
      }
      expect(
        t.getRect(find.bySemanticsLabel('Hide Sidebar')),
        const Rect.fromLTWH(226, 10, 44, 44),
      );
      // The page starts after it, as a safe area does.
      expect(t.getTopLeft(find.text('Page')).dx, greaterThan(280));
    },
  );

  testWidgets(
    'right to left it lies along the right, Hide Sidebar at its end',
    (t) async {
      await pad(t, app(), way: TextDirection.rtl);
      expect(t.getRect(find.byType(GlassSidebar<int>)).left, size.width - 280);
      expect(
        t.getRect(find.bySemanticsLabel('Hide Sidebar')).left,
        size.width - 280 + 10,
      );
    },
  );

  testWidgets(
    'an arrow chooses and gives the keyboard to the page, as an iPad\'s does: the place turns grey and the next arrows are the page\'s',
    (t) async {
      final chosen = <int>[];
      await pad(t, app(chosen: chosen));
      // Until the sidebar is used the page is: its chosen place is grey at launch.
      expect(accent('Today'), isFalse);
      // Tab comes to Hide Sidebar, then to the chosen place alone.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(focused(), 'Today');
      expect(accent('Today'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(chosen, [1]);
      expect(focused(), isNull);
      expect(accent('Tasks'), isFalse);
      expect(
        find.ancestor(
          of: find.text('Tasks'),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
      // A second arrow, and one back, choose nothing more and leave the keyboard where it is.
      final page = FocusManager.instance.primaryFocus;
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pumpAndSettle();
      expect(chosen, [1]);
      expect(accent('Tasks'), isFalse);
      expect(FocusManager.instance.primaryFocus, same(page));
      // Shift-Tab comes back to the chosen place, on the accent again, and the arrows go on from it.
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
      expect(focused(), 'Tasks');
      expect(accent('Tasks'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(chosen, [1, 2]);
      expect(accent('Time'), isFalse);
    },
  );

  testWidgets(
    'a click leaves the place grey but the keyboard on it: an arrow chooses the next at once, and Tab goes on to the page',
    (t) async {
      final chosen = <int>[];
      await pad(t, app(chosen: chosen));
      await t.tap(row('Tasks'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(chosen, [1]);
      expect(focused(), 'Tasks');
      // Grey after a tap, as an iPad's.
      expect(accent('Tasks'), isFalse);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(chosen, [1, 2]);
      expect(focused(), isNull);
      expect(accent('Time'), isFalse);
      // Tab or Shift-Tab into the sidebar puts its place on the accent.
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
      expect(focused(), 'Time');
      expect(accent('Time'), isTrue);

      await pad(t, app(chosen: chosen..clear()));
      await t.tap(row('Time'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      // The other places aren't on Tab's way: it goes on to the page, past Hide Sidebar.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(focused(), isNull);
      expect(
        FocusManager.instance.primaryFocus?.context?.widget,
        isNot(isA<Semantics>()),
      );
      expect(accent('Time'), isFalse);
    },
  );

  testWidgets(
    'a pointer resting on a place lays nothing under it, as on an iPad; the place is chosen as a press lifts',
    (t) async {
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await pad(t, app());
      Color wash() {
        final boxes = find
            .descendant(of: row('Time'), matching: find.byType(DecoratedBox))
            .evaluate()
            .map((e) => (e.widget as DecoratedBox).decoration);
        return boxes.whereType<ShapeDecoration>().first.color ??
            const Color(0x00000000);
      }

      await mouse.moveTo(t.getCenter(row('Time')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 240));
      expect(wash().a, 0);
      await mouse.down(t.getCenter(row('Time')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(wash().a, 0);
      expect(accent('Time'), isFalse);
      await mouse.up();
      await t.pumpAndSettle();
      expect(focused(), 'Time');
      expect(accent('Time'), isFalse);
    },
  );

  testWidgets(
    'once an arrow has handed the page the keyboard, Tab goes straight to its first key and Shift-Tab straight back, never resting where nothing shows',
    (t) async {
      final semantics = t.ensureSemantics();
      final chosen = <int>[];
      await pad(t, app(chosen: chosen));
      List<SemanticsNode> lit() {
        final out = <SemanticsNode>[];
        bool walk(SemanticsNode node) {
          if (!node.isMergedIntoParent &&
              node.getSemanticsData().flagsCollection.isFocused ==
                  Tristate.isTrue) {
            out.add(node);
          }
          node.visitChildren(walk);
          return true;
        }

        walk(
          t.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ??
              t.getSemantics(find.byType(GlassSplitView)),
        );
        return out;
      }

      Rect key() => t.getRect(find.bySemanticsLabel('Help'));
      await t.tap(row('Tasks'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pumpAndSettle();
      expect(chosen, [1, 2]);
      // The page holds the keyboard off Tab's way, and says so, so that a browser's own focus is there too and Tab goes on from the page.
      final held = FocusManager.instance.primaryFocus!;
      expect(held.skipTraversal, isTrue);
      expect(lit(), hasLength(1));
      expect(lit().single.rect.size.width, greaterThan(key().width));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        key().contains(FocusManager.instance.primaryFocus!.rect.center),
        isTrue,
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('Help')),
        isSemantics(isFocused: true),
      );
      expect(lit(), hasLength(1));
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
      expect(focused(), 'Time');
      expect(accent('Time'), isTrue);
      expect(lit(), hasLength(1));
      semantics.dispose();
    },
  );

  testWidgets(
    'hidden, no bar gets Show Sidebar: the strip has it, at its start, and right to left at its end',
    (t) async {
      var columns = GlassSplitColumns.all, shown = 0;
      Widget strip() => Align(
        alignment: Alignment.topCenter,
        child: GlassTabBar.strip(
          tabs: [for (final name in names) GlassTab(label: name)],
          index: 0,
          onChanged: (_) {},
          onShowSidebar: () => shown++,
        ),
      );
      await pad(
        t,
        StatefulBuilder(
          builder: (context, setState) => Stack(
            children: [
              app(
                columns: columns,
                onColumns: (c) => setState(() => columns = c),
              ),
              if (columns == GlassSplitColumns.detailOnly) strip(),
            ],
          ),
        ),
      );
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pumpAndSettle();
      expect(columns, GlassSplitColumns.detailOnly);
      expect(find.bySemanticsLabel('Show Sidebar'), findsOneWidget);
      final key = t.getRect(find.bySemanticsLabel('Show Sidebar')),
          first = t.getRect(find.text('Today').first);
      expect(key.width, 56);
      expect(key.right, lessThanOrEqualTo(first.left));
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      expect(shown, 1);

      await pad(
        t,
        Directionality(textDirection: TextDirection.rtl, child: strip()),
        way: TextDirection.rtl,
      );
      expect(
        t.getRect(find.bySemanticsLabel('Show Sidebar')).left,
        greaterThanOrEqualTo(t.getRect(find.text('Settings').first).right),
      );
    },
  );

  testWidgets(
    'in a split view\'s sidebar an arrow chooses the next place, and Enter the one the keyboard is on',
    (t) async {
      final chosen = <int>[];
      await pad(
        t,
        GlassSplitView(
          columns: GlassSplitColumns.all,
          sidebar: GlassSidebar<int>(
            value: 0,
            onChanged: chosen.add,
            sections: [
              GlassSidebarSection(
                items: [
                  for (final (i, name) in names.indexed)
                    GlassSidebarItem(
                      value: i,
                      icon: const SizedBox.square(dimension: 24),
                      label: Text(name),
                    ),
                ],
              ),
            ],
          ),
          detail: page(),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
      expect(focused(), 'Tasks');
      expect(chosen, [1]);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(chosen, [1, 1]);
    },
  );

  // Passwords' head: More… 12 before Hide Sidebar, both circles of 44 (frames 36 at 174 and 230, their glass 4 larger all round).
  group('a button before Hide Sidebar', () {
    Widget more([List<String>? picked]) => GlassMenu(
      semanticLabel: 'More',
      items: [
        GlassMenuItem(
          label: 'New Task',
          onPressed: () => picked?.add('New Task'),
        ),
        GlassMenuItem(
          label: 'Show the Tour',
          onPressed: () => picked?.add('Show the Tour'),
        ),
      ],
      child: const Icon(IconData(0xe000)),
    );

    final keys = ['More', 'Hide Sidebar'];

    testWidgets(
      'is a circle of glass 44 across, 12 before it, both 10 from the top without a status bar and the pair 10 from the end',
      (t) async {
        await pad(t, app(buttons: [more()]));
        expect(
          t.getRect(find.bySemanticsLabel('More')),
          const Rect.fromLTWH(170, 10, 44, 44),
        );
        expect(
          t.getRect(find.bySemanticsLabel('Hide Sidebar')),
          const Rect.fromLTWH(226, 10, 44, 44),
        );
        // Their glass: the menu's unfolds out of a circle of 44, Hide Sidebar's is one.
        expect(
          t.getRect(find.byType(GlassUnfold)),
          const Rect.fromLTWH(170, 10, 44, 44),
        );
        expect([
          for (final glass in find.byType(Glass).evaluate())
            t.getRect(find.byWidget(glass.widget)),
        ], contains(const Rect.fromLTWH(226, 10, 44, 44)));
        // The places stay where they were.
        expect(t.getRect(row('Today')).top, 73);
      },
    );

    testWidgets(
      'right to left the head is mirrored: Hide Sidebar 10 from the sidebar\'s left, the button 12 after it',
      (t) async {
        await pad(t, app(buttons: [more()]), way: TextDirection.rtl);
        const left = 1376.0 - 280;
        expect(
          t.getRect(find.bySemanticsLabel('Hide Sidebar')),
          const Rect.fromLTWH(left + 10, 10, 44, 44),
        );
        expect(
          t.getRect(find.bySemanticsLabel('More')),
          const Rect.fromLTWH(left + 66, 10, 44, 44),
        );
      },
    );

    testWidgets(
      'its menu opens over the sidebar, as an iPad\'s from a sidebar\'s head: its end on the button\'s, 8 from the screen\'s side',
      (t) async {
        for (final way in TextDirection.values) {
          await pad(t, app(buttons: [more()]), way: way);
          await t.tap(find.bySemanticsLabel('More'));
          await t.pumpAndSettle();
          final glass = t.getRect(
            find
                .ancestor(
                  of: find.text('New Task'),
                  matching: find.byType(UnfoldWords),
                )
                .first,
          );
          // Level with the button's top, 224 wide, from 8 to 232 points from the screen's side the sidebar is on.
          expect(glass.top, 10, reason: '$way');
          expect(glass.width, 224, reason: '$way');
          expect(
            way == TextDirection.ltr ? glass.left : 1376 - glass.right,
            8,
            reason: '$way',
          );
          await t.tapAt(const Offset(800, 600));
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'after a finger or a pointer its menu leaves the chosen place grey and the keyboard nowhere, open and shut, as an iPad\'s More does',
      (t) async {
        final semantics = t.ensureSemantics();
        final picked = <String>[];
        await pad(t, app(buttons: [more(picked)]));
        bool onMore() =>
            t
                .getSemantics(find.bySemanticsLabel('More'))
                .getSemanticsData()
                .flagsCollection
                .isFocused ==
            Tristate.isTrue;
        expect(accent('Today'), isFalse);
        for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
          // Shut by a tap beside it, then by a row.
          for (final row in [null, 'New Task']) {
            await t.tap(find.bySemanticsLabel('More'), kind: kind);
            await t.pumpAndSettle();
            expect(find.text('New Task'), findsOneWidget, reason: '$kind');
            expect(accent('Today'), isFalse, reason: '$kind');
            await (row == null
                ? t.tapAt(const Offset(800, 600), kind: kind)
                : t.tap(find.text(row), kind: kind));
            await t.pumpAndSettle();
            expect(find.text('New Task'), findsNothing, reason: '$kind $row');
            expect(accent('Today'), isFalse, reason: '$kind $row');
            expect(onMore(), isFalse, reason: '$kind $row');
            // The keyboard on the page's own scope, no key: as before it opened.
            expect(
              FocusManager.instance.primaryFocus,
              isA<FocusScopeNode>(),
              reason: '$kind $row',
            );
          }
        }
        expect(picked, ['New Task', 'New Task']);
        semantics.dispose();
      },
    );

    testWidgets(
      'the keyboard on the keys of the head or in the menu leaves the chosen place grey, and comes back to More; on the place it takes the sidebar',
      (t) async {
        final semantics = t.ensureSemantics();
        final picked = <String>[];
        await pad(t, app(buttons: [more(picked)]));
        bool onMore() =>
            t
                .getSemantics(find.bySemanticsLabel('More'))
                .getSemanticsData()
                .flagsCollection
                .isFocused ==
            Tristate.isTrue;
        Future<void> key(LogicalKeyboardKey key, {bool shift = false}) async {
          if (shift) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await t.sendKeyEvent(key);
          if (shift) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await t.pumpAndSettle();
        }

        // On More, its menu open and shut by Escape and by a row, then on Hide Sidebar: grey all along, the keyboard back on More each time.
        await key(LogicalKeyboardKey.tab);
        expect(accent('Today'), isFalse);
        for (final shut in [
          LogicalKeyboardKey.escape,
          LogicalKeyboardKey.enter,
        ]) {
          await key(LogicalKeyboardKey.enter);
          expect(find.text('New Task'), findsOneWidget);
          expect(accent('Today'), isFalse);
          await key(shut);
          expect(find.text('New Task'), findsNothing);
          expect(accent('Today'), isFalse);
          expect(onMore(), isTrue, reason: '$shut');
        }
        expect(picked, ['New Task']);
        await key(LogicalKeyboardKey.tab);
        expect(accent('Today'), isFalse);
        // On the chosen place it is in the accent, the one sign that it has the keyboard; back on Hide Sidebar and on More, its menu open and
        // shut, it is grey again, and forwards it takes the accent anew.
        await key(LogicalKeyboardKey.tab);
        expect(focused(), 'Today');
        expect(accent('Today'), isTrue);
        await key(LogicalKeyboardKey.tab, shift: true);
        expect(accent('Today'), isFalse);
        await key(LogicalKeyboardKey.tab, shift: true);
        expect(accent('Today'), isFalse);
        await key(LogicalKeyboardKey.enter);
        expect(find.text('New Task'), findsOneWidget);
        expect(accent('Today'), isFalse);
        await key(LogicalKeyboardKey.escape);
        expect(find.text('New Task'), findsNothing);
        expect(accent('Today'), isFalse);
        expect(onMore(), isTrue);
        await key(LogicalKeyboardKey.tab);
        await key(LogicalKeyboardKey.tab);
        expect(focused(), 'Today');
        expect(accent('Today'), isTrue);
        semantics.dispose();
      },
    );

    testWidgets(
      'at twice the text both keep their circles and places, as a bar\'s buttons do, and nothing overflows',
      (t) async {
        await pad(t, app(buttons: [more()]), text: 2);
        expect(t.takeException(), isNull);
        expect(
          t.getRect(find.bySemanticsLabel('More')),
          const Rect.fromLTWH(170, 10, 44, 44),
        );
        expect(
          t.getRect(find.bySemanticsLabel('Hide Sidebar')),
          const Rect.fromLTWH(226, 10, 44, 44),
        );
        // Their icons grow, no more than a bar's words: 21 for 17.
        final icon = t.widget<RichText>(
          find.descendant(
            of: find.byType(GlassMenu),
            matching: find.byType(RichText),
          ),
        );
        expect(icon.text.style?.fontSize, closeTo(24 * 21 / 17, .01));
      },
    );

    // Its words at a size of text: 15 points times this.
    double words(WidgetTester t, String label) =>
        t
            .widget<RichText>(
              find.descendant(
                of: find.text(label),
                matching: find.byType(RichText),
              ),
            )
            .textScaler
            .scale(15) /
        15;

    testWidgets(
      'its menu takes the app\'s text, as the same menu on a page, though its key keeps a bar\'s; from accessibility sizes 343 wide, its words alone and wrapping',
      (t) async {
        final menu = GlassMenu(
          semanticLabel: 'More',
          items: [
            GlassMenuItem(
              label: 'New Task',
              icon: const Icon(IconData(0xe001)),
              onPressed: () {},
            ),
            GlassMenuItem(
              label: 'Export Data to Another App',
              onPressed: () {},
            ),
          ],
          child: const Icon(IconData(0xe000)),
        );
        // Passwords' and Files' More menus: 224 wide up to xxxLarge (about 1.35), 343 from accessibility 1 (about 1.65) on, with no icons.
        for (final (text, wide, icons) in [
          (1.0, 224.0, true),
          (1.35, 224.0, true),
          (2.0, 343.0, false),
        ]) {
          await pad(t, app(buttons: [menu]), text: text);
          await t.tap(find.bySemanticsLabel('More'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          expect(words(t, 'New Task'), text, reason: '$text');
          expect(
            t
                .getRect(
                  find
                      .ancestor(
                        of: find.text('New Task'),
                        matching: find.byType(UnfoldWords),
                      )
                      .first,
                )
                .width,
            wide,
            reason: '$text',
          );
          expect(
            find.byIcon(const IconData(0xe001)),
            icons ? findsOneWidget : findsNothing,
            reason: '$text',
          );
          if (text == 2) {
            // Long words wrap; short ones keep a line.
            final line = 15 * text;
            expect(
              t
                  .getSize(
                    find.descendant(
                      of: find.text('Export Data to Another App'),
                      matching: find.byType(RichText),
                    ),
                  )
                  .height,
              greaterThan(line * 1.5),
            );
            expect(
              t
                  .getSize(
                    find.descendant(
                      of: find.text('New Task'),
                      matching: find.byType(RichText),
                    ),
                  )
                  .height,
              lessThan(line * 1.5),
            );
            // The key's icon still grows no more than a bar's words: 21 for 17.
            final icon = t.widget<RichText>(
              find.descendant(
                of: find.byIcon(const IconData(0xe000)),
                matching: find.byType(RichText),
              ),
            );
            expect(icon.text.style?.fontSize, closeTo(24 * 21 / 17, .01));
          }
          await t.tapAt(const Offset(800, 600));
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'a size of text that the app sets on its own key reaches its menu as it is',
      (t) async {
        await pad(
          t,
          app(buttons: [MediaQuery.withNoTextScaling(child: more())]),
          text: 2,
        );
        await t.tap(find.bySemanticsLabel('More'));
        await t.pumpAndSettle();
        expect(words(t, 'New Task'), 1);
      },
    );

    testWidgets(
      'on a Mac a pointer\'s menu from it takes the app\'s text too',
      (t) async {
        await pad(
          t,
          RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: app(buttons: [more()]),
          ),
          text: 2,
        );
        await t.tap(
          find.bySemanticsLabel('More'),
          kind: PointerDeviceKind.mouse,
        );
        await t.pumpAndSettle();
        expect(find.byType(DeskMenu), findsOneWidget);
        expect(words(t, 'New Task'), 2);
      },
    );

    testWidgets(
      'Tab comes to it, then to Hide Sidebar, then to the chosen place; Enter opens its menu, a row is chosen',
      (t) async {
        final semantics = t.ensureSemantics();
        final picked = <String>[];
        await pad(t, app(buttons: [more(picked)]));
        bool lit(String label) =>
            t
                .getSemantics(find.bySemanticsLabel(label))
                .getSemanticsData()
                .flagsCollection
                .isFocused ==
            Tristate.isTrue;
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(lit('More'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(lit('More'), isFalse);
        expect(lit('Hide Sidebar'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(focused(), 'Today');
        // Shift-Tab twice, back to the button.
        for (var i = 0; i < 2; i++) {
          await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        }
        await t.pumpAndSettle();
        expect(lit('More'), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(find.text('New Task'), findsOneWidget);
        await t.tap(find.text('Show the Tour'));
        await t.pumpAndSettle();
        expect(picked, ['Show the Tour']);
        expect(find.text('New Task'), findsNothing);
        semantics.dispose();
      },
    );

    for (final way in TextDirection.values) {
      testWidgets(
        'a screen reader hears the head first, the button then Hide Sidebar, then the places (${way.name})',
        (t) async {
          final semantics = t.ensureSemantics();
          await pad(t, app(buttons: [more()]), way: way);
          final heard = [
            for (final node in t.semantics.simulatedAccessibilityTraversal())
              node.getSemanticsData().label,
          ].where((label) => [...keys, ...names].contains(label)).toList();
          expect(heard, [...keys, ...names]);
          semantics.dispose();
        },
      );
    }
  });

  testWidgets(
    'Hide Sidebar and Show Sidebar say what the app gives them, in its language',
    (t) async {
      await pad(t, app(hideLabel: 'サイドバーを非表示'));
      expect(find.bySemanticsLabel('サイドバーを非表示'), findsOneWidget);
      await pad(
        t,
        GlassTabBar.strip(
          index: 0,
          onChanged: (_) {},
          onShowSidebar: () {},
          showSidebarLabel: 'サイドバーを表示',
          tabs: [for (final name in names) GlassTab(label: name)],
        ),
      );
      expect(find.bySemanticsLabel('サイドバーを表示'), findsOneWidget);
    },
  );
}
