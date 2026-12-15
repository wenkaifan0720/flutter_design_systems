import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'theme.dart';

/// Loads Archivo, the typeface Polariscope bundles, into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(polariscopeLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
///
/// {@category Theme}
Future<void> polariscopeLoadFonts() => rawLoadFonts({
  'packages/$polariscopeFontPackage/$polariscopeFontFamily': [
    'packages/$polariscopeFontPackage/assets/fonts/Archivo.ttf',
  ],
});
