// A toast is as wide as its words and its action need.
import 'package:ui_core_test/toast.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  testToast(
    app: (home) => WeApp(home: home),
    show: (context, message, action) => showWeToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showWeToast(context, Text(message)),
  );
}
