/// Where Fluent 2's typefaces come from. An app built from this source bundles
/// Selawik and the icon typefaces itself; the `fluent2_design_ui` package bundles them in the package, and its
/// build sets [fluent2FontPackage] to its own name, which is the one line in
/// which the package differs from this source.
library;

import 'package:flutter/services.dart';

/// The package that bundles Fluent 2's typefaces, or null when the app does. Every
/// Fluent 2 text style and glyph passes it (`TextStyle.package`,
/// `IconData.fontPackage`).
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? fluent2FontPackage = 'fluent2_design_ui';

/// [family] under the name Flutter registers it by: `Selawik` when the app
/// bundles it, `packages/fluent2_design_ui/Selawik` from the package. A test that
/// loads the typefaces itself loads them under this name.
///
/// ```dart
/// final loader = FontLoader(fluent2FontFamily('Selawik'))..addFont(bytes);
/// await loader.load();
/// ```
String fluent2FontFamily(String family) => fluent2FontPackage == null
    ? family
    : 'packages/$fluent2FontPackage/$family';

/// The typefaces Fluent 2 bundles, by family, each file's name under
/// `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Selawik': ['Selawik-Regular', 'Selawik-Semibold', 'Selawik-Bold'],
  'Fluent2Icons': ['Fluent2Icons-Regular'],
  'Fluent2IconsFilled': ['Fluent2Icons-Filled'],
};

/// Loads the typefaces Fluent 2 bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(fluent2LoadFonts);
/// ```
Future<void> fluent2LoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _loader(family, files).load(),
]);

FontLoader _loader(String family, List<String> files) {
  final loader = FontLoader(fluent2FontFamily(family));
  for (final file in files) {
    loader.addFont(
      rootBundle.load(
        fluent2FontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$fluent2FontPackage/assets/fonts/$file.ttf',
      ),
    );
  }
  return loader;
}
