// A toast is as wide as its words and its action need.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => StreamlineApp(home: home),
    show: (context, message, action) => showStreamlineToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showStreamlineToast(context, Text(message)),
  );
}
