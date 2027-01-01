# Motion and haptics

A motion token is a `RawMotion`: a spring (`RawMotion.spring`, a damping ratio and a stiffness, run through
`rawSpring` and `springTo`), a duration on a curve (`RawMotion.timed`, as Flutter's `AnimationStyle` holds one;
`RawMotion.fromAnimationStyle` takes Flutter's own), or `RawMotion.none`. A design system keeps its tokens on its theme, a
part takes its own through `RawStyle.motion`, and `RawMotion.drive` runs one on a controller. A part that animates by
time (an `AnimatedContainer`, an `AnimatedOpacity`) takes `RawMotion.durationOf(token, mode: mode)` and
`RawMotion.curveOf(token, mode: mode)`: a timed token's own, or a spring's settling time and its own path, so it moves
as `drive` would. `RawCarousel.motion` (a turn) and `RawAdaptiveShell.branches`' `transitionMotion` (a change of
destination) take one too. The other durations are timings, not motion (a tooltip's open delay, a carousel's autoplay
interval, a field's debounce).

How much moves is a `RawMotionMode`: `full`, `reduced` or `off`. An app asks for one below a `RawMotionScope`
(`off` for a test's screenshots, a kiosk or its own setting); the reader's Reduce Motion still holds, and
`RawMotionScope.of(context)` gives the stricter of the two. Under `reduced`, `RawMotionPolicy` critically damps every spatial spring (one that moves, resizes or reshapes something), at its own stiffness or at what it
takes to settle no later than it does with its bounce, so nothing overshoots and nothing is slower; a timed token keeps its time on a curve that does not overshoot; and every effects motion
(opacity, colour) becomes a short fade, critically damped at a stiffness of at least 8600
(`RawMotionPolicy.reducedEffectsStiffness`), settled within 100 ms. Neither is cut to an instant change, which reads
as a flash. Under `off`, every part lands at its end at once.

How much moves (by the reader's setting or an app's scope) is one read, `RawMotionScope.of(context)`, and every part
of ui_core goes by it. The platforms ask differently:

| Platform | The setting | What Flutter sets |
| --- | --- | --- |
| Android | Remove animations | `MediaQuery.disableAnimationsOf` |
| Web | `prefers-reduced-motion` | both |
| iOS | Reduce Motion | only dart:ui's `AccessibilityFeatures.reduceMotion`, which MediaQuery does not carry |
| Linux | Animations off in GNOME's settings | `MediaQuery.disableAnimationsOf` |
| Windows | Animation effects off | nothing: ui_core reads it, again each time the user comes back to the app |

So `MediaQuery.disableAnimationsOf(context)` alone misses an iPhone with Reduce Motion on and a Windows computer with
Animation effects off, and Flutter's own widgets, which ask it, still move there; read
`RawMotionScope.of(context)` instead. A widget that read it hears it when either setting changes, in
`didChangeDependencies` and in `build`: a spinner on the screen stops there.

## Page transitions

An app on a `WidgetsApp` host, as "Start a new app" builds it, pushes `RawPage` (`RawPageRoute` for
`Navigator.push`) with the design system's builder, as the end of this section shows. An app hosted in a `MaterialApp` pushes
Flutter's `MaterialPageRoute`, which plays the push its Material theme names and never reads a theme a design system builds for
itself: on a Mac it plays the Cupertino slide. So a design system exposes its push as a map of widgets-level
`PageTransitionsBuilder`s, which a `RawPage` takes one of and a Material theme's `PageTransitionsTheme` takes whole:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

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
```

On iOS a page pops with a swipe from the screen's leading edge, and the swipe lives in Cupertino's page transition,
which a design system's own push replaces. `SwipeBackPageTransitionsBuilder` keeps it round any builder: while a finger
drives the swipe, the page follows it and the page under it shows, as on every iOS screen; otherwise the design system's push
and pop play. `rawSwipeBack(map)` wraps a map's iOS entry the same way, for a map built at run time.

In an app hosted in a `MaterialApp`, the map goes in the app's `ThemeData`:

```dart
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
```

`example/test/page_transitions_test.dart` holds it: under that theme, Flutter's `MaterialPageRoute` plays the design system's
push on every platform, and without it a Mac's plays the Cupertino slide; on iOS, a swipe from the left edge past half
way pops the page, and one let go short of it settles back. A design system's example copies the test with its own map.

An app that builds its own routes, or a router's page list, takes `RawPage` (`RawPageRoute` for `Navigator.push`), as a
Material app takes `MaterialPage`: given the design system's bare builder, it adds iOS's swipe back once, on iOS only, and fades
under Reduce Motion. `RawBottomSheetPage` puts a `RawBottomSheetRoute` in the same page list. A screen's bar reads
where the screen stands from `RawRoutePresentation.of(context)`, a root, a pushed page or a sheet, and the words its back
or close control says from `dismissLabel(context)`, in the app's language.

## Haptics

The moments a behaviour marks with a haptic are one table, `RawHaptics`: `selectionChanged` (a wheel's row crossing
its centre, a slider's thumb crossing a division, a rating's step while dragged), `longPress` (a long press that opened
something) and `thresholdCrossed` (a drag passing the point where letting go acts). Each is a callback that defaults
to the platform's own feedback; null plays nothing. A `RawHapticsScope` swaps the table for its subtree:
`RawHaptics.silent()` for none, or your own callbacks. Under flutter_test nothing plays; a test that checks a
haptic gives a scope a table that records.
