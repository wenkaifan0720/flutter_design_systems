import 'package:flutter/services.dart';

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
/// {@category Theme}
Future<void> polariscopeLoadFonts() =>
    (FontLoader('packages/$polariscopeFontPackage/$polariscopeFontFamily')
          ..addFont(
            rootBundle.load(
              'packages/$polariscopeFontPackage/assets/fonts/Archivo.ttf',
            ),
          ))
        .load();
