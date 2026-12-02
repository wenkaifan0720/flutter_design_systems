// Where Minimal's bundled faces and sign-in marks are found: the package's
// own name, which the package's build writes in, and a family's registered
// name under it. Glue for the parts and the tests, not for an app.
library;

/// The package that bundles Minimal's faces and its sign-in marks, or null
/// when the app does. Every Minimal text style passes it as
/// `TextStyle.package`, and a sign-in mark looks under its assets.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? minimalFontPackage = 'minimal_ui';

/// [family] under the name Flutter registers it by: `Geist` when the app
/// bundles it, `packages/minimal_ui/Geist` from the package.
String minimalFontFamily(String family) => minimalFontPackage == null
    ? family
    : 'packages/$minimalFontPackage/$family';
