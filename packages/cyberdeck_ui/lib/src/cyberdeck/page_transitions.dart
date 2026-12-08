/// How Cyberdeck changes pages: the new page is cut in from the reading
/// end as a block with its leading top corner cut, sliding a short way as
/// it comes, a line of the fill text colour along its leading edge; back reverses it.
/// A full-screen dialog is cut in from below. Under Reduce Motion it is a
/// plain fade.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Cyberdeck's page change, for a `PageTransitionsTheme`: a wipe from the
/// reading end over [motion] (the theme's [CyberdeckMotion.travel]: 220 ms,
/// linear), its leading edge a
/// cut block's ([cut] at its top corner), the page sliding [travel] pixels
/// as it comes.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: cyberdeckPageTransitions))
/// ```
class CyberdeckPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Cyberdeck's page change over [motion].
  const CyberdeckPageTransitionsBuilder({this.motion = _travel});

  /// The change's time and curve ([RawMotion.durationOf],
  /// [RawMotion.curveOf]); [RawMotion.none] changes at once.
  final RawMotion motion;

  /// How far the new page slides as it is cut in.
  static const double travel = 20;

  /// The cut at the leading edge's top corner.
  static const double cut = 40;

  @override
  Duration get transitionDuration => RawMotion.durationOf(motion);

  @override
  Duration get reverseTransitionDuration => RawMotion.durationOf(motion);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curve = RawMotion.curveOf(motion);
    return _CutIn(
      animation: curve == Curves.linear
          ? animation
          : animation.drive(CurveTween(curve: curve)),
      rises: route.fullscreenDialog,
      child: child,
    );
  }
}

const RawMotion _travel = RawMotion.timed(
  duration: Duration(milliseconds: 220),
  curve: Curves.linear,
);

/// Cyberdeck's page change for every platform travelling on [travel], as
/// [cyberdeckPageTransitions] does on the look's own: what [CyberdeckTheme]
/// puts under a theme by its [CyberdeckMotion.travel].
///
/// ```dart
/// PageTransitionsTheme(builders: cyberdeckPageTransitionsOf(RawMotion.none))
/// ```
Map<TargetPlatform, PageTransitionsBuilder> cyberdeckPageTransitionsOf(
  RawMotion travel,
) {
  if (travel == _travel) return cyberdeckPageTransitions;
  final cut = CyberdeckPageTransitionsBuilder(motion: travel);
  return {
    TargetPlatform.android: cut,
    TargetPlatform.fuchsia: cut,
    TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(cut),
    TargetPlatform.linux: cut,
    TargetPlatform.macOS: cut,
    TargetPlatform.windows: cut,
  };
}

// The page change of the theme above the route's navigator.
PageTransitionsBuilder _builderAt(NavigatorState? navigator) {
  final travel = navigator == null
      ? _travel
      : CyberdeckTheme.of(navigator.context).motion.travel;
  return cyberdeckPageTransitionsOf(travel)[defaultTargetPlatform] ??
      CyberdeckPageTransitionsBuilder(motion: travel);
}

/// Cyberdeck's page change for every platform, for a
/// `PageTransitionsTheme`; on iOS wrapped in
/// `SwipeBackPageTransitionsBuilder`, so a swipe from the screen's edge goes
/// back.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: cyberdeckPageTransitions)))
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> cyberdeckPageTransitions = {
  TargetPlatform.android: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.fuchsia: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    CyberdeckPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.macOS: CyberdeckPageTransitionsBuilder(),
  TargetPlatform.windows: CyberdeckPageTransitionsBuilder(),
};

class _CutIn extends StatelessWidget {
  const _CutIn({
    required this.animation,
    required this.rises,
    required this.child,
  });

