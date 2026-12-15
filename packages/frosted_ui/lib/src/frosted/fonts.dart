/// Where Frosted's typefaces come from: Bricolage Grotesque and DM Sans. The
/// `frosted_ui` package bundles both and sets [frostedFontPackage] to its own
/// name; a host app that bundles the typefaces itself leaves it null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Frosted's typefaces, or null when the app does.
/// Every Frosted text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? frostedFontPackage = 'frosted_ui';

/// [family] under the name Flutter registers it by: `DMSans` when the app
/// bundles it, `packages/frosted_ui/DMSans` from the package. A test that
/// loads the typefaces itself loads them under this name.
///
/// ```dart
/// final loader = FontLoader(frostedFontFamily('DMSans'))..addFont(bytes);
/// await loader.load();
/// ```
String frostedFontFamily(String family) => frostedFontPackage == null
    ? family
    : 'packages/$frostedFontPackage/$family';

/// The typefaces Frosted bundles, by family, each file's name under
/// `assets/fonts/`: both are variable typefaces, one file each.
const Map<String, List<String>> _faces = {
  'BricolageGrotesque': ['BricolageGrotesque-Variable'],
  'DMSans': ['DMSans-Variable'],
};

/// Loads the typefaces Frosted bundles and the Lucide icon font its parts draw
/// their glyphs from (`FrostedGlyphs`) into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(frostedLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> frostedLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    frostedFontFamily(family): [
      for (final file in files)
        frostedFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$frostedFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `FrostedGlyphs` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
