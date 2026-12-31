// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => KeycapApp(home: home),
    field: (hint, lines) =>
        KeycapTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
