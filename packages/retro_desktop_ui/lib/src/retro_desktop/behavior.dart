import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Retro Desktop's motion: each kind of change a token ([RawMotion]: a duration on a curve, a spring, or none). None
/// by default: the look changes state at once, as its desktops did. An app gives its own timing without replacing any
/// part; the reader's Reduce Motion, or an app's [RawMotionScope] that reduces motion or turns it off, makes every
/// change instant again.
///
/// ```dart
/// RetroDesktopMotion(state: RawMotion.timed(duration: Duration(milliseconds: 100), curve: Curves.easeOut))
/// ```
@immutable
class RetroDesktopMotion with Diagnosticable {
  /// Sets each kind of change's token.
  const RetroDesktopMotion({
    this.press = RawMotion.none,
    this.state = RawMotion.none,
    this.move = RawMotion.none,
    this.raise = RawMotion.none,
    this.travel = RawMotion.none,
    this.leave = RawMotion.none,
  });

  /// Pointer and keyboard press feedback.
  final RawMotion press;

  /// Selection, check and toggle changes.
  final RawMotion state;

  /// Movement within a page.
  final RawMotion move;

  /// A raised surface entering.
  final RawMotion raise;

  /// A page or sheet entering.
  final RawMotion travel;

  /// A surface leaving.
  final RawMotion leave;

  /// No motion anywhere: the look's own.
  static const still = RetroDesktopMotion();

  /// The times and curves in force at [context]: the theme's tokens ([timings]), or none where motion is reduced or
  /// off (`rawReduceMotionOf`: the platform's Remove animations, prefers-reduced-motion or Reduce Motion, or an app's
  /// [RawMotionScope]).
  static RetroDesktopTimings of(BuildContext context) {
    if (rawReduceMotionOf(context)) return RetroDesktopTimings.still;
    // Read token by token, so a copy of this file that owns these classes still reads the theme's.
    final m = RetroDesktopTheme.of(context).motion;
    return RetroDesktopMotion(
      press: m.press,
      state: m.state,
      move: m.move,
      raise: m.raise,
      travel: m.travel,
      leave: m.leave,
    ).timings;
  }

  /// Cuts an explicitly supplied duration when motion is reduced or off.
  static Duration durationOf(BuildContext context, Duration duration) =>
      rawReduceMotionOf(context) ? Duration.zero : duration;

  /// These tokens as the times and curves a part animates by ([RawMotion.durationOf], [RawMotion.curveOf]); a
  /// spring's are its settling time and its own path.
  RetroDesktopTimings get timings => RetroDesktopTimings(
    press: RawMotion.durationOf(press),
    state: RawMotion.durationOf(state, effects: true),
    move: RawMotion.durationOf(move),
    raise: RawMotion.durationOf(raise),
    travel: RawMotion.durationOf(travel),
    leave: RawMotion.durationOf(leave),
    pressCurve: RawMotion.curveOf(press),
    stateCurve: RawMotion.curveOf(state, effects: true),
    moveCurve: RawMotion.curveOf(move),
    raiseCurve: RawMotion.curveOf(raise),
    travelCurve: RawMotion.curveOf(travel),
    leaveCurve: RawMotion.curveOf(leave),
  );

  /// Replaces the tokens given.
  RetroDesktopMotion copyWith({
    RawMotion? press,
    RawMotion? state,
    RawMotion? move,
    RawMotion? raise,
    RawMotion? travel,
    RawMotion? leave,
  }) => RetroDesktopMotion(
    press: press ?? this.press,
    state: state ?? this.state,
    move: move ?? this.move,
    raise: raise ?? this.raise,
    travel: travel ?? this.travel,
    leave: leave ?? this.leave,
  );

