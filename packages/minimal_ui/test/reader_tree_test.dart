// Whatever opens and closes, a screen reader on a Mac goes on hearing the page: the
// binding fails a test by itself where it would be gone.
@Tags(['alone'])
library;

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/reader_tree.dart';

const _name = 'Note';

final _items = [
  MinimalMenuItem('First', onPressed: () {}),
  MinimalMenuItem('Second', onPressed: () {}),
];

Widget _button(FutureOr<void> Function(BuildContext context) open) => Builder(
  builder: (context) => MinimalButton(
    onPressed: () => unawaited(Future.sync(() => open(context))),
    child: const Text(_name),
  ),
);

final _opens = <String, Widget Function()>{
  'a menu': () => MinimalMenu(items: _items, child: const Text(_name)),
  'a split button': () =>
      MinimalSplitButton('Save', onPressed: () {}, actions: _items),
  'a select': () => MinimalSelect<int>(
    labelText: _name,
    options: const [
      MinimalSelectOption(1, 'One'),
      MinimalSelectOption(2, 'Two'),
    ],
    value: 1,
    onChanged: (_) {},
  ),
  'a popover': () => MinimalPopover(
    anchor: (context, toggle, open) =>
        MinimalButton(onPressed: toggle, child: const Text(_name)),
    content: (context, close) => const Text('Three crates'),
  ),
  'a date': () => MinimalDatePicker(
    labelText: _name,
    value: DateTime(2027, 1, 12),
    onChanged: (_) {},
  ),
  'a combobox': () => MinimalCombobox<String>(
    labelText: _name,
    options: const ['Lisbon', 'London'],
    onSelected: (_) {},
  ),
  'a dialog': () => _button(
    (context) => showMinimalDialog<void>(
      context,
      builder: (_) => const MinimalDialog(title: Text('Three crates')),
    ),
  ),
  'a bottom sheet': () => _button(
    (context) => showMinimalBottomSheet<void>(
      context,
      builder: (_) => const Text('Three crates'),
    ),
  ),
};

void main() {
  ReaderTreeBinding.ensureInitialized();

  for (final MapEntry(key: what, value: opener) in _opens.entries) {
    testWidgets(what, (tester) async {
      await tester.pumpWidget(MinimalApp(home: Center(child: opener())));

      Future<void> goes(int frames) async {
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
      }

      String heard() => find.semantics
          .byPredicate((node) => node.label.isNotEmpty)
          .evaluate()
          .map((node) => node.label)
          .join('|');

      Future<void> opens() async {
        if (what == 'a combobox') {
          return tester.enterText(find.byType(EditableText), 'L');
        }
        final buttons = find.semantics
            .byPredicate(
              (node) => node.getSemanticsData().hasAction(SemanticsAction.tap),
            )
            .evaluate()
            .toList();
        // While it closes, the page is not there to be pressed yet.
        if (buttons.isEmpty) return;
        final button = buttons.last;
        button.owner!.performAction(button.id, SemanticsAction.tap);
      }

      Future<void> closes() => tester.sendKeyEvent(LogicalKeyboardKey.escape);

      await goes(16);
      final page = heard();
      await opens();
      await goes(16);
      expect(heard(), isNot(page), reason: 'it has opened');
      await closes();
      await goes(16);
      expect(heard(), page, reason: 'it has closed');
      // Closed while it still comes, and opened while it still goes.
      await opens();
      await goes(3);
      await closes();
      await goes(2);
      await opens();
      await goes(2);
      await closes();
      await goes(16);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
