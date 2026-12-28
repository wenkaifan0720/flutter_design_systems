// Hairline, a preset of Neumorphism.
// Add the package first: flutter pub add neumorphism_ui
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData themeFor(Brightness brightness) =>
    hairlineStyle(neumorphismColors(brightness));

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The look's own colours, Porcelain's.
NeumorphicColors neumorphismColors(Brightness brightness) =>
    NeumorphicThemeData.porcelain(brightness).colors;

/// Hairline: a tenth of the relief. Below a fifth the look draws a fine line round every part in place of the shadows.
/// Its colours are the look's own.
NeumorphicThemeData hairlineStyle(NeumorphicColors colors) =>
    NeumorphicThemeData(
      colors: colors,
      relief: NeumorphicReliefStyle.standard.copyWith(intensity: .1),
    );
