// A toast is as wide as its words and its action need.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => SpectrumApp(home: home),
    show: (context, message, action) => showSpectrumToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showSpectrumToast(context, Text(message)),
  );
}
