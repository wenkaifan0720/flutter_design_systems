// A toast is as wide as its words and its action need.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => StudioApp(home: home),
    show: (context, message, action) =>
        showStudioToast(context, message, actionLabel: action, onAction: () {}),
    showWithoutAction: showStudioToast,
  );
}
