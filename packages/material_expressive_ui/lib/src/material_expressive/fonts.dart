/// Where Expressive's typefaces come from: Roboto Flex, the optional Jost family,
/// and the Material Symbols Rounded subset, all bundled in this package.
library;

import 'package:flutter/services.dart';

/// The package that bundles Expressive's typefaces. Every Expressive text style
/// passes it as `TextStyle.package`, and every [ExpressiveSymbols] glyph as
/// `IconData.fontPackage`.
const String expressiveFontPackage = 'material_expressive_ui';

/// [family] under the name Flutter registers it by:
/// `packages/material_expressive_ui/RobotoFlex` for `RobotoFlex`. A test
/// that loads the typefaces itself loads them under this name.
///
/// ```dart
/// final loader = FontLoader(expressiveFontFamily('RobotoFlex'))..addFont(bytes);
/// await loader.load();
/// ```
String expressiveFontFamily(String family) =>
    'packages/$expressiveFontPackage/$family';

/// Loads the bundled text and symbol fonts into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text
/// in its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(expressiveLoadFonts);
/// ```
Future<void> expressiveLoadFonts() => Future.wait([
  for (final (family, files) in const [
    ('RobotoFlex', ['RobotoFlex.ttf']),
    ('Jost', ['Jost-400.ttf', 'Jost-500.ttf', 'Jost-600.ttf']),
    ('MaterialSymbolsRounded', ['MaterialSymbolsRounded.ttf']),
  ])
    () {
      final loader = FontLoader(expressiveFontFamily(family));
      for (final file in files) {
        loader.addFont(
          rootBundle.load('packages/$expressiveFontPackage/assets/fonts/$file'),
        );
      }
      return loader.load();
    }(),
]);
