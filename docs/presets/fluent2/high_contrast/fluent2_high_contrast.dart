// High contrast, a preset of Fluent based on Fluent’s high-contrast theme (MIT).
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) =>
    highContrastTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// High contrast, the same in both brightnesses.
Fluent2ThemeData highContrastTheme([Brightness? _]) =>
    Fluent2ThemeData.lapis(Brightness.dark).highContrast;
