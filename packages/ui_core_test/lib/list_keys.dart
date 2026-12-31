/// A test for the keyboard in a design system's list or sidebar with a selection
/// ([testListKeys]).
///
/// ```dart
/// testListKeys(
///   app: (home) => PlannerApp(home: home),
///   list: (items, selected, onSelected) => PlannerList(
///     items: items,
///     selected: selected,
///     onSelected: onSelected,
///   ),
/// );
/// ```
library;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests a list in which one row is selected, as a desktop's lists work: a click on a row gives the list the keyboard,
/// Up and Down select the row above or below and stop at the ends, a typed letter selects a row that starts with it,
/// and Tab leaves the list.
///
/// [app] puts a home page in the design system's app. [list] builds the list with its items, the selected one and the
/// callback for a selection. A list on `RawListSelection` (ui_core 3.24.0) does all of this.
///
/// Set [arrowsSelect] to false for a list in which the arrow keys and letters only move and Space selects.
void testListKeys({
  required Widget Function(Widget home) app,
  required Widget Function(
    List<String> items,
    String? selected,
    ValueChanged<String> onSelected,
  )
  list,
  bool arrowsSelect = true,
}) {
  testWidgets(
    'a list with a selection: a click, the arrow keys${arrowsSelect ? '' : ' that only move'}, a letter and Tab',
    (tester) async {
      String? selected = 'Inbox';
      // Where Tab goes from the list.
      final next = FocusNode(debugLabel: 'after the list');
      addTearDown(next.dispose);
      await tester.pumpWidget(
        app(
          Align(
            alignment: Alignment.topLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 280,
                  height: 480,
                  child: StatefulBuilder(
                    builder: (context, setState) => list(
                      _items,
                      selected,
                      (to) => setState(() => selected = to),
                    ),
                  ),
                ),
                Focus(
                  focusNode: next,
                  child: const SizedBox(width: 280, height: 40),
                ),
              ],
            ),
          ),
        ),
      );
      await _rest(tester);
      Future<String?> press(LogicalKeyboardKey key, [String? letter]) async {
        final before = selected;
        await tester.sendKeyEvent(key, character: letter);
        await _rest(tester);
        if (!arrowsSelect && key != LogicalKeyboardKey.tab) {
          expect(selected, before, reason: '${key.keyLabel} only moves.');
          await tester.sendKeyEvent(LogicalKeyboardKey.space, character: ' ');
          await _rest(tester);
        }
        return selected;
      }

      await tester.tap(
        find.text('Sent').hitTestable(),
        kind: PointerDeviceKind.mouse,
      );
      await _rest(tester);
      expect(selected, 'Sent', reason: 'A click selects a row.');
      const down = LogicalKeyboardKey.arrowDown,
          up = LogicalKeyboardKey.arrowUp;
      expect(
        await press(down),
        'Trash',
        reason: 'After a click Down selects the next row.',
      );
      expect(await press(down), 'Trash', reason: 'Down stops at the last row.');
      expect(await press(up), 'Sent');
      expect(
        await press(LogicalKeyboardKey.keyD, 'd'),
        'Drafts',
        reason: 'A letter selects a row that starts with it.',
      );
      expect(await press(up), 'Inbox');
      expect(await press(up), 'Inbox', reason: 'Up stops at the first row.');
      await press(LogicalKeyboardKey.tab);
      expect(
        next.hasFocus,
        isTrue,
        reason: 'The list is one stop for Tab, which goes on to what follows.',
      );
      expect(
        await press(down),
        'Inbox',
        reason: 'Tab leaves the list, so Down selects nothing any more.',
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}

const _items = ['Inbox', 'Drafts', 'Sent', 'Trash'];

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}
