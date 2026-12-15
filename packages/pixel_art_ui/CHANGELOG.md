## 0.1.1

- `PixelLocalizations`: Pixel's own words an app gives in its language: a carousel's play and pause keys and a data
  table's select-all box. With no words of the app's, the select-all box says ui_core's word in another language.
- `pixelLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load. Asks for ui_core ^3.7.0.

## 0.1.0

- First release: Pixel, controls drawn as pixel art on one grid snapped to the device's pixels, at every density.
- `PixelApp` on `WidgetsApp`, `PixelTheme` with Pixel's palette by day and by night, `PixelEffects` (full, quiet,
  plain) and a text ladder in pixel faces that follows the reader's text size in whole pixels.
- Pixel text, editable and not, set in device pixels: the caret, selection, an input method's composing range, copy
  and paste and right to left as Flutter's own; type too large for a glyph atlas is set smaller and shown in whole
  blocks. `PixelText(fit: true)` keeps a figure to one line by stepping down whole pixels, and gives one
  still too wide the lines it needs.
- Buttons, a text field, checkbox, radio, switch, chip, slider, select, tabs, card, list row, avatar, divider, dialog,
  toast, progress bar and spinner, on ui_core's behaviours; focus drawn as corner brackets; Reduce Motion lands every
  step at once.
- A value is never cut to another, at every text size: a gauge's and a dial's reading, a segmented control's choices,
  a stat's label, a heatmap's picked cell and a date and time field's value step down, share the width by need or take
  the lines they need. The choices of one control stand at one size, and a heatmap names its columns at one even step,
  inside its own box.
- Pixel Art 10 and 12 (from Fusion Pixel) for Latin, Greek, Cyrillic and Vietnamese, and Pixel Art Unifont 10 and 12
  (from GNU Unifont) for combining marks, Hebrew, Arabic and Thai, on the same grid; other scripts (Chinese, Japanese,
  Korean among them) fall back to the platform's fonts, or to an app's own faces through
  `PixelTextTheme.apply(fontFamilyFallback:)`. Pixelarticons' icons as 12 x 12 bitmaps.
- On the web, where the font for a script the package doesn't bundle (Chinese, Japanese, Korean) arrives after the first
  frame, every part that measures its words measures them again as it comes.
- Tabs too wide for their room scroll along their tray, the chosen one kept in view; tabs that share the tray's width
  (`PixelTabBar.expand`) share it by need before they scroll, so no name is cut short. A button group or a toolbar too
  wide for its room scrolls as well, with no scrollbar over its keys.
