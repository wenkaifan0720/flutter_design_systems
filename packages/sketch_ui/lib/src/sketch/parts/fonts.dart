/// Where Sketch's two hands come from, for a part built from them: the
/// typefaces' families, their cap heights and the package that bundles them.
/// The `sketch_ui` package bundles Caveat and Shantell Sans and sets
/// [sketchFontPackage] to its own name; an app that carries a copy of the
/// look's code and bundles the typefaces itself leaves it null.
library;

/// The package that bundles Sketch's typefaces: `sketch_ui`, or null in an app
/// that carries a copy of the look's code and bundles them itself.
/// Every Sketch text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? sketchFontPackage = 'sketch_ui';

/// The hand for every word you scan: titles, labels, keys, tabs, tags and
/// places. Caveat Bold, a quick, legible handwriting (OFL); Latin and
/// Cyrillic. Arabic comes from [sketchArabicFamily]; another script it
/// lacks (Hebrew, CJK) falls back to the platform's typeface.
const String sketchHandFamily = 'Caveat';

/// The hand for every word you read at length, fields, tables and every
/// number: Shantell Sans (OFL) fixed at its calm instance, Informality 0
/// and Bounce 0, so its letters sit still; Latin, Vietnamese and Cyrillic
/// in Regular and Bold.
const String sketchTextFamily = 'Shantell Sans';

/// The typeface for Arabic letters, which neither hand draws: Noto Sans Arabic
/// (OFL), Regular and Bold, subset to the Arabic blocks. Every Sketch style
/// falls back to it, so a page in Arabic is set in one typeface, not the
/// platform's of the moment.
const String sketchArabicFamily = 'Noto Sans Arabic';

/// Caveat's capitals as a fraction of its size (its OS/2 cap height, 610,
/// over its 1000 units per em): what `RawCapCenter` centres a label by.
const double sketchHandCapHeightFactor = 0.61;

/// Shantell Sans's capitals as a fraction of its size (700 over 1000).
const double sketchTextCapHeightFactor = 0.7;

/// How much larger Caveat is set than the size it stands for: its
/// x-height is 0.40 of its size, Shantell's 0.49, and a label reads at
/// the size of the text beside it when its x-height is 0.53 of the size
/// asked (the study's `font-size-adjust: ex-height .53`): 0.53 / 0.40.
const double sketchHandSizeAdjust = 1.325;

/// [family] under the name Flutter registers it by: `Caveat` when the app
/// bundles it, `packages/sketch_ui/Caveat` from the package.
String sketchRegisteredFamily(String family) =>
    sketchFontPackage == null ? family : 'packages/$sketchFontPackage/$family';
