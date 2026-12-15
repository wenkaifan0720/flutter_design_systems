/// Keycap's typeface, Rubik, and [keycapLoadFonts], which loads it with
/// Lucide's glyphs before the first frame. The package bundles both.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Keycap's surface, or null when the app does. Every
/// Keycap text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? keycapFontPackage = 'keycap_ui';

/// Keycap's one typeface: Rubik, a sans whose slightly rounded corners read
/// like a legend moulded into a cap, and which still sets body copy. Its
/// Latin, Arabic, Hebrew and Cyrillic are bundled in Regular, Medium and
/// SemiBold.
const String keycapFontFamily = 'Rubik';

/// Rubik's capitals as a fraction of its size (its OS/2 cap height, 700, over
/// its 1000 units per em): what `RawCapCenter` centres a legend by.
const double keycapCapHeightFactor = 0.7;

const Map<int, String> _weights = {
  400: 'Rubik-Regular.ttf',
  500: 'Rubik-Medium.ttf',
  600: 'Rubik-SemiBold.ttf',
};

/// [family] under the name Flutter registers it by: `Rubik` when the app
/// bundles it, `packages/keycap_ui/Rubik` from the package. A test that loads
/// the typeface itself loads it under this name.
///
/// ```dart
/// final loader = FontLoader(keycapRegisteredFamily(keycapFontFamily));
/// ```
String keycapRegisteredFamily(String family) =>
    keycapFontPackage == null ? family : 'packages/$keycapFontPackage/$family';

/// Loads the typeface Keycap bundles and Lucide's glyphs, which its parts draw with
/// (a select's chevron, a field's clear key, a toast's mark) into a widget
/// test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(keycapLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> keycapLoadFonts() => rawLoadFonts({
  keycapRegisteredFamily(keycapFontFamily): [
    for (final file in _weights.values)
      keycapFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$keycapFontPackage/assets/fonts/$file',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
