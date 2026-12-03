// The tap-target guidelines on every gallery page, in every preset, light and dark: the 40 px floor and a label on
// every tappable node. Each is evaluated on its own, so one failing never hides another. They read only semantics and
// run everywhere.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery_support.dart';
import 'palette_fixtures.dart';
import 'tiers.dart';

void main() {
  setUpAll(loadFluent2TestFonts);

  // Every run checks the targets on each page in the first preset (leak tracked, so each page's disposal is held),
  // light and dark in turn, and each other preset once, on pages spread over the gallery, the other way; the sweep,
  // the rest.
  final presets = [for (final p in testPalettes) p.id];
  final step = galleryPages.length ~/ (presets.length - 1);
  for (final (i, page) in galleryPages.indexed) {
    final mode = Brightness.values[i % 2];
    final k = i ~/ step;
    final other = i % step == 0 && k < presets.length - 1
        ? presets[1 + k]
        : null;
    for (final (preset, b) in presetsAndModes) {
      final everyday =
          (preset == presets.first && b == mode) ||
          (preset == other && b != mode);
      testWidgets(
        '${page.id} in $preset ${b.name} meets the target guidelines',
        experimentalLeakTesting: leakTestingIn(preset),
        tags: sweepUnless(everyday),
        (tester) async {
          final semantics = tester.ensureSemantics();
          try {
            await pumpGalleryPage(tester, page, preset, b);
            final failed = <String>[];
            for (final (name, guideline) in [
              ('24 px targets (the floor)', touchFloorGuideline),
              ('labelled targets', labeledTapTargetGuideline),
            ]) {
              final result = await guideline.evaluate(tester);
              if (!result.passed) failed.add('$name: ${result.reason}');
            }
            expect(failed, isEmpty, reason: failed.join('\n'));
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  }
}
