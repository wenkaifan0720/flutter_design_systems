/// Where Brutal's typeface comes from. The `brutal_ui` package bundles Space
/// Grotesk and sets [brutalFontPackage] to its own name; a host app that
/// bundles the typeface itself leaves it null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Brutal's typeface, or null when the app does. Every
/// Brutal text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? brutalFontPackage = 'brutal_ui';

/// Brutal's one typeface: Space Grotesk, a plain grotesk with a variable
/// weight axis (300 to 700).
const String brutalFontFamily = 'SpaceGrotesk';

/// Space Grotesk's capitals as a fraction of its size (its OS/2 cap height,
/// 700, over its 1000 units per em): what `RawCapCenter` centres a label by.
const double brutalCapHeightFactor = 0.7;

/// [family] under the name Flutter registers it by: `SpaceGrotesk` when the
/// app bundles it, `packages/brutal_ui/SpaceGrotesk` from the package. A test
/// that loads the typeface itself loads it under this name.
///
/// ```dart
/// final loader = FontLoader(brutalRegisteredFamily(brutalFontFamily)) ..addFont(rootBundle.load('assets/fonts/SpaceGrotesk.ttf')); await loader.load();
/// ```
String brutalRegisteredFamily(String family) =>
    brutalFontPackage == null ? family : 'packages/$brutalFontPackage/$family';

/// Loads the fonts Brutal draws with into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(brutalLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> brutalLoadFonts() => rawLoadFonts({
  brutalRegisteredFamily(brutalFontFamily): const [
    brutalFontPackage == null
        ? 'assets/fonts/SpaceGrotesk.ttf'
        : 'packages/$brutalFontPackage/assets/fonts/SpaceGrotesk.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
