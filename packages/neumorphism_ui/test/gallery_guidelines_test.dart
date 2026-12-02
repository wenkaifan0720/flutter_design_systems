// The accessibility guidelines on every gallery page, in every preset, by day and by night: ui_core's touch floor, 40 px
// on every platform (touchFloorTargets, in place of Flutter's Android 48 and iOS 44), and a label on every tappable node.
// Each is evaluated on its own, so one failing never hides another.
import 'package:flutter_test/flutter_test.dart';

import 'gallery_support.dart';
import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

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
            ('40 px targets', touchFloorTargets),
            ('labelled targets', labeledTapTargetGuideline),
          ]) {
            final result = await guideline.evaluate(tester);
            if (!result.passed) failed.add('$name: ${result.reason}');
          }
          expect(failed, isEmpty, reason: failed.join('\n'));
        } finally {
          semantics.dispose();
        }
      }, tags: ['goldens']);
    }
  }
}
