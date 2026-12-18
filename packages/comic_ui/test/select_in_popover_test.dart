// A select in a popover: a pick in its list takes the option, and the
// popover it was opened from stays open.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPopover;

import 'support.dart';

// ui_core's popover under a button, holding [content]: the case a Stint
// screen met, a select in a popover.
Widget _inPopover(Widget content) => RawPopover(
  anchorBuilder: (context, anchor) => RawButton(
    onPressed: anchor.toggle,
    builder: (context, states, _) => const Text('Filters'),
  ),
  overlayBuilder: (context, info) => SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const Text('In the popover'), content],
    ),
  ),
);

Finder get _surface => find.text('In the popover');

Future<void> _openPopover(WidgetTester tester) async {
  await tester.tap(find.text('Filters'));
  await tester.pumpAndSettle();
  expect(_surface, findsOneWidget);
}

// Opens the list from [trigger], picks [option] in it.
Future<void> _pick(WidgetTester tester, Finder trigger, String option) async {
  await tester.tap(trigger);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a pick in the list of a select in a popover takes the option '
      'and leaves the popover open', (tester) async {
    var value = 3;
    await tester.pumpWidget(
      comicApp(
        _inPopover(
          StatefulBuilder(
            builder: (context, setState) => ComicSelect<int>(
              labelText: 'Row',
              value: value,
              options: [
                for (var i = 1; i <= 6; i++) ComicSelectOption(i, 'Row $i'),
              ],
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    await _openPopover(tester);
    await _pick(tester, find.text('Row 3'), 'Row 5');
    expect(value, 5);
    expect(_surface, findsOneWidget, reason: 'the popover stays open');
  });
}
