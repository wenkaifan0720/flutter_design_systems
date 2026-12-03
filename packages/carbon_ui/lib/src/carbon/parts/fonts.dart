/// Where Carbon's face comes from, for a part built from it: the families,
/// the cap height and the package that bundles them. The `carbon_ui`
/// package bundles IBM Plex and sets [carbonFontPackage] to its own
/// name; an app that carries a copy of the look's code and bundles the face
/// itself leaves it null.
library;

/// The package that bundles Carbon's faces: `carbon_ui`, or null in an app
/// that carries a copy of the look's code and bundles them itself.
/// Every Carbon text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? carbonFontPackage = 'carbon_ui';

/// The face for every word and number: IBM Plex Sans (OFL 1.1), Carbon's
/// own, Light, Regular and SemiBold; Latin, Cyrillic and Greek. Arabic comes
/// from [carbonArabicFamily], Japanese from [carbonJapaneseFamily]; another
/// script it lacks (Hebrew, Chinese, Korean) falls back to the platform's
/// face.
const String carbonTextFamily = 'IBM Plex Sans';

/// The face for code: IBM Plex Mono (OFL 1.1), Regular.
const String carbonMonoFamily = 'IBM Plex Mono';

/// The face for Arabic letters, which Plex Sans does not draw: IBM Plex
/// Sans Arabic (OFL 1.1), Regular and SemiBold. Every Carbon style falls
/// back to it, so a page in Arabic is set in Plex too.
const String carbonArabicFamily = 'IBM Plex Sans Arabic';

/// The face for Japanese (kana and kanji), which Plex Sans does not draw:
/// IBM Plex Sans JP (OFL 1.1), Regular and SemiBold. Every Carbon style
/// falls back to it after [carbonArabicFamily].
const String carbonJapaneseFamily = 'IBM Plex Sans JP';

/// IBM Plex Sans's capitals as a fraction of its size (its OS/2 cap
/// height, 698, over its 1000 units per em): what `RawCapCenter` centres a
/// label by.
const double carbonTextCapHeightFactor = 0.698;

/// [family] under the name Flutter registers it by: `IBM Plex Sans` when
/// the app bundles it, `packages/carbon_ui/IBM Plex Sans` from the
/// package.
String carbonRegisteredFamily(String family) =>
    carbonFontPackage == null ? family : 'packages/$carbonFontPackage/$family';
