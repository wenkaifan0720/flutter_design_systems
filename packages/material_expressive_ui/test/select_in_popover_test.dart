// A select in a popover: a pick in its list takes the option, and the
// popover it was opened from stays open.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPopover;

import 'palette_fixtures.dart';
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

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) => ExpressiveHost(
    theme: testTheme('bloom', Brightness.light),
    brightness: Brightness.light,
    child: app!,
  ),
  home: plainPage(Padding(padding: const EdgeInsets.all(20), child: child)),
);

void main() {
  testWidgets('a pick in the list of a select in a popover takes the option '
      'and leaves the popover open', (tester) async {
    String? value;
    await tester.pumpWidget(
      _app(
        _inPopover(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveSelect<String>(
              options: const [
                ExpressiveSelectOption('s', 'Small'),
                ExpressiveSelectOption('m', 'Medium'),
              ],
              labelText: 'Size',
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    await _openPopover(tester);
    await _pick(tester, find.byType(ExpressiveSelect<String>), 'Medium');
    expect(value, 'm');
    expect(_surface, findsOneWidget, reason: 'the popover stays open');
  });

  testWidgets('a pick in the list of a combobox in a popover takes the '
      'option and leaves the popover open', (tester) async {
    String? value;
    await tester.pumpWidget(
      _app(
        _inPopover(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveCombobox<String>(
              options: const [
                ExpressiveSelectOption('s', 'Small'),
                ExpressiveSelectOption('m', 'Medium'),
              ],
              labelText: 'Size',
              onSelected: (o) => setState(() => value = o.value),
            ),
          ),
        ),
      ),
    );
    await _openPopover(tester);
    await _pick(tester, find.byType(ExpressiveCombobox<String>), 'Medium');
    expect(value, 'm');
    expect(_surface, findsOneWidget, reason: 'the popover stays open');
  });
}
