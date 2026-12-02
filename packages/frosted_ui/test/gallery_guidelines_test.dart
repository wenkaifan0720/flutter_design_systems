// The accessibility guidelines on every gallery page, in every preset, by day and by night: the 40 px finger floor
// (ui_core's, touchFloorGuideline) and a label on every tappable node. Each is evaluated on its own, so one failing
// never hides another.
import 'package:flutter_test/flutter_test.dart';

import 'gallery_support.dart';

import 'package:frosted_ui/frosted_ui.dart';

void main() {
  setUpAll(frostedLoadFonts);

  for (final page in galleryPages) {
    for (final (preset, b) in presetsAndModes) {
      testWidgets('${page.id} in $preset ${b.name} meets the guidelines', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpGalleryPage(tester, page, preset, b);
        final failed = <String>[];
        for (final (name, guideline) in [
          ('40 px targets', touchFloorGuideline),
          ('labelled targets', labeledTapTargetGuideline),
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) failed.add('$name: ${result.reason}');
        }
        semantics.dispose();
        expect(failed, isEmpty, reason: failed.join('\n'));
      });
    }
  }
}
