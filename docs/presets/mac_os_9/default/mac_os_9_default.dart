// Mac OS 9 as it ships.
// Add the package first: flutter pub add mac_os_9_ui
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(
  MacOs9App(
    theme: MacOs9ThemeData.light(),
    darkTheme: MacOs9ThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
