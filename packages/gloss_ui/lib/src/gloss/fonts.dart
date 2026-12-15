/// Where Gloss's typeface comes from. The `gloss_ui` package bundles Plus Jakarta
/// Sans and sets [glossFontPackage] to its own name; a host app that bundles
/// the typeface itself leaves it null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Gloss's typeface, or null when the app does. Every
/// Gloss text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? glossFontPackage = 'gloss_ui';

/// Gloss's one typeface: Plus Jakarta Sans, a friendly modern grotesk with a
/// variable weight axis (200 to 800).
const String glossFontFamily = 'PlusJakartaSans';

/// Plus Jakarta Sans's capitals as a fraction of its size (its OS/2 cap
/// height, 745, over its 1000 units per em): what `RawCapCenter` centres a
/// label by.
const double glossCapHeightFactor = 0.745;

/// [family] under the name Flutter registers it by: `PlusJakartaSans` when
/// the app bundles it, `packages/gloss_ui/PlusJakartaSans` from the package.
/// A test that loads the typeface itself loads it under this name.
///
/// ```dart
/// final loader = FontLoader(glossRegisteredFamily(glossFontFamily)) ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf')); await loader.load();
/// ```
String glossRegisteredFamily(String family) =>
    glossFontPackage == null ? family : 'packages/$glossFontPackage/$family';

/// Loads the typeface Gloss bundles and Lucide's glyphs, which its parts draw with
/// into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(glossLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> glossLoadFonts() => rawLoadFonts({
  glossRegisteredFamily(glossFontFamily): const [
    glossFontPackage == null
        ? 'assets/fonts/PlusJakartaSans.ttf'
        : 'packages/$glossFontPackage/assets/fonts/PlusJakartaSans.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
