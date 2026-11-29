import 'package:sketch_ui/sketch_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// [words] as Sketch sets them, as written.
Finder say(String words) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    Text(:final data?) => data == words,
    Text(:final textSpan?) => textSpan.toPlainText() == words,
    EditableText(:final controller) => controller.text == words,
    _ => false,
  },
  description: 'text "$words"',
);

/// The Sketch button whose words are [label].
Finder key(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is SketchButton &&
      widget.child is Text &&
      (widget.child as Text).data == label,
  description: 'button "$label"',
);
