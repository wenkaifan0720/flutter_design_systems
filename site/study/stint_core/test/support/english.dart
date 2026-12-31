import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

// Names that stay as they are, an agent's also as the two letters of its face.
final _names = RegExp(
  r'\b(Stint|Quill|Tally|Pin|Qu|Ta|Pi|ST-\d+|ID|AI|English|Español|Control|Command|'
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
/// [language]: in the words drawn on it, and in the names, the tips and the
/// actions a screen reader has.
Iterable<String> saidInEnglish(WidgetTester tester, StintLanguage language) {
  if (language == StintLanguage.en) return const [];
  final english = language == StintLanguage.es ? _inSpanish : _latin;
  final said = {
    for (final node in heard(tester))
      if (node.getSemanticsData() case final data) ...[
        data.label,
        data.value,
        data.hint,
        data.tooltip,
        for (final id in data.customSemanticsActionIds ?? const <int>[])
          ?CustomSemanticsAction.getAction(id)?.label,
      ],
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(includePlaceholders: false),
  };
  return {
    for (final line in english.allMatches(
      said.join('\n').replaceAll(_names, ''),
    ))
      'in English: ${line[0]}',
  };
}
