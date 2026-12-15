import 'package:flutter/widgets.dart';

/// [text] in capitals, right for [locale]'s language.
///
/// [String.toUpperCase] ignores the language. This gives what it does but in
/// two cases:
///
/// * Turkish and Azerbaijani (`tr`, `az`): `i` takes its dot in capitals and
///   `ı` has none, so `bilgi` is `BİLGİ`, not `BILGI`.
/// * Greek letters, in any language: capitals drop accents and breathings and
///   keep a diaeresis, so `Κράτηση` is `ΚΡΑΤΗΣΗ`, not `ΚΡΆΤΗΣΗ`. An accent that
///   kept two vowels apart becomes a diaeresis (`άι` is `ΑΪ`), and `ή` standing
///   alone, the word "or", keeps its accent.
///
/// Capitals are for the eye: give a screen reader the words as written.
///
/// ```dart
/// Text(
///   upperCaseFor(label, Localizations.maybeLocaleOf(context)),
///   semanticsLabel: label,
/// )
/// ```
///
/// {@category Localization}
String upperCaseFor(String text, Locale? locale) {
  final turkic = switch (locale?.languageCode) {
    'tr' || 'az' => true,
    _ => false,
  };
  final runes = text.runes.toList();
  if (!turkic && !runes.any(_isGreek)) return text.toUpperCase();
  final out = StringBuffer();
  // Whether the last letter has a case, and whether it was a vowel whose
  // accent was dropped.
  var afterCased = false;
  var afterAccent = false;
  for (var i = 0; i < runes.length; i++) {
    final c = runes[i];
    final letter = _greekLetters[c];
    if (letter == null) {
      if (turkic && c == 0x69) {
        out.writeCharCode(0x130); // i: İ
      } else if (turkic && c == 0x131) {
        out.writeCharCode(0x49); // ı: I
      } else {
        out.write(String.fromCharCode(c).toUpperCase());
      }
      if (!_isMark(c)) {
        afterCased = _isCased(c);
        afterAccent = false;
      }
      continue;
    }
    var upper = letter & 0xFFFF;
    var marks = letter >> 16;
    var iotas = marks & _iota != 0 ? 1 : 0;
    // The marks set after it.
    while (i + 1 < runes.length) {
      final mark = _greekMarks[runes[i + 1]];
      if (mark == null) break;
      marks |= mark;
      if (mark & _iota != 0) iotas++;
      i++;
    }
    final vowel = marks & _vowel != 0;
    final accent = marks & _accent != 0;
    final nextAfterAccent = vowel && accent && marks & _diaeresis == 0;
    if (vowel && afterAccent && (upper == 0x399 || upper == 0x3A5)) {
      marks |= _diaeresis;
    }
    var keepAccent = false;
    if (upper == 0x397 &&
        accent &&
        iotas == 0 &&
        !afterCased &&
        !_casedFollows(runes, i + 1)) {
      keepAccent = true;
    } else if (marks & _diaeresis != 0 && (upper == 0x399 || upper == 0x3A5)) {
      upper = upper == 0x399 ? 0x3AA : 0x3AB; // Ϊ, Ϋ
      marks &= ~_diaeresis;
    }
    out.writeCharCode(keepAccent ? 0x389 : upper); // Ή
    if (marks & _diaeresis != 0) out.writeCharCode(0x308);
    for (var n = 0; n < iotas; n++) {
      out.writeCharCode(0x399);
    }
    afterCased = true;
    afterAccent = nextAfterAccent;
  }
  return out.toString();
}

const int _vowel = 1;
const int _accent = 2;
const int _diaeresis = 4;
const int _iota = 8;

bool _isGreek(int c) =>
    (c >= 0x370 && c <= 0x3FF) || (c >= 0x1F00 && c <= 0x1FFF);

bool _isMark(int c) => c >= 0x300 && c <= 0x36F;

bool _isCased(int c) {
  final s = String.fromCharCode(c);
  return s.toUpperCase() != s.toLowerCase();
}

// Whether a letter with a case comes next after [from], past marks and
// apostrophes.
bool _casedFollows(List<int> runes, int from) {
  for (var i = from; i < runes.length; i++) {
    final c = runes[i];
    if (_isMark(c) || c == 0x27 || c == 0x2019) continue;
    return _isCased(c);
  }
  return false;
}

// The marks that may follow a Greek letter, and what each is.
const Map<int, int> _greekMarks = {
  0x300: _accent, // varia
  0x301: _accent, // tonos, oxia
  0x302: _accent,
  0x303: _accent,
  0x311: _accent,
  0x342: _accent, // perispomeni
  0x308: _diaeresis, // dialytika
  0x344: _diaeresis | _accent, // dialytika tonos
  0x345: _iota, // ypogegrammeni
  0x304: 0, // macron
  0x306: 0, // vrachy
  0x313: 0, // psili
  0x314: 0, // dasia
  0x343: 0, // koronis
};

