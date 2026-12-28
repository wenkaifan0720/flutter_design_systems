// Backlit as it ships.
// Add the package first: flutter pub add backlit_ui
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
