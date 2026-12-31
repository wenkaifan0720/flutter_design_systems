// A toast is as wide as its words and its action need.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => LacquerApp(home: home),
    show: (context, message, action) => showLacquerToast(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showLacquerToast,
  );
}
