import 'package:flutter/services.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// [words] as Hologram sets them, in a [Text], rich text or a field.
Finder say(String words) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    Text(:final data?) => data == words || data == words.toUpperCase(),
    Text(:final textSpan?) => textSpan.toPlainText() == words,
    EditableText(:final controller) => controller.text == words,
    _ => false,
  },
  description: 'text "$words"',
);

/// The Hologram button whose words are [label].
Finder key(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is HologramButton &&
      widget.child is Text &&
      (widget.child as Text).data == label,
  description: 'button "$label"',
);

/// Loads Hologram's face, Sora, as an app gets it from the package.
Future<void> loadHologramFonts() =>
    (FontLoader('packages/hologram_ui/Sora')..addFont(
          rootBundle.load('packages/hologram_ui/assets/fonts/Sora.ttf'),
        ))
        .load();
