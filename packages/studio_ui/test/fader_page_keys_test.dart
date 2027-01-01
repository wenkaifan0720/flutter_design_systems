// Page Up and Page Down move a slider by a tenth, however many steps it has.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  for (final (divisions, page) in [
    (null, 10.0),
    (20, 10.0),
    (100, 10.0),
    (4, 25.0),
  ]) {
    testWidgets('Page Up and Page Down in a slider with $divisions divisions', (
      tester,
    ) async {
      var value = 50.0;
      await tester.pumpWidget(
        StudioApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) => StudioFader(
                  value: value,
                  max: 100,
                  divisions: divisions,
                  autofocus: true,
                  onChanged: (to) => setState(() => value = to),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pumpAndSettle();
      expect(value, moreOrLessEquals(50 + page));
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(value, moreOrLessEquals(50));
    });
  }
}
