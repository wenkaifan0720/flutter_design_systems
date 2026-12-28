// HyperOS as it ships.
// Add the package first: flutter pub add hyper_design_ui
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  HyperApp(
    theme: HyperThemeData.light(),
    darkTheme: HyperThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
