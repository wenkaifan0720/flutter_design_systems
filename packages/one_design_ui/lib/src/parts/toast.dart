import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// Shows toasts above the pages of an app. A [OneApp] has one already.
///
/// {@category Feedback}
class OneToaster extends StatelessWidget {
  /// Shows toasts above [child].
  const OneToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// The style of each toast, over [OneThemeData.toastStyle]: the panel, the
  /// text, the icon, the corners and the space inside.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: OneMotion.fade,
    padding: const EdgeInsets.fromLTRB(31, 12, 31, 32),
    constraints: const BoxConstraints(maxWidth: 420),
    gap: 8,
    toastBuilder: (context, details) => _Toast(details, style),
    child: Builder(
      builder: (context) =>
          _InToaster(toaster: RawToaster.of(context), child: child),
    ),
  );
}

// The app's own toaster for all that is in it: a sheet has one more between,
// which shows nothing (see OneOverBar).
class _InToaster extends InheritedWidget {
  const _InToaster({required this.toaster, required super.child});

  final RawToasterState toaster;

  static RawToasterState of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InToaster>()?.toaster ??
      RawToaster.of(context);

  @override
  bool updateShouldNotify(_InToaster old) => toaster != old.toaster;
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = OnePart(
      context,
      [style, OneTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final line = type.secondary.copyWith(fontSize: 14.7, height: 18.7 / 14.7);
    final title =
        toast.titleWidget ?? (toast.title == null ? null : Text(toast.title!));
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final run = details.runAction;
    // A button's target is as high as the whole note.
    final inset = part.padding(
      action == null || run == null
          ? const EdgeInsets.symmetric(horizontal: 20, vertical: 9)
          : const EdgeInsetsDirectional.only(start: 20, end: 12),
    );
    final piece = part.surface(
      OneFace(fill: c.toast, radius: 24),
      washes: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36.7),
        child: Padding(
          padding: inset,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Padding(
                  // Several lines stay as clear of the edge as one does.
                  padding: EdgeInsets.only(
                    top: math.max(0, 9 - inset.top),
                    bottom: math.max(0, 9 - inset.bottom),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        DefaultTextStyle(
                          style: part.text(
                            oneWeight(line, 600),
                            part.ink(c.onToast),
                          ),
                          child: title,
                        ),
                      DefaultTextStyle(
                        style: part.text(line, part.ink(c.onToast)),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        child: toast.messageWidget ?? Text(toast.message),
                      ),
                    ],
                  ),
                ),
              ),
              if (action != null && run != null) ...[
                const SizedBox(width: 12),
                OneButton.text(
                  size: OneButtonSize.small,
                  style: OneStyle(
                    foregroundColor: WidgetStatePropertyAll(c.onToast),
                    minimumSize: const WidgetStatePropertyAll(Size(0, 28)),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                  onPressed: run,
                  child: action,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      // It is swiped away or goes by itself; a screen reader closes it so.
      onDismiss: details.dismiss,
      child: OneFading(
        opacity: details.animation,
        child: Center(heightFactor: 1, child: piece),
      ),
    );
  }
}

/// Shows [message] at the bottom of the page for four seconds, or for ten with
/// an action. With [persist] it stays until it is closed. A screen reader reads
/// it.
///
/// ```dart
/// showOneToast(
///   context,
///   const Text('Task deleted'),
///   actionLabel: const Text('Undo'),
///   onAction: restore,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showOneToast(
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
  return _InToaster.of(context).show(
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
