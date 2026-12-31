// A toast is as wide as its words and its action need.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => PixelApp(home: home),
    show: (context, message, action) => showPixelToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showPixelToast(context, Text(message)),
  );
}
