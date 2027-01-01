/// Texts with places for values, and the forms of a counted one.
library;

final _placeholder = RegExp(r'\{(\w+)\}');
final _letter = RegExp(r'\p{L}', unicode: true);
// A letter written from right to left, or the mark that makes signs run that way,
// as in Arabic's date pattern.
final _rtlLetter = RegExp(
  '[\u{200F}\u{590}-\u{8FF}\u{FB1D}-\u{FDFF}\u{FE70}-\u{FEFC}]',
);

/// [template] with each `{name}` replaced by what [valueOf] has for it; a place
/// without a value stays. A value that runs the other way keeps its place in the
/// sentence.
String fillTemplate(String template, String? Function(String name) valueOf) =>
    template.replaceAllMapped(_placeholder, (m) {
      final value = valueOf(m[1]!);
      return value == null ? m[0]! : _apart(value, template);
    });

// [value] for a place in [template]. If the one is written from right to left
// and the other from left to right, marks around the value (Unicode's first
// strong isolate) keep the punctuation next to it where it belongs.
String _apart(String value, String template) {
  final text = template.replaceAll(_placeholder, '');
  if (!text.contains(_letter) || !value.contains(_letter)) return value;
  return text.contains(_rtlLetter) == value.contains(_rtlLetter)
      ? value
      : '\u{2068}$value\u{2069}';
}

/// The plural category of the whole number [n] under [rule] (CLDR's rules, for
/// counts).
String pluralCategory(String rule, int n) {
  final i = n.abs();
  final i10 = i % 10;
  final i100 = i % 100;
  final fewSlavic = i10 >= 2 && i10 <= 4 && (i100 < 12 || i100 > 14);
  return switch (rule) {
    'one' => i == 1 ? 'one' : 'other',
    'zeroOne' => i <= 1 ? 'one' : 'other',
    'eastSlavic' =>
      i10 == 1 && i100 != 11
          ? 'one'
          : fewSlavic
          ? 'few'
          : 'many',
    'polish' =>
      i == 1
          ? 'one'
          : fewSlavic
          ? 'few'
          : 'many',
    'czech' =>
      i == 1
          ? 'one'
          : i >= 2 && i <= 4
          ? 'few'
          : 'other',
    'arabic' =>
      i == 0
          ? 'zero'
          : i == 1
          ? 'one'
          : i == 2
          ? 'two'
          : i100 >= 3 && i100 <= 10
          ? 'few'
          : i100 >= 11
          ? 'many'
          : 'other',
    'hebrew' =>
      i == 1
          ? 'one'
          : i == 2
          ? 'two'
          : 'other',
    'romanian' =>
      i == 1
          ? 'one'
          : i == 0 || (i100 >= 1 && i100 <= 19)
          ? 'few'
          : 'other',
    'filipino' => i10 != 4 && i10 != 6 && i10 != 9 ? 'one' : 'other',
    _ => 'other',
  };
}
