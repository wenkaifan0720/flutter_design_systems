import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

// Names that stay as they are.
final _names = RegExp(
  r'\b(Stint|Quill|Tally|Pin|ST-\d+|ID|English|Español|Control|Command|'
  r'Ctrl|Cmd|Alt|Esc|PDF|HEIC|KB|MB|Pasarela, 200 m|'
  r'Ranunculus ficaria|Ficaria verna|Epilobium angustifolium|'
  r'Chamaenerion angustifolium|Polygonum amphibium|Persicaria amphibia)\b'
  r'|\.(png|jpe?g|heic|pdf)\b|_v\d',
  caseSensitive: false,
);

// Spanish is told from English by words only English has.
final _inSpanish = RegExp(
  r'.*\b(the|and|of|to|is|with|for|your|you|task|tasks|open|close|'
  r'more|send|message|page|week|play|pause|unread|working|back|'
  r'select|attach|search|sort|tab|next|previous|remove)\b.*',
  caseSensitive: false,
);
final _latin = RegExp('.*[A-Za-z]{2,}.*');

/// What the page now says in English, seen or heard, while the app speaks
/// [language].
Iterable<String> saidInEnglish(WidgetTester tester, StintLanguage language) {
  if (language == StintLanguage.en) return const [];
  final english = language == StintLanguage.es ? _inSpanish : _latin;
  return [
    for (final line in english.allMatches(words(tester).replaceAll(_names, '')))
      'in English: ${line[0]}',
  ];
}
