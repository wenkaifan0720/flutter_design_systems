// A toast is as wide as its words and its action need.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => BrutalApp(home: home),
    show: (context, message, action) =>
        showBrutalToast(context, message, actionLabel: action, onAction: () {}),
    showWithoutAction: showBrutalToast,
  );
}
