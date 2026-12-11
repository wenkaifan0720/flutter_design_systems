/// Traditional Chinese pixel faces for [pixel_art_ui](https://pub.dev/packages/pixel_art_ui).
///
/// Add the package to an app's dependencies and Pixel's text draws Traditional Chinese
/// in these faces: Pixel's typefaces fall back to them, the app's own locale
/// first. There is nothing to import or call in an app.
library;

import 'package:flutter/services.dart';

/// Loads the faces into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` draws text in its test font until a test loads them:
///
/// ```dart
/// setUpAll(() async {
///   await pixelLoadFonts();
///   await pixelLoadZhHantFonts();
/// });
/// ```
Future<void> pixelLoadZhHantFonts() => Future.wait([
  for (final size in const [10, 12])
    (FontLoader(
          'packages/pixel_art_ui_zh_hant/Pixel Art ZhHant $size',
        )..addFont(
          rootBundle.load(
            'packages/pixel_art_ui_zh_hant/assets/fonts/PixelArtZhHant$size.ttf',
          ),
        ))
        .load(),
]);
