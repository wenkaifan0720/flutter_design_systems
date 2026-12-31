// A toast is as wide as its words and its action need.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => NothingApp(home: home),
    show: (context, message, action) => showNothingToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showNothingToast(context, Text(message)),
  );
}
