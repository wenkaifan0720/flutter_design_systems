import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package with this package's typeface; null when the app has it itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? winXpFontPackage = 'windows_xp_ui';

/// This package's typeface. Its letters are made of whole pixels at a size of 11, and
/// its lines are 13 high.
const String winXpFontFamily = 'WinXp Sans';

/// The typeface of the title bars: Fira Sans, whose letters are smooth.
const String winXpTitleFamily = 'Fira Sans';

/// The typeface of the start button and of the name in the start menu: Libre
/// Franklin.
const String winXpStartFamily = 'Libre Franklin';

/// The size at which a pixel of a letter is a pixel of the grid.
const int winXpFontSize = 11;

/// The height of a line of text, in pixels.
const int winXpLine = 13;

/// The sizes that this package's letters are drawn for, each with the height of its
/// lines.
const Map<int, int> winXpLetterSizes = {winXpFontSize: winXpLine};

/// The name of the typeface for letters of [size], one of [winXpLetterSizes].
String winXpFamilyOf(int size) =>
    size == winXpFontSize ? winXpFontFamily : '$winXpFontFamily $size';

/// The size that the letters of [family] are drawn for; null when it isn't one
/// of this package's.
int? winXpLetterSizeOf(String? family) => _sizes[family];

final Map<String?, int> _sizes = {
  for (final size in winXpLetterSizes.keys) ...{
    winXpFamilyOf(size): size,
    winXpRegisteredFamily(winXpFamilyOf(size)): size,
  },
};

/// [family] as Flutter registers it: `packages/windows_xp_ui/WinXp Sans` from the
/// package. A test that loads the font itself uses this name.
String winXpRegisteredFamily(
  String family, {
  String? package = winXpFontPackage,
}) => package == null ? family : 'packages/$package/$family';

/// Whether [family] is this package's own typeface.
bool isWinXpFont(String? family) => winXpLetterSizeOf(family) != null;

/// Whether this package's typeface has every letter of [text]: those of the
/// languages of Europe that are written in Latin letters. The others come from
/// the platform's.
bool winXpHasLetters(String text) => text.codeUnits.every(
  (unit) =>
      unit == 10 ||
      (unit >= 0x20 && unit < 0x7f) ||
      (unit >= 0xa0 && unit < 0x180 && !_missing.contains(unit)) ||
      _more.contains(unit),
);

final Set<int> _missing = '¤¦¨ª¬¯²³´¸¹º¼½¾ĦħĲĳĸĿŀŉŊŋŦŧſ'.codeUnits.toSet();

final Set<int> _more = 'ȘșȚț–—‘’‚“”„•…‹›€™←↑→↓⇧≈≠≤≥⌘\u{2009}\u{202f}\u{2011}'
    .codeUnits
    .toSet();

/// Loads this package's typefaces in a widget test, which otherwise draws its test
/// font.
///
/// ```dart
/// setUpAll(winXpLoadFonts);
/// ```
///
/// An app doesn't need it: Flutter loads a package's fonts by itself.
Future<void> winXpLoadFonts() => rawLoadFonts({
  for (final size in winXpLetterSizes.keys)
    winXpRegisteredFamily(winXpFamilyOf(size)): [
      for (final weight in const [400, 700])
        winXpFontPackage == null
            ? _file(size, weight)
            : 'packages/$winXpFontPackage/${_file(size, weight)}',
    ],
  for (final MapEntry(key: family, value: names) in const {
    winXpTitleFamily: ['FiraSans-700'],
    winXpStartFamily: ['LibreFranklin-600', 'LibreFranklin-700Italic'],
  }.entries)
    winXpRegisteredFamily(family): [
      for (final name in names)
        winXpFontPackage == null
            ? 'assets/fonts/$name.ttf'
            : 'packages/$winXpFontPackage/assets/fonts/$name.ttf',
    ],
});

String _file(int size, int weight) =>
    'assets/fonts/WinXpSans${size == winXpFontSize ? '' : size}-$weight.ttf';
