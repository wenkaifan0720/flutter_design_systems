// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => OneApp(home: home),
    field: (hint, lines) =>
        OneTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
