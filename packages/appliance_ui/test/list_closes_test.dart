// What hangs on a control closes in one time, whatever it hangs on. The list of a select, a menu and a calendar stood there
// unchanged for a tenth of a second and were gone after twice the time that the menu of a menu bar takes.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final entries = [RawMenuEntry(label: 'Rename', onPressed: () {})];
  // Each with what opens it and something in it.
  final parts = <String, (Widget, Finder, Finder)>{
    'a menu bar': (
      ApplianceMenuBar(
        menus: [RawMenuEntry(label: 'File', children: entries)],
      ),
      find.text('File'),
      find.text('Rename'),
    ),
    'a menu': (
      ApplianceMenu(
        entries: entries,
        builder: (context, anchor) => ApplianceButton(
          onPressed: anchor.toggle,
          child: const Text('More'),
        ),
      ),
      find.text('More'),
      find.text('Rename'),
    ),
    'a popover': (
      AppliancePopover(
        content: (_, _) => const Text('Only you can read it.'),
        builder: (context, anchor) => ApplianceButton(
          onPressed: anchor.toggle,
          child: const Text('Details'),
        ),
      ),
      find.text('Details'),
      find.text('Only you can read it.'),
    ),
    'a select': (
      ApplianceSelect<String>(
        labelText: 'Paper size',
        value: 'A4',
        items: const [
          ApplianceSelectItem(value: 'A4', label: Text('A4')),
          ApplianceSelectItem(value: 'A5', label: Text('A5')),
        ],
        onChanged: (_) {},
      ),
      find.text('A4'),
      find.text('A5'),
    ),
    'a date field': (
      ApplianceDatePicker(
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
  testWidgets('each as soon as the menu of a menu bar', (tester) async {
    final gone = <String, int>{};
    for (final MapEntry(key: name, value: (part, opener, inside))
        in parts.entries) {
      await tester.pumpWidget(
        ApplianceApp(
          key: ValueKey(name),
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: 320, child: part),
          ),
        ),
      );
      await tester.tap(opener);
      await tester.pumpAndSettle();
      expect(inside, findsOneWidget);
      double shown() => inside.evaluate().isEmpty
          ? 0
          : tester
                .widget<Opacity>(
                  find
                      .ancestor(of: inside, matching: find.byType(Opacity))
                      .last,
                )
                .opacity;
      expect(shown(), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      var ms = 0;
      for (; shown() > 0.1 && ms < 400; ms += 5) {
        await tester.pump(const Duration(milliseconds: 5));
      }
      gone[name] = ms;
      await tester.pumpAndSettle();
    }
    final soon = gone['a menu bar']!;
    expect(soon, lessThan(200));
    for (final MapEntry(key: name, value: ms) in gone.entries) {
      expect(
        ms,
        inInclusiveRange(soon - 10, soon + 10),
        reason: '$name: $gone',
      );
    }
  });
}
