import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package with the typefaces; null when the app has them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? macOs9FontPackage = 'mac_os_9_ui';

/// The typeface of titles, menus, buttons and labels.
const String macOs9FontFamily = 'MacOs9 Sans';

/// The typeface of lists and notes.
const String macOs9SmallFontFamily = 'MacOs9 Sans Small';

/// The letters of one width, for code.
const String macOs9MonoFontFamily = 'MacOs9 Mono';

/// The sizes that the letters of each of the package's typefaces are drawn for, in
/// whole pixels, with the height of their lines. The first size is for a mouse.
/// The larger ones are typefaces of their own, such as `MacOs9 Sans 14`.
const Map<String, Map<int, int>> macOs9LetterSizes = {
  macOs9FontFamily: {12: 16, 14: 18, 18: 23, 34: 40},
  macOs9SmallFontFamily: {10: 13, 12: 16, 13: 18},
  macOs9MonoFontFamily: {10: 13, 12: 16},
};

/// The name of the typeface with the letters of [family] that are drawn for
/// [size], one of its [macOs9LetterSizes].
String macOs9FamilyOf(String family, int size) =>
    size == macOs9LetterSizes[family]!.keys.first ? family : '$family $size';

/// The size that the letters of [family] are drawn for; null when it isn't one
/// of the package's.
int? macOs9LetterSizeOf(String? family) => _letters[family]?.$2;

/// Which of the [macOs9LetterSizes] the typeface [family] is: the name of the
/// first size, and its own size. Null when it isn't one of the package's.
(String, int)? macOs9LettersOf(String? family) => _letters[family];

final Map<String?, (String, int)> _letters = {
  for (final MapEntry(key: family, value: sizes) in macOs9LetterSizes.entries)
    for (final size in sizes.keys) ...{
      macOs9FamilyOf(family, size): (family, size),
      macOs9RegisteredFamily(macOs9FamilyOf(family, size)): (family, size),
    },
};

/// [family] as Flutter registers it: `packages/mac_os_9_ui/MacOs9 Sans` from the
/// package. A test that loads the font itself uses this name.
String macOs9RegisteredFamily(
  String family, {
  String? package = macOs9FontPackage,
}) => package == null ? family : 'packages/$package/$family';

/// Whether [family] is one of the package's typefaces.
bool isMacOs9Font(String? family) => macOs9LetterSizeOf(family) != null;

/// Whether the package's typefaces have every letter of [text]: those of the
/// languages in Latin letters, and the signs of the keys. The others come from the platform's typefaces.
bool macOs9HasLetters(String text) => text.codeUnits.every(
  (unit) =>
      unit == 10 ||
      (unit >= 32 && unit < 127) ||
      (unit >= 0xa0 && unit < 0x180 && !_notInLatin.contains(unit)) ||
      _more.contains(unit),
);

final Set<int> _notInLatin = '¤¦¨ª¬¯²³´¸¹º¼½¾ĦħĲĳĵĸĿŀŉŊŋŦŧſ'.codeUnits.toSet();

final Set<int> _more =
    'ȘșȚț–—‘’‚“”„•…‹›€™←→↑↓≤≥≠≈⌘⇧⌥⌃⌫⌦↵⎋⇥\u{2009}\u{202f}\u{2011}'.codeUnits
        .toSet();

/// Loads the package's typefaces in a widget test, which otherwise draws its test
/// font.
///
/// ```dart
/// setUpAll(macOs9LoadFonts);
/// ```
///
/// An app doesn't need it: Flutter loads a package's fonts by itself.
Future<void> macOs9LoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: sizes) in macOs9LetterSizes.entries)
    for (final (size, name) in sizes.keys.map(
      (size) => (size, macOs9FamilyOf(family, size)),
    ))
      macOs9RegisteredFamily(name): [
        for (final weight in [
          '400',
          if (family == macOs9SmallFontFamily) ...[
            '700',
            '400-italic',
            '700-italic',
          ],
          if (family == macOs9FontFamily && size < 18) '400-italic',
        ])
          _file('${name.replaceAll(' ', '')}-$weight'),
      ],
});

String _file(String name) => macOs9FontPackage == null
    ? 'assets/fonts/$name.ttf'
    : 'packages/$macOs9FontPackage/assets/fonts/$name.ttf';
