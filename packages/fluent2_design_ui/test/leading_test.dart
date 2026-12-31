// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => Fluent2App(home: home),
    field: (hint, lines) =>
        lines == 1 ? Fluent2TextField(hintText: hint) : null,
  );
}
