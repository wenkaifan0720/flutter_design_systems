// A toast is as wide as its words and its action need.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => AuroraApp(home: home),
    show: (context, message, action) => showAuroraToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showAuroraToast(context, Text(message)),
  );
}
