// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => ExpressiveApp(home: home),
    field: (hint, lines) => lines == 1
        ? ExpressiveTextField(hintText: hint)
        : ExpressiveTextArea(hintText: hint, minLines: lines, maxLines: lines),
  );
}
