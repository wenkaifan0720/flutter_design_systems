// Flutter's accessibility guidelines on every gallery page, in every preset, by day and by night: the 40 px finger floor
// and a label on every tappable node. Each is evaluated on its own, so one failing never hides another. Colour is the
// app's to choose: no contrast number is read here.
import 'package:flutter_test/flutter_test.dart';

import 'gallery_support.dart';
import 'support.dart';

void main() {
  setUpAll(loadComicFonts);

  for (final page in galleryPages) {
    for (final (preset, b) in presetsAndModes) {
      testWidgets('${page.id} in $preset ${b.name} meets the guidelines', (
        tester,
      ) async {
        await pumpGalleryPage(tester, page, preset, b);
        final failed = <String>[];
        for (final (name, guideline) in [
          ('40 px targets (the floor)', touchFloorGuideline),
          ('labelled targets', labeledTapTargetGuideline),
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) failed.add('$name: ${result.reason}');
        }
        expect(failed, isEmpty, reason: failed.join('\n'));
      }, tags: 'goldens');
    }
  }
}
