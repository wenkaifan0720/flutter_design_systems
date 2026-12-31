// All toasts have one width, a short one too.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => ExpressiveApp(home: home),
    show: (context, message, action) => showExpressiveSnackBar(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showExpressiveSnackBar,
    oneWidth: (window) => true,
  );
}
