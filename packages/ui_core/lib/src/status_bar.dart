import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'page_keys.dart';
import 'platform.dart';

/// Scrolls the page to its top when the user taps the status bar on iOS or macOS, as Material's `Scaffold` does. Put it
/// round the body of a page.
///
/// It scrolls the page's [PrimaryScrollController], so a scroll view with a controller of its own doesn't move. Only
/// the page in front scrolls.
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
  // The strip under the status bar, which only a screen in front has at the
  // window's origin (Scaffold's _HitTestableAtOrigin).
  final GlobalKey _statusBar = GlobalKey(debugLabel: 'status bar');

  final Set<ScrollController> _followers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void activate() {
    super.activate();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void deactivate() {
    WidgetsBinding.instance.removeObserver(this);
    super.deactivate();
  }

  @override
  void handleStatusBarTap() {
    super.handleStatusBarTap();
    final controllers = {
      ?PrimaryScrollController.maybeOf(context),
      if (widget case SheetStatusBarScrollToTop(:final controller)) controller,
      ..._followers,
    }.where((controller) => controller.hasClients);
    if (controllers.isEmpty || !_inFront()) return;
    for (final controller in controllers) {
      controller.animateTo(
        0.0,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCirc,
      );
    }
  }

  // Whether a hit test at the window's origin reaches the status bar's strip,
  // as the iOS embedder's old fake touch at the origin did. Elsewhere (no
  // strip) it is not, where Scaffold asserts.
  bool _inFront() {
    final strip = _statusBar.currentContext?.findRenderObject();
    if (strip == null) return false;
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      Offset.zero,
      View.of(context).viewId,
    );
    return result.path.any((entry) => entry.target == strip);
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
              height: MediaQuery.paddingOf(context).top,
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
