// A toast is as wide as its words and its action need.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => HyperApp(home: home),
    show: (context, message, action) => showHyperToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showHyperToast(context, Text(message)),
  );
}
