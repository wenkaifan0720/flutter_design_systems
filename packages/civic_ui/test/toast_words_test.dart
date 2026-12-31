// A toast is as wide as its words and its action need.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => CivicApp(home: home),
    show: (context, message, action) => CivicToast.show(
      context,
      message,
      actionLabel: action,
      onActionPressed: () {},
    ),
    showWithoutAction: CivicToast.show,
  );
}
