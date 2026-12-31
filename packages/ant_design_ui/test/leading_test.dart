// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => AntApp(home: home),
    field: (hint, lines) =>
        AntInput(hintText: hint, minLines: lines, maxLines: lines),
  );
}
