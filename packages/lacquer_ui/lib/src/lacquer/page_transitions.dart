/// How Lacquer changes pages: the new page stands where it will stay and a
/// glint of brass light crosses it from the reading end, the page beneath
/// dims; back reverses it. Nothing slides, so no value at a page's end is
/// ever clipped. A full-screen dialog rises from the keyboard's front edge.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Lacquer's page change, for a `PageTransitionsTheme`: the new page stands
/// at its place, opaque by its first frame or two on a background of its own,
/// and a glint of brass light crosses it from the reading end and fades;
/// the page beneath dims. The light moves, not the page. Under Reduce Motion
/// it is a plain fade.
///
/// ```dart
/// const PageTransitionsTheme(builders: {TargetPlatform.android: LacquerPageTransitionsBuilder()})
/// ```
class LacquerPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Lacquer's page change.
  const LacquerPageTransitionsBuilder();

  /// How far a full-screen dialog rises.
  static const double travel = 28;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _PageSettle(
    animation: animation,
    secondaryAnimation: secondaryAnimation,
    rises: route.fullscreenDialog,
    child: child,
  );
}

/// Lacquer's page change for every platform, for a `PageTransitionsTheme`;
/// on iOS wrapped in `SwipeBackPageTransitionsBuilder`, so a swipe
/// from the screen's edge goes back.
///
/// ```dart
/// const PageTransitionsTheme(builders: lacquerPageTransitions)
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> lacquerPageTransitions = {
  TargetPlatform.android: LacquerPageTransitionsBuilder(),
  TargetPlatform.fuchsia: LacquerPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    LacquerPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: LacquerPageTransitionsBuilder(),
  TargetPlatform.macOS: LacquerPageTransitionsBuilder(),
  TargetPlatform.windows: LacquerPageTransitionsBuilder(),
};

// A critically damped spring's way from 0 to 1, as a curve over the
// route's fixed duration: no overshoot, settled by the end.
class _SpringCurve extends Curve {
  const _SpringCurve(this.omega);

  final double omega;

  double _x(double t) => 1 - (1 + omega * t) * math.exp(-omega * t);

  @override
  double transformInternal(double t) => _x(t) / _x(1);
}

class _PageSettle extends StatefulWidget {
  const _PageSettle({
    required this.animation,
    required this.secondaryAnimation,
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final bool rises;
  final Widget child;

  @override
  State<_PageSettle> createState() => _PageSettleState();
}

class _PageSettleState extends State<_PageSettle> {
  // ω 8 over 0.3 s: settled by the end, never past it.
  static const _curve = _SpringCurve(8);

  late CurvedAnimation _in = _curved(widget.animation);
  late CurvedAnimation _under = _curved(widget.secondaryAnimation);

  CurvedAnimation _curved(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: _curve,
    reverseCurve: _curve.flipped,
  );

  @override
  void didUpdateWidget(_PageSettle old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _in.dispose();
      _in = _curved(widget.animation);
    }
    if (old.secondaryAnimation != widget.secondaryAnimation) {
      _under.dispose();
      _under = _curved(widget.secondaryAnimation);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _under.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return AnimatedBuilder(
      animation: Listenable.merge([_in, _under]),
      child: widget.child,
      builder: (context, child) {
        final arrive = _in.value;
        final under = _under.value;
        if (still) {
          return Opacity(opacity: arrive.clamp(0.0, 1.0), child: child);
        }
        // Solid by its second frame, on a ground of its own that does not
        // travel, so two pages never show through each other and no sliver
        // of the one beneath shows beside it as it settles.
        final opacity = (arrive / 0.06).clamp(0.0, 1.0);
        final colors = LacquerTheme.maybeOf(context)?.colors;
        Widget page = widget.rises
            ? Transform.translate(
                offset: Offset(
                  0,
                  1.5 * LacquerPageTransitionsBuilder.travel * (1 - arrive),
                ),
                child: child,
              )
            : child!;
        if (colors != null && !widget.rises) {
          // The page at its place on its own ground; a glint of brass
          // light crosses it from the reading end, brightest midway.
          final glint = math.sin(math.pi * arrive.clamp(0.0, 1.0));
          final x = end * (1.3 - 2.6 * arrive);
          final light = colors.metalLight.withValues(
            alpha: (colors.brightness == Brightness.dark ? 0.12 : 0.24) * glint,
          );
          page = Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(child: ColoredBox(color: colors.background)),
              page,
              if (glint > 0.01)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(x - 0.45, -0.2),
                          end: Alignment(x + 0.45, 0.2),
                          colors: [
                            light.withValues(alpha: 0),
                            light,
                            light.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        }
        if (under > 0) {
          page = Stack(
            fit: StackFit.passthrough,
            children: [
              page,
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Color.fromRGBO(20, 18, 16, 0.12 * under),
                  ),
                ),
              ),
            ],
          );
        }
        return Opacity(opacity: opacity, child: page);
      },
    );
  }
}

/// A page for a `Navigator.pages` list or a router that changes in
/// Lacquer's way on every platform (iOS's edge swipe included).
///
/// ```dart
/// Navigator(pages: [LacquerPage(child: home)], onDidRemovePage: (page) {})
/// ```
class LacquerPage<T> extends Page<T> {
  /// A page holding [child].
  const LacquerPage({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _LacquerPageRoute<T>(this);
}

/// A pushed page that changes in Lacquer's way on every platform (iOS's
/// edge swipe included), as `MaterialPageRoute` is Material's: the page
/// stands at its place and a glint of brass light crosses it. A
/// [fullscreenDialog] rises from the keyboard's front edge instead.
///
/// ```dart
/// Navigator.of(context).push(LacquerPageRoute<void>(builder: (context) => const Text('Orlando')))
/// ```
class LacquerPageRoute<T> extends PageRoute<T> with _LacquerTransitions<T> {
  /// A page [builder] builds.
  LacquerPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    this.maintainState = true,
  });

  /// Builds the page's content.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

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
}

class _LacquerPageRoute<T> extends PageRoute<T> with _LacquerTransitions<T> {
  _LacquerPageRoute(LacquerPage<T> page) : super(settings: page);

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: (settings as LacquerPage<T>).child,
  );
}

// Lacquer's page change, its timing and its barrier for a page route.
mixin _LacquerTransitions<T> on PageRoute<T> {
  PageTransitionsBuilder get _builder =>
      lacquerPageTransitions[defaultTargetPlatform] ??
      const LacquerPageTransitionsBuilder();

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => _builder.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _builder.reverseTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _builder.buildTransitions<T>(
    this,
    context,
    animation,
    secondaryAnimation,
    child,
  );
}
