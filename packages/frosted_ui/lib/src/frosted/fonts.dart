/// Where Frosted's typefaces come from: Bricolage Grotesque and DM Sans. The
/// `frosted_ui` package bundles both and sets [frostedFontPackage] to its own
/// name; a host app that bundles the typefaces itself leaves it null.
library;

import 'package:flutter/services.dart';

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
Future<void> frostedLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _loader(family, files).load(),
  _icons().load(),
]);

/// The Lucide icon font under the family `FrostedGlyphs` names, as Flutter
/// registers a package's font.
FontLoader _icons() => FontLoader('packages/lucide_icons_flutter/Lucide')
  ..addFont(rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'));

FontLoader _loader(String family, List<String> files) {
  final loader = FontLoader(frostedFontFamily(family));
  for (final file in files) {
    loader.addFont(
      rootBundle.load(
        frostedFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$frostedFontPackage/assets/fonts/$file.ttf',
      ),
    );
  }
  return loader;
}
