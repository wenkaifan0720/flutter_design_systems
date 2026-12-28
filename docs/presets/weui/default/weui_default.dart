// WeUI as it ships.
// Add the package first: flutter pub add we_design_ui
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
