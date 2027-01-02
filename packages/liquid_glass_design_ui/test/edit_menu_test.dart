import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show DeskMenu;
import 'package:liquid_glass_design_ui/src/float.dart'
    show MenuChevron, MenuRow;
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

import 'solid.dart';

// The numbers are Apple's, measured on its edit menu on the iOS 27.2 simulator, an iPhone 17 Pro Max:
// the capsule 15 under the selection's line, 20 in from the screen's sides, the open menu with its end 5 past the capsule's, 8 over the
// keyboard. The test font draws every letter as wide as it is high, so the capsule's width is the test's own.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  ContextMenuButtonItem item(
    ContextMenuButtonType type, {
    String? label,
    bool on = true,
  }) => ContextMenuButtonItem(
    type: type,
    label: label,
    onPressed: on ? () => ran.add(label ?? type.name) : null,
  );
  List<ContextMenuButtonItem> word() => [
    item(ContextMenuButtonType.cut),
    item(ContextMenuButtonType.copy),
    item(ContextMenuButtonType.paste),
    item(ContextMenuButtonType.custom, label: 'Replace…'),
    item(ContextMenuButtonType.lookUp),
    item(ContextMenuButtonType.searchWeb),
    item(ContextMenuButtonType.share),
  ];

  // A line of text from 289 to 311 with its middle at [x], as Apple's field at 300; 62 over the page and a keyboard from 609.
  TextSelectionToolbarAnchors line(double x, {double top = 289}) =>
      TextSelectionToolbarAnchors(
        primaryAnchor: Offset(x, top),
        secondaryAnchor: Offset(x, top + 22),
      );

  Future<void> show(
    WidgetTester t, {
    TextSelectionToolbarAnchors? anchors,
    List<ContextMenuButtonItem>? items,
    TargetPlatform platform = TargetPlatform.iOS,
    TextDirection way = TextDirection.ltr,
    double text = 1,
    bool still = false,
    Widget? child,
    Size size = const Size(440, 956),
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
        home:
            child ??
            GlassEditMenu.buttonItems(
              anchors: anchors ?? line(171),
              buttonItems: items ?? word(),
            ),
        builder: (context, home) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(top: 62),
            viewInsets: const EdgeInsets.only(bottom: 347),
            textScaler: TextScaler.linear(text),
            disableAnimations: still,
          ),
          child: Directionality(
            textDirection: way,
            child: RawPlatformScope(
              platform: platform,
              child: GlassScope(child: home!),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder glass() => find.byType(Glass);
  Rect bar(WidgetTester t) => t.getRect(glass().first);
  Rect panel(WidgetTester t) => t.getRect(glass().last);
  Finder inPanel(Pattern text) => find.descendant(
    of: glass().last,
    matching: text is String ? find.text(text) : find.textContaining(text),
  );
  Future<void> more(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Next page'));
    await t.pumpAndSettle();
  }

  testWidgets('a tap anywhere on it stays in it, between its words too', (
    t,
  ) async {
    await show(t, anchors: line(220));
    expectSolid(t, glass().first, radius: 22);
  });

  group('capsule', () {
    testWidgets(
      'lies 15 under the line, centred on it, 44 high, with what fits and a chevron',
      (t) async {
        await show(t, anchors: line(220));
        // Cut, Copy and Paste (45, 60 and 75 wide in the test font, 16.5 each side), the chevron 36, 4.5 and 4 inside the capsule.
        final width = 4.5 + 78 + 93 + 108 + 36 + 4;
        expect(
          bar(t),
          rectMoreOrLessEquals(
            Rect.fromLTWH(220 - width / 2, 326, width, 44),
            epsilon: .01,
          ),
        );
        expect(find.text('Cut'), findsOneWidget);
        expect(find.text('Paste'), findsOneWidget);
        expect(find.text('Replace…'), findsNothing);
        expect(find.bySemanticsLabel('Next page'), findsOneWidget);
      },
    );

    // Apple's, on an iPad upright and on its side: 13 entries of 35.5 points each on it and no fourteenth, 497.5 wide (iPadOS 27.2).
    testWidgets('is 500 wide at most on an iPad', (t) async {
      for (final size in [const Size(834, 1210), const Size(1210, 834)]) {
        await show(t, anchors: line(size.width / 2), size: size);
        // Cut, Copy, Paste and Replace…; Look Up would make it 557.
        expect(bar(t).width, lessThanOrEqualTo(500));
        expect(bar(t).center.dx, moreOrLessEquals(size.width / 2));
        expect(find.text('Replace…'), findsOneWidget);
        expect(find.text('Look Up'), findsNothing);
        expect(find.bySemanticsLabel('Next page'), findsOneWidget);
        await more(t);
        expect(inPanel('Look Up'), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      }
      // What fits has no chevron.
      await show(
        t,
        anchors: line(417),
        items: word().take(4).toList(),
        size: const Size(834, 1210),
      );
      expect(find.text('Replace…'), findsOneWidget);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
    });

    testWidgets(
      'keeps 20 from the side of the screen (Apple: 21 for a word at 171)',
      (t) async {
        await show(t, anchors: line(60));
        expect(bar(t).left, 20);
      },
    );

    testWidgets(
      'stands over the line where the keyboard leaves no room under it',
      (t) async {
        await show(t, anchors: line(220, top: 560));
        expect(bar(t).bottom, 560 - 15);
      },
    );

    testWidgets('an entry does what it says', (t) async {
      await show(t);
      await t.tap(find.text('Copy'));
      expect(ran, ['copy']);
    });

    testWidgets('an entry that can do nothing is dimmed and takes no tap', (
      t,
    ) async {
      await show(
        t,
        items: [
          item(ContextMenuButtonType.cut, on: false),
          item(ContextMenuButtonType.copy),
        ],
      );
      expect(
        t.widget<Text>(find.text('Cut')).style!.color!.a,
        moreOrLessEquals(.3),
      );
      await t.tap(find.text('Cut'), warnIfMissed: false);
      expect(ran, isEmpty);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
    });

    testWidgets('right to left: the chevron at the start, pointing left', (
      t,
    ) async {
      await show(t, anchors: line(220), way: TextDirection.rtl);
      expect(
        t.getRect(find.bySemanticsLabel('Next page')).right,
        lessThan(t.getRect(find.text('Cut')).left),
      );
    });

    testWidgets(
      'at accessibility size 2: entries 61 high, 39 from the side (Apple: 62, 40)',
      (t) async {
        await show(t, text: 33 / 17);
        expect(
          bar(t).height,
          moreOrLessEquals(15 * 33 / 17 * 1.2 + 26, epsilon: .01),
        );
        expect(bar(t).left, moreOrLessEquals(20 * 33 / 17, epsilon: .01));
      },
    );

    testWidgets('shows nothing with nothing to offer', (t) async {
      await show(t, items: const []);
      expect(glass(), findsNothing);
    });
  });

  group('open menu', () {
    testWidgets(
      'opens from the chevron: its end 5 past the capsule, moved up to 8 over the keyboard',
      (t) async {
        await show(t);
        final capsule = bar(t);
        await more(t);
        // The marks 77 (nothing over them) + 11 + four rows of 42 + two gaps of 21 + 10. In the tests' square letters one label takes two
        // lines, 13.2 more.
        const high = 77 + 11 + 4 * 42 + 13.2 + 2 * 21 + 10.0;
        expect(
          panel(t),
          rectMoreOrLessEquals(
            Rect.fromLTRB(
              capsule.right + 5 - 250,
              609 - 8 - high,
              capsule.right + 5,
              609 - 8,
            ),
            epsilon: .01,
          ),
        );
        // Cut, Copy and Paste as marks over their labels, a third of the menu each.
        expect(
          t.getRect(inPanel('Copy')).center.dx,
          moreOrLessEquals(panel(t).left + 8 + 78 * 1.5, epsilon: .01),
        );
        // The rows: Replace… alone, Look Up with Search Web, then Share, 42 high, Search Web on two lines 13.2 more.
        final rows = [
          for (final w in [
            'Replace…',
            'Look Up',
            'Search Web',
            RegExp('^Share'),
          ])
            t.getRect(inPanel(w)).center.dy,
        ];
        expect(rows[1] - rows[0], moreOrLessEquals(42 + 21, epsilon: .01));
        expect(rows[2] - rows[1], moreOrLessEquals(42 + 6.6, epsilon: .01));
        expect(
          rows[3] - rows[2],
          moreOrLessEquals(42 + 21 + 6.6, epsilon: .01),
        );
      },
    );

    testWidgets('its rows and marks do what they say', (t) async {
      await show(t);
      await more(t);
      await t.tap(inPanel('Search Web'));
      await t.tap(inPanel('Paste'));
      expect(ran, ['searchWeb', 'paste']);
    });

    testWidgets('right to left: its start 5 past the capsule\'s', (t) async {
      await show(t, anchors: line(260), way: TextDirection.rtl);
      final capsule = bar(t);
      await more(t);
      expect(panel(t).left, moreOrLessEquals(capsule.left - 5, epsilon: .01));
    });

    testWidgets('with animations off it is there at once', (t) async {
      await show(t, still: true);
      await t.tap(find.bySemanticsLabel('Next page'));
      await t.pump();
      expect(glass(), findsOneWidget);
      expect(
        find
            .ancestor(of: glass().last, matching: find.byType(Opacity))
            .evaluate()
            .every((e) => (e.widget as Opacity).opacity == 1),
        isTrue,
      );
    });

    testWidgets(
      "with a Mac's sizes a right-click opens a Mac's menu at the pointer, without the capsule",
      (t) async {
        await show(
          t,
          anchors: const TextSelectionToolbarAnchors(
            primaryAnchor: Offset(100, 120),
          ),
          platform: TargetPlatform.macOS,
        );
        expect(glass(), findsOneWidget);
        expect(panel(t).topLeft, const Offset(100, 120));
        expect(find.byType(DeskMenu), findsOneWidget);
      },
    );
  });

  testWidgets("a field's menu stands under its selection", (t) async {
    final field = GlobalKey<EditableTextState>(),
        text = TextEditingController(text: 'Meet at the station at six'),
        focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    await show(
      t,
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(54, 289, 0, 0),
          child: SizedBox(
            width: 332,
            child: EditableText(
              key: field,
              controller: text,
              focusNode: focus,
              style: const TextStyle(fontSize: 17, color: Color(0xFF000000)),
              strutStyle: const StrutStyle(
                fontSize: 17,
                height: 22 / 17,
                forceStrutHeight: true,
              ),
              cursorColor: const Color(0xFF0088FF),
              backgroundCursorColor: const Color(0xFF888888),
              contextMenuBuilder: (context, state) =>
                  GlassEditMenu.editableText(editableTextState: state),
            ),
          ),
        ),
      ),
    );
    focus.requestFocus();
    await t.pump();
    field.currentState!.userUpdateTextEditingValue(
      text.value.copyWith(
        selection: const TextSelection(baseOffset: 8, extentOffset: 11),
      ),
      SelectionChangedCause.doubleTap,
    );
    field.currentState!.showToolbar();
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(bar(t).top, moreOrLessEquals(289 + 22 + 15, epsilon: .01));
    // "the" is letters 8 to 11, 17 wide each.
    expect(bar(t).center.dx, moreOrLessEquals(54 + 9.5 * 17, epsilon: .5));
    // The chevron opens the menu, and the field keeps its focus and selection.
    await more(t);
    expect(panel(t).width, moreOrLessEquals(250, epsilon: .01));
    expect(focus.hasFocus, isTrue);
    expect(
      text.selection,
      const TextSelection(baseOffset: 8, extentOffset: 11),
    );
  });
  testWidgets("at a caret a phone's menu offers to select the word there", (
    t,
  ) async {
    final field = GlobalKey<EditableTextState>(),
        text = TextEditingController(text: 'Meet at  the station '),
        focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    await show(
      t,
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 289, 0, 0),
          child: SizedBox(
            width: 380,
            child: EditableText(
              key: field,
              controller: text,
              focusNode: focus,
              style: const TextStyle(fontSize: 17, color: Color(0xFF000000)),
              cursorColor: const Color(0xFF0088FF),
              backgroundCursorColor: const Color(0xFF888888),
              selectionControls: _Handles(),
              contextMenuBuilder: (context, state) =>
                  GlassEditMenu.editableText(editableTextState: state),
            ),
          ),
        ),
      ),
    );
    focus.requestFocus();
    await t.pump();
    // The caret, and the word that Select takes: in a word, at its end, between two, past the last.
    for (final (caret, word) in [
      (1, 'Meet'),
      (4, 'Meet'),
      (8, 'the'),
      (21, 'station'),
    ]) {
      field.currentState!.userUpdateTextEditingValue(
        text.value.copyWith(selection: TextSelection.collapsed(offset: caret)),
        SelectionChangedCause.longPress,
      );
      field.currentState!.showToolbar();
      await t.pumpAndSettle();
      expect(find.text('Select All'), findsOneWidget);
      await t.tap(find.text('Select'));
      await t.pumpAndSettle();
      expect(text.selection.textInside(text.text), word, reason: '$caret');
      // What can be done with the word is offered next.
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Select'), findsNothing);
      field.currentState!.hideToolbar();
      await t.pumpAndSettle();
    }
    // Nothing but spaces: nothing to select.
    text.value = const TextEditingValue(
      text: '  ',
      selection: TextSelection.collapsed(offset: 1),
    );
    await t.pump();
    field.currentState!.showToolbar();
    await t.pumpAndSettle();
    expect(find.text('Select'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  group('items of its own', () {
    GlassEditMenuItem mine(String label, {bool red = false}) =>
        GlassEditMenuItem(
          label: label,
          icon: const SizedBox.square(dimension: 20, key: ValueKey('mark')),
          onPressed: () => ran.add(label),
          isDestructiveAction: red,
        );
    List<GlassEditMenuItem> apple() => [
      GlassEditMenuItem.button(item(ContextMenuButtonType.cut)),
      GlassEditMenuItem.button(item(ContextMenuButtonType.copy)),
      GlassEditMenuItem.button(item(ContextMenuButtonType.paste)),
      GlassEditMenuItem.submenu(
        label: 'Replace…',
        icon: const SizedBox.square(dimension: 20),
        items: [mine('statin'), mine('stations'), mine("station's")],
      ),
      GlassEditMenuItem.button(item(ContextMenuButtonType.lookUp)),
      mine('Translate'),
      GlassEditMenuItem.button(item(ContextMenuButtonType.searchWeb)),
      mine('Erase', red: true),
    ];
    Future<void> showMine(WidgetTester t) => show(
      t,
      child: GlassEditMenu(anchors: line(171), items: apple()),
    );

    testWidgets(
      'a submenu row in the open menu has its chevron, and opens over the menu under its heading',
      (t) async {
        await showMine(t);
        await more(t);
        expect(find.byType(MenuChevron), findsWidgets);
        final menu = panel(t),
            row = t.getRect(
              find
                  .ancestor(
                    of: inPanel('Replace…'),
                    matching: find.byType(MenuRow),
                  )
                  .first,
            );
        await t.tap(inPanel('Replace…'));
        await t.pumpAndSettle();
        // The open menu draws back about its middle and lies 33 lower; the heading 4.8 over the row there, then a line and the rows.
        final k = 242 / 250,
            moved = menu.center.dy + k * (row.top - menu.center.dy) + 33;
        expect(
          t.getRect(glass().first).top,
          moreOrLessEquals(
            menu.center.dy + k * (menu.top - menu.center.dy) + 33,
            epsilon: .01,
          ),
        );
        expect(
          t.getRect(glass().last).top,
          moreOrLessEquals(moved - 4.8 - 10, epsilon: .01),
        );
        expect(
          find.descendant(of: glass().last, matching: find.text('stations')),
          findsOneWidget,
        );
        await t.tap(
          find.descendant(of: glass().last, matching: find.text('stations')),
        );
        expect(ran, ['stations']);
      },
    );

    testWidgets('its heading puts the submenu away', (t) async {
      await showMine(t);
      await more(t);
      await t.tap(inPanel('Replace…'));
      await t.pumpAndSettle();
      final glasses = glass().evaluate().length;
      await t.tap(
        find.descendant(of: glass().last, matching: find.text('Replace…')),
      );
      await t.pumpAndSettle();
      expect(glass().evaluate().length, glasses - 1);
    });

    testWidgets(
      'chosen in the capsule, a submenu opens alone under its name in grey',
      (t) async {
        await show(
          t,
          child: GlassEditMenu(
            anchors: line(171),
            items: [apple()[3], apple()[1]],
          ),
        );
        final capsule = bar(t);
        await t.tap(find.text('Replace…'));
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        expect(find.text('statin'), findsOneWidget);
        final title = t.widget<Text>(
          find.descendant(of: glass().last, matching: find.text('Replace…')),
        );
        expect(title.style!.fontSize, 13);
        expect(title.style!.color!.a, lessThan(1));
        expect(panel(t).top, moreOrLessEquals(capsule.top, epsilon: .01));
        expect(
          panel(t).right,
          moreOrLessEquals(capsule.right + 5, epsilon: .01),
        );
      },
    );

    testWidgets('marks of its own in the open menu; a destructive one is red', (
      t,
    ) async {
      await showMine(t);
      await more(t);
      expect(find.byKey(const ValueKey('mark')), findsWidgets);
      // The system red's hue; the glass under it sets its shade (destructive_red_test.dart).
      expect(
        t.widget<Text>(inPanel('Erase')).style!.color,
        const Color(0xFFFF383C),
      );
    });
  });

  group('motion', () {
    testWidgets(
      'the capsule comes 45 ms late, out of a little over half its width, in about a seventh of a second',
      (t) async {
        t.view
          ..physicalSize = const Size(440, 956)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await show(t, child: const SizedBox());
        await t.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF0088FF),
            builder: (context, _) => Directionality(
              textDirection: TextDirection.ltr,
              child: RawPlatformScope(
                platform: TargetPlatform.iOS,
                child: GlassScope(
                  child: GlassEditMenu.buttonItems(
                    anchors: line(220),
                    buttonItems: word(),
                  ),
                ),
              ),
            ),
          ),
        );
        double now() => t.getRect(glass().first).width;
        double seen() => t
            .widget<Opacity>(
              find
                  .ancestor(of: glass().first, matching: find.byType(Opacity))
                  .first,
            )
            .opacity;
        await t.pump(const Duration(milliseconds: 40));
        expect(seen(), 0);
        // Apple's, from its first sight: .67 at 25 ms, .95 at 93.
        await t.pump(const Duration(milliseconds: 30));
        final early = now();
        await t.pump(const Duration(milliseconds: 68));
        final later = now();
        await t.pumpAndSettle();
        expect(early / now(), inInclusiveRange(.6, .72));
        expect(later / now(), inInclusiveRange(.93, .98));
      },
    );

    testWidgets(
      'opening, the capsule draws in towards its end and a drop out of it swells into the menu, past it and back',
      (t) async {
        await show(t);
        final capsule = bar(t);
        await t.tap(find.bySemanticsLabel('Next page'));
        await t.pump();
        await t.pump();
        await t.pump(const Duration(milliseconds: 30));
        final drawn = t.getRect(glass().first);
        expect(drawn.right, moreOrLessEquals(capsule.right, epsilon: .01));
        expect(drawn.left, greaterThan(capsule.left + 20));
        await t.pump(const Duration(milliseconds: 40));
        final drop = t.getRect(glass().last);
        expect(drop.width, lessThan(120));
        expect(drop.top, greaterThan(capsule.top));
        // Past its place at the far side and at the top a little over 200 ms in, back by 600.
        double left = drop.left, top = drop.top;
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 16));
          left = math.min(left, t.getRect(glass().last).left);
          top = math.min(top, t.getRect(glass().last).top);
        }
        await t.pumpAndSettle();
        final rest = panel(t);
        expect(rest.left - left, inInclusiveRange(3, 12));
        expect(rest.top - top, inInclusiveRange(2, 12));
        expect(find.text('Look Up'), findsOneWidget);
      },
    );

    testWidgets(
      'closing, its glass shrinks into the selection after the menu has gone',
      (t) async {
        final shown = ValueNotifier(true);
        addTearDown(shown.dispose);
        await show(
          t,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (context, on, _) => on
                ? GlassEditMenu.buttonItems(
                    anchors: line(171),
                    buttonItems: word(),
                  )
                : const SizedBox.expand(),
          ),
        );
        final was = bar(t);
        shown.value = false;
        await t.pump();
        await t.pump();
        expect(glass(), findsNothing);
        final ghost = find.byType(GlassPane);
        expect(t.getRect(ghost), rectMoreOrLessEquals(was, epsilon: .5));
        // It carries what it showed, inert, which fades in its first 60 ms.
        expect(find.text('Copy'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.text('Copy'),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
        // 75 ms still, then 100 into shrinking: a little over half its size, most of the way to the middle of the line (300).
        await t.pump(const Duration(milliseconds: 175));
        final mid = t.getRect(ghost);
        expect(mid.width / was.width, inInclusiveRange(.45, .65));
        expect(find.text('Copy'), findsNothing);
        expect(
          (mid.center.dy - 300).abs(),
          lessThan((was.center.dy - 300).abs() / 2),
        );
        await t.pumpAndSettle();
        expect(ghost, findsNothing);
      },
    );

    testWidgets(
      'put away by a finger coming down, its glass waits for the finger to be lifted (Apple: 75 ms after the up)',
      (t) async {
        final shown = ValueNotifier(true);
        addTearDown(shown.dispose);
        await show(
          t,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (context, on, _) => on
                ? GlassEditMenu.buttonItems(
                    anchors: line(171),
                    buttonItems: word(),
                  )
                : const SizedBox.expand(),
          ),
        );
        final was = bar(t);
        final finger = await t.startGesture(const Offset(220, 800));
        shown.value = false;
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        final ghost = find.byType(GlassPane);
        expect(t.getRect(ghost), rectMoreOrLessEquals(was, epsilon: .5));
        await finger.up();
        await t.pump();
        await t.pump(const Duration(milliseconds: 70));
        expect(t.getRect(ghost), rectMoreOrLessEquals(was, epsilon: .5));
        await t.pump(const Duration(milliseconds: 105));
        expect(t.getRect(ghost).width / was.width, inInclusiveRange(.45, .65));
        await t.pumpAndSettle();
        expect(ghost, findsNothing);
      },
    );

    for (final (name, act) in <(String, Future<void> Function(TestGesture))>[
      ('lifted before the next frame', (finger) => finger.up()),
      (
        'that scrolls',
        (finger) async {
          await finger.moveBy(const Offset(0, -12));
          await finger.moveBy(const Offset(0, -12));
        },
      ),
      ('the system takes away', (finger) => finger.cancel()),
    ]) {
      testWidgets('its glass does not stay for a finger $name', (t) async {
        final shown = ValueNotifier(true);
        addTearDown(shown.dispose);
        await show(
          t,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (context, on, _) => on
                ? GlassEditMenu.buttonItems(
                    anchors: line(171),
                    buttonItems: word(),
                  )
                : const SizedBox.expand(),
          ),
        );
        final finger = await t.startGesture(const Offset(220, 800));
        shown.value = false;
        // The menu goes in this frame; its glass comes in the next.
        await t.pump();
        await act(finger);
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        await t.pump();
        expect(find.byType(GlassPane), findsNothing);
      });
    }

    testWidgets('no finger is followed for glass that is never built', (
      t,
    ) async {
      int routes() => t.binding.pointerRouter.debugGlobalRouteCount;
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await show(t, child: const SizedBox.expand());
      final before = routes();
      await show(
        t,
        child: ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, on, _) => on
              ? GlassEditMenu.buttonItems(
                  anchors: line(171),
                  buttonItems: word(),
                )
              : const SizedBox.expand(),
        ),
      );
      final finger = await t.startGesture(const Offset(220, 800));
      shown.value = false;
      // The menu goes in this frame, and all of the app in the next.
      await t.pump();
      await t.pumpWidget(const SizedBox());
      await finger.up();
      await show(t, child: const SizedBox.expand());
      expect(routes(), before);
    });

    // A field on a page, with its own menu.
    testWidgets(
      'a finger that scrolls the page puts it away for good, a menu of a field and its glass',
      (t) async {
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async =>
              call.method == 'Clipboard.hasStrings' ? {'value': true} : null,
        );
        addTearDown(
          () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await t.pumpWidget(
          GlassApp(
            home: ListView(
              children: [
                const SizedBox(height: 200),
                GlassTextField(focusNode: focus, semanticLabel: 'Notes'),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        );
        for (final leaves in [false, true]) {
          await t.longPress(find.byType(EditableText));
          await t.pumpAndSettle();
          expect(find.text('Paste'), findsOneWidget);
          final finger = await t.startGesture(const Offset(200, 400));
          // As in a browser, where a finger beside the field takes its focus.
          if (leaves) focus.unfocus();
          await finger.moveBy(const Offset(0, -40));
          await finger.moveBy(const Offset(0, -40));
          await t.pump();
          await t.pump();
          await t.pump(const Duration(milliseconds: 400));
          await t.pump();
          // With the finger still down.
          expect(find.text('Paste'), findsNothing);
          expect(find.byType(EditableText), findsOneWidget);
          await finger.up();
          await t.pumpAndSettle();
          expect(find.text('Paste'), findsNothing);
          expect(focus.hasFocus, !leaves);
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('closing with animations off, nothing is left', (t) async {
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await show(
        t,
        still: true,
        child: ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, on, _) => on
              ? GlassEditMenu.buttonItems(
                  anchors: line(171),
                  buttonItems: word(),
                )
              : const SizedBox.expand(),
        ),
      );
      shown.value = false;
      await t.pump();
      await t.pump();
      expect(find.byType(GlassPane), findsNothing);
    });

    testWidgets("the chevron's lines thicken with the text", (t) async {
      await show(t, text: 33 / 17);
      expect(
        t.widget<MenuChevron>(find.byType(MenuChevron).first).weight,
        moreOrLessEquals(2 * 33 / 17, epsilon: .01),
      );
    });
  });
}

// As the package's own fields have them: the menu's entries are the builder's.
class _Handles extends EmptyTextSelectionControls
    with TextSelectionHandleControls {}
