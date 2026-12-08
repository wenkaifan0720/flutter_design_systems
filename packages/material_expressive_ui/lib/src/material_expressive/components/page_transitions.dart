/// Material Expressive's push and pop as a map an app puts in its own
/// `ThemeData`: [expressivePageTransitions]. In the main library, beside the
/// theme an app installs, so the one import an app takes reaches it;
/// [ExpressivePage] and its builder stay in the host layer.
library;

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart' show PageTransitionsBuilder;
import 'package:ui_core/ui_core.dart' show SwipeBackPageTransitionsBuilder;

import '../internal/flutter/cupertino_page_transition.dart'
    show CupertinoSlidePageTransitionsBuilder;
import '../internal/flutter/predictive_back.dart'
    show SharedElementPredictiveBackBuilder;
import 'page.dart' show ExpressivePage, ExpressivePageTransitionsBuilder;

/// Material Expressive's push and pop for every platform, as a map of
/// widgets-level [PageTransitionsBuilder]s that fits the `PageTransitionsTheme`
/// of both Materials, Flutter's and material_ui's: what an [ExpressivePage]
/// plays, for an app's own page routes.
///
/// - macOS, Windows, Linux and Fuchsia (and the web on any of them):
///   [ExpressivePageTransitionsBuilder], the fade-forwards an
///   [ExpressivePage] pushes with;
/// - Android: the same fade-forwards, with Android's predictive back (its
///   shared element transition, as Material's predictive back builder draws
///   it) while the system's back gesture lasts;
/// - iOS: the Cupertino slide, with ui_core's edge swipe back round it.
///
/// An app on `MaterialApp`, Flutter's or material_ui's, pushes a
/// `MaterialPageRoute`, which reads only the app's own `ThemeData` (on a
/// Mac it would play the Cupertino slide across the window), so the app names
/// the map there:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: const PageTransitionsTheme(
///       builders: expressivePageTransitions,
///     ),
///   ),
///   builder: (context, child) => ExpressiveTheme(
///     data: ExpressiveThemeData.baseline(),
///     child: child!,
///   ),
/// )
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> expressivePageTransitions =
    <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: SharedElementPredictiveBackBuilder(
        ExpressivePageTransitionsBuilder(),
      ),
      TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
        CupertinoSlidePageTransitionsBuilder(),
      ),
      TargetPlatform.macOS: ExpressivePageTransitionsBuilder(),
      TargetPlatform.windows: ExpressivePageTransitionsBuilder(),
      TargetPlatform.linux: ExpressivePageTransitionsBuilder(),
      TargetPlatform.fuchsia: ExpressivePageTransitionsBuilder(),
    };
