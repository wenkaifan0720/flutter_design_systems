import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'focus.dart';

/// The place where toasts show, at the bottom of the screen. [PixelHost] has
/// one.
///
/// The key F6 moves the focus to the toasts.
///
/// {@category Feedback}
class PixelToaster extends StatelessWidget {
  /// Toasts over [child].
  const PixelToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Its style, over [PixelThemeData.toastStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `padding` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return RawToaster(
      motion: PixelTheme.of(context).motion.travel(3),
      padding: EdgeInsets.all(grid.art(8)),
      constraints: BoxConstraints(maxWidth: grid.art(220)),
      gap: grid.art(4),
      toastBuilder: (context, details) => _Toast(details, style),
      child: child,
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final words = RawWidgetsLocalizations.of(context);
    final title = t.titleWidget ?? (t.title == null ? null : Text(t.title!));
    final action =
        t.actionWidget ?? (t.actionLabel == null ? null : Text(t.actionLabel!));
    final run = details.runAction;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf(
      [style, theme.toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelInsetsFor(Directionality.of(context), 8, 6, 4, 6);
    final drop = look.relief(theme.relief).drop;
    // Steps in: the window shows when the travel is a third done, whole.
    return AnimatedBuilder(
      animation: details.animation,
      builder: (context, child) =>
          details.animation.value < 0.34 ? const SizedBox.shrink() : child!,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: PixelFocusMark(
          shown: details.focused,
          child: PixelPaint(
            painter: (canvas) => canvas.window(
              colors: c,
              effects: look.relief(theme.relief),
              ramp: look.ramp(c.surface),
              edge: look.sideColor,
              double: true,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                grid.art(room.left),
                grid.art(room.top),
                grid.art(room.right),
                grid.art(room.bottom + drop),
              ),
              child: Row(
                children: [
                  PixelIcon(PixelIcons.info, color: look.glyph(c.fill.shade)),
                  const PixelGapX(4),
                  // The action stands on the line of the words, and in the middle of
                  // several.
                  Expanded(
                    child: Row(
                      crossAxisAlignment:
                          title == null && !t.message.contains('\n')
                          ? CrossAxisAlignment.baseline
                          : CrossAxisAlignment.center,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: _MidLine(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (title != null)
                                  pixelLabel(
                                    title,
                                    style: theme.textTheme.title,
                                    color: look.words(c.text),
                                  ),
                                pixelLabel(
                                  t.messageWidget ?? Text(t.message),
                                  style: theme.textTheme.body,
                                  color: look.words(
                                    title == null ? c.text : c.textMuted,
                                  ),
                                  maxLines: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (action != null && run != null) ...[
                          const PixelGapX(4),
                          PixelButton.text(onPressed: run, child: action),
                        ],
                      ],
                    ),
                  ),
                  const PixelGapX(2),
                  PixelIconButton(
                    icon: const PixelIcon(PixelIcons.close),
                    semanticLabel: words.closeButtonLabel,
                    flat: true,
                    onPressed: details.dismiss,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The text of a toast, which its action lines up with. Of several lines, the
/// middle counts.
class _MidLine extends SingleChildRenderObjectWidget {
  const _MidLine({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMidLine();
}

class _RenderMidLine extends RenderProxyBox {
  /// How far the middle of a text of [height] is below that of its first line.
  double _down(double height) =>
      (height - child!.getMinIntrinsicHeight(double.infinity)) / 2;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final first = super.computeDistanceToActualBaseline(baseline);
    return first == null ? null : first + _down(size.height);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final first = super.computeDryBaseline(constraints, baseline);
    return first == null
        ? null
        : first + _down(getDryLayout(constraints).height);
  }
}

/// Shows [message] at the bottom of the screen for [duration], with an optional
/// button [actionLabel] that calls [onAction].
///
/// It stays four seconds by default and ten with a button, or with [persist]
/// until it is closed.
///
/// ```dart
/// showPixelToast(context, const Text('Book saved'), actionLabel: const Text('Undo'), onAction: undo)
/// ```
///
/// {@category Feedback}
RawToastController showPixelToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) {
  String? words(Widget? w) =>
      w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;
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

/// An animation in [frames] steps, with the timing of the theme.
RawMotion pixelTravel(BuildContext context, int frames) =>
    PixelTheme.of(context).motion.travel(frames);

/// The timing of Pixel's menus and dialogs.
const PixelMotion pixelOverlayMotion = PixelMotion.standard;
