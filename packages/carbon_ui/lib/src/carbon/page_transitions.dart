/// How one page changes to the next.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Carbon's animation from one page to the next, for a `PageTransitionsTheme`: the background covers the old page, then
/// the new one fades in. When animations are off it only fades.
///
/// Its curve is that of [CarbonMotion.page] in the theme. In a [CarbonPageRoute] and a [CarbonPage] its duration is too;
/// in a route of Material it is always 240 ms.
///
/// ```dart
/// ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: carbonPageTransitions))
/// ```
///
/// {@category Shell and navigation}
class CarbonPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Carbon's page change.
  const CarbonPageTransitionsBuilder();

  /// How far the new page moves in.
  static const double travel = 24;

  /// How much of the animation the background takes before the new page shows, from 0 to 1.
  static const double backgroundShare = 0.35;

  @override
  Duration get transitionDuration => _timeOf(CarbonMotion.standard.page);

  @override
  Duration get reverseTransitionDuration =>
      _timeOf(CarbonMotion.standard.page, back: true);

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

/// Carbon's page change for every platform, for a `PageTransitionsTheme`. On iOS a swipe from the screen's edge goes
/// back.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: carbonPageTransitions)))
/// ```
///
/// {@category Shell and navigation}
const Map<TargetPlatform, PageTransitionsBuilder> carbonPageTransitions = {
  TargetPlatform.android: CarbonPageTransitionsBuilder(),
  TargetPlatform.fuchsia: CarbonPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    CarbonPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: CarbonPageTransitionsBuilder(),
  TargetPlatform.macOS: CarbonPageTransitionsBuilder(),
  TargetPlatform.windows: CarbonPageTransitionsBuilder(),
};

// How long a page takes to come, or to go [back].
Duration _timeOf(RawMotion page, {bool back = false}) => switch (page) {
  RawTimedMotion(:final reverseDuration?) when back => reverseDuration,
  _ => RawMotion.durationOf(page),
};

// The theme's motion for the pages of [navigator]. A route asks for it as it comes and goes, so the navigator doesn't
// rebuild with the theme.
RawMotion _pageMotion(NavigatorState? navigator) =>
    (navigator?.context
                .findAncestorWidgetOfExactType<CarbonTheme>()
                ?.data
                .motion ??
            CarbonMotion.standard)
        .page;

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
  RawMotion? _motion;
  late CurvedAnimation _travel;

  CurvedAnimation _curved(RawMotion motion) => CurvedAnimation(
    parent: widget.animation,
    curve: RawMotion.curveOf(motion),
    reverseCurve: switch (motion) {
      RawTimedMotion(:final reverseCurve) => reverseCurve,
      _ => null,
    },
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = CarbonTheme.of(context).motion.page;
    if (motion == _motion) return;
    if (_motion != null) _travel.dispose();
    _motion = motion;
    _travel = _curved(motion);
  }

  @override
  void didUpdateWidget(_PageSettle old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _travel.dispose();
      _travel = _curved(_motion!);
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final end = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    final theme = CarbonTheme.of(context);
    final ground = theme.colors.background;
    return AnimatedBuilder(
      animation: _travel,
      child: widget.child,
      builder: (context, child) {
        // Through the bare ground, on the run's own clock: the ground first,
        // then its words. One page's words never cross another's.
        final run = widget.animation.value.clamp(0.0, 1.0);
        const share = CarbonPageTransitionsBuilder.backgroundShare;
        final sheet = (run / share).clamp(0.0, 1.0);
        final words = ((run - share) / (1 - share)).clamp(0.0, 1.0);
        final travel = still ? 0.0 : CarbonPageTransitionsBuilder.travel;
        final left = travel * (1 - _travel.value);
        final offset = widget.rises
            ? Offset(0, left * 1.5)
            : Offset(end * left, 0);
        return Opacity(
          opacity: sheet,
          child: ColoredBox(
            color: ground,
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

/// A page with Carbon's page change, for `Navigator.pages` or a router.
///
/// ```dart
/// Navigator(pages: [CarbonPage(child: home)], onDidRemovePage: (page) {})
/// ```
///
/// {@category Shell and navigation}
class CarbonPage<T> extends Page<T> {
  /// A page with [child].
  const CarbonPage({required this.child, super.key, super.name});

  /// The content of the page.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _CarbonPageRoute<T>(this);
}

/// A route with Carbon's page change. Push it where a Material app pushes a `MaterialPageRoute`; [CarbonApp] uses it
/// for its own routes.
///
/// ```dart
/// Navigator.of(context).push(CarbonPageRoute<void>(builder: (context) => const CarbonScreen(topBar: CarbonAppBar(title: Text('Stoner')), body: SizedBox())))
/// ```
///
/// {@category Shell and navigation}
class CarbonPageRoute<T> extends RawPageRoute<T> {
  /// A route that shows what [builder] returns.
  CarbonPageRoute({
    required super.builder,
    super.maintainState,
    super.settings,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.requestFocus,
    super.barrierDismissible,
  }) : super(transitionsBuilder: const CarbonPageTransitionsBuilder());

  @override
  Duration get motionDuration => _timeOf(_pageMotion(navigator));

  @override
  Duration get reverseMotionDuration =>
      _timeOf(_pageMotion(navigator), back: true);
}

class _CarbonPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  _CarbonPageRoute(CarbonPage<T> page) : super(settings: page);

  static const _builder = CarbonPageTransitionsBuilder();

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get motionDuration => _timeOf(_pageMotion(navigator));

  @override
  Duration get reverseMotionDuration =>
      _timeOf(_pageMotion(navigator), back: true);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => (settings as CarbonPage<T>).child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => (carbonPageTransitions[RawPlatformScope.of(context)] ?? _builder)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
