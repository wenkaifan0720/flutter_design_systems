// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ui_core/ui_core.dart';

import 'first_screen.dart';

void main() => runApp(const NotesApp());

/// The app: Flutter's WidgetsApp under the design's theme, no Material.
class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return NotesTheme(
      data: const NotesThemeData(),
      child: WidgetsApp(
        color: const Color(0xFF2563EB),
        textStyle: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
        // The words ui_core says itself (Close, Today, "Slide 2 of 5") in 30
        // languages, and each language's reading direction.
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        // Every page the app pushes by name plays the design's transition.
        pageRouteBuilder: <T>(settings, builder) => RawPageRoute<T>(
          settings: settings,
          transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
          builder: builder,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
