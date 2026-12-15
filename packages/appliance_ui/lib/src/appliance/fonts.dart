/// Where Appliance's typeface comes from. The `appliance_ui` package bundles
/// Barlow and sets [applianceFontPackage] to its own name; a host app that
/// bundles the typeface itself leaves it null.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Appliance's typeface, or null when the app does.
/// Every Appliance text style passes it as `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? applianceFontPackage = 'appliance_ui';

/// Appliance's one typeface: Barlow, a quiet grotesk with rounded terminals,
/// close to the legend printed on a control panel. Regular, Medium and
/// SemiBold are bundled.
const String applianceFontFamily = 'Barlow';

/// Barlow's capitals as a fraction of its size (its OS/2 cap height, 700,
/// over its 1000 units per em): what `RawCapCenter` centres a label by.
const double applianceCapHeightFactor = 0.7;

const Map<int, String> _weights = {
  400: 'Barlow-Regular.ttf',
  500: 'Barlow-Medium.ttf',
  600: 'Barlow-SemiBold.ttf',
};

/// [family] under the name Flutter registers it by: `Barlow` when the app
/// bundles it, `packages/appliance_ui/Barlow` from the package. A test that
/// loads the typeface itself loads it under this name.
///
/// ```dart
/// final loader = FontLoader(applianceRegisteredFamily(applianceFontFamily));
/// ```
String applianceRegisteredFamily(String family) => applianceFontPackage == null
    ? family
    : 'packages/$applianceFontPackage/$family';

/// Loads the typeface Appliance bundles and Lucide, the glyphs its parts draw
/// ([LucideIcons]) into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(applianceLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> applianceLoadFonts() => rawLoadFonts({
  applianceRegisteredFamily(applianceFontFamily): [
    for (final file in _weights.values)
      applianceFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$applianceFontPackage/assets/fonts/$file',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
