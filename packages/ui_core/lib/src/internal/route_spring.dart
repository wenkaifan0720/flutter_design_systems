/// What ui_core's modal routes share: one spring for every open and close,
/// focus given back as they close, and Escape that closes them even where a
/// barrier tap does not. Inside ui_core; not exported.
library;

import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../motion.dart';
import 'quiet_focus.dart';

/// The motion in force at [context], read without depending on it (a
/// route reads it as it is pushed or popped, outside a build): the stricter
/// of the nearest [RawMotionScope]'s mode and the reader's Reduce Motion, as
/// [RawMotionScope.of] gives it.
RawMotionMode motionModeNow(BuildContext context) {
  final media = context.getInheritedWidgetOfExactType<MediaQuery>()?.data;
  final reader =
      (media?.disableAnimations ?? false) ||
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .reduceMotion;
  final app =
      context.getInheritedWidgetOfExactType<RawMotionScope>()?.mode ??
      RawMotionMode.full;
  return reader && app == RawMotionMode.full ? RawMotionMode.reduced : app;
}

/// Whether motion is reduced or off at [context] ([motionModeNow]), read
/// without depending on it.
bool reduceMotionNow(BuildContext context) =>
    motionModeNow(context) != RawMotionMode.full;

/// A route's motion: one token, run as a spring
/// ([RawMotionPolicy.springOf]), drives the route's controller, which
/// Flutter keeps inside 0 to 1 (its barrier and its lifecycle read it), and
/// [presence], the same spring unclamped, so a panel shows an underdamped
/// token's overshoot. Closing (to 0) runs on the close token, the open token
/// unless the route gives its own. Under Reduce Motion the route fades on
/// the effects spring instead ([RawMotionPolicy.effects]).
class RouteSpring {
  /// The motion of a route that opens on [motion] and closes on
  /// [closeMotion] ([motion] unless given). A token left null comes from
  /// the route's deprecated pairs: ([dampingRatio], [stiffness]), and
  /// ([closeDampingRatio], [closeStiffness]) when either is given.
  RouteSpring({
    required RawMotion? motion,
    required RawMotion? closeMotion,
    required double dampingRatio,
    required double stiffness,
    double? closeDampingRatio,
    double? closeStiffness,
  }) : motion =
           motion ??
           RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness),
       closeMotion =
           closeMotion ??
           (closeDampingRatio == null && closeStiffness == null
               ? motion ??
                     RawMotion.spring(
                       dampingRatio: dampingRatio,
                       stiffness: stiffness,
                     )
               : RawMotion.spring(
                   dampingRatio: closeDampingRatio ?? dampingRatio,
                   stiffness: closeStiffness ?? stiffness,
                 ));

  /// The open token.
  final RawMotion motion;

  /// The close token: [motion] unless the route gives its own.
  final RawMotion closeMotion;

  AnimationController? _controller;
  Simulation? _simulation;

  /// The route's presence on its spring, unclamped: 0 gone, 1 open, past 1
  /// while an underdamped token overshoots.
  late final Animation<double> presence = _Presence(this);

  /// Whether the route last chose the Reduce Motion fade.
  bool reduced = false;

  /// A speed (route units a second) the next [simulation] starts at, once:
  /// a drag's, let go to close.
  double? carry;

  /// Drives [controller], the route's own.
  void attach(AnimationController controller) => _controller = controller;

  /// The spring the route runs at [context] now: [closing], the close
  /// token's. Under Reduce Motion either is a short fade on the effects
  /// spring.
  SpringDescription springAt(BuildContext context, {bool closing = false}) {
    final mode = motionModeNow(context);
    reduced = mode != RawMotionMode.full;
    return RawMotionPolicy(mode: mode)
        .springOf(closing ? closeMotion : motion, effects: reduced);
  }

  /// The simulation from where the route is to [to], at [velocity] (route
  /// units a second; the controller's own when null, or a drag's [carry]),
  /// on the close token when [to] is 0. Kept, so [presence] reads it
  /// unclamped.
  Simulation simulation(
    BuildContext context, {
    required double to,
    double? velocity,
  }) {
    final c = _controller!;
    return _simulation = rawSpringSimulation(
      springAt(context, closing: to <= 0),
      from: c.value,
      to: to,
      velocity: velocity ?? _takeCarry() ?? c.velocity,
    );
  }

  double? _takeCarry() {
    final v = carry;
    carry = null;
    return v;
  }

  /// Runs the controller to [to] on the spring (a settle after a drag),
  /// forward or back by where [to] lies.
  TickerFuture settle(BuildContext context, double to, {double? velocity}) {
    final c = _controller!;
    final simulation = this.simulation(context, to: to, velocity: velocity);
    return to >= c.value
        ? c.animateWith(simulation)
        : c.animateBackWith(simulation);
  }
}

