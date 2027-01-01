// What hangs on a control goes as soon as it has moved back. It isn't see-through
// and doesn't fade: a list that stood still for a tenth of a second and then was
// gone looked stuck.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  // Each with what opens it and something in it.
  final parts = <String, (Widget, Finder, Finder)>{
    'a menu': (
      KeycapMenu(
        entries: [RawMenuEntry(label: 'Rename', onPressed: () {})],
        builder: (context, anchor) =>
            KeycapButton(onPressed: anchor.toggle, child: const Text('More')),
      ),
      find.text('More'),
      find.text('Rename'),
    ),
    'a menu bar': (
      KeycapMenuBar(
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [RawMenuEntry(label: 'New note', onPressed: () {})],
          ),
        ],
      ),
      find.text('File'),
      find.text('New note'),
    ),
    'a split button': (
      KeycapSplitButton(
        label: const Text('Save'),
        onPressed: () {},
        actions: [RawSplitAction(label: 'Save a copy', onPressed: () {})],
      ),
      find.byIcon(LucideIcons.chevronDown),
      find.text('Save a copy'),
    ),
    'a select': (
      KeycapSelect<String>(
        labelText: 'Paper size',
        value: 'A4',
        items: const [
          KeycapSelectItem(value: 'A4', label: Text('A4')),
          KeycapSelectItem(value: 'A5', label: Text('A5')),
        ],
        onChanged: (_) {},
      ),
      find.text('A4'),
      find.text('A5'),
    ),
    'a date field': (
      KeycapDatePicker(
        labelText: 'Due date',
        value: DateTime(2026, 11, 12),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onChanged: (_) {},
      ),
      find.textContaining('2026'),
      find.text('27'),
    ),
  };
  for (final MapEntry(key: name, value: (part, opener, inside))
      in parts.entries) {
    testWidgets('$name is gone once it has moved back', (tester) async {
      await tester.pumpWidget(
        KeycapApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: 320, child: part),
          ),
        ),
      );
      await tester.tap(opener);
      await tester.pumpAndSettle();
      expect(inside, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      var ms = 0;
      for (; inside.evaluate().isNotEmpty && ms < 400; ms += 10) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(ms, inInclusiveRange(80, 150));
    });
  }

  testWidgets('the card of a tour is gone with its dark ground', (
    tester,
  ) async {
    int? step = 0;
    await tester.pumpWidget(
      KeycapApp(
        home: StatefulBuilder(
          builder: (context, set) => KeycapTour(
            steps: const [
              KeycapTourStep(
                title: 'Search',
                description: Text('Find a task.'),
              ),
            ],
            step: step,
            onStepChanged: (next) => set(() => step = next),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();
    var ms = 0;
    for (; find.text('Search').evaluate().isNotEmpty && ms < 400; ms += 10) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(ms, inInclusiveRange(80, 150));
  });
}
