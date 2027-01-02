// 1995, a preset of Windows 95.
// Add the package first: flutter pub add windows_95_ui
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(
  Win95App(
    theme: Win95ThemeData(year: Win95Year.y1995),
    home: const Center(child: Text('Hello')),
  ),
);
