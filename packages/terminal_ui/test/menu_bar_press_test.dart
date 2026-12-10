// A menu bar's name held under a finger (state audit round 2, touch with the
// site's semantics off): it shows in inverse video at once, as a held
// destination does and as the menu's name shows once it opens on lift.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show RawMenuEntry;
import 'package:terminal_ui/terminal_ui.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      final how = '(${brightness.name}, ${direction.name})';
      testWidgets('a menu name shows a finger held on it $how', (tester) async {
        await showPart(
          tester,
          TermMenuBar(
            menus: [
              RawMenuEntry(
                label: 'Edit',
                children: [RawMenuEntry(label: 'Copy', onPressed: () {})],
              ),
              RawMenuEntry(
                label: 'View',
                children: [RawMenuEntry(label: 'Zoom', onPressed: () {})],
              ),
            ],
          ),
          brightness: brightness,
          direction: direction,
        );
        final name = inPartFrame(tester, tester.getRect(find.text('Edit')));
        final rest = await partPixels(tester);
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Edit')),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        // Not yet open: the press alone.
        expect(find.text('Copy'), findsNothing);
        expect(
          ringChange(
            rest.$1,
            (await partPixels(tester)).$1,
            rest.$2,
            name.inflate(4),
          ),
          readsAtAGlance,
        );
        await finger.cancel();
        await tester.pumpAndSettle();
      });
    }
  }
}
