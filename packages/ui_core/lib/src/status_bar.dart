import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'platform.dart';

/// On iOS and macOS, a tap on the status bar scrolls the screen's primary
/// scroll view to its top, as Material's `Scaffold` does for its body: a
/// design system's screen puts it round its body.
///
/// The scroll view is the one [PrimaryScrollController.maybeOf] gives, which
/// a page route gives the scroll views on its page (a `ListView` with
/// `primary: true`; any vertical one with no controller on iOS), animated
/// to its top in a second on [Curves.easeOutCirc], as `Scaffold`'s is.
///
/// Only a screen in front scrolls. Like `Scaffold`, it marks the strip the
/// status bar covers (the top of [MediaQuery.paddingOf]) and scrolls only when
/// a hit test at the window's top left corner reaches that mark: a screen
/// under another, or not at the window's top, or with no status bar above it,
/// is left. The mark lets taps through to [child]. The platform is
/// [RawPlatformScope.of]'s, as `Scaffold`'s is `ThemeData.platform`.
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
  /// Scrolls [child]'s primary scroll view to its top on a status-bar tap.
  const RawStatusBarScrollToTop({super.key, required this.child});

  /// The screen's body, laid out as if this were not there.
  final Widget child;

  @override
  State<RawStatusBarScrollToTop> createState() =>
      _RawStatusBarScrollToTopState();
}

class _RawStatusBarScrollToTopState extends State<RawStatusBarScrollToTop>
    with WidgetsBindingObserver {
  // The strip under the status bar, which only a screen in front has at the
  // window's origin (Scaffold's _HitTestableAtOrigin).
  final GlobalKey _statusBar = GlobalKey(debugLabel: 'status bar');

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
    final controller = PrimaryScrollController.maybeOf(context);
    if (controller != null && controller.hasClients && _inFront()) {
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
    return Stack(
      // The same size as the child, so no direction is needed to align it.
      alignment: Alignment.topLeft,
      fit: StackFit.passthrough,
      children: [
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
    );
  }
}
