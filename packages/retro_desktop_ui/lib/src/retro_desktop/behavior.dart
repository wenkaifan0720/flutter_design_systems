import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The animations of a theme, for [RetroDesktopThemeData.motion]. By default there are none: everything changes at
/// once.
///
/// A device that asks for less motion turns them off.
///
/// ```dart
/// RetroDesktopMotion(state: RawMotion.timed(duration: Duration(milliseconds: 100), curve: Curves.easeOut))
/// ```
@immutable
class RetroDesktopMotion with Diagnosticable {
  /// The given animations; the others are off.
  const RetroDesktopMotion({
    this.press = RawMotion.none,
    this.state = RawMotion.none,
    this.move = RawMotion.none,
    this.raise = RawMotion.none,
    this.travel = RawMotion.none,
    this.leave = RawMotion.none,
  });

  /// A control that is pressed.
  final RawMotion press;

  /// Something that is selected, checked or turned on.
  final RawMotion state;

  /// Something that moves within a page.
  final RawMotion move;

  /// A menu or a dialog that opens.
  final RawMotion raise;

  /// A page or a sheet that opens.
  final RawMotion travel;

  /// Something that closes.
  final RawMotion leave;

  /// No animations, the default.
  static const still = RetroDesktopMotion();

  /// The times and curves at [context]: the theme's, or none if the device asks for less motion.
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

  /// [duration], or zero if the device asks for less motion.
  static Duration durationOf(BuildContext context, Duration duration) =>
      rawReduceMotionOf(context) ? Duration.zero : duration;

  /// These animations as times and curves.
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

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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

/// The times and curves of a [RetroDesktopMotion].
@immutable
class RetroDesktopTimings {
  /// The given times and curves; the others are zero and linear.
  const RetroDesktopTimings({
    this.press = Duration.zero,
    this.state = Duration.zero,
    this.move = Duration.zero,
    this.raise = Duration.zero,
    this.travel = Duration.zero,
    this.leave = Duration.zero,
    @Deprecated(
      'A press is at once. This has no effect. '
      'This was deprecated in retro_desktop_ui 5.12.0 and goes in 6.0.',
    )
    this.pressCurve = Curves.linear,
    this.stateCurve = Curves.linear,
    this.moveCurve = Curves.linear,
    this.raiseCurve = Curves.linear,
    this.travelCurve = Curves.linear,
    this.leaveCurve = Curves.linear,
  });

  /// No animations.
  static const still = RetroDesktopTimings();

  /// A control that is pressed.
  final Duration press;

  /// Something that is selected, checked or turned on.
  final Duration state;

  /// Something that moves within a page.
  final Duration move;

  /// A menu or a dialog that opens.
  final Duration raise;

  /// A page or a sheet that opens.
  final Duration travel;

  /// Something that closes.
  final Duration leave;

  /// The curve of [press].
  @Deprecated(
    'A press is at once. This has no effect. '
    'This was deprecated in retro_desktop_ui 5.12.0 and goes in 6.0.',
  )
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

/// A route to a page, with Retro Desktop's transition: the page is there at once.
///
/// In a `MaterialApp` with [retroDesktopPageTransitions] a `MaterialPageRoute` does the same.
///
/// ```dart
/// RetroDesktopPageRoute<void>(builder: (context) => const Text('Project notes'))
/// ```
class RetroDesktopPageRoute<T> extends PageRoute<T> {
  /// A route to the page that [builder] builds.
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
    return RawPlatformScope.of(context) == TargetPlatform.iOS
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

/// The ring around the component with the focus, for [RetroDesktopThemeData.new].
///
/// ```dart
/// const RetroDesktopFocusRing(color: Color(0xFF000000), width: 3, gap: 2)
/// ```
@immutable
class RetroDesktopFocusRing {
  /// A ring [width] wide, at a distance of [gap].
  const RetroDesktopFocusRing({
    this.color,
    this.width = 2,
    this.gap = 2,
    this.inside = false,
    this.dotted = false,
  });

  /// The ring of [RetroDesktopAppearance.platinum]: 2 wide, around the component.
  static const RetroDesktopFocusRing platinum = RetroDesktopFocusRing(gap: 1);

  /// The ring of [RetroDesktopAppearance.chisel]: a dotted line inside the component.
  static const RetroDesktopFocusRing chisel = RetroDesktopFocusRing(
    width: 1,
    gap: 3,
    inside: true,
    dotted: true,
  );

  /// Its colour; null takes the accent colour outside a component and the text colour inside one.
  final Color? color;

  /// How wide the line is.
  final double width;

  /// The distance from the outline of the component.
  final double gap;

  /// Whether it is inside the component.
  final bool inside;

  /// Whether it is dotted.
  final bool dotted;

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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
