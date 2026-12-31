// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => StreamlineApp(home: home),
    field: (hint, lines) =>
        StreamlineTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
