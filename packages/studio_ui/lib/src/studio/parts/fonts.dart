/// Where Studio's surfaces come from: the `studio_ui` package bundles them and
/// names itself in [studioFontPackage]. A part copied out of the package sets
/// its text in them through these names, as Studio's theme and charts do.
library;

/// The package that bundles Studio's surface, or null when the app does. Every
/// Studio text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? studioFontPackage = 'studio_ui';

/// Studio's primary typeface: Barlow, the plain grotesque of instrument
/// legends, in four weights (400 to 700), with tabular figures for readouts.
const String studioFontFamily = 'Barlow';

/// Barlow's capitals as a fraction of its size (its OS/2 cap height, 700,
/// over its 1000 units per em): what `RawCapCenter` centres a label by.
const double studioCapHeightFactor = 0.7;

/// [family] under the name Flutter registers it by: `Barlow` when the app
/// bundles it, `packages/studio_ui/Barlow` from the package. A test that
/// loads the typeface itself loads it under this name.
String studioRegisteredFamily(String family) =>
    studioFontPackage == null ? family : 'packages/$studioFontPackage/$family';
