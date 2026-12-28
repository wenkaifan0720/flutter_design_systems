// Square, a preset of Nothing OS.
// Add the package first: flutter pub add nothing_ui
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(corners: const NothingCorners.all(4)),
    darkTheme: NothingThemeData.dark(corners: const NothingCorners.all(4)),
    home: const Center(child: Text('Hello')),
  ),
);
