// A toast is as wide as its words and its action need.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => CyberdeckApp(home: home),
    show: (context, message, action) => showCyberdeckToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showCyberdeckToast(context, Text(message)),
  );
}
