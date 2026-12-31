// Home and End in the lists that keep their rows: RawAnimatedRows and
// RawReorderableList.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const Size _window = Size(400, 300);

Widget _button(String item) =>
    RawButton(onPressed: () {}, builder: (context, states, _) => Text(item));

Widget _row(String item, double height) =>
    SizedBox(height: height, child: _button(item));

Widget _animated(
  List<String> items,
  Widget Function(String item, int index) row,
) => SingleChildScrollView(
  child: RawAnimatedRows<String>(
    items: items,
    itemBuilder: (context, item) => row(item, items.indexOf(item)),
    transitionBuilder: (context, details, child) => child,
  ),
);

Widget _reorderable(
  List<String> items,
  Widget Function(String item, int index) row, {
  bool shrinkWrap = false,
}) => RawReorderableList<String>(
  items: items,
  labelOf: (item) => item,
  onReorder: (from, to) {},
  shrinkWrap: shrinkWrap,
  itemBuilder: (context, item, reorder) => row(item, reorder.index),
);

final Map<String, Widget Function(List<String>, Widget Function(String, int))>
_lists = {
  'animated rows': _animated,
  'a list to reorder': _reorderable,
  'a list to reorder in a page': (items, row) =>
      SingleChildScrollView(child: _reorderable(items, row, shrinkWrap: true)),
};

List<String> _items(int count) => [for (var i = 0; i < count; i++) 'Row $i'];

Future<void> _show(WidgetTester tester, Widget list) async {
  tester.view
    ..physicalSize = _window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(harness(list));
}

String? _focused(WidgetTester tester) {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null || focus is FocusScopeNode) return null;
  return tester
      .widget<Text>(
        find.descendant(
          of: find.byWidget(focus.context!.widget),
          matching: find.byType(Text),
        ),
      )
      .data;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  const home = LogicalKeyboardKey.home, end = LogicalKeyboardKey.end;
  const windows = TargetPlatformVariant({TargetPlatform.windows});

  for (final MapEntry(key: name, value: list) in _lists.entries) {
    testWidgets('End goes to the last row of $name, out of sight, and Home to '
        'the first', (tester) async {
      await _show(
        tester,
        // Rows of different heights: how long the list is, is a guess at first.
        list(_items(60), (item, i) => _row(item, i < 12 ? 40 : 40.0 + i)),
      );
      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focused(tester), 'Row 1');
      await _press(tester, end);
      expect(_focused(tester), 'Row 59');
      final last = tester.getRect(find.text('Row 59'));
      expect((Offset.zero & _window).contains(last.center), isTrue);
      await _press(tester, home);
      expect(_focused(tester), 'Row 0');
      expect(tester.getTopLeft(find.text('Row 0')).dy, inInclusiveRange(0, 40));
    }, variant: windows);

    testWidgets('a text field in a row of $name keeps Home and End', (
      tester,
    ) async {
      final text = TextEditingController(text: 'Hall');
      addTearDown(text.dispose);
      await _show(
        tester,
        list(
          _items(4),
          (item, i) => SizedBox(
            height: 40,
            child: i == 1 ? RawTextField(controller: text) : _button(item),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      final field = FocusManager.instance.primaryFocus;
      for (final (key, caret) in [(home, 0), (end, 4)]) {
        await _press(tester, key);
        expect(FocusManager.instance.primaryFocus, field);
        expect(text.selection.extentOffset, caret);
      }
    }, variant: windows);

    testWidgets(
      'on a Mac, and with Shift, Home and End leave the focus in '
      '$name',
      (tester) async {
        await _show(tester, list(_items(4), (item, _) => _row(item, 40)));
        await _press(tester, LogicalKeyboardKey.tab);
        await _press(tester, LogicalKeyboardKey.tab);
        final mac = defaultTargetPlatform == TargetPlatform.macOS;
        if (!mac) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await _press(tester, end);
        expect(_focused(tester), 'Row 1');
        await _press(tester, home);
        expect(_focused(tester), 'Row 1');
        if (!mac) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.macOS,
      }),
    );
  }

  testWidgets('the page stays as End goes to the last row in sight', (
    tester,
  ) async {
    final page = ScrollController();
    addTearDown(page.dispose);
    await _show(
      tester,
      RawPageKeys(
        child: SingleChildScrollView(
          controller: page,
          child: Column(
            children: [
              RawAnimatedRows<String>(
                items: _items(4),
                itemBuilder: (context, item) => _row(item, 40),
                transitionBuilder: (context, details, child) => child,
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, end);
    expect(_focused(tester), 'Row 3');
    expect(page.offset, 0);
    // Without the focus in the list, the key is the page's.
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    await _press(tester, end);
    expect(page.offset, page.position.maxScrollExtent);
  }, variant: windows);

  testWidgets('End goes past rows with no control', (tester) async {
    await _show(
      tester,
      _animated(_items(4), (item, i) => i == 3 ? Text(item) : _row(item, 40)),
    );
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, end);
    expect(_focused(tester), 'Row 2');
  }, variant: windows);
}
