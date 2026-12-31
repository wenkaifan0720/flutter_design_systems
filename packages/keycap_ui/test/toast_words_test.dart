// A toast is as wide as its words and its action need.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => KeycapApp(home: home),
    show: (context, message, action) => showKeycapToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showKeycapToast(context, Text(message)),
  );
}
