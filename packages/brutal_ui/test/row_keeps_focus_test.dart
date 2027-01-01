// A row finds out in its first frame that a button stands at its end, and is laid out anew for it. Whoever gave it the focus in that frame, such
// as an app that brings a deleted row back, finds it there.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'a row with a button at its end keeps the focus it gets at once',
    (tester) async {
      await tester.pumpWidget(
        BrutalApp(
          home: Column(
            children: [
              BrutalListTile(
                title: const Text('Walk'),
                onTap: () {},
                trailing: BrutalButton(
                  onPressed: () {},
                  child: const Text('More'),
                ),
              ),
            ],
          ),
        ),
      );
      FocusNode row() => Focus.of(tester.element(find.text('Walk')));
      row().requestFocus();
      await tester.pumpAndSettle();
      expect(row().hasPrimaryFocus, isTrue);
    },
  );
}
