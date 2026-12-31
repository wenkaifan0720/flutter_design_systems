// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:ui_core_test/text_leading.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  testLeading(
    app: (home) => WeApp(home: home),
    field: (hint, lines) =>
        WeTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
