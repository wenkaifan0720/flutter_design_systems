// Care mode, a preset of WeUI.
// Add the package first: flutter pub add we_design_ui
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: WeThemeData.light(care: true),
    darkTheme: WeThemeData.dark(care: true),
    home: const Center(child: Text('Hello')),
  ),
);
