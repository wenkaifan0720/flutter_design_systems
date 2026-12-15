/// Loading a design system's fonts by hand: a test, or a host that leaves
/// them out of its font manifest.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Loads font files into Flutter, each family from its files, and completes
/// when every one has loaded or failed.
///
/// A file that can't be loaded never fails the future: an app that waits for
/// its fonts before `runApp` still starts, and text in that file's weight is
/// drawn in the family's other files or the fallback font. The file is tried
/// three times over three quarters of a second, then reported to
/// [FlutterError.reportError] by name, and the others load all the same.
///
/// [families] gives each family, under the name a text style asks for
/// (`packages/<package>/<family>` for a package's), the assets of its files.
/// They are read from [bundle], the [rootBundle] by default.
///
/// An app needs no call for the fonts its pubspec, or a package's, lists:
/// Flutter registers those as it starts. `flutter_test` doesn't, so a design
/// system offers one call that loads all of its own:
///
/// ```dart
/// Future<void> acmeLoadFonts() => rawLoadFonts(const {
///   'packages/acme_ui/Acme Sans': [
///     'packages/acme_ui/assets/fonts/AcmeSans-Regular.ttf',
///     'packages/acme_ui/assets/fonts/AcmeSans-Bold.ttf',
///   ],
/// });
/// ```
///
/// {@category Theme}
Future<void> rawLoadFonts(
  Map<String, List<String>> families, {
  AssetBundle? bundle,
}) => Future.wait([
  for (final MapEntry(key: family, value: assets) in families.entries)
    for (final asset in assets) _load(family, asset, bundle ?? rootBundle),
]);

Future<void> _load(String family, String asset, AssetBundle bundle) async {
  try {
    final loader = FontLoader(family)..addFont(_fetch(asset, bundle));
    await loader.load();
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'ui_core',
        context: ErrorDescription(
          'while loading the font file $asset of the family "$family"; its '
          'text is drawn in another face',
        ),
      ),
    );
  }
}

Future<ByteData> _fetch(String asset, AssetBundle bundle) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await bundle.load(asset);
    } on Object {
      if (attempt == 3) rethrow;
      await Future<void>.delayed(Duration(milliseconds: 250 * attempt));
    }
  }
}
