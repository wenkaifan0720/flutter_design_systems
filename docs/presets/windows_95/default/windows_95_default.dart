// Windows 95 as it ships.
// Add the package first: flutter pub add windows_95_ui
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(
  Win95App(
    theme: Win95ThemeData.light(),
    home: const Center(child: Text('Hello')),
  ),
);
