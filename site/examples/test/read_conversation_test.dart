// The docs' "Read a conversation" scrolls where it has no room, as an app's
// conversation does: on a phone held sideways, and with the text at 200 %. Its page
// opens it in a window of its own ("Open preview").
import 'package:design_system_examples/generated/all.dart';
import 'package:design_system_examples/preview_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'look_fonts.dart';
import 'looks.dart';

void main() {
  setUpAll(loadLookFonts);
  for (final MapEntry(key: id, value: look) in allExamples.entries) {
    final example = look.examples['chat-bubble/read-conversation'];
    if (example == null || !looks.contains(id)) continue;
    for (final (where, window, scale) in const [
      ('held sideways', Size(844, 390), 1.0),
      ('held sideways, text at 200 %', Size(844, 390), 2.0),
      ("in its page's frame, text at 200 %", Size(390, 670), 2.0),
    ]) {
      testWidgets('$id, $where: one can read to the end', (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          PreviewPage(
            look: look,
            component: 'chat-bubble',
            example: example,
            navigator: GlobalKey<NavigatorState>(),
            scale: scale,
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);

        final last = find
            .bySemanticsLabel(RegExp('bring the (tickets|snacks)'))
            .first;
        await tester.ensureVisible(last);
        await tester.pump();
        final at = tester.getRect(last);
        expect(at.top, greaterThanOrEqualTo(0));
        expect(at.bottom, lessThanOrEqualTo(window.height));

        semantics.dispose();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }
  }
}
