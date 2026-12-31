// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => AuroraApp(home: home),
    field: (hint, lines) =>
        AuroraTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