// The route's controller, read through the spring driving it so it is not
// clamped: an underdamped token passes 1 and comes back.
class _Presence extends Animation<double>
    with AnimationWithParentMixin<double> {
  _Presence(this.spring);

  final RouteSpring spring;

  @override
  Animation<double> get parent => spring._controller!;

  @override
  double get value {
    final c = spring._controller;
    if (c == null) return 0;
    final simulation = spring._simulation;
    final elapsed = c.lastElapsedDuration;
    if (!c.isAnimating || simulation == null || elapsed == null) {
      return c.value;
    }
    return simulation.x(
      elapsed.inMicroseconds / Duration.microsecondsPerSecond,
    );
  }
}

/// The node that held focus as a route opened, given focus back as it
/// closes, quietly (a field given focus back does not reopen its list).
class RouteFocusReturn {
  FocusNode? _opener;

  /// Notes the node that holds focus now.
  void capture() => _opener = FocusManager.instance.primaryFocus;

  /// Gives focus back to the noted node, while it can take it.
  void giveBack() {
    final node = _opener;
    _opener = null;
    if (node == null || node.context == null || !node.canRequestFocus) return;
    RawQuietFocus.restore(node);
  }
}

/// [child] with Escape closing its route through `maybePop`, even where the
/// route's barrier does not dismiss (an alert): Flutter's own Escape on a
/// modal route goes only as far as its barrier. It closes the route however
/// the focus sits: inside the route, or on the route's own scope, where it
/// rests from the push until something in the route takes it (a dialog with
/// no field and no button that takes the focus on opening), above these
/// actions. Escape that something in the route handles (a list's, a field's)
/// stays theirs. Place it at the top of the route's page, under the route's
/// focus scope and no other. [onEscape], where given, closes it in place of
/// `maybePop` (a route that says what asked).
Widget escapeCloses(
  BuildContext context,
  Widget child, {
  VoidCallback? onEscape,
}) => _EscapeCloses(closes: true, onEscape: onEscape, child: child);

/// [child] with Escape leaving its route open, for a route whose own
/// controls must answer it: Escape does nothing however the focus sits, the
/// route's barrier dismissing or not, and Escape that something in the
/// route handles (a list's, a field's) stays theirs. Back (`maybePop`)
/// still closes the route. Place it where [escapeCloses] would go.
Widget escapeKept(BuildContext context, Widget child) =>
    _EscapeCloses(closes: false, child: child);

class _EscapeCloses extends StatefulWidget {
  const _EscapeCloses({
    required this.closes,
    required this.child,
    this.onEscape,
  });

  // Whether Escape closes the route; else it is taken and does nothing.
  final bool closes;

  // Closes the route in place of `maybePop`.
  final VoidCallback? onEscape;

  final Widget child;

  @override
  State<_EscapeCloses> createState() => _EscapeClosesState();
}

class _EscapeClosesState extends State<_EscapeCloses> {
  // The route's focus scope, whose key handler this one stands in front of
  // while it is mounted.
  FocusScopeNode? _scope;
  FocusOnKeyEventCallback? _given;
  ModalRoute<Object?>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    final scope = FocusScope.of(context);
    if (identical(scope, _scope)) return;
    _unhook();
    _scope = scope;
    _given = scope.onKeyEvent;
    scope.onKeyEvent = _atScope;
  }

  void _unhook() {
    final scope = _scope;
    if (scope != null && scope.onKeyEvent == _atScope) {
      scope.onKeyEvent = _given;
    }
    _scope = null;
    _given = null;
  }

  @override
  void dispose() {
    _unhook();
    super.dispose();
  }

  // Escape reaching the route's scope with the focus on the scope itself.
  KeyEventResult _atScope(FocusNode node, KeyEvent event) {
    final handled = _given?.call(node, event) ?? KeyEventResult.ignored;
    if (handled != KeyEventResult.ignored) return handled;
    final keyboard = HardwareKeyboard.instance;
    final route = _route;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        FocusManager.instance.primaryFocus != _scope ||
        route == null ||
        !route.isCurrent) {
      return KeyEventResult.ignored;
    }
    if (widget.closes) _close();
    return KeyEventResult.handled;
  }

  void _close() {
    final onEscape = widget.onEscape;
    if (onEscape != null) {
      onEscape();
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
  }

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      DismissIntent: widget.closes
          ? CallbackAction<DismissIntent>(onInvoke: (_) => _close())
          : DoNothingAction(),
    },
    child: widget.child,
  );
}
