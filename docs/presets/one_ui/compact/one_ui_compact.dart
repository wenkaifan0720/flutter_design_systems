// Compact, a preset of One UI.
// Add the package first: flutter pub add one_design_ui
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(
      feel: const OneFeel(corners: 0.6, headroom: 0),
      bar: OneBarPlace.fixed,
    ),
    darkTheme: OneThemeData.dark(
      feel: const OneFeel(corners: 0.6, headroom: 0),
      bar: OneBarPlace.fixed,
    ),
    home: const Center(child: Text('Hello')),
  ),
);
