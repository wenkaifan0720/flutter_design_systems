// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The design system's push: the page fades in over the one under it.
class ComicPageTransitionsBuilder extends PageTransitionsBuilder {
  const ComicPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

const Map<TargetPlatform, PageTransitionsBuilder> comicPageTransitions = {
  TargetPlatform.android: ComicPageTransitionsBuilder(),
  // iOS's swipe back from the screen's edge, round the design system's push.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    ComicPageTransitionsBuilder(),
  ),
  TargetPlatform.macOS: ComicPageTransitionsBuilder(),
  // ...
};
