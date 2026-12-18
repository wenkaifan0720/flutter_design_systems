// A select in a popover: a pick in its list takes the option, and the
// popover it was opened from stays open.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPopover;

import 'support/plain_page.dart';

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
  for (final presentation in MinimalSelectPresentation.values) {
    testWidgets('a pick in the ${presentation.name} of a select in a popover '
        'takes the option and leaves the popover open', (tester) async {
      var value = 'd';
      await tester.pumpWidget(
        MinimalApp(
          light: MinimalThemeData.standard(Brightness.light),
          dark: MinimalThemeData.standard(Brightness.dark),
          brightness: Brightness.light,
          home: plainPage(
            Padding(
              padding: const EdgeInsets.all(18),
              child: _inPopover(
                StatefulBuilder(
                  builder: (context, setState) => MinimalSelect<String>(
                    labelText: 'Repeats',
                    presentation: presentation,
                    value: value,
                    options: const [
                      MinimalSelectOption('d', 'Every day'),
                      MinimalSelectOption('w', 'Weekdays'),
                    ],
                    onChanged: (v) => setState(() => value = v),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await _openPopover(tester);
      await _pick(tester, find.text('Repeats').first, 'Weekdays');
      expect(value, 'w');
      expect(_surface, findsOneWidget, reason: 'the popover stays open');
    });
  }
}
