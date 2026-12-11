# pixel_art_ui_zh_hans

Simplified Chinese pixel faces for [pixel_art_ui](https://pub.dev/packages/pixel_art_ui). With this package in an app, Pixel's text draws Simplified Chinese on the same pixel grid as its Latin, at 10 and 12 pixels.

## Install

```yaml
dependencies:
  pixel_art_ui: ^0.1.0
  pixel_art_ui_zh_hans: ^0.1.0
```

There is nothing to import or call. Pixel's typefaces fall back to the CJK companion packages an app depends on, the faces for the app's locale first. Text in a script no companion covers falls back to the platform's fonts.

## What is in it

| Face | Size | Characters |
| --- | --- | --- |
| Pixel Art ZhHans 10 | 1.0 MB | GB 2312, CJK punctuation, the full-width forms |
| Pixel Art ZhHans 12 | 1.3 MB | the same set at 12 pixels, for titles |

Fonts are not tree-shaken, so each locale has a package of its own: an app pays only for the scripts it shows. The other companions are pixel_art_ui_ja, pixel_art_ui_zh_hans, pixel_art_ui_zh_hant and pixel_art_ui_ko.

## Tests

`flutter_test` draws text in its own test font until a test loads the faces:

```dart
setUpAll(() async {
  await pixelLoadFonts();
  await pixelLoadZhHansFonts();
});
```

## Licence

The package's code is under the BSD 3-Clause licence in LICENSE. The faces are subsets of [Fusion Pixel Font](https://github.com/TakWolf/fusion-pixel-font), under the SIL Open Font License 1.1: see THIRD_PARTY_NOTICES/.