// Each Greek letter that is a vowel or carries marks, from Unicode's
// decompositions: the letter, its capital without marks, and in hex what it
// carries (1 a vowel, 2 an accent, 4 a diaeresis, 8 an iota below).
final Map<int, int> _greekLetters = {
  for (var i = 0; i < _greekData.length; i += 3)
    _greekData.codeUnitAt(i):
        _greekData.codeUnitAt(i + 1) |
        int.parse(_greekData[i + 2], radix: 16) << 16,
};

const String _greekData =
    'ΆΑ3ΈΕ3ΉΗ3ΊΙ3ΌΟ3ΎΥ3ΏΩ3ΐΙ7ΑΑ1ΕΕ1ΗΗ1ΙΙ1ΟΟ1ΥΥ1ΩΩ1ΪΙ5ΫΥ5άΑ3έΕ3ήΗ3ίΙ3ΰΥ7αΑ1εΕ1'
    'ηΗ1ιΙ1οΟ1υΥ1ωΩ1ϊΙ5ϋΥ5όΟ3ύΥ3ώΩ3ϓϒ2ϔϒ4ϵΕ1ἀΑ1ἁΑ1ἂΑ3ἃΑ3ἄΑ3ἅΑ3ἆΑ3ἇΑ3ἈΑ1ἉΑ1ἊΑ3'
    'ἋΑ3ἌΑ3ἍΑ3ἎΑ3ἏΑ3ἐΕ1ἑΕ1ἒΕ3ἓΕ3ἔΕ3ἕΕ3ἘΕ1ἙΕ1ἚΕ3ἛΕ3ἜΕ3ἝΕ3ἠΗ1ἡΗ1ἢΗ3ἣΗ3ἤΗ3ἥΗ3ἦΗ3'
    'ἧΗ3ἨΗ1ἩΗ1ἪΗ3ἫΗ3ἬΗ3ἭΗ3ἮΗ3ἯΗ3ἰΙ1ἱΙ1ἲΙ3ἳΙ3ἴΙ3ἵΙ3ἶΙ3ἷΙ3ἸΙ1ἹΙ1ἺΙ3ἻΙ3ἼΙ3ἽΙ3ἾΙ3'
    'ἿΙ3ὀΟ1ὁΟ1ὂΟ3ὃΟ3ὄΟ3ὅΟ3ὈΟ1ὉΟ1ὊΟ3ὋΟ3ὌΟ3ὍΟ3ὐΥ1ὑΥ1ὒΥ3ὓΥ3ὔΥ3ὕΥ3ὖΥ3ὗΥ3ὙΥ1ὛΥ3ὝΥ3'
    'ὟΥ3ὠΩ1ὡΩ1ὢΩ3ὣΩ3ὤΩ3ὥΩ3ὦΩ3ὧΩ3ὨΩ1ὩΩ1ὪΩ3ὫΩ3ὬΩ3ὭΩ3ὮΩ3ὯΩ3ὰΑ3άΑ3ὲΕ3έΕ3ὴΗ3ήΗ3ὶΙ3'
    'ίΙ3ὸΟ3όΟ3ὺΥ3ύΥ3ὼΩ3ώΩ3ᾀΑ9ᾁΑ9ᾂΑbᾃΑbᾄΑbᾅΑbᾆΑbᾇΑbᾈΑ9ᾉΑ9ᾊΑbᾋΑbᾌΑbᾍΑbᾎΑbᾏΑbᾐΗ9'
    'ᾑΗ9ᾒΗbᾓΗbᾔΗbᾕΗbᾖΗbᾗΗbᾘΗ9ᾙΗ9ᾚΗbᾛΗbᾜΗbᾝΗbᾞΗbᾟΗbᾠΩ9ᾡΩ9ᾢΩbᾣΩbᾤΩbᾥΩbᾦΩbᾧΩbᾨΩ9'
    'ᾩΩ9ᾪΩbᾫΩbᾬΩbᾭΩbᾮΩbᾯΩbᾰΑ1ᾱΑ1ᾲΑbᾳΑ9ᾴΑbᾶΑ3ᾷΑbᾸΑ1ᾹΑ1ᾺΑ3ΆΑ3ᾼΑ9ιΙ1ῂΗbῃΗ9ῄΗbῆΗ3'
    'ῇΗbῈΕ3ΈΕ3ῊΗ3ΉΗ3ῌΗ9ῐΙ1ῑΙ1ῒΙ7ΐΙ7ῖΙ3ῗΙ7ῘΙ1ῙΙ1ῚΙ3ΊΙ3ῠΥ1ῡΥ1ῢΥ7ΰΥ7ῤΡ0ῥΡ0ῦΥ3ῧΥ7'
    'ῨΥ1ῩΥ1ῪΥ3ΎΥ3ῬΡ0ῲΩbῳΩ9ῴΩbῶΩ3ῷΩbῸΟ3ΌΟ3ῺΩ3ΏΩ3ῼΩ9';
