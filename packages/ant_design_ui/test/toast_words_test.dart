// A toast is as wide as its words and its action need.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => AntApp(home: home),
    show: (context, message, action) => showAntMessage(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showAntMessage(context, Text(message)),
  );
}
