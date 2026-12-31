// A toast is as wide as its words and its action need.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => OneApp(home: home),
    show: (context, message, action) => showOneToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showOneToast(context, Text(message)),
  );
}
