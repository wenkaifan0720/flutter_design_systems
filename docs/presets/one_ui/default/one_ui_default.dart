// One UI as it ships.
// Add the package first: flutter pub add one_design_ui
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(),
    darkTheme: OneThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
