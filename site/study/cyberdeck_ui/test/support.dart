import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// [words] as Cyberdeck sets them: a label in capitals (a screen reader
/// still hears them as written), other text as it is.
Finder say(String words) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    Text(:final data?) => data == words || data == words.toUpperCase(),
    Text(:final textSpan?) => textSpan.toPlainText() == words,
    EditableText(:final controller) => controller.text == words,
    _ => false,
  },
  description: 'text "$words"',
);

/// The Cyberdeck button whose words are [label].
Finder key(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is CyberdeckButton &&
      widget.child is Text &&
      (widget.child as Text).data == label,
  description: 'button "$label"',
);
