import 'package:design_system_examples/generated/typed.dart'
    show fontLoaders, styleFonts;
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

/// Loads the fonts of every look and of its styles. Without them a test measures
/// text in Flutter's test font, whose letters are twice as wide.
Future<void> loadLookFonts() async {
  await loadFontManifest();
  for (final load in fontLoaders.values) {
    await load();
  }
  for (final fonts in styleFonts.values) {
    await fonts.loadAll();
  }
}
