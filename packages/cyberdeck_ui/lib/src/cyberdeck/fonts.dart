/// Where Cyberdeck's typefaces come from. The `cyberdeck_ui` package bundles
/// them and sets [cyberdeckFontPackage] to its own name; a host app that
/// bundles the typefaces itself leaves it null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Cyberdeck's typefaces, or null when the app does.
/// Every Cyberdeck text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? cyberdeckFontPackage = 'cyberdeck_ui';

/// Cyberdeck's typeface: Saira, a technical sans whose width axis runs from 50
/// to 125. Titles, labels and keys are set in its condensed capitals, the
/// body at its normal width; one variable file holds both.
const String cyberdeckFontFamily = 'Saira';

/// The read-outs' typeface: Share Tech Mono, for codes, times and counters.
const String cyberdeckMonoFontFamily = 'Share Tech Mono';

/// The Arabic typeface, a geometric Kufi that stands beside Saira: every
/// Cyberdeck style falls back to it for Arabic letters.
const String cyberdeckArabicFontFamily = 'Noto Kufi Arabic';

const Map<String, String> _files = {
  cyberdeckFontFamily: 'Saira-Variable.ttf',
  cyberdeckMonoFontFamily: 'ShareTechMono-Regular.ttf',
  cyberdeckArabicFontFamily: 'NotoKufiArabic-Variable.ttf',
};

/// [family] under the name Flutter registers it by: `Saira` when the app
/// bundles it, `packages/cyberdeck_ui/Saira` from the package. A test that
/// loads the typefaces itself loads each under this name.
///
/// ```dart
/// final loader = FontLoader(cyberdeckRegisteredFamily(cyberdeckFontFamily));
/// ```
String cyberdeckRegisteredFamily(String family) => cyberdeckFontPackage == null
    ? family
    : 'packages/$cyberdeckFontPackage/$family';

/// Loads the typefaces Cyberdeck bundles and the Lucide icon font its parts
/// draw their glyphs in into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(cyberdeckLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> cyberdeckLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: file) in _files.entries)
    cyberdeckRegisteredFamily(family): [
      cyberdeckFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$cyberdeckFontPackage/assets/fonts/$file',
    ],
  // The family Lucide's icons name, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
