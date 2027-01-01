import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Fields and rows on one page, by the mouse and the keys, with a Mac's sizes and an iPad's: what each key and click does, side by side.
void main() {
  SceneBinding.instance;
  const beforeField = Offset(2, 0);

  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(1100, 900));
    final search = TextEditingController(text: 'oak'),
        name = TextEditingController(text: 'Lisbon tiles'),
        scroll = ScrollController(),
        told = <String>[];
    for (final c in [search, name, scroll]) {
      addTearDown(c.dispose);
    }
    var steps = 5.0;
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: StatefulBuilder(
          builder: (context, set) => ListView(
            controller: scroll,
            padding: const EdgeInsets.all(20),
            children: [
              GlassSearchField(
                controller: search,
                onChanged: (words) => told.add('typed $words'),
                onSubmitted: (words) => told.add('search $words'),
              ),
              const SizedBox(height: 20),
              GlassTextField(controller: name),
              const SizedBox(height: 20),
              GlassStepper(
                value: steps,
                onChanged: (value) => set(() => steps = value),
              ),
              const SizedBox(height: 20),
              RepaintBoundary(
                child: GlassListSection(
                  children: [
                    for (final tree in ['Ash', 'Birch', 'Cedar'])
                      GlassListRow(
                        title: Text(tree),
                        onTap: () => told.add('open $tree'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final fields = find.byType(EditableText);
    BuildContext? held() => FocusManager.instance.primaryFocus?.context;
    String at() {
      final words = held()
          ?.findAncestorStateOfType<EditableTextState>()
          ?.widget
          .controller;
      if (words != null) return words == search ? 'search' : 'name';
      final row = held()?.findAncestorWidgetOfExactType<GlassListRow>();
      return row != null
          ? (row.title as Text).data!
          : held()?.findAncestorWidgetOfExactType<GlassStepper>() != null
          ? 'stepper'
          : '-';
    }

    String marked(TextEditingController c) =>
        c.selection.isValid ? c.selection.textInside(c.text) : '-';
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    Future<void> click(Offset at, [int buttons = 1]) async {
      await t.tapAt(at, kind: PointerDeviceKind.mouse, buttons: buttons);
      await t.pumpAndSettle();
    }

    final got = <String, Object?>{};
    await click(t.getCenter(fields.first));
    await key(LogicalKeyboardKey.tab);
    got['Tab from a search with words'] = at();
    got['marked there'] = marked(name);

    final box = t.getRect(fields.last), start = box.centerLeft + beforeField;
    final drag = await t.startGesture(start, kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(const Offset(8, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    await t.pumpAndSettle();
    got['a drag from the start marks'] = marked(name);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await click(box.centerRight - beforeField);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    got['Shift and a click at the end'] = marked(name);

    await key(LogicalKeyboardKey.tab);
    got['Tab once more'] = at();
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 33));
      await t.sendKeyRepeatEvent(LogicalKeyboardKey.arrowUp);
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    await t.pumpAndSettle();
    got['Up held on a stepper, 4 repeats'] = steps;

    await key(LogicalKeyboardKey.tab);
    got['Tab to the rows'] = at();
    told.clear();
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.arrowDown);
    got['Return and Down'] = '$told, ${at()}';

    told.clear();
    await click(t.getCenter(fields.first));
    await t.enterText(fields.first, 'oa');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    got['typed, and Return'] = '$told, ${search.text}';
    got['the page'] = scroll.offset;

    await click(t.getCenter(fields.first), kSecondaryButton);
    got['a right click in the search'] = [
      for (final row in ['Cut', 'Copy', 'Paste', 'Select All'])
        if (find.text(row).evaluate().isNotEmpty) row,
    ];
    await key(LogicalKeyboardKey.escape);
    got['Escape leaves the words'] = search.text;
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      'Tab from a search with words': 'name',
      'marked there': 'Lisbon tiles',
      'a drag from the start marks': 'Lisb',
      'Shift and a click at the end': 'Lisbon tiles',
      'Tab once more': 'stepper',
      'Up held on a stepper, 4 repeats': 10.0,
      'Tab to the rows': 'Ash',
      'Return and Down': '[open Ash], Birch',
      'typed, and Return': '[typed oa, search oa], oa',
      'the page': 0.0,
      'a right click in the search': ['Cut', 'Copy', 'Paste'],
      'Escape leaves the words': 'oa',
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'Tab from a search with words': 'name',
      // The caret stands at its end, as on an iPad.
      'marked there': '',
      'a drag from the start marks': 'Lis',
      'Shift and a click at the end': 'Lisbon tiles',
      'Tab once more': 'stepper',
      'Up held on a stepper, 4 repeats': 10.0,
      'Tab to the rows': 'Ash',
      'Return and Down': '[open Ash], Birch',
      'typed, and Return': '[typed oa, search oa], oa',
      'the page': 0.0,
      // Nothing was copied, so it has no Paste.
      'a right click in the search': ['Select All'],
      'Escape leaves the words': 'oa',
    }),
  );
}
