// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => CivicApp(home: home),
    field: (hint, lines) => CivicTextField(
      labelText: 'Message',
      hintText: hint,
      minLines: lines,
      maxLines: lines,
    ),
  );
}
