// A typed letter goes to the next item of an open menu that begins with it.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> press(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
    for (final key in keys) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      // The next letter begins a new word.
      await tester.pump(const Duration(seconds: 2));
    }
  }

  testWidgets('in an AntDropdown and in the menu beside it', (tester) async {
    final chosen = <String>[];
    AntDropdownItem item(String label) =>
        AntDropdownItem(label: label, onPressed: () => chosen.add(label));
    await tester.pumpWidget(
      AntApp(
        home: Center(
          child: AntDropdown(
            items: [
              item('Rename'),
              item('Duplicate'),
              item('Delete'),
              AntDropdownItem(
                label: 'Move',
                children: [item('Archive'), item('Studio'), item('Shelf')],
              ),
            ],
            builder: (context, anchor) =>
                AntButton(onPressed: anchor.toggle, child: const Text('More')),
          ),
        ),
      ),
    );
    Future<void> choose(List<LogicalKeyboardKey> keys) async {
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await press(tester, [...keys, LogicalKeyboardKey.enter]);
    }

    await choose([LogicalKeyboardKey.keyD]);
    await choose([LogicalKeyboardKey.keyD, LogicalKeyboardKey.keyD]);
    await choose([
      LogicalKeyboardKey.keyM,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.keyS,
      LogicalKeyboardKey.keyS,
    ]);
    expect(chosen, ['Duplicate', 'Delete', 'Shelf']);
  });

  testWidgets('in the menu that an AntMenu opens', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      AntApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: AntMenu<String>(
            mode: AntMenuMode.horizontal,
            value: null,
            onChanged: chosen.add,
            items: const [
              AntMenuItem(
                value: 'team',
                label: 'Team',
                children: [
                  AntMenuItem(value: 'people', label: 'People'),
                  AntMenuItem(value: 'roles', label: 'Roles'),
                  AntMenuItem(value: 'rooms', label: 'Rooms'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    await press(tester, [
      LogicalKeyboardKey.keyR,
      LogicalKeyboardKey.keyR,
      LogicalKeyboardKey.enter,
    ]);
    expect(chosen, ['rooms']);
  });
}
