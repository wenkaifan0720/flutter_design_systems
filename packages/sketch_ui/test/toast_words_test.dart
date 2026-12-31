// A toast is as wide as its words and its action need.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => SketchApp(home: home),
    show: (context, message, action) =>
        showSketchToast(context, message, actionLabel: action, onAction: () {}),
    showWithoutAction: showSketchToast,
  );
}
