/// Where Lacquer's typefaces come from. The `lacquer_ui` package bundles them
/// and sets [lacquerFontPackage] to its own name; a host app that bundles
/// the typefaces itself leaves it null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Lacquer's typefaces, or null when the app does.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? lacquerFontPackage = 'lacquer_ui';

/// Lacquer's titles and amounts: Marcellus, an inscriptional capital.
const String lacquerDisplayFamily = 'Marcellus';

/// Lacquer's text: Jost, a geometric sans, in three weights.
const String lacquerTextFamily = 'Jost';

/// Lacquer's Arabic: Amiri, a naskh, the fallback under both typefaces.
const String lacquerArabicFamily = 'Amiri';

/// Jost's and Marcellus's capitals as a fraction of their size (700 over
/// 1000; 1434 over 2048): what `RawCapCenter` centres a label by.
const double lacquerCapHeightFactor = 0.7;

const Map<String, List<String>> _faces = {
  lacquerDisplayFamily: ['Marcellus-Regular.ttf'],
  lacquerTextFamily: ['Jost-400.ttf', 'Jost-500.ttf', 'Jost-600.ttf'],
  lacquerArabicFamily: ['Amiri-Regular.ttf'],
};

/// [family] under the name Flutter registers it by: `Jost` when the app
/// bundles it, `packages/lacquer_ui/Jost` from the package.
///
/// ```dart
/// final loader = FontLoader(lacquerRegisteredFamily(lacquerTextFamily));
/// ```
String lacquerRegisteredFamily(String family) => lacquerFontPackage == null
    ? family
    : 'packages/$lacquerFontPackage/$family';

/// Loads the typefaces Lacquer bundles and the Lucide icon font its parts draw
/// their glyphs in into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(lacquerLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> lacquerLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    lacquerRegisteredFamily(family): [
      for (final file in files)
        lacquerFontPackage == null
            ? 'assets/fonts/$file'
            : 'packages/$lacquerFontPackage/assets/fonts/$file',
    ],
  // The family Lucide's icons name, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
