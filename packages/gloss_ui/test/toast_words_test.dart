// A toast is as wide as its words and its action need.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => GlossApp(home: home),
    show: (context, message, action) => showGlossToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showGlossToast(context, Text(message)),
  );
}
