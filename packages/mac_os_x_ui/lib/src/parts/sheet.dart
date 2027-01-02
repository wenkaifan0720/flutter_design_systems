import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/ground.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window.dart';

/// Opens a [MacOsXAlert] or a [MacOsXDialog] as a sheet, which slides out
/// from under the title bar of the [MacOsXWindow] round [context], and returns
/// what it is closed with.
///
/// Use it for what concerns this window alone, such as whether to save it. Outside
/// of a window it slides out from the top of the screen.
///
/// Return presses its [MacOsXButton.isDefault] button and Escape closes it with
/// null; a click beside it does nothing. With Reduce Motion it appears at once.
///
/// ```dart
/// final saves = await showMacOsXSheet<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => MacOsXAlert(
///     title: const Text('Do you want to save the changes?'),
///     actions: [
///       MacOsXButton(
///         isCancel: true,
///         onPressed: () => Navigator.pop(context),
///         child: const Text('Cancel'),
///       ),
///       MacOsXButton(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Save'),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showMacOsXSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final window = MacOsXFrame.maybeOf(context);
  final closed = navigator.push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotionPolicy.of(context).reduceMotion
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 240),
              reverseDuration: Duration(milliseconds: 270),
              curve: Curves.linear,
              exact: true,
            ),
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: false,
      barrierColor: const Color(0x00000000),
      builder: (context, details) => themes.wrap(
        RawAboveKeyboard(
          child: _Hung(
            window: window,
            animation: details.animation,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
  window?.hold(closed);
  return closed;
}

// Hangs a sheet under the title bar of [window] and lets it slide out.
class _Hung extends StatelessWidget {
  const _Hung({
    required this.window,
    required this.animation,
    required this.child,
  });

  final MacOsXFrameState? window;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
    delegate: _HungDelegate(
      window?.place(context),
      MediaQuery.paddingOf(context),
      MediaQuery.devicePixelRatioOf(context),
    ),
    child: _SheetScope(
      animation: animation,
      phase: window?.bar ?? 0,
      child: ClipRect(
        clipper: const _BelowBar(),
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) => FractionalTranslation(
            translation: Offset(0, animation.value.clamp(0, 1) - 1),
            child: child,
          ),
          child: child,
        ),
      ),
    ),
  );
}

// All that is below its top, and the shadow at its sides.
class _BelowBar extends CustomClipper<Rect> {
  const _BelowBar();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-20, 0, size.width + 20, size.height + 20);

  @override
  bool shouldReclip(_BelowBar oldClipper) => false;
}

class _HungDelegate extends SingleChildLayoutDelegate {
  const _HungDelegate(this.window, this.padding, this.devicePixelRatio);

  // The window below its title bar, or null.
  final Rect? window;
  final EdgeInsets padding;
  final double devicePixelRatio;

  Rect _room(Size size) => window ?? padding.deflateRect(Offset.zero & size);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    return BoxConstraints(
      // A small window may have a larger sheet.
      maxWidth: size.width - padding.horizontal - 16,
      maxHeight: (size.height - padding.bottom - _room(size).top - 16).clamp(
        0,
        double.infinity,
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double whole(double v) =>
        (v * devicePixelRatio).roundToDouble() / devicePixelRatio;
    final room = _room(size);
    final right = size.width - padding.right - 8 - childSize.width;
    return Offset(
      whole(
        (room.center.dx - childSize.width / 2).clamp(
          padding.left + 8,
          right < padding.left + 8 ? padding.left + 8 : right,
        ),
      ),
      whole(room.top),
    );
  }

  @override
  bool shouldRelayout(_HungDelegate oldDelegate) =>
      window != oldDelegate.window ||
      padding != oldDelegate.padding ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

class _SheetScope extends InheritedWidget {
  const _SheetScope({
    required this.animation,
    required this.phase,
    required super.child,
  });

  final Animation<double> animation;
  final double phase;

  @override
  bool updateShouldNotify(_SheetScope oldWidget) =>
      animation != oldWidget.animation || phase != oldWidget.phase;
}

/// The stripes and the shadow of a sheet, round [child].
class MacOsXSheetSurface extends StatelessWidget {
  /// A sheet with [child].
  const MacOsXSheetSurface({super.key, required this.child});

  /// The content.
  final Widget child;

  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .5, down: 4.2, soft: 2.8, radius: 3),
  ]);

  /// Whether [context] is in a [showMacOsXSheet].
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SheetScope>() != null;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SheetScope>()!;
    final MacOsXColors(:ground, :isDark) = MacOsXTheme.of(context).colors;
    final from = scope.phase.round() % ground.length;
    return AnimatedBuilder(
      animation: scope.animation,
      builder: (context, child) => MacOsXPaint(
        painter: (canvas) {
          final width = canvas.size.width, height = canvas.size.height;
          // Its shadow comes when it hangs still.
          if (scope.animation.isCompleted) {
            canvas.shadow(0, 0, width, height, _shadow);
          }
        },
        foregroundPainter: isDark
            ? macOsXEdge
            : (canvas) => canvas
                ..rect(0, 0, canvas.size.width, 1, const Color(0x0D000000))
                ..rect(0, 1, canvas.size.width, 1, const Color(0x08000000)),
        child: child,
      ),
      child: MacOsXStripes(
        colors: [
          for (final color in [...ground.skip(from), ...ground.take(from)])
            color.withValues(alpha: isDark ? .95 : .89),
        ],
        child: child,
      ),
    );
  }
}
