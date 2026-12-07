// Where Neumorphism's bundled faces are found: the package's own name, which the package's build writes in, and a
// family's registered name under it. Glue for the parts and the tests, not for an app.
library;

/// The package that bundles Neumorphism's typefaces, or null when the app does. Every Neumorphism text style passes it as
/// `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? neumorphicFontPackage = 'neumorphism_ui';

/// [family] under the name Flutter registers it by: `Manrope` when the app bundles it, `packages/neumorphism_ui/Manrope` from the
/// package. A test that loads the typefaces itself loads them under this name.
String neumorphicFontFamily(String family) => neumorphicFontPackage == null
    ? family
    : 'packages/$neumorphicFontPackage/$family';
