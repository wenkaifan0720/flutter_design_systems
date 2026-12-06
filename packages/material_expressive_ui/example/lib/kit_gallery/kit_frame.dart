/// The frame a whole-page demo stands in: a phone-sized box that is the
/// page's screen.
library;

import 'package:flutter/widgets.dart';

/// Publishes its box as the screen to the page inside it, and the
/// [platform] that page behaves as on.
///
/// The box's size is published as `MediaQuery.size`, so a page lays out
/// for the box, not the window; a box smaller than the window stands
/// without the window's safe-area insets. The frame's scroll behaviour
/// follows [platform], and [platformOf] reads it inside.
class KitScreenFrame extends StatelessWidget {
  /// A frame for [child] on [platform], in [brightness].
  const KitScreenFrame({
    required this.child,
    this.platform = TargetPlatform.android,
    this.brightness = Brightness.light,
    super.key,
  });

  /// The page, usually an app of its own.
  final Widget child;

  /// The platform the page behaves as on.
  final TargetPlatform platform;

  /// The brightness published as the platform's.
  final Brightness brightness;

  /// The platform of the frame around [context]; null outside any frame.
  static TargetPlatform? platformOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KitFrameScope>()?.platform;

  @override
  Widget build(BuildContext context) {
    final scoped = _KitFrameScope(
      platform: platform,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(platform: platform),
        child: child,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final mq =
            MediaQuery.maybeOf(context) ??
            MediaQueryData.fromView(View.of(context));
        final box = constraints.biggest;
        final whole =
            box.width >= mq.size.width && box.height >= mq.size.height;
        return MediaQuery(
          data: mq.copyWith(
            size: box.isFinite ? box : mq.size,
            padding: whole ? mq.padding : EdgeInsets.zero,
            viewPadding: whole ? mq.viewPadding : EdgeInsets.zero,
            platformBrightness: brightness,
          ),
          child: scoped,
        );
      },
    );
  }
}

class _KitFrameScope extends InheritedWidget {
  const _KitFrameScope({required this.platform, required super.child});

  final TargetPlatform platform;

  @override
  bool updateShouldNotify(_KitFrameScope oldWidget) =>
      platform != oldWidget.platform;
}
