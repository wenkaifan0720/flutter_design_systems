// A toast is as wide as its words and its action need.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => ApplianceApp(home: home),
    show: (context, message, action) => showApplianceToast(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showApplianceToast,
  );
}
