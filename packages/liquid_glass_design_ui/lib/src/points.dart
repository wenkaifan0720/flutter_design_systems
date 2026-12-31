import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// How many pixels of the screen a point has.
///
/// A web page that shows an app in several places, or in none yet, has no view of its own. All of them are on the same screen.
double pixelsToAPoint([ui.PlatformDispatcher? of]) {
  final screens = of ?? WidgetsBinding.instance.platformDispatcher;
  return (screens.implicitView ?? screens.views.firstOrNull)
          ?.devicePixelRatio ??
      1;
}
