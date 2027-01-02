import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';
import 'unroll.dart';

/// Shows the messages of [showWin95Toast] over the pages of an app. A
/// [Win95App] and a [Win95Host] have one already.
///
/// {@category Status}
class Win95Toaster extends StatelessWidget {
  /// Shows messages over [child].
  const Win95Toaster({super.key, this.style, required this.child});

  /// The style of the messages, over [Win95ThemeData.toastStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  /// The app's pages.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    return RawToaster(
      motion: win95MotionOf(context),
      alignment: touched
          ? AlignmentDirectional.bottomCenter
          : AlignmentDirectional.bottomEnd,
      padding: EdgeInsets.all(grid.size(touched ? 7 : 4)),
      gap: grid.size(2),
      constraints: BoxConstraints(maxWidth: grid.size(touched ? 360 : 300)),
      toastBuilder: (context, details) =>
          _Balloon(details: details, style: style),
      child: child,
    );
  }
}

/// Shows [message] in a balloon at the bottom of the page, for four seconds or,
/// with an action, for ten. With [persist] it stays until it is closed.
///
/// A press on it closes it, and a screen reader reads it. Don't use it for
/// something that the user has to answer: that is a [Win95MessageBox].
///
/// ```dart
/// showWin95Toast(
///   context,
///   const Text('Print attendance sheets'),
///   title: const Text('Task done'),
///   actionLabel: const Text('Undo'),
///   onAction: reopen,
/// );
/// ```
///
/// {@category Status}
RawToastController showWin95Toast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  VoidCallback? onAction,
  String? semanticLabel,
  Duration? duration,
  bool persist = false,
}) {
  String? words(Widget? text) =>
      text is Text ? text.data ?? text.textSpan?.toPlainText() : null;
  return RawToaster.of(context).show(
    RawToast(
      message: semanticLabel ?? words(message) ?? '',
      title: words(title),
      actionLabel: actionLabel == null ? null : words(actionLabel) ?? '',
      onAction: onAction,
      duration: persist
          ? null
          : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
      messageWidget: message,
      titleWidget: title,
      actionWidget: actionLabel,
    ),
  );
}

// A balloon with a point below the newest one.
class _Balloon extends StatelessWidget {
  const _Balloon({required this.details, required this.style});

  final RawToastDetails details;
  final Win95Style? style;

  // How far the point reaches below the balloon, and its shadow to the end and
  // below.
  static const int _point = 11, _shadow = 3;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.toastStyle], const {});
    final ink = look.foregroundColor ?? c.onTooltip;
    final frame = c.isDark ? c.light : c.darkShadow;
    final toast = details.toast;
    final title = toast.titleWidget;
    final action = toast.actionWidget;
    final run = details.runAction;
    final side = touched ? 12 : 8;
    final times = win95TimesOf(context, theme.textTheme.title);
    final disc = (touched ? 18 : 15) * times;
    final gap = touched ? 8 : 6;
    final text = win95Label(
      context,
      toast.messageWidget ?? Text(toast.message),
      style: look.text(theme.textTheme.caption),
      color: ink,
      maxLines: null,
    );
    final words = title == null
        ? text
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Win95Paint(
                    size: (disc, disc),
                    painter: (canvas) => _info(canvas, disc, times),
                  ),
                  Flexible(
                    child: win95Padding(
                      context,
                      win95Label(
                        context,
                        title,
                        style: look.text(theme.textTheme.title),
                        color: ink,
                        maxLines: null,
                      ),
                      start: gap,
                    ),
                  ),
                ],
              ),
              win95Padding(
                context,
                text,
                start: disc + gap,
                top: touched ? 4 : 2,
              ),
            ],
          );
    final body = Semantics(
      onDismiss: details.dismiss,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: details.dismiss,
        child: Win95Paint(
          painter: (canvas) => _draw(
            canvas,
            look.backgroundColor ?? c.tooltip,
            frame,
            atEnd: !touched,
            pointed: details.isNewest,
          ),
          foregroundPainter: (canvas) {
            if (!details.focused) return;
            canvas.dots(
              3,
              3,
              canvas.width - _shadow - 6,
              canvas.height - _point - 6,
              ink,
            );
          },
          child: win95Padding(
            context,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: words),
                if (action != null && run != null)
                  win95Padding(
                    context,
                    Win95Link(
                      onPressed: run,
                      // As large as the words beside it.
                      style: Win95Style.from(
                        textStyle: look.text(theme.textTheme.caption),
                      ),
                      child: action,
                    ),
                    start: 12,
                  ),
              ],
            ),
            start: side,
            top: touched ? 10 : 6,
            end: side + _shadow,
            bottom: (touched ? 10 : 7) + _point,
          ),
        ),
      ),
    );
    return Win95Unroll(
      animation: details.animation,
      from: () => Alignment.bottomCenter,
      child: body,
    );
  }

  static void _draw(
    Win95Canvas canvas,
    Color ground,
    Color frame, {
    required bool atEnd,
    required bool pointed,
  }) {
    final w = canvas.width - _shadow, h = canvas.height - _point;
    const shade = Color(0x40000000);
    canvas
      ..rect(w, _shadow, _shadow, h, shade)
      ..rect(_shadow, h, w - _shadow, _shadow, shade)
      ..rect(1, 0, w - 2, h, frame)
      ..rect(0, 1, w, h - 2, frame)
      ..rect(1, 1, w - 2, h - 2, ground);
    if (!pointed) return;
    final x = atEnd ? w - 32 : w ~/ 2 - 6;
    for (var i = 0; i <= _point; i++) {
      canvas
        ..rect(x, h - 1 + i, 13 - i, 1, frame)
        ..rect(x + 1, h - 1 + i, 11 - i, 1, ground);
    }
  }

  // A blue disc of [size] pixels with an i.
  static void _info(Win95Canvas canvas, int size, int times) {
    final own = size ~/ times;
    final middle = (own - 1) / 2, round = own / 2;
    for (var y = 0; y < own; y++) {
      for (var x = 0; x < own; x++) {
        final dx = x - middle, dy = y - middle;
        final far = dx * dx + dy * dy;
        if (far > round * round) continue;
        canvas.rect(
          x * times,
          y * times,
          times,
          times,
          far > (round - 1.1) * (round - 1.1)
              ? const Color(0xFF000000)
              : const Color(0xFF0000C0),
        );
      }
    }
    const white = Color(0xFFFFFFFF);
    final start = (own - 2) ~/ 2, width = own.isEven ? 2 : 3;
    canvas
      ..rect(start * times, 3 * times, width * times, 2 * times, white)
      ..rect(
        start * times,
        7 * times,
        width * times,
        (own - 11) * times,
        white,
      );
  }
}
