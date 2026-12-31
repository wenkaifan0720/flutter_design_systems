// All toasts have one width, a short one too.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => CarbonApp(home: home),
    show: (context, message, action) =>
        showCarbonToast(context, message, actionLabel: action, onAction: () {}),
    showWithoutAction: showCarbonToast,
    oneWidth: (window) => true,
  );
}
