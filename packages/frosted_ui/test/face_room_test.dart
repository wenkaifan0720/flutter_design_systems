// The room a label keeps on its face (ui_core_test's DesignFaceInsetCheck, 4 at the least) where it ran short at 200%
// text, on the gallery's pages where it was found:
// - by night a pill's heavier word drew past the width it was set at, 3.6 px from the round end of "Transfer \$500.00"
//   in a row of two; the pill now grows by what the heavier word reaches;
// - the floating bar's act wrapped "Remind me Thursday" onto a second line 3 px over its foot;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart' show FrostedGlass;
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'gallery_support.dart';

// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/theme.dart';

GalleryPage _page(String id) => galleryPages.firstWhere((p) => p.id == id);

void main() {
  setUpAll(frostedLoadFonts);

  for (final brightness in Brightness.values) {
    final tag = brightness == Brightness.dark ? 'night' : 'day';
    for (final id in ['controls', 'action-bar']) {
      testWidgets('the $id page at 200% keeps every label 4 off its face '
          '($tag)', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpGalleryPage(t, _page(id), kitPreset, brightness);
        t.takeException();
        final report = await const DesignFaceInsetCheck(
          label: 'Frosted',
          faces: {FrostedGlass},
        ).check(t.binding.rootElement!, runAsync: t.runAsync);
        expect(report.problems, isEmpty);
      });
    }
  }
}
