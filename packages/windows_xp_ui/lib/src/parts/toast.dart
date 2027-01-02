import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'link.dart';
import 'panel_looks.dart';
import 'unroll.dart';

/// Shows the messages of [showWinXpToast] over the pages of an app. A
/// [WinXpApp] and a [WinXpHost] have one already.
///
/// {@category Status}
class WinXpToaster extends StatelessWidget {
  /// Shows messages over [child].
  const WinXpToaster({super.key, this.style, required this.child});

  /// The style of the messages, over [WinXpThemeData.toastStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final WinXpStyle? style;

  /// The app's pages.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final window = MediaQuery.sizeOf(context).width;
    final strip = math.min(window, grid.size(600));
    return RawToaster(
      motion: winXpMotionOf(context),
      alignment: touched
          ? AlignmentDirectional.bottomCenter
          : AlignmentDirectional.bottomEnd,
      // The point of a balloon ends on the task bar, above the clock.
      padding: touched
          ? EdgeInsets.zero
          : EdgeInsets.fromLTRB(
              grid.size(6),
              grid.size(6),
              grid.size(6),
              grid.size(26),
            ),
      gap: touched ? 0 : grid.size(2),
      constraints: touched
          ? BoxConstraints.tightFor(width: strip)
          : BoxConstraints(maxWidth: grid.size(300)),
      toastBuilder: (context, details) => touched
          ? _Strip(details: details, style: style, isWide: strip == window)
          : _Balloon(details: details, style: style),
      child: child,
    );
  }
}

/// Shows [message] in a balloon at the corner of the page, or with a finger in a
/// strip at its foot, for four seconds or, with an action, for ten. With
/// [persist] it stays until it is closed.
///
/// A press on it closes it, and a screen reader reads it. Don't use it for
/// something that the user has to answer: that is a [WinXpMessageBox].
///
/// ```dart
/// showWinXpToast(
///   context,
///   const Text('Print attendance sheets'),
///   title: const Text('Task done'),
///   actionLabel: const Text('Undo'),
///   onAction: reopen,
/// );
/// ```
///
/// {@category Status}
RawToastController showWinXpToast(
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

// What a message is made of.
class _Words {
  _Words(
    this.context,
    this.details,
    WinXpStyle? style, {
    required this.disc,
    required this.gap,
  }) : look = WinXpStyleOf([
         style,
         WinXpTheme.of(context).toastStyle,
       ], const {});

  final BuildContext context;
  final RawToastDetails details;
  final WinXpStyleOf look;
  final int disc, gap;

  Color get ground =>
      look.backgroundColor ?? WinXpTheme.of(context).colors.tooltip;
  Color get ink =>
      look.foregroundColor ?? WinXpTheme.of(context).colors.onTooltip;

  // The line round it: black, or what one sees on a dark ground.
  Color get line => WinXpTheme.of(context).colors.isDark
      ? Color.lerp(ground, ink, .45)!
      : ink;

  Widget get sign => WinXpPaint(
    size: (disc, disc),
    painter: (canvas) =>
        canvas.surface(winXpInfoSign(disc), directional: false),
  );

  Widget? get title => switch (details.toast.titleWidget) {
    final title? => winXpLabel(
      context,
      title,
      style: look.text(WinXpTheme.of(context).textTheme.title),
      color: ink,
      maxLines: null,
    ),
    _ => null,
  };

  Widget get message => winXpLabel(
    context,
    details.toast.messageWidget ?? Text(details.toast.message),
    style: look.text(WinXpTheme.of(context).textTheme.caption),
    color: ink,
    maxLines: null,
  );

  // [child] closes the message when it is pressed, and has the dots of the focus.
  Widget closing(Widget child) => Semantics(
    onDismiss: details.dismiss,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: details.dismiss,
      child: child,
    ),
  );
}

// A balloon with a point below the newest one, for a mouse.
class _Balloon extends StatelessWidget {
  const _Balloon({required this.details, required this.style});

  final RawToastDetails details;
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final times = winXpTimesOf(context, WinXpTheme.of(context).textTheme.title);
    final words = _Words(context, details, style, disc: 16 * times, gap: 7);
    final _Words(:line, :ground, :title, :message) = words;
    final action = details.toast.actionWidget, run = details.runAction;
    final text = title == null
        ? message
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  words.sign,
                  Flexible(
                    child: winXpPadding(context, title, start: words.gap),
                  ),
                ],
              ),
              winXpPadding(context, message, top: 5),
            ],
          );
    final body = WinXpPaint(
      painter: (canvas) {
        final w = canvas.width;
        final h = canvas.height - winXpBalloonPoint;
        canvas.surface(
          winXpBalloonLook(line: line, face: ground),
          area: (x: 0, y: 0, w: w, h: h + winXpBubbleShadow),
        );
        if (!details.isNewest) return;
        canvas.surface(
          winXpPointLook(line: line, face: ground),
          area: (
            x: w - 40,
            y: h - 1,
            w: winXpBalloonPoint,
            h: winXpBalloonPoint + 1,
          ),
        );
      },
      foregroundPainter: (canvas) {
        if (!details.focused) return;
        canvas.dots(
          3,
          3,
          canvas.width - 6,
          canvas.height - winXpBalloonPoint - 6,
          (_, _) => words.ink,
        );
      },
      child: winXpPadding(
        context,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: text),
            if (action != null && run != null)
              winXpPadding(
                context,
                WinXpLink(onPressed: run, child: action),
                start: 14,
              ),
          ],
        ),
        start: 10,
        top: 8,
        end: 12,
        bottom: 9 + winXpBalloonPoint,
      ),
    );
    return WinXpFadeIn(
      animation: details.animation,
      child: words.closing(body),
    );
  }
}

// A strip over the whole width, for a finger.
class _Strip extends StatelessWidget {
  const _Strip({
    required this.details,
    required this.style,
    required this.isWide,
  });

  final RawToastDetails details;
  final WinXpStyle? style;

  // Whether it is as wide as the window.
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final c = WinXpTheme.of(context).colors;
    final words = _Words(context, details, style, disc: 24, gap: 12);
    final _Words(:ground, :title, :message) = words;
    final line = Color.lerp(ground, words.ink, c.isDark ? .45 : .5)!;
    final action = details.toast.actionWidget, run = details.runAction;
    final body = WinXpPaint(
      minSize: const (0, 60),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        // Its shadow falls up, on the page.
        for (var i = 1; i <= 4; i++) {
          canvas.rect(
            0,
            -i,
            w,
            1,
            const Color(0xFF14205A).withValues(alpha: .2 - .045 * i),
          );
        }
        canvas
          ..rect(0, 0, w, h, ground)
          ..rect(0, 0, w, 1, line);
        if (isWide) return;
        canvas
          ..rect(0, 0, 1, h, line)
          ..rect(w - 1, 0, 1, h, line);
      },
      foregroundPainter: (canvas) {
        if (!details.focused) return;
        canvas.dots(
          3,
          3,
          canvas.width - 6,
          canvas.height - 6,
          (_, _) => words.ink,
        );
      },
      child: winXpPadding(
        context,
        Row(
          children: [
            words.sign,
            Expanded(
              child: winXpPadding(
                context,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [?title, message],
                ),
                start: words.gap,
                end: 12,
              ),
            ),
            if (action != null && run != null)
              WinXpButton(onPressed: run, child: action),
          ],
        ),
        start: 20,
        top: 10,
        end: 12,
        bottom: 10,
      ),
    );
    return WinXpUnroll(
      animation: details.animation,
      from: () => Alignment.bottomCenter,
      child: words.closing(body),
    );
  }
}