  /// Between [a] and [b], token by token ([RawMotion.lerp]).
  static RetroDesktopMotion lerp(
    RetroDesktopMotion a,
    RetroDesktopMotion b,
    double t,
  ) => RetroDesktopMotion(
    press: RawMotion.lerp(a.press, b.press, t)!,
    state: RawMotion.lerp(a.state, b.state, t)!,
    move: RawMotion.lerp(a.move, b.move, t)!,
    raise: RawMotion.lerp(a.raise, b.raise, t)!,
    travel: RawMotion.lerp(a.travel, b.travel, t)!,
    leave: RawMotion.lerp(a.leave, b.leave, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopMotion &&
      press == other.press &&
      state == other.state &&
      move == other.move &&
      raise == other.raise &&
      travel == other.travel &&
      leave == other.leave;

  @override
  int get hashCode => Object.hash(press, state, move, raise, travel, leave);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, token) in [
      ('press', press),
      ('state', state),
      ('move', move),
      ('raise', raise),
      ('travel', travel),
      ('leave', leave),
    ]) {
      properties.add(
        DiagnosticsProperty<RawMotion>(
          name,
          token,
          defaultValue: RawMotion.none,
        ),
      );
    }
  }
}

/// The times and curves Retro Desktop's parts animate by: [RetroDesktopMotion]'s tokens where they stand
/// ([RetroDesktopMotion.of]). Zero times, so every change lands at once, unless an app gave the look motion.
@immutable
class RetroDesktopTimings {
  /// Each kind of change's time and curve.
  const RetroDesktopTimings({
    this.press = Duration.zero,
    this.state = Duration.zero,
    this.move = Duration.zero,
    this.raise = Duration.zero,
    this.travel = Duration.zero,
    this.leave = Duration.zero,
    this.pressCurve = Curves.linear,
    this.stateCurve = Curves.linear,
    this.moveCurve = Curves.linear,
    this.raiseCurve = Curves.linear,
    this.travelCurve = Curves.linear,
    this.leaveCurve = Curves.linear,
  });

  /// No motion: every change at once.
  static const still = RetroDesktopTimings();

  /// Pointer and keyboard press feedback.
  final Duration press;

  /// Selection, check and toggle changes.
  final Duration state;

  /// Movement within a page.
  final Duration move;

  /// A raised surface entering.
  final Duration raise;

  /// A page or sheet entering.
  final Duration travel;

  /// A surface leaving.
  final Duration leave;

  /// The curve of [press].
  final Curve pressCurve;

  /// The curve of [state].
  final Curve stateCurve;

  /// The curve of [move].
  final Curve moveCurve;

  /// The curve of [raise].
  final Curve raiseCurve;

  /// The curve of [travel].
  final Curve travelCurve;

  /// The curve of [leave].
  final Curve leaveCurve;
}

/// A page pushed the look's way: it stands in its place at once, as the period's screens changed, and goes the same
/// way when popped; nothing travels across the screen. Under any app (a `WidgetsApp`'s `pageRouteBuilder`, or pushed
/// by hand); a `MaterialPageRoute` on material_ui's `MaterialApp` changes the same way under [RetroDesktopHost], and on
/// Flutter's own `MaterialApp` with [retroDesktopPageTransitions] in its theme (the README's "Pages change in place").
///
/// ```dart
/// RetroDesktopPageRoute<void>(builder: (context) => const Text('Project notes'))
/// ```
class RetroDesktopPageRoute<T> extends PageRoute<T> {
  /// Creates a [RetroDesktopPageRoute] that builds its page with [builder].
  RetroDesktopPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  // The look's motion where the navigator stands (its theme above the app's pages), read as the route needs it.
  RetroDesktopTimings get _motion {
    final context = navigator?.context;
    return context == null
        ? RetroDesktopTimings.still
        : RetroDesktopMotion.of(context);
  }

  @override
  Duration get transitionDuration => _motion.travel;

