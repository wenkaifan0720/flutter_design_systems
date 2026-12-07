/// Where Lacquer's typefaces come from. The `lacquer_ui` package bundles them
/// and sets [lacquerFontPackage] to its own name; a host app that bundles
/// the typefaces itself leaves it null.
library;

import 'package:flutter/services.dart';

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

/// Loads the typefaces Lacquer bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(lacquerLoadFonts);
/// ```
Future<void> lacquerLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    (FontLoader(lacquerRegisteredFamily(family))..let(files)).load(),
]);

extension _LacquerFaceFiles on FontLoader {
  void let(List<String> files) {
    for (final file in files) {
      addFont(
        rootBundle.load(
          lacquerFontPackage == null
              ? 'assets/fonts/$file'
              : 'packages/$lacquerFontPackage/assets/fonts/$file',
        ),
      );
    }
  }
}
