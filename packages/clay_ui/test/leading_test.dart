// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => ClayApp(home: home),
    field: (hint, lines) =>
        ClayTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