  @override
  Duration get reverseTransitionDuration => _motion.leave;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  CurvedAnimation? _fade;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final motion = RetroDesktopMotion.of(context);
    final page = motion.travel == Duration.zero && motion.leave == Duration.zero
        ? child
        : FadeTransition(
            opacity: _fade ??= CurvedAnimation(
              parent: animation,
              curve: motion.travelCurve,
              reverseCurve: motion.leaveCurve,
            ),
            child: child,
          );
    // On iOS the swipe back from the screen's edge pops it, as it does every page there (ui_core's swipe back).
    return defaultTargetPlatform == TargetPlatform.iOS
        ? const SwipeBackPageTransitionsBuilder(
            _AsBuilt(),
          ).buildTransitions(this, context, animation, secondaryAnimation, page)
        : page;
  }

  @override
  void dispose() {
    _fade?.dispose();
    super.dispose();
  }
}

// The page as [RetroDesktopPageRoute] built it, for ui_core's swipe back to stand round.
class _AsBuilt extends PageTransitionsBuilder {
  const _AsBuilt();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// The keyboard focus outline: [width] of [color], [gap] outside the focused part's own outline and concentric with it.
/// An app sets its own on the theme (`RetroDesktopThemeData(focus: ...)`); any width, gap and colour draw as given.
///
/// ```dart
/// const RetroDesktopFocusRing(color: Color(0xFF000000), width: 3, gap: 2)
/// ```
@immutable
class RetroDesktopFocusRing {
  /// Draws [width] logical pixels of [color], [gap] outside the part, or
  /// [gap] inside it when [inside]; [dotted] draws it one pixel on, one off.
  const RetroDesktopFocusRing({
    this.color,
    this.width = 2,
    this.gap = 2,
    this.inside = false,
    this.dotted = false,
  });

  /// Platinum's: two pixels of the highlight, a pixel outside the part.
  static const RetroDesktopFocusRing platinum = RetroDesktopFocusRing(gap: 1);

  /// Chisel's: a dotted rectangle of the text's colour, three pixels inside the surface.
  static const RetroDesktopFocusRing chisel = RetroDesktopFocusRing(
    width: 1,
    gap: 3,
    inside: true,
    dotted: true,
  );

  /// Outline colour; when null, the theme's: the highlight outside a part, the text's colour inside one. The theme's
  /// `focus` always gives one.
  final Color? color;

  /// Outline thickness.
  final double width;

  /// Space between the part's outline and the ring; the ring's radius is the
  /// part's plus this (outside) or minus it (inside).
  final double gap;

  /// Whether the ring stands inside the part's surface, as the Chisel appearance's
  /// dotted focus rectangle does, rather than outside it.
  final bool inside;

  /// Whether the ring is drawn dotted, one pixel on and one off.
  final bool dotted;

  /// Replaces one of the outline tokens.
  RetroDesktopFocusRing copyWith({
    Color? color,
    double? width,
    double? gap,
    bool? inside,
    bool? dotted,
  }) => RetroDesktopFocusRing(
    color: color ?? this.color,
    width: width ?? this.width,
    gap: gap ?? this.gap,
    inside: inside ?? this.inside,
    dotted: dotted ?? this.dotted,
  );

  /// Blends outlines when a theme changes.
  static RetroDesktopFocusRing lerp(
    RetroDesktopFocusRing a,
    RetroDesktopFocusRing b,
    double t,
  ) => RetroDesktopFocusRing(
    color: Color.lerp(a.color, b.color, t),
    width: math.max(0, lerpDouble(a.width, b.width, t)!),
    gap: math.max(0, lerpDouble(a.gap, b.gap, t)!),
    inside: t < .5 ? a.inside : b.inside,
    dotted: t < .5 ? a.dotted : b.dotted,
  );
  @override
  bool operator ==(Object other) =>
      other is RetroDesktopFocusRing &&
      color == other.color &&
      width == other.width &&
      gap == other.gap &&
      inside == other.inside &&
      dotted == other.dotted;
  @override
  int get hashCode => Object.hash(color, width, gap, inside, dotted);
}
