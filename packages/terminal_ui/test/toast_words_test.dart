// A toast is as wide as its words and its action need.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => TermApp(home: home),
    show: (context, message, action) => showTermToast(
      context,
      message: message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showTermToast(context, message: message),
  );
}
