import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package with this design system's typeface; null when the app has it itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? win95FontPackage = 'windows_95_ui';

/// This design system's typeface. Its letters are made of whole pixels at a size
/// of 11, and its lines are 13 high.
const String win95FontFamily = 'Win95 Sans';

/// The size at which a pixel of a letter is a pixel of the grid.
const int win95FontSize = 11;

/// The height of a line of text, in pixels.
const int win95Line = 13;

/// The sizes that the letters are drawn for, each with the height of its
/// lines. The letters of 13, 15 and 18 are for a finger, in typefaces of their
/// own, such as `Win95 Sans 15`.
const Map<int, int> win95LetterSizes = {11: win95Line, 13: 16, 15: 19, 18: 22};

/// The letters of one width, for code.
const String win95MonoFontFamily = 'Win95 Mono';

/// The sizes that the letters for code are drawn for, each with the height of its
/// lines. Those of 15 are for a finger, in a typeface of their own.
const Map<int, int> win95MonoLetterSizes = {13: 16, 15: 19};

/// The name of the typeface for code with letters of [size], one of
/// [win95MonoLetterSizes].
String win95MonoFamilyOf(int size) => size == win95MonoLetterSizes.keys.first
    ? win95MonoFontFamily
    : '$win95MonoFontFamily $size';

/// The name of the typeface for letters of [size], one of [win95LetterSizes].
String win95FamilyOf(int size) =>
    size == win95FontSize ? win95FontFamily : '$win95FontFamily $size';

/// The size that the letters of [family] are drawn for; null when it isn't one
/// of this design system's.
int? win95LetterSizeOf(String? family) => _sizes[family];

final Map<String?, int> _sizes = {
  for (final size in win95LetterSizes.keys) ...{
    win95FamilyOf(size): size,
    win95RegisteredFamily(win95FamilyOf(size)): size,
  },
  for (final size in win95MonoLetterSizes.keys) ...{
    win95MonoFamilyOf(size): size,
    win95RegisteredFamily(win95MonoFamilyOf(size)): size,
  },
};

/// [family] as Flutter registers it: `packages/windows_95_ui/Win95 Sans` from the
/// package. A test that loads the font itself uses this name.
String win95RegisteredFamily(
  String family, {
  String? package = win95FontPackage,
}) => package == null ? family : 'packages/$package/$family';

/// Whether [family] is one of this design system's own typefaces.
bool isWin95Font(String? family) => win95LetterSizeOf(family) != null;

/// Whether [win95FontFamily] has every letter of [text]: Latin, Greek and
/// Cyrillic ones, in each of its sizes. The others come from the platform's.
bool win95HasLetters(String text) => text.codeUnits.every(
  (unit) =>
      win95IsMark(unit) ||
      unit == 10 ||
      (unit >= 0x20 && unit < 0x7f) ||
      (unit >= 0xa0 && unit < 0x180) ||
      (unit >= 0x386 &&
          unit < 0x3cf &&
          !const {0x38b, 0x38d, 0x3a2}.contains(unit)) ||
      (unit >= 0x400 && unit < 0x460) ||
      _more.contains(unit),
);

/// Whether [unit] is a mark without a shape, such as one that turns the direction
/// of a text. The typeface has none of them.
bool win95IsMark(int unit) =>
    (unit >= 0x200b && unit <= 0x200f) ||
    (unit >= 0x202a && unit <= 0x202e) ||
    (unit >= 0x2066 && unit <= 0x2069);

final Set<int> _more =
    'ƒȘșȚțẞ–—‘’‚“”„†•…‰′″‹›€™←↑→↓−≈≠≤≥Ґґ\u{2009}\u{202f}\u{2011}'.codeUnits
        .toSet();

/// Loads this design system's typefaces in a widget test, which otherwise draws
/// its test font.
///
/// ```dart
/// setUpAll(win95LoadFonts);
/// ```
///
/// An app doesn't need it: Flutter loads a package's fonts by itself.
Future<void> win95LoadFonts() => rawLoadFonts({
  for (final size in win95LetterSizes.keys)
    win95RegisteredFamily(win95FamilyOf(size)): [
      for (final face in const ['400', '700', '400-italic', '700-italic'])
        _file(win95FamilyOf(size), face),
    ],
  for (final size in win95MonoLetterSizes.keys)
    win95RegisteredFamily(win95MonoFamilyOf(size)): [
      for (final face in const ['400', '400-italic'])
        _file(win95MonoFamilyOf(size), face),
    ],
});

String _file(String family, String face) {
  final file = 'assets/fonts/${family.replaceAll(' ', '')}-$face.ttf';
  return win95FontPackage == null ? file : 'packages/$win95FontPackage/$file';
}
