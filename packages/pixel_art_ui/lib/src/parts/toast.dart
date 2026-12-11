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

/// The toaster [PixelHost] puts over an app: toasts stack at the foot of the
/// screen, step in and out (no fade), pause under a pointer or focus, and F6
/// reaches them from the keyboard.
///
/// {@category Feedback}
class PixelToaster extends StatelessWidget {
  /// Toasts over [child].
  const PixelToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides, over [PixelThemeData.toastStyle], for every toast: the
  /// window (`backgroundColor`, or a whole `PixelStyleSlots.ramp`;
  /// `sideColor` its frame), the words (`foregroundColor`), the glyph
  /// (`iconColor`) and the room inside (`padding`, 8, 6, 4, 6 art pixels
  /// of its own).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `padding` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return RawToaster(
      motion: PixelTheme.of(context).motion.travel(3),
      padding: EdgeInsets.all(grid.art(8)),
      constraints: BoxConstraints(maxWidth: grid.art(220)),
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
    final drop = theme.effects.light ? 2 : 0;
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
              effects: theme.effects,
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
                  Expanded(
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
                  if (action != null && run != null) ...[
                    const PixelGapX(4),
                    PixelButton.text(onPressed: run, child: action),
                  ],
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

/// Shows a toast at the foot of the screen: [message] (under a [title]),
/// with an [actionLabel] button calling [onAction]. It leaves after
/// [duration] (4 s, or 10 s with an action), unless [persist].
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

/// Pixel's motion for a part that travels [frames] frames.
RawMotion pixelTravel(BuildContext context, int frames) =>
    PixelTheme.of(context).motion.travel(frames);

/// The stepped motion every Pixel overlay uses.
const PixelMotion pixelOverlayMotion = PixelMotion.standard;
