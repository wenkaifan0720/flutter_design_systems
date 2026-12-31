// A toast is as wide as its words and its action need.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => MinimalApp(home: home),
    show: (context, message, action) => showMinimalSnackBar(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showMinimalSnackBar,
  );
}
