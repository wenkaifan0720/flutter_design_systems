// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:material_ui/material_ui.dart';

import 'comic_page_transitions.dart';

Widget comicApp({required Widget home}) => MaterialApp(
  theme: ThemeData(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: comicPageTransitions,
    ),
  ),
  home: home,
);
