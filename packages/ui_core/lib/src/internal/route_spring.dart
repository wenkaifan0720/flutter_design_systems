/// Opens and closes routes with a spring, gives the focus back, and handles
/// Escape. Inside ui_core; not exported.
library;

import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../motion.dart';
import 'held_key.dart';
import 'quiet_focus.dart';

/// The motion setting at [context], from [RawMotionScope] and Reduce Motion. It
/// doesn't rebuild [context].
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

/// Whether animations are reduced or off at [context]. It doesn't rebuild
/// [context].
bool reduceMotionNow(BuildContext context) =>
    motionModeNow(context) != RawMotionMode.full;

/// Animates a route with a spring. With Reduce Motion the route fades.
class RouteSpring {
  /// Opens with [motion] and closes with [closeMotion]; null uses the old
  /// damping ratios and stiffnesses.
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

  /// How the route opens.
  final RawMotion motion;

  /// How the route closes.
  final RawMotion closeMotion;

  AnimationController? _controller;
  Simulation? _simulation;

  /// From 0 (closed) to 1 (open). It can go past 1 for a moment, which the
  /// route's own animation can't.
  late final Animation<double> presence = _Presence(this);

  /// Whether the route fades because of Reduce Motion.
  bool reduced = false;

  /// The speed the next animation starts with, from a drag; null for none.
  double? carry;

  /// Animates [controller], the one of the route.
  void attach(AnimationController controller) => _controller = controller;

  /// The spring for [context], for opening or [closing].
  SpringDescription springAt(BuildContext context, {bool closing = false}) =>
      _policyAt(context)
          .springOf(closing ? closeMotion : motion, effects: reduced);

  RawMotionPolicy _policyAt(BuildContext context) {
    final mode = motionModeNow(context);
    reduced = mode != RawMotionMode.full;
    return RawMotionPolicy(mode: mode);
  }

  /// The animation from where the route is now to [to]. [velocity] is the speed
  /// at the start; null uses [carry] or the current speed.
  Simulation simulation(
    BuildContext context, {
    required double to,
    double? velocity,
  }) {
    final c = _controller!;
    final policy = _policyAt(context);
    return _simulation = policy.simulationOf(
      to <= 0 ? closeMotion : motion,
      from: c.value,
      to: to,
      velocity: velocity ?? _takeCarry() ?? c.velocity,
      effects: reduced,
    );
  }

  double? _takeCarry() {
    final v = carry;
    carry = null;
    return v;
  }

  /// Animates the route to [to], such as after a drag.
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

/// Remembers which widget had the focus when a route opened, and gives it back
/// when the route closes.
class RouteFocusReturn {
  FocusNode? _opener;

  /// Remembers the widget that has the focus now.
  void capture() => _opener = FocusManager.instance.primaryFocus;

  /// Gives the focus back, if the widget can still take it.
  void giveBack() {
    final node = _opener;
    _opener = null;
    if (node == null || node.context == null || !node.canRequestFocus) return;
    RawQuietFocus.restore(node);
  }
}

/// Lets Escape close the route of [context], even if a tap on the barrier
/// doesn't. Put it at the top of the route's page.
///
/// [onEscape] replaces `maybePop`. A widget in [child] that handles Escape
/// itself, such as an open list, comes first.
Widget escapeCloses(
  BuildContext context,
  Widget child, {
  VoidCallback? onEscape,
}) => _EscapeCloses(closes: true, onEscape: onEscape, child: child);

/// Keeps Escape from closing the route of [context]. The back button still
/// closes it. Put it at the top of the route's page.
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

  // Enter held since it opened the route presses nothing in it.
  final RawHeldKey _held = RawHeldKey();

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

  // Command-Period cancels as Escape does on Apple's systems.
  static const SingleActivator _cancel = SingleActivator(
    LogicalKeyboardKey.period,
    meta: true,
  );
  static bool get _apple => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };

  // Escape reaching the route's scope with the focus on the scope itself.
  KeyEventResult _atScope(FocusNode node, KeyEvent event) {
    final handled = _given?.call(node, event) ?? KeyEventResult.ignored;
    if (handled != KeyEventResult.ignored) return handled;
    if (_held.isFromBefore(event)) return KeyEventResult.handled;
    final keyboard = HardwareKeyboard.instance;
    final route = _route;
    final escape =
        event.logicalKey == LogicalKeyboardKey.escape &&
        !keyboard.isShiftPressed &&
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed;
    if (event is! KeyDownEvent ||
        !(escape || _apple && _cancel.accepts(event, keyboard)) ||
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
    child: Shortcuts(
      shortcuts: _apple ? const {_cancel: DismissIntent()} : const {},
      child: widget.child,
    ),
  );
}
