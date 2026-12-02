part of '../alignment.dart';

/// Loads every font family the package's `FontManifest.json` lists (its own
/// fonts and its packages'), so a check that reads pixels sees the real
/// glyphs.
///
/// Under `flutter test` a family that is not loaded is drawn in the test's
/// own font, whose letters are solid boxes of one width, standing on the
/// baseline: [DesignLabelCheck] then fails the screen once, with that reason,
/// and [DesignContrastCheck] and [DesignClipCheck] read boxes for words. Load
/// the fonts once, before the checks:
///
/// ```dart
/// setUpAll(loadFontManifest);
/// ```
///
/// [bundle] is the asset bundle to read from; null reads [rootBundle], which a
/// test reads the package's own assets from. A package with no fonts has an
/// empty manifest, and nothing is loaded.
Future<void> loadFontManifest({AssetBundle? bundle}) async {
  final assets = bundle ?? rootBundle;
  final manifest = jsonDecode(await assets.loadString('FontManifest.json'));
  if (manifest is! List) return;
  for (final entry in manifest.whereType<Map<String, Object?>>()) {
    final family = entry['family'];
    final fonts = entry['fonts'];
    if (family is! String || fonts is! List) continue;
    final loader = FontLoader(family);
    for (final font in fonts.whereType<Map<String, Object?>>()) {
      final asset = font['asset'];
      if (asset is String) loader.addFont(assets.load(asset));
    }
    await loader.load();
  }
}
