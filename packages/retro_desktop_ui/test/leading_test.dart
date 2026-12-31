// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => RetroDesktopApp(home: home),
    field: (hint, lines) =>
        RetroDesktopTextField(hintText: hint, lines: lines, maxLines: lines),
  );
}
