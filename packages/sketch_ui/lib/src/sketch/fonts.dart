/// Where Sketch's two hands come from. The `sketch_ui` package bundles
/// Caveat and Shantell Sans and sets [sketchFontPackage] to its own name; a
/// host app that bundles the faces itself leaves it null.
library;

import 'package:flutter/services.dart';

/// The package that bundles Sketch's faces, or null when the app does.
/// Every Sketch text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? sketchFontPackage = 'sketch_ui';

/// The hand for every word you scan: titles, labels, keys, tabs, tags and
/// places. Caveat Bold, a quick, legible handwriting (OFL); Latin and
/// Cyrillic. Arabic comes from [sketchArabicFamily]; another script it
/// lacks (Hebrew, CJK) falls back to the platform's face.
const String sketchHandFamily = 'Caveat';

/// The hand for every word you read at length, fields, tables and every
/// number: Shantell Sans (OFL) fixed at its calm instance, Informality 0
/// and Bounce 0, so its letters sit still; Latin, Vietnamese and Cyrillic
/// in Regular and Bold.
const String sketchTextFamily = 'Shantell Sans';

/// The face for Arabic letters, which neither hand draws: Noto Sans Arabic
/// (OFL), Regular and Bold, subset to the Arabic blocks. Every Sketch style
/// falls back to it, so a page in Arabic is set in one face, not the
/// platform's of the moment.
const String sketchArabicFamily = 'Noto Sans Arabic';

/// Caveat's capitals as a fraction of its size (its OS/2 cap height, 610,
/// over its 1000 units per em): what `RawCapCenter` centres a label by.
const double sketchHandCapHeightFactor = 0.61;

/// Shantell Sans's capitals as a fraction of its size (700 over 1000).
const double sketchTextCapHeightFactor = 0.7;

/// How much larger Caveat is set than the size it stands for: its
/// x-height is 0.40 of its size, Shantell's 0.49, and a label reads at
/// the size of the words beside it when its x-height is 0.53 of the size
/// asked (the study's `font-size-adjust: ex-height .53`): 0.53 / 0.40.
const double sketchHandSizeAdjust = 1.325;

const Map<String, Map<int, String>> _faces = {
  sketchHandFamily: {700: 'Caveat-700.ttf'},
  sketchTextFamily: {
    400: 'ShantellSans-Calm-400.ttf',
    700: 'ShantellSans-Calm-700.ttf',
  },
  sketchArabicFamily: {
    400: 'NotoSansArabic-400.ttf',
    700: 'NotoSansArabic-700.ttf',
  },
};

/// [family] under the name Flutter registers it by: `Caveat` when the app
/// bundles it, `packages/sketch_ui/Caveat` from the package. A test that
/// loads the faces itself loads them under this name.
///
/// ```dart
/// final loader = FontLoader(sketchRegisteredFamily(sketchHandFamily));
/// ```
String sketchRegisteredFamily(String family) =>
    sketchFontPackage == null ? family : 'packages/$sketchFontPackage/$family';

/// Loads the faces Sketch bundles, so the first frame is set in them. Await
/// it before `runApp`: on the web a bundled face otherwise arrives after
/// the first frames, which flash in a fallback face.
///
/// ```dart
/// Future<void> main() async {WidgetsFlutterBinding.ensureInitialized(); await sketchLoadFonts(); runApp(const MyApp());}
/// ```
Future<void> sketchLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    () {
      final loader = FontLoader(sketchRegisteredFamily(family));
      for (final file in files.values) {
        loader.addFont(
          rootBundle.load(
            sketchFontPackage == null
                ? 'assets/fonts/$file'
                : 'packages/$sketchFontPackage/assets/fonts/$file',
          ),
        );
      }
      return loader.load();
    }(),
]);
