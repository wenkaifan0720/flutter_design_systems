// Nothing OS as it ships.
// Add the package first: flutter pub add nothing_ui
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(),
    darkTheme: NothingThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
