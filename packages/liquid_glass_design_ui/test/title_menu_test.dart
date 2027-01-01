import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/fields.dart' show BarNameField;
import 'package:liquid_glass_design_ui/src/ring.dart';
import 'package:liquid_glass_design_ui/src/title_menu.dart';

import 'scene.dart';

// The menu a bar's title opens, and the field it is renamed in.
void main() {
  setUpAll(loadGlass);
  const phone = Size(402, 874), pad = Size(834, 1194);

  late String name;
  late List<String> told;
  final list = ScrollController();
  tearDownAll(list.dispose);

  Future<void> show(
    WidgetTester t, {
    Size size = phone,
    bool mac = false,
    bool large = false,
    bool rename = true,
    List<GlassMenuItem>? menu,
    Widget? title,
    TextDirection way = TextDirection.ltr,
  }) async {
    await ready(t, size: size);
    name = 'Letters';
    told = [];
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: (mac ? GlassSizes.desktop : GlassSizes.touch)(
            child: StatefulBuilder(
              builder: (context, set) => Stack(
                children: [
                  ListView(
                    controller: list,
                    padding: const EdgeInsets.only(top: 150),
                    children: [
                      for (var i = 0; i < 40; i++)
                        SizedBox(height: 50, child: Text('Line $i')),
                    ],
                  ),
                  GlassNavigationBar(
                    title: title ?? Text(name),
                    large: large,
                    controller: list,
                    titleMenu:
                        menu ??
                        [GlassMenuItem(label: 'Duplicate', onPressed: () {})],
                    rename: rename
                        ? GlassRename(
                            name: name,
                            onRenamed: (next) => set(() {
                              name = next;
                              told.add(next);
                            }),
                          )
                        : null,
                    leading: [
                      GlassButtonGroup(
                        items: [GlassBarItem.back(onPressed: () {})],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final field = find.byType(BarNameField), back = find.byType(GlassButtonGroup);

  Future<void> begin(WidgetTester t) async {
    await t.tap(find.text('Letters'));
    await t.pumpAndSettle();
    await t.tap(find.text('Rename'));
    await t.pumpAndSettle();
  }

  // Where the name in the field stands.
  Rect words(WidgetTester t) {
    final box = t
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
    return box
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 7),
        )
        .first
        .toRect()
        .shift(box.localToGlobal(Offset.zero));
  }

  TextEditingValue typed(WidgetTester t) =>
      t.widget<EditableText>(find.byType(EditableText)).controller.value;

  testWidgets('the menu has Rename first, then the app\'s rows', (t) async {
    await show(t);
    expect(find.text('Rename'), findsNothing);
    await t.tap(find.text('Letters'));
    await t.pumpAndSettle();
    expect(
      t.getTopLeft(find.text('Rename')).dy,
      lessThan(t.getTopLeft(find.text('Duplicate')).dy),
    );
  });

  testWidgets('without a name to change there is no such row', (t) async {
    await show(t, rename: false);
    await t.tap(find.text('Letters'));
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
    expect(find.text('Duplicate'), findsOne);
  });

  testWidgets('on a phone the field takes the row, and Return keeps the name', (
    t,
  ) async {
    await show(t);
    expect(back.hitTestable(), findsOne);
    await begin(t);
    expect(t.getSize(field), const Size(402 - 2 * 16, 34));
    expect(back.hitTestable(), findsNothing);
    // All of it is marked, from its start on.
    expect(typed(t).selection.textInside(typed(t).text), 'Letters');
    await t.enterText(find.byType(EditableText), 'Parcels');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(told, ['Parcels']);
    expect(field, findsNothing);
    expect(find.text('Parcels').hitTestable(), findsOne);
    expect(back.hitTestable(), findsOne);
  });

  testWidgets('Escape and an empty field leave the old name', (t) async {
    await show(t);
    await begin(t);
    await t.enterText(find.byType(EditableText), 'Parcels');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(field, findsNothing);
    await begin(t);
    await t.enterText(find.byType(EditableText), ' ');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.text('Letters').hitTestable(), findsOne);
    expect(told, isEmpty);
  });

  testWidgets('the cross empties the field and leaves it there', (t) async {
    await show(t);
    await begin(t);
    final box = t.getRect(field);
    await t.tapAt(box.centerRight - const Offset(15, 0));
    await t.pumpAndSettle();
    expect(field, findsOne);
    expect(typed(t).text, isEmpty);
    await t.enterText(find.byType(EditableText), 'Parcels');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(told, ['Parcels']);
  });

  testWidgets('a name kept as it was isn\'t told', (t) async {
    await show(t);
    await begin(t);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(field, findsNothing);
    expect(told, isEmpty);
  });

  testWidgets('a press beside the field and a scroll keep what was typed', (
    t,
  ) async {
    await show(t);
    await begin(t);
    await t.enterText(find.byType(EditableText), 'Beside');
    await t.tapAt(const Offset(200, 500));
    await t.pumpAndSettle();
    expect(field, findsNothing);
    expect(told, ['Beside']);
    await t.tap(find.text('Beside'));
    await t.pumpAndSettle();
    await t.tap(find.text('Rename'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'Scrolled');
    list.jumpTo(60);
    await t.pumpAndSettle();
    expect(field, findsNothing);
    expect(told, ['Beside', 'Scrolled']);
  });

  testWidgets('on an iPad it stands where the title does, beside the buttons', (
    t,
  ) async {
    await show(t, size: pad);
    final title = t.getTopLeft(find.text('Letters')).dx;
    await begin(t);
    expect(t.getSize(field), const Size(280, 34));
    expect(words(t).left, closeTo(title, .5));
    expect(back.hitTestable(), findsOne);
  });

  testWidgets('right to left it goes on to the left there', (t) async {
    await show(t, size: pad, way: TextDirection.rtl);
    final title = t.getTopRight(find.text('Letters')).dx;
    await begin(t);
    expect(words(t).right, closeTo(title, .5));
  });

  testWidgets('with a Mac\'s sizes it is 24 high', (t) async {
    await show(t, size: const Size(1200, 800), mac: true);
    await begin(t);
    expect(t.getSize(field), const Size(280, 24));
    expect(back.hitTestable(), findsOne);
  });

  testWidgets('a large title has no menu until the small one is there', (
    t,
  ) async {
    await show(t, large: true);
    await t.tap(find.text('Letters').last);
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
    list.jumpTo(300);
    await t.pumpAndSettle();
    await t.tap(find.text('Letters').hitTestable());
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsOne);
  });

  testWidgets('a title that is more than words has it too', (t) async {
    await show(
      t,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [SizedBox.square(dimension: 18), Text('Maya')],
      ),
    );
    await t.tap(find.text('Maya'));
    await t.pumpAndSettle();
    await t.tap(find.text('Rename'));
    await t.pumpAndSettle();
    expect(typed(t).text, 'Letters');
  });

  testWidgets(
    'a mouse pressed on the title goes on to Rename and lets go there',
    (t) async {
      await show(t, size: pad);
      final mouse = await t.startGesture(
        t.getCenter(find.text('Letters')),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      await mouse.moveTo(t.getCenter(find.text('Rename')));
      await t.pump(const Duration(milliseconds: 100));
      await mouse.up();
      await t.pumpAndSettle();
      expect(field, findsOne);
      await t.enterText(find.byType(EditableText), 'Parcels');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(told, ['Parcels']);
    },
  );

  testWidgets('by keys alone, and the title has the keyboard after it', (
    t,
  ) async {
    await show(t);
    Future<void> press(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.tab);
    await press(LogicalKeyboardKey.tab);
    await press(LogicalKeyboardKey.enter);
    expect(find.text('Rename'), findsOne);
    await press(LogicalKeyboardKey.enter);
    expect(field, findsOne);
    await t.enterText(find.byType(EditableText), 'Keyed');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(told, ['Keyed']);
    await press(LogicalKeyboardKey.enter);
    expect(find.text('Rename'), findsOne);
  });

  for (final size in [phone, pad]) {
    testWidgets(
      'the keyboard\'s ring lies on none of the title\'s words, ${size.width.toInt()} wide',
      (t) async {
        await show(t, size: size);
        for (var i = 0; i < 2; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await t.pumpAndSettle();
        final found = find.descendant(
          of: find.byType(TitleMenu),
          matching: find.byType(Ring),
        );
        final ring = t.widget<Ring>(found), words = t.getSize(found);
        expect(ring.shown, isTrue);
        final inner = ring.outline!(words, round: false)!.getBounds().deflate(
          Ring.within,
        );
        expect(inner.top, lessThan(0));
        expect(inner.bottom, greaterThan(words.height));
        expect(inner.left, lessThan(0));
        expect(inner.right, greaterThan(words.width));
      },
    );
  }

  testWidgets(
    'another document in the bar isn\'t given the name typed for the one before',
    (t) async {
      await ready(t, size: phone);
      final told = <String>[];
      Widget bar(String name) => GlassApp(
        home: Stack(
          children: [
            GlassNavigationBar(
              title: Text(name),
              rename: GlassRename(
                name: name,
                onRenamed: (next) => told.add('$name to $next'),
              ),
            ),
          ],
        ),
      );
      await t.pumpWidget(bar('Letters'));
      await begin(t);
      await t.enterText(find.byType(EditableText), 'Parcels');
      await t.pumpWidget(bar('Invoices'));
      await t.pumpAndSettle();
      expect(field, findsNothing);
      expect(find.text('Invoices').hitTestable(), findsOne);
      expect(told, isEmpty);
    },
  );

  testWidgets('another list under the bar keeps what was typed', (t) async {
    await ready(t, size: phone);
    final lists = [
      ScrollController(),
      ScrollController(initialScrollOffset: 200),
    ];
    for (final one in lists) {
      addTearDown(one.dispose);
    }
    var name = 'Letters', at = 0;
    late StateSetter set;
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Stack(
              children: [
                for (final one in lists)
                  ListView(
                    controller: one,
                    children: const [SizedBox(height: 3000)],
                  ),
                GlassNavigationBar(
                  title: Text(name),
                  controller: lists[at],
                  rename: GlassRename(
                    name: name,
                    onRenamed: (next) => setState(() => name = next),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    await begin(t);
    await t.enterText(find.byType(EditableText), 'Parcels');
    set(() => at = 1);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(field, findsNothing);
    expect(find.text('Parcels').hitTestable(), findsOne);
  });

  testWidgets('a screen reader hears one title: a heading and a button', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await show(t);
    final node = t.getSemantics(find.text('Letters'));
    expect(node.label, 'Letters');
    expect(node.flagsCollection.isHeader, isTrue);
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });
}
