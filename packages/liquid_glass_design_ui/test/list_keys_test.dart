import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A sidebar and the list beside it by the keys, as AppKit's: one stop for Tab, at what is chosen; an arrow chooses the next and stops at the
// ends; a letter chooses what starts with it; a click gives the list the keyboard.
void main() {
  const places = ['Inbox', 'Drafts', 'Sent', 'Archive'];
  late List<int> boxes, mails;
  setUp(() {
    boxes = [];
    mails = [];
  });

  Widget sidebar(int box, ValueChanged<int> change, {required bool tabs}) {
    final sections = [
      for (final part in [
        [0, 1],
        [2, 3],
      ])
        GlassSidebarSection(
          items: [
            for (final i in part)
              GlassSidebarItem(
                value: i,
                icon: const SizedBox.square(dimension: 20),
                label: Text(places[i]),
              ),
          ],
        ),
    ];
    return tabs
        ? GlassSidebar<int>.tabs(
            value: box,
            onChanged: change,
            sections: sections,
          )
        : GlassSidebar<int>(value: box, onChanged: change, sections: sections);
  }

  Widget app({bool tabs = false, bool desk = true, int off = -1}) {
    var box = 1, mail = 0;
    return StatefulBuilder(
      builder: (context, set) {
        final side = sidebar(tabs: tabs, box, (v) {
          boxes.add(v);
          set(() => box = v);
        });
        final page = Column(
          children: [
            const SizedBox(height: 100),
            GlassButton(onPressed: () {}, child: const Text('Reply')),
          ],
        );
        final all = tabs
            ? GlassSplitView.tabs(sidebar: side, detail: page)
            : GlassSplitView(
                columns: GlassSplitColumns.all,
                sidebar: side,
                content: GlassColumnList<int>(
                  items: [
                    for (var i = 0; i < 300; i++)
                      GlassColumnItem(
                        value: i,
                        title: Text(i == 200 ? 'Zebra' : 'Mail $i'),
                        enabled: i != off,
                      ),
                  ],
                  value: mail,
                  onChanged: (v) {
                    mails.add(v);
                    set(() => mail = v);
                  },
                ),
                detail: page,
              );
        return desk
            ? GlassSizes.desktop(child: all)
            : GlassSizes.touch(child: all);
      },
    );
  }

  Future<void> show(WidgetTester t, Widget app) async {
    t.view
      ..physicalSize = const Size(1376, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(stage(size: const Size(1376, 900), app));
    await t.pumpAndSettle();
  }

  Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }

  // Whether the keyboard is on the row called [name].
  bool on(String name) {
    final node = FocusManager.instance.primaryFocus;
    return find
        .ancestor(
          of: find.text(name),
          matching: find.byWidgetPredicate(
            (w) => w is Focus && w.focusNode == node,
          ),
        )
        .evaluate()
        .isNotEmpty;
  }

  const down = LogicalKeyboardKey.arrowDown,
      up = LogicalKeyboardKey.arrowUp,
      tab = LogicalKeyboardKey.tab;

  for (final tabs in [false, true]) {
    testWidgets(
      'on a Mac the arrows go through the sidebar\'s places and the keyboard stays there${tabs ? ', in a tab view too' : ''}',
      (t) async {
        await show(t, app(tabs: tabs));
        await t.tap(find.text('Inbox'), kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
        expect(boxes, [0]);
        expect(on('Inbox'), isTrue, reason: 'a click gives it the keyboard');
        for (var i = 0; i < 5; i++) {
          await key(t, down);
        }
        expect(boxes, [0, 1, 2, 3], reason: 'and stops at the last');
        expect(on('Archive'), isTrue);
        await key(t, up);
        expect(boxes.last, 2);
        await key(t, LogicalKeyboardKey.keyD);
        expect(boxes.last, 1, reason: 'D goes to Drafts');
        expect(on('Drafts'), isTrue);
        await key(t, tab);
        expect(places.any(on), isFalse, reason: 'Tab leaves the sidebar');
      },
    );
  }

  testWidgets(
    'the arrows go through the list beside it, over one that is off',
    (t) async {
      await show(t, app(off: 3));
      await t.tap(find.text('Mail 1'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      await key(t, down);
      await key(t, down);
      expect(mails, [1, 2, 4]);
      expect(on('Mail 4'), isTrue);
      for (var i = 0; i < 30; i++) {
        await t.sendKeyEvent(down);
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(mails.last, 34);
      expect(on('Mail 34'), isTrue);
      expect(t.getRect(find.text('Mail 34')).bottom, lessThan(900));
      await key(t, LogicalKeyboardKey.keyZ);
      expect(mails.last, 200, reason: 'a row that was not built yet');
      expect(on('Zebra'), isTrue);
      expect(boxes, isEmpty);
    },
  );

  testWidgets('by a finger a row is chosen and the keyboard goes nowhere', (
    t,
  ) async {
    await show(t, app(desk: false));
    await t.tap(find.text('Mail 2'));
    await t.pumpAndSettle();
    expect(mails, [2]);
    expect(on('Mail 2'), isFalse);
  });
}
