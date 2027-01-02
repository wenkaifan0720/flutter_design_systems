import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'frame.dart';
import 'icon.dart';

/// Shows the messages of [showMacOs9Toast] over the pages of an app. A
/// [MacOs9App] and a [MacOs9Host] have one already.
///
/// {@category Status}
class MacOs9Toaster extends StatelessWidget {
  /// Shows messages over [child].
  const MacOs9Toaster({super.key, this.style, required this.child});

  /// The style of the messages, over [MacOs9ThemeData.toastStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

  /// The app's pages.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    return RawToaster(
      // A window is there at once.
      motion: RawMotion.none,
      alignment: AlignmentDirectional.bottomEnd,
      padding: EdgeInsets.all(grid.size(touched ? 9 : 6)),
      gap: grid.size(4),
      constraints: BoxConstraints(maxWidth: grid.size(touched ? 360 : 300)),
      toastBuilder: (context, details) =>
          _Window(details: details, style: style),
      child: child,
    );
  }
}

/// Shows [message] in a small window at the bottom of the page, for four seconds
/// or, with an action, for ten. With [persist] it stays until it is closed.
///
/// A screen reader reads it. Don't use it for something that the user has to
/// answer: that is a [MacOs9Alert].
///
/// ```dart
/// showMacOs9Toast(
///   context,
///   const Text('Print attendance sheets'),
///   title: const Text('Task done'),
///   actionLabel: const Text('Undo'),
///   onAction: reopen,
/// );
/// ```
///
/// {@category Status}
RawToastController showMacOs9Toast(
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

// A small window over the others, with dots in its title bar.
class _Window extends StatelessWidget {
  const _Window({required this.details, required this.style});

  final RawToastDetails details;
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf([style, theme.toastStyle], const {});
    final ground =
        look.backgroundColor ??
        (c.isDark ? const Color(0xFF4A4630) : const Color(0xFFFFFFCC));
    final ink =
        look.foregroundColor ??
        (c.isDark ? const Color(0xFFFFF4C0) : const Color(0xFF000000));
    final toast = details.toast;
    final title = toast.titleWidget;
    final action = toast.actionWidget;
    final run = details.runAction;
    final times = macOs9TimesOf(context, theme.textTheme.body);
    final disc = (touched ? 26 : 20) * times;
    final box = 13 * times, bar = box + 6;
    final text = macOs9Label(
      toast.messageWidget ?? Text(toast.message),
      style: look.text(theme.textTheme.caption),
      color: ink,
      maxLines: null,
    );
    final body = macOs9Padding(
      context,
      MacOs9Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacOs9Paint(
            size: (disc, disc),
            painter: (canvas) => _paintDisc(canvas, c, disc, times),
          ),
          Flexible(
            child: macOs9Padding(
              context,
              title == null
                  ? text
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        macOs9Label(
                          title,
                          style: look.text(theme.textTheme.body),
                          color: ink,
                          maxLines: null,
                        ),
                        macOs9Padding(context, text, top: 1),
                      ],
                    ),
              start: 10,
            ),
          ),
          if (action != null && run != null)
            macOs9Padding(
              context,
              MacOs9Button(
                onPressed: run,
                style: MacOs9Style(
                  minimumSize: WidgetStatePropertyAll(
                    Size(grid.size(58), grid.size(touched ? 28 : 20)),
                  ),
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(
                      horizontal: grid.size(10),
                      vertical: grid.size(2),
                    ),
                  ),
                  textStyle: WidgetStatePropertyAll(macOs9SmallTitle(context)),
                ),
                child: action,
              ),
              start: 12,
            ),
        ],
      ),
      start: 10,
      top: touched ? 10 : 6,
      end: 10,
      bottom: touched ? 10 : 6,
    );
    return Semantics(
      onDismiss: details.dismiss,
      child: MacOs9Paint(
        painter: (canvas) => _paintWindow(
          canvas,
          c,
          bar,
          ground,
          // The dots begin after the box.
          start: box + 10,
          focused: details.focused,
        ),
        child: Stack(
          children: [
            macOs9Padding(
              context,
              body,
              start: 6,
              top: bar + 1,
              end: 9,
              bottom: 9,
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              child: RawTapTargetPadding(
                alignment: AlignmentDirectional.topStart,
                child: macOs9Padding(
                  context,
                  MacOs9TitleBox.close(
                    onPressed: details.dismiss,
                    times: times,
                  ),
                  start: 5,
                  top: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _paintWindow(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int bar,
  Color ground, {
  required int start,
  required bool focused,
}) {
  final s = c.shades;
  final w = canvas.width - 3, h = canvas.height - 3;
  final shadow = Color.fromRGBO(0, 0, 0, c.isDark ? .53 : .33);
  canvas
    ..rect(w, 3, 3, h, shadow)
    ..rect(3, h, w - 3, 3, shadow)
    ..rect(0, 0, w, h, s[0])
    ..rect(1, 1, w - 2, h - 2, c.frame)
    ..rect(1, 1, w - 3, 1, s[15])
    ..rect(1, 1, 1, h - 3, s[15])
    ..rect(w - 2, 2, 1, h - 3, s[9])
    ..rect(2, h - 2, w - 3, 1, s[9]);
  for (var y = 5; y + 2 < bar; y += 3) {
    for (var x = start + (y.isEven ? 2 : 0); x < w - 8; x += 4) {
      canvas
        ..rect(x, y, 1, 1, s[15])
        ..rect(x + 1, y + 1, 1, 1, s[7]);
    }
  }
  canvas
    ..rect(5, bar, w - 10, h - bar - 5, s[0])
    ..rect(6, bar + 1, w - 12, h - bar - 7, ground);
  if (!focused) return;
  for (var i = 0; i < 2; i++) {
    canvas.outline(
      6 + i,
      bar + 1 + i,
      w - 12 - 2 * i,
      h - bar - 7 - 2 * i,
      c.focus,
    );
  }
}

// A disc of [size] pixels in the accent, with a tick.
void _paintDisc(MacOs9Canvas canvas, MacOs9Colors c, int size, int times) {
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
        far > (round - 1.3) * (round - 1.3) ? c.shades[0] : c.highlight,
      );
    }
  }
  final tick = MacOs9Icons.check.picture;
  canvas.picture(
    tick,
    (size - tick.width * times) ~/ 2,
    (size - tick.height * times) ~/ 2,
    c,
    color: const Color(0xFFFFFFFF),
    times: times,
  );
}
