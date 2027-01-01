// A window that gets narrower or wider with a chat or a project open, by its own
// edge or by the documentation page's Device buttons, keeps what is open, and
// what is typed in it. In a look that shows the list beside it, the page of both
// once came to lie inside itself: the app stood still for eight seconds.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';
import 'open_plain.dart';

void main() {
  for (final id in looks) {
    for (final page in ['chat', 'project']) {
      testWidgets('$id: an open $page stays as the window changes', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Future<void> window(double width) async {
          tester.view.physicalSize = Size(width, 900);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
        }

        final launch = StintLaunch.fromUri(
          Uri.parse('https://stint.example/?page=$page&theme=day'),
        );
        final settings = StintSettings(launch);
        final app = await tester.runAsync(
          () => openPlain(id, launch.sharing(settings)),
        );
        tester.view.physicalSize = const Size(1440, 900);
        await tester.pumpWidget(app!);
        await window(1440);

        const typed = 'Water the beds';
        await tester.enterText(find.byType(EditableText).last, typed);
        await tester.pump();
        for (final width in [820.0, 390.0, 820.0, 1440.0, 390.0, 1440.0]) {
          await window(width);
          expect(tester.takeException(), isNull, reason: 'at $width');
          expect(
            find.byWidgetPredicate(
              (field) =>
                  field is EditableText && field.controller.text == typed,
            ),
            findsOne,
            reason: 'at $width',
          );
        }
        debugDefaultTargetPlatformOverride = null;
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    }
  }
}
