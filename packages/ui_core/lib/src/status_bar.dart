import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/page_in_use.dart' show isUnderSurface;
import 'page_keys.dart';
import 'platform.dart';

/// Scrolls the page to its top when the user taps the status bar on iOS or macOS, as Material's `Scaffold` does. Put it
/// round the body of a page.
///
/// It scrolls the page's [PrimaryScrollController], so a scroll view with a controller of its own doesn't move. To name
/// that one, put a [PrimaryScrollController] with its controller round this widget.
///
/// Only the page in front scrolls, and nothing under an open dialog, sheet or menu. A header may stand above the page.
/// Flutter doesn't say where the finger was. So with several pages beside each other, such as a list and its detail on
/// an iPad, the one under the middle of the window's top edge scrolls, or else the one on its left. To choose another,
/// put a [PrimaryScrollController.none] round this widget in those that shouldn't scroll.
///
/// Page Up, Page Down, Home and End scroll the page too, with any controller ([RawPageKeys]).
///
/// ```dart
/// RawStatusBarScrollToTop(
///   child: ListView.builder(
///     primary: true,
///     itemCount: 50,
///     itemBuilder: (context, index) => Text('Row $index'),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawStatusBarScrollToTop extends StatefulWidget {
  /// Scrolls [child] to its top on a tap on the status bar.
  const RawStatusBarScrollToTop({super.key, required this.child});

  /// The body of the page.
  final Widget child;

  @override
  State<RawStatusBarScrollToTop> createState() =>
      _RawStatusBarScrollToTopState();
}

/// The same for a sheet: it scrolls [controller] and those added with [follow]. Not exported.
class SheetStatusBarScrollToTop extends RawStatusBarScrollToTop {
  /// Scrolls a sheet to its top on a tap on the status bar.
  const SheetStatusBarScrollToTop({
    super.key,
    required this.controller,
    required super.child,
  });

  /// The sheet's controller.
  final ScrollController controller;

  /// Makes the tap scroll [more] as well when [context] is in a sheet. Call the function it returns to stop; null
  /// outside a sheet.
  static VoidCallback? follow(
    BuildContext context,
    List<ScrollController> more,
  ) {
    final sheet = context
        .dependOnInheritedWidgetOfExactType<_SheetTap>()
        ?.followers;
    if (sheet == null) return null;
    sheet.addAll(more);
    return () => sheet.removeAll(more);
  }
}

// What else scrolls in a sheet.
class _SheetTap extends InheritedWidget {
  const _SheetTap({required this.followers, required super.child});

  final Set<ScrollController> followers;

  @override
  bool updateShouldNotify(_SheetTap oldWidget) =>
      followers != oldWidget.followers;
}

class _RawStatusBarScrollToTopState extends State<RawStatusBarScrollToTop>
    with WidgetsBindingObserver {
  // The strip at its top, under the status bar.
  final GlobalKey _statusBar = GlobalKey(debugLabel: 'status bar');

  final Set<ScrollController> _followers = {};

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void activate() {
    super.activate();
    _listen();
  }

  void _listen() {
    _all.add(this);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void deactivate() {
    _all.remove(this);
    WidgetsBinding.instance.removeObserver(this);
    super.deactivate();
  }

  // What a tap scrolls.
  Iterable<ScrollController> get _controllers => {
    ?PrimaryScrollController.maybeOf(context),
    if (widget case SheetStatusBarScrollToTop(:final controller)) controller,
    ..._followers,
  }.where((controller) => controller.hasClients);

  @override
  void handleStatusBarTap() {
    super.handleStatusBarTap();
    if (!_isMeant() || isUnderSurface(context)) return;
    for (final controller in _controllers) {
      controller.animateTo(
        0.0,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCirc,
      );
    }
  }

  // All in the tree, and those that the tap goes to, found once for all.
  static final Set<_RawStatusBarScrollToTopState> _all = {};
  static final Map<int, Set<_RawStatusBarScrollToTopState>> _meant = {};

  // Whether the tap is for this page.
  bool _isMeant() {
    final view = View.of(context);
    if (_meant.isEmpty) scheduleMicrotask(_meant.clear);
    return (_meant[view.viewId] ??= _pagesMeant(view)).contains(this);
  }

  // The pages under the middle of the window's top edge, or else those at its
  // corner, where the iOS embedder's old fake touch came down.
  static Set<_RawStatusBarScrollToTopState> _pagesMeant(FlutterView view) {
    final middle = view.physicalSize.width / view.devicePixelRatio / 2;
    for (final x in [middle, 0.0]) {
      var top = double.infinity;
      final first = <_RawStatusBarScrollToTopState>{};
      for (final page in _all) {
        final y = page._topAt(x, view.viewId);
        if (y == null || y > top + .5) continue;
        if (y < top - .5) {
          top = y;
          first.clear();
        }
        first.add(page);
      }
      if (first.isNotEmpty) return first;
    }
    return const {};
  }

  // How far down it begins in the column at [x]: null where it has nothing to
  // scroll, isn't in that column, or something lies over it.
  double? _topAt(double x, int viewId) {
    final strip = _statusBar.currentContext?.findRenderObject() as RenderBox?;
    if (strip == null || !strip.hasSize || !strip.attached) return null;
    if (View.of(context).viewId != viewId || _controllers.isEmpty) return null;
    final y = strip.localToGlobal(Offset.zero).dy;
    // No status bar over it.
    if (y < .5 && MediaQuery.paddingOf(context).top <= 0) return null;
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, Offset(x, y + .5), viewId);
    return result.path.any((entry) => entry.target == strip) ? y : null;
  }

  @override
  Widget build(BuildContext context) {
    final apple = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    return RawPageKeys(
      child: Stack(
        // The same size as the child, so no direction is needed to align it.
        alignment: Alignment.topLeft,
        fit: StackFit.passthrough,
        children: [
          if (widget is SheetStatusBarScrollToTop)
            _SheetTap(followers: _followers, child: widget.child)
          else
            widget.child,
          if (apple)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              // Of a page under a header, which takes the status bar's room, one
              // pixel is enough to find out that it is in front.
              height: math.max(1, MediaQuery.paddingOf(context).top),
              child: MetaData(
                key: _statusBar,
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
        ],
      ),
    );
  }
}
