// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => ApplianceApp(home: home),
    field: (hint, lines) =>
        ApplianceTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
