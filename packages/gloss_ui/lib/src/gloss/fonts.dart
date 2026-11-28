/// Where Gloss's face comes from. The `gloss_ui` package bundles Plus Jakarta
/// Sans and sets [glossFontPackage] to its own name; a host app that bundles
/// the face itself leaves it null.
library;

import 'package:flutter/services.dart';

/// The package that bundles Gloss's face, or null when the app does. Every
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
/// A test that loads the face itself loads it under this name.
///
/// ```dart
/// final loader = FontLoader(glossRegisteredFamily(glossFontFamily)) ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf')); await loader.load();
/// ```
String glossRegisteredFamily(String family) =>
    glossFontPackage == null ? family : 'packages/$glossFontPackage/$family';

/// Loads the face Gloss bundles and Lucide's glyphs, which its parts draw
/// with, so the first frame is set in them. Await it before `runApp`: on the
/// web a font otherwise arrives after the first frames, which flash in a
/// fallback face and draw every icon as an empty box. Each file is fetched
/// up to three times, and one that still fails is skipped, never thrown: the
/// engine then loads it as it would have.
///
/// ```dart
/// Future<void> main() async {WidgetsFlutterBinding.ensureInitialized(); await glossLoadFonts(); runApp(const Placeholder());}
/// ```
Future<void> glossLoadFonts() async {
  await Future.wait([
    _load(
      glossRegisteredFamily(glossFontFamily),
      glossFontPackage == null
          ? 'assets/fonts/PlusJakartaSans.ttf'
          : 'packages/$glossFontPackage/assets/fonts/PlusJakartaSans.ttf',
    ),
    _load(_iconFamily, _iconAsset),
  ]);
}

/// Lucide's glyphs, as Flutter registers them from their package.
const String _iconFamily = 'packages/lucide_icons_flutter/Lucide';
const String _iconAsset = 'packages/lucide_icons_flutter/assets/lucide.ttf';

Future<void> _load(String family, String asset) async {
  try {
    await (FontLoader(family)..addFont(_fetch(asset))).load();
  } on Object {
    // A font that can't be fetched keeps the engine's own attempt.
  }
}

Future<ByteData> _fetch(String asset) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await rootBundle.load(asset);
    } on Object {
      if (attempt == 3) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 250 * attempt));
    }
  }
}
