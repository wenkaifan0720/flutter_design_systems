/// Where Minimal's faces come from: the `minimal_ui` package bundles Geist
/// and Geist Mono, and [minimalFontPackage] names the package they load
/// from.
library;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The package that bundles Minimal's faces and its sign-in marks, or null
/// when the app does. Every Minimal text style passes it as
/// `TextStyle.package`, and a sign-in mark looks under its assets.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? minimalFontPackage = 'minimal_ui';

/// [family] under the name Flutter registers it by: `Geist` when the app
/// bundles it, `packages/minimal_ui/Geist` from the package. A test that
/// loads the faces itself loads them under this name.
///
/// ```dart
/// final loader = FontLoader(minimalFontFamily('Geist'))..addFont(bytes);
/// await loader.load();
/// ```
String minimalFontFamily(String family) => minimalFontPackage == null
    ? family
    : 'packages/$minimalFontPackage/$family';

/// The faces Minimal bundles, by family, each file's name under
/// `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Geist': ['Geist-400', 'Geist-500', 'Geist-600'],
  'GeistMono': ['GeistMono-400', 'GeistMono-500', 'GeistMono-600'],
};

/// Loads the faces Minimal bundles and Lucide, the glyphs every part draws
/// ([LucideIcons], on its 300 cut and its own face), so the first frame is
/// set in them. Await it before `runApp`: on the web a face otherwise
/// arrives after the first frames, which flash in a fallback face and draw
/// the glyphs as empty boxes. An app that names its own
/// faces (`MinimalTypeface.app`) loads those itself, the same way, with a
/// `FontLoader`.
///
/// ```dart
/// Future<void> main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await minimalLoadFonts();
///   runApp(const MyApp());
/// }
/// ```
Future<void> minimalLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _loader(family, files).load(),
  for (final (family, file) in _glyphs) _glyphLoader(family, file).load(),
]);

/// Lucide's families Minimal draws, each with its file in Lucide's package:
/// the 300 cut a glyph is re-cut onto, and the face's own.
const List<(String, String)> _glyphs = [
  ('Lucide300', 'assets/build_font/LucideVariable-w300.ttf'),
  ('Lucide', 'assets/lucide.ttf'),
];

/// [family] from Lucide's own package, under the name its glyphs ask for.
FontLoader _glyphLoader(String family, String file) {
  final package = LucideIcons.search.fontPackage;
  return FontLoader('packages/$package/$family')
    ..addFont(rootBundle.load('packages/$package/$file'));
}

FontLoader _loader(String family, List<String> files) {
  final loader = FontLoader(minimalFontFamily(family));
  for (final file in files) {
    loader.addFont(
      rootBundle.load(
        minimalFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$minimalFontPackage/assets/fonts/$file.ttf',
      ),
    );
  }
  return loader;
}
