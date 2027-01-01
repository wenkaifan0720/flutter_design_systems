import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'select.dart';

/// Shows toasts above the pages of an app. A [HyperApp] has one already.
///
/// {@category Feedback}
class HyperToaster extends StatelessWidget {
  /// Shows toasts above [child].
  const HyperToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// The style of each toast, over [HyperThemeData.toastStyle]: the panel, the
  /// text, the icon, the corners and the space inside.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: hyperOpeningMotion,
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
    constraints: const BoxConstraints(maxWidth: 420),
    gap: 8,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  static final Animatable<double> _arrival = CurveTween(
    curve: const Interval(0, 0.5),
  );

  final RawToastDetails details;
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final title =
        toast.titleWidget ?? (toast.title == null ? null : Text(toast.title!));
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final run = details.runAction;
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    final piece = HyperGround(
      kind: HyperGroundKind.glass,
      child: part.surface(
        HyperFace(
          fill: c.menu,
          edge: part.floatEdge,
          edgeWidth: part.floatEdge == null ? 0 : 1,
          material: HyperMaterial.glass,
          radius: 18,
          smooth: HyperFace.soft,
          lift: HyperLift.high,
        ),
        washes: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: part.padding(
              // The action's word ends as far from the edge as the message
              // begins, its own room counted.
              EdgeInsetsDirectional.fromSTEB(
                18,
                9,
                action == null ? 18 : 9.6,
                9,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        DefaultTextStyle(
                          style: part.text(type.bodyStrong, part.ink(c.ink)),
                          child: title,
                        ),
                      DefaultTextStyle(
                        style: title == null
                            ? part.text(
                                type.body.copyWith(
                                  fontSize: 15,
                                  height: 20 / 15,
                                ),
                                part.ink(c.ink),
                              )
                            : type.secondary,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        child: toast.messageWidget ?? Text(toast.message),
                      ),
                    ],
                  ),
                ),
                if (action != null && run != null) ...[
                  const SizedBox(width: 12),
                  HyperButton.text(
                    size: HyperButtonSize.small,
                    style: const HyperStyle(
                      textStyle: WidgetStatePropertyAll(
                        TextStyle(
                          fontSize: 15,
                          height: 20 / 15,
                          leadingDistribution: TextLeadingDistribution.even,
                        ),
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
      ),
    );
    return Semantics(
      // It is swiped away or goes by itself; a screen reader closes it so.
      onDismiss: details.dismiss,
      child: AnimatedBuilder(
        animation: details.animation,
        builder: (context, child) {
          final t = details.animation.value;
          return Transform.translate(
            offset: Offset(0, moves ? 24 * (1 - t) : 0),
            child: Transform.scale(
              scale: moves ? 0.96 + 0.04 * t : 1,
              child: child,
            ),
          );
        },
        child: HyperFading(
          opacity: details.animation.drive(_arrival),
          child: piece,
        ),
      ),
    );
  }
}

/// Shows [message] at the bottom of the page for four seconds, or for ten with
/// an action. With [persist] it stays until it is closed. A screen reader reads
/// it.
///
/// ```dart
/// showHyperToast(
///   context,
///   const Text('Task deleted'),
///   actionLabel: const Text('Undo'),
///   onAction: restore,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showHyperToast(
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
