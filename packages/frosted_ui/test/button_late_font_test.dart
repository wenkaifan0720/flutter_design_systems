@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

// A browser fetches a script's font once a page needs it: the words are laid
// out before, and again when it is there.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a button hugs its words when their font comes after them, '
        '${brightness.name}', (tester) async {
      Future<Size> shown() async {
        await tester.pumpWidget(
          FrostedApp(
            key: UniqueKey(),
            theme: FrostedThemeData.opal(brightness),
            home: Center(
              child: FrostedButton(onPressed: () {}, child: const Text('Save')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(FrostedButton));
      }

      final before = await shown();
      await tester.runAsync(frostedLoadFonts);
      await tester.pumpAndSettle();
      final after = tester.getSize(find.byType(FrostedButton));
      expect(after, await shown());
      // The fonts stay loaded for the second of the two.
      if (brightness == Brightness.values.first) {
        expect(after.width, lessThan(before.width));
      }
    });
  }
}
