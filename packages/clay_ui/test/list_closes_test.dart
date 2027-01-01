// What hangs on a control goes as soon as it has shrunk. Clay isn't see-through,
// so it doesn't fade: a list that stood there small for a tenth of a second and
// then was gone looked stuck.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Each with what opens it and something in it.
  final parts = <String, (Widget, Finder, Finder)>{
    'a menu': (
      ClayMenu(
        items: [ClayMenuItem(label: const Text('Rename'), onPressed: () {})],
        builder: (context, toggle, isOpen) =>
            ClayButton(onPressed: toggle, child: const Text('More')),
      ),
      find.text('More'),
      find.text('Rename'),
    ),
    'a menu bar': (
      ClayMenuBar(
        menus: [
          ClayMenuBarMenu(
            label: 'File',
            items: [
              ClayMenuItem(label: const Text('New note'), onPressed: () {}),
            ],
          ),
        ],
      ),
      find.text('File'),
      find.text('New note'),
    ),
    'a select': (
      ClaySelect<String>(
        labelText: 'Paper size',
        value: 'A4',
        items: const [
          ClaySelectItem(value: 'A4', label: Text('A4')),
          ClaySelectItem(value: 'A5', label: Text('A5')),
        ],
        onChanged: (_) {},
      ),
      find.text('A4'),
      find.text('A5'),
    ),
    'a date field': (
      ClayDatePicker(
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
    testWidgets('$name is gone once it has shrunk', (tester) async {
      await tester.pumpWidget(
        ClayApp(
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
      ClayApp(
        home: StatefulBuilder(
          builder: (context, set) => ClayTour(
            steps: const [ClayTourStep(title: 'Search', body: 'Find a task.')],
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
