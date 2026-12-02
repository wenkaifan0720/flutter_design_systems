// The bundle's fonts for the goldens: every family the FontManifest names,
// icons included, and the package's own (Geist) under the name the theme
// asks for, `packages/minimal_ui/Geist`, as an app's bundle names them.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads every family the bundle's FontManifest names.
Future<void> loadManifestFonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  await Future.wait([
    for (final family in manifest.cast<Map<String, Object?>>())
      for (final name in {
        family['family']! as String,
        if (!(family['family']! as String).startsWith('packages/'))
          'packages/minimal_ui/${family['family']}',
      })
        (FontLoader(name)..addAll(
              (family['fonts']! as List).cast<Map<String, Object?>>().map(
                (font) => rootBundle.load(font['asset']! as String),
              ),
            ))
            .load(),
  ]);
}

extension on FontLoader {
  void addAll(Iterable<Future<ByteData>> fonts) => fonts.forEach(addFont);
}
