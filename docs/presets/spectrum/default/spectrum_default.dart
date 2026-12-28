// Adobe Spectrum as it ships.
// Add the package first: flutter pub add spectrum_ui
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
