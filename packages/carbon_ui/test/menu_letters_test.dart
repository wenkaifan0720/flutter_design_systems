// A typed letter goes to the next item of an open menu that begins with it.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a letter goes to the next item of a menu that begins with it', (
    tester,
  ) async {
    final chosen = <String>[];
    CarbonMenuItem item(String label) =>
        CarbonMenuItem(label: label, onPressed: () => chosen.add(label));
    await tester.pumpWidget(
      CarbonApp(
        home: Center(
          child: CarbonMenu(
            items: [item('Rename'), item('Duplicate'), item('Delete')],
            builder: (context, toggle, open) =>
                CarbonButton(onPressed: toggle, child: const Text('More')),
          ),
        ),
      ),
    );
    Future<void> choose(List<LogicalKeyboardKey> keys) async {
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      for (final key in keys) {
        await tester.sendKeyEvent(key);
        await tester.pump(const Duration(seconds: 2));
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    await choose([LogicalKeyboardKey.keyD]);
    await choose([LogicalKeyboardKey.keyD, LogicalKeyboardKey.keyD]);
    expect(chosen, ['Duplicate', 'Delete']);
  });
}
