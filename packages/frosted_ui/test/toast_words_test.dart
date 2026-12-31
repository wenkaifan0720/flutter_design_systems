// A toast is as wide as its words and its action need.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => FrostedApp(home: home),
    show: (context, message, action) => showFrostedSnackBar(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showFrostedSnackBar(context, Text(message)),
  );
}
