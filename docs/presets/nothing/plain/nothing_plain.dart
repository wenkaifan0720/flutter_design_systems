// Plain, a preset of Nothing OS.
// Add the package first: flutter pub add nothing_ui
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(
      titles: NothingTitles.plain,
      figures: NothingFigures.plain,
    ),
    darkTheme: NothingThemeData.dark(
      titles: NothingTitles.plain,
      figures: NothingFigures.plain,
    ),
    home: const Center(child: Text('Hello')),
  ),
);
