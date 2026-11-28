/// Where Cyberdeck's faces come from. The `cyberdeck_ui` package bundles
/// them and sets [cyberdeckFontPackage] to its own name; a host app that
/// bundles the faces itself leaves it null.
library;

import 'package:flutter/services.dart';

/// The package that bundles Cyberdeck's faces, or null when the app does.
/// Every Cyberdeck text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? cyberdeckFontPackage = 'cyberdeck_ui';

/// Cyberdeck's face: Saira, a technical sans whose width axis runs from 50
/// to 125. Titles, labels and keys are set in its condensed capitals, the
/// body at its normal width; one variable file holds both.
const String cyberdeckFontFamily = 'Saira';

/// The read-outs' face: Share Tech Mono, for codes, times and counters.
const String cyberdeckMonoFontFamily = 'Share Tech Mono';

/// The Arabic face, a geometric Kufi that stands beside Saira: every
/// Cyberdeck style falls back to it for Arabic letters.
const String cyberdeckArabicFontFamily = 'Noto Kufi Arabic';

/// Saira's capitals as a fraction of its size (its OS/2 cap height, 688,
/// over its 1000 units per em): what `RawCapCenter` centres a label by.
const double cyberdeckCapHeightFactor = 0.688;

const Map<String, String> _files = {
  cyberdeckFontFamily: 'Saira-Variable.ttf',
  cyberdeckMonoFontFamily: 'ShareTechMono-Regular.ttf',
  cyberdeckArabicFontFamily: 'NotoKufiArabic-Variable.ttf',
};

/// [family] under the name Flutter registers it by: `Saira` when the app
/// bundles it, `packages/cyberdeck_ui/Saira` from the package. A test that
/// loads the faces itself loads each under this name.
///
/// ```dart
/// final loader = FontLoader(cyberdeckRegisteredFamily(cyberdeckFontFamily));
/// ```
String cyberdeckRegisteredFamily(String family) => cyberdeckFontPackage == null
    ? family
    : 'packages/$cyberdeckFontPackage/$family';

/// Loads the faces Cyberdeck bundles, so the first frame is set in them.
/// Await it before `runApp`: on the web a bundled face otherwise arrives
/// after the first frames, which flash in a fallback face.
///
/// ```dart
/// Future<void> main() async {WidgetsFlutterBinding.ensureInitialized(); await cyberdeckLoadFonts(); runApp(const MyApp());}
/// ```
Future<void> cyberdeckLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: file) in _files.entries)
    (FontLoader(cyberdeckRegisteredFamily(family))..addFont(
          rootBundle.load(
            cyberdeckFontPackage == null
                ? 'assets/fonts/$file'
                : 'packages/$cyberdeckFontPackage/assets/fonts/$file',
          ),
        ))
        .load(),
]);
