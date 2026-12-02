// The accessibility guidelines on every gallery page, in every preset, by day and by night: tap targets at ui_core's
// touch floor, 40 px on every platform (touchFloorTargets, which also holds a calendar's days tiling their rows) and a
// label on every tappable node. Each is evaluated on its own, so one failing never hides another. Readability of the
// colours is judged by eye in review, not held to a number.
import 'package:flutter_test/flutter_test.dart';

import 'gallery_support.dart';
import 'support.dart';

void main() {
  setUpAll(loadRetroDesktopFonts);

  for (final page in galleryPages) {
    for (final (preset, b) in presetsAndModes) {
      testWidgets('${page.id} in $preset ${b.name} meets the guidelines', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        try {
          await pumpGalleryPage(tester, page, preset, b);
          final failed = <String>[];
          for (final (name, guideline) in [
            ('40 px targets', touchFloorTargets(tester)),
            ('labelled targets', labeledTapTargetGuideline),
          ]) {
            final result = await guideline.evaluate(tester);
            if (!result.passed) failed.add('$name: ${result.reason}');
          }
          expect(failed, isEmpty, reason: failed.join('\n'));
        } finally {
          semantics.dispose();
        }
      }, tags: const ['goldens']);
    }
  }
}
