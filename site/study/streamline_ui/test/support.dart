import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// [words] as Streamline sets them: a key's legend and a section's heading
/// engraved in capitals (a screen reader still hears them as written),
/// other text as it is.
Finder say(String words) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    Text(:final data?) => data == words || data == words.toUpperCase(),
    Text(:final textSpan?) => textSpan.toPlainText() == words,
    EditableText(:final controller) => controller.text == words,
    _ => false,
  },
  description: 'text "$words"',
);

/// The [type] widgets that hold [words], as Streamline sets them.
Finder withWords(Type type, String words) =>
    find.ancestor(of: say(words), matching: find.byType(type));