  final Animation<double> animation;
  final bool rises;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (rawReduceMotionOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final edge = CyberdeckTheme.of(context).colors.fillEdge;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final p = animation.value;
        if (p >= 1) return child!;
        const travel = CyberdeckPageTransitionsBuilder.travel;
        final left = travel * (1 - p);
        final offset = rises ? Offset(0, left) : Offset(rtl ? -left : left, 0);
        return CustomPaint(
          foregroundPainter: _EdgePainter(p, rises, rtl, edge),
          child: ClipPath(
            clipper: _CutClipper(p, rises, rtl),
            child: Transform.translate(offset: offset, child: child),
          ),
        );
      },
    );
  }
}

// The region a page shows at [p]: everything past its leading edge, the
// edge's top (or, rising, its start) corner cut.
Path _cutPath(Size size, double p, bool rises, bool rtl) {
  const c = CyberdeckPageTransitionsBuilder.cut;
  final w = size.width;
  final h = size.height;
  if (rises) {
    final e = (h + c) * (1 - p) - c;
    return Path()
      ..moveTo(0, e + c)
      ..lineTo(c, e)
      ..lineTo(w - c, e)
      ..lineTo(w, e + c)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
  }
  final e = (w + c) * (1 - p) - c;
  final path = Path()
    ..moveTo(e, c)
    ..lineTo(e + c, 0)
    ..lineTo(w, 0)
    ..lineTo(w, h)
    ..lineTo(e, h)
    ..close();
  if (!rtl) return path;
  return path.transform(
    (Matrix4.identity()
          ..translateByDouble(w, 0, 0, 1)
          ..scaleByDouble(-1, 1, 1, 1))
        .storage,
  );
}

class _CutClipper extends CustomClipper<Path> {
  const _CutClipper(this.p, this.rises, this.rtl);

  final double p;
  final bool rises;
  final bool rtl;

  @override
  Path getClip(Size size) => _cutPath(size, p, rises, rtl);

  @override
  bool shouldReclip(_CutClipper old) =>
      old.p != p || old.rises != rises || old.rtl != rtl;
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.p, this.rises, this.rtl, this.color);

  final double p;
  final bool rises;
  final bool rtl;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0) return;
    canvas.drawPath(
      _cutPath(size, p, rises, rtl),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CyberdeckMetrics.ruleWidth * 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.p != p || old.rises != rises || old.rtl != rtl || old.color != color;
}

/// A page for a `Navigator.pages` list or a router that changes in
/// Cyberdeck's way on every platform (iOS's edge swipe included).
///
/// ```dart
/// Navigator(pages: [CyberdeckPage(child: home)], onDidRemovePage: (page) {})
/// ```
class CyberdeckPage<T> extends Page<T> {
  /// A page holding [child].
  const CyberdeckPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
  });

  /// The page's content.
  final Widget child;

  /// Whether it is cut in from below, as a full-screen dialog.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) => _CyberdeckPageRoute<T>(this);
}

/// A page pushed with Cyberdeck's change ([CyberdeckPageTransitionsBuilder];
/// on iOS a swipe from the leading edge takes it back), as
/// `CupertinoPageRoute` pushes Cupertino's: what `CyberdeckApp` pushes for
/// [WidgetsApp.home] and every page pushed by name, and what an app pushes
/// itself with [Navigator.push].
///
/// ```dart
/// Navigator.of(context).push(CyberdeckPageRoute<void>(builder: (context) => const Text('detail')))
/// ```
class CyberdeckPageRoute<T> extends PageRoute<T> {
  /// A route whose page [builder] builds.
  CyberdeckPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  PageTransitionsBuilder get _builder => _builderAt(navigator);

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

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
    // A route scope for screen readers, as Material's page routes give.
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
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

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

class _CyberdeckPageRoute<T> extends PageRoute<T> {
  _CyberdeckPageRoute(CyberdeckPage<T> page)
    : super(settings: page, fullscreenDialog: page.fullscreenDialog);

  PageTransitionsBuilder get _builder => _builderAt(navigator);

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
    child: (settings as CyberdeckPage<T>).child,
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
