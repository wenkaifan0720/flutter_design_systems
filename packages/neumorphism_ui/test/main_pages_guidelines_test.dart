import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore_for_file: avoid_relative_lib_imports — the gallery under test is the example app, not a package dependency.
import '../example/lib/kit_gallery/hearth.dart' show hearthScreens;
import '../example/lib/gallery.dart';
import 'gallery_support.dart' show loadBundledFonts, settle, touchFloorTargets;
import 'support.dart' show loadNeumorphicFonts;

/// The touch floor and labelled targets on the gallery's main pages and the app's screens, by day and by night.
void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadBundledFonts();
  });

  // The main pages and the app's screens, by day and by night.
  final main = {
    for (final id in const [
      'overview',
      'buttons',
      'fields',
      'selection',
      'pickers',
      'navigation',
      'lists',
      'cards',
      'dialogs',
    ])
      id,
    for (final screen in hearthScreens) screen.id,
  };
  for (final page in main) {
    for (final brightness in Brightness.values) {
      testWidgets('$page meets the guidelines ${brightness.name}', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390 * 3, 3000 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          GalleryApp(initialPage: page, initialBrightness: brightness),
        );
        await settle(tester);
        final semantics = tester.ensureSemantics();
        try {
          await expectLater(tester, meetsGuideline(touchFloorTargets));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        } finally {
          semantics.dispose();
        }
      }, tags: ['goldens']);
    }
  }
}
