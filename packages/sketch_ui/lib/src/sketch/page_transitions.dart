/// How Sketch changes pages: through plain paper. A fresh sheet is laid
/// over the page, then its text comes up as it settles a short way from
/// the reading end; back fades the text to plain paper, then lifts the
/// sheet. Two pages' text never print on one sheet. A full-screen dialog
/// rises from the foot.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Sketch's page change, for a `PageTransitionsTheme`: through plain
/// paper. Over the first [paperShare] of the run the new page's sheet (the
/// theme's paper) covers the old one; then its text fades in as it comes
/// [travel] pixels in from the reading end and settles without a bounce.
/// Back runs it the other way: text to plain paper, then the sheet away.
/// The page beneath never moves. Under Reduce Motion the same fade with
/// no travel.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: sketchPageTransitions))
/// ```
///
/// {@category Shell and navigation}
class SketchPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Sketch's page change.
  const SketchPageTransitionsBuilder();

  /// How far the new page comes in.
  static const double travel = 24;

  /// The share of the run the plain sheet takes before the text shows.
  static const double paperShare = 0.35;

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
    rises: route.fullscreenDialog,
    child: child,
  );
}

/// Sketch's page change for every platform, for a `PageTransitionsTheme`;
/// on iOS wrapped in `SwipeBackPageTransitionsBuilder`, so a swipe
/// from the screen's edge goes back.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: sketchPageTransitions)))
/// ```
///
/// {@category Shell and navigation}
const Map<TargetPlatform, PageTransitionsBuilder> sketchPageTransitions = {
  TargetPlatform.android: SketchPageTransitionsBuilder(),
  TargetPlatform.fuchsia: SketchPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    SketchPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: SketchPageTransitionsBuilder(),
  TargetPlatform.macOS: SketchPageTransitionsBuilder(),
  TargetPlatform.windows: SketchPageTransitionsBuilder(),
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
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final bool rises;
  final Widget child;

  @override
  State<_PageSettle> createState() => _PageSettleState();
}

class _PageSettleState extends State<_PageSettle> {
  // ω 8 over 0.3 s: settled by the end, never past it.
  static const _curve = _SpringCurve(8);

  late CurvedAnimation _travel = _curved(widget.animation);

  CurvedAnimation _curved(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: _curve,
    reverseCurve: _curve.flipped,
  );

  @override
  void didUpdateWidget(_PageSettle old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _travel.dispose();
      _travel = _curved(widget.animation);
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    final theme = SketchTheme.of(context);
    final paper = theme.colors.paper;
    // Without SketchEffects.pageTravel the page fades through the paper alone.
    final travels = theme.effects.pageTravel;
    return AnimatedBuilder(
      animation: _travel,
      child: widget.child,
      builder: (context, child) {
        // Through plain paper, on the run's own clock: the sheet first,
        // then its words. One page's words never cross another's.
        final run = widget.animation.value.clamp(0.0, 1.0);
        const share = SketchPageTransitionsBuilder.paperShare;
        final sheet = (run / share).clamp(0.0, 1.0);
        final words = ((run - share) / (1 - share)).clamp(0.0, 1.0);
        final travel = still || !travels
            ? 0.0
            : SketchPageTransitionsBuilder.travel;
        final left = travel * (1 - _travel.value);
        final offset = widget.rises
            ? Offset(0, left * 1.5)
            : Offset(end * left, 0);
        return Opacity(
          opacity: sheet,
          child: ColoredBox(
            color: paper,
            child: Opacity(
              opacity: words,
              child: Transform.translate(offset: offset, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// A page for a `Navigator.pages` list or a router that changes in
/// Sketch's way on every platform (iOS's edge swipe included).
///
/// ```dart
/// Navigator(pages: [SketchPage(child: home)], onDidRemovePage: (page) {})
/// ```
///
/// {@category Shell and navigation}
class SketchPage<T> extends Page<T> {
  /// A page holding [child].
  const SketchPage({required this.child, super.key, super.name});

  /// The page's content.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _SketchPageRoute<T>(this);
}

/// A route that changes pages in Sketch's way on every platform (iOS's
/// edge swipe included, a fade under Reduce Motion): what [SketchApp]
/// builds for its home, its routes and named routes, and what an app
/// pushes, as a Material app pushes a `MaterialPageRoute`.
///
/// ```dart
/// Navigator.of(context).push(SketchPageRoute<void>(builder: (context) => const SketchScreen(topBar: SketchAppBar(title: Text('Stoner')), body: SizedBox())))
/// ```
///
/// {@category Shell and navigation}
class SketchPageRoute<T> extends RawPageRoute<T> {
  /// A route whose screen [builder] builds.
  SketchPageRoute({
    required super.builder,
    super.maintainState,
    super.settings,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
    super.barrierDismissible,
  }) : super(transitionsBuilder: const SketchPageTransitionsBuilder());
}

class _SketchPageRoute<T> extends PageRoute<T> {
  _SketchPageRoute(SketchPage<T> page) : super(settings: page);

  PageTransitionsBuilder get _builder =>
      sketchPageTransitions[defaultTargetPlatform] ??
      const SketchPageTransitionsBuilder();

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => _builder.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _builder.reverseTransitionDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: (settings as SketchPage<T>).child,
  );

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
