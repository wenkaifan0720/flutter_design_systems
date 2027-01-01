import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// Shows toasts above the pages of an app. A [NothingApp] has one already.
///
/// {@category Feedback}
class NothingToaster extends StatelessWidget {
  /// Shows toasts above [child].
  const NothingToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// The style of each toast, over [NothingThemeData.toastStyle]: the panel,
  /// the text, the icon, the corners and the space inside.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: nothingNoteMotion,
    padding:
        NothingTheme.of(context).textTheme.density == NothingDensity.compact
        ? const EdgeInsets.fromLTRB(20, 20, 20, 32)
        : const EdgeInsets.all(20),
    constraints: const BoxConstraints(maxWidth: 440),
    gap: 8,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = NothingPart(
      context,
      [style, NothingTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final c = part.colors;
    final type = part.type;
    final title =
        toast.titleWidget ?? (toast.title == null ? null : Text(toast.title!));
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final run = details.runAction;
    final ink = part.ink(c.page);
    final words = type.reading.copyWith(fontSize: type.label.fontSize! + 1);
    // As wide as its words, in the middle of its place.
    return Center(
      heightFactor: 1,
      child: NothingOpening(
        part: part,
        animation: details.animation,
        from: 0.4,
        face: NothingFace(
          fill: c.ink,
          radius: math.min(part.corners.control, 24),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: part.padding(
              // What is pressed has room of its own round it: its word ends as
              // far from the edge as the message begins.
              EdgeInsetsDirectional.only(
                start: 20,
                end: action != null && run != null || toast.duration == null
                    ? 10
                    : 20,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          DefaultTextStyle(
                            style: part.text(
                              words.copyWith(
                                fontWeight: FontWeight.w500,
                                fontVariations: const [
                                  FontVariation.weight(500),
                                ],
                              ),
                              ink,
                            ),
                            child: title,
                          ),
                        DefaultTextStyle(
                          style: part.text(words, ink),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          child: toast.messageWidget ?? Text(toast.message),
                        ),
                      ],
                    ),
                  ),
                ),
                if (action != null && run != null) ...[
                  const SizedBox(width: 6),
                  _press(
                    context,
                    run,
                    (states) => DefaultTextStyle(
                      style: part.text(
                        words.copyWith(
                          fontWeight: FontWeight.w500,
                          fontVariations: const [FontVariation.weight(500)],
                          decoration: TextDecoration.underline,
                          decorationColor: ink,
                        ),
                        ink,
                      ),
                      child: action,
                    ),
                  ),
                ] else if (toast.duration == null)
                  _press(
                    context,
                    details.dismiss,
                    label: RawWidgetsLocalizations.of(context).closeButtonLabel,
                    (states) => NothingIcon(
                      NothingIcons.close,
                      size: 20,
                      color: part.iconInk(ink),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // What is pressed in it: a word with a line under it, or a cross.
  Widget _press(
    BuildContext context,
    VoidCallback onPressed,
    Widget Function(Set<WidgetState> states) builder, {
    String? label,
  }) {
    final c = NothingTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states, _) {
        final over = states.contains(WidgetState.pressed)
            ? 0.24
            : states.contains(WidgetState.hovered)
            ? 0.14
            : 0.0;
        return NothingPressable(
          child: NothingSurface(
            face: NothingFace(
              fill: c.page.withValues(alpha: over),
              radius: math.min(8, NothingTheme.of(context).corners.control),
              line: states.contains(WidgetState.focused) ? c.page : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: builder(states),
            ),
          ),
        );
      },
    );
  }
}

/// Shows [message] at the bottom of the page for four seconds, or for ten with
/// an action. With [persist] it stays until it is closed. A screen reader reads
/// it.
///
/// ```dart
/// showNothingToast(
///   context,
///   const Text('Task deleted'),
///   actionLabel: const Text('Undo'),
///   onAction: restore,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showNothingToast(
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
