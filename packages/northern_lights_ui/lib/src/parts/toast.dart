import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart';

/// Shows toasts above the pages of an app. An [AuroraApp] has one already.
///
/// {@category Feedback}
class AuroraToaster extends StatelessWidget {
  /// Shows toasts above [child].
  const AuroraToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// The style of each toast, over [AuroraThemeData.toastStyle]: the light, the
  /// panel, the text, the icon, the corners and the space inside.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: auroraOpeningMotion,
    padding: const EdgeInsets.all(20),
    constraints: const BoxConstraints(maxWidth: 440),
    gap: 12,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).toastStyle],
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
    // As wide as its words, in the middle of its place.
    return Center(
      heightFactor: 1,
      child: AuroraOpening(
        part: part,
        animation: details.animation,
        face: AuroraFace(
          fill: c.float,
          hairline: 0.09,
          radius: 21,
          reach: 0,
          lift: 16,
          flare: part.isPlain
              ? null
              : const AuroraFlare(width: 0.6, height: 18),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(15, 5, 5, 5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AuroraIcon(AuroraIcons.check, color: part.iconInk(c.ink)),
              const SizedBox(width: 9),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        DefaultTextStyle(
                          style: part.text(type.label, part.ink(c.ink)),
                          child: title,
                        ),
                      DefaultTextStyle(
                        style: title == null
                            ? part.text(type.label, part.ink(c.ink))
                            : type.secondary,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        child: toast.messageWidget ?? Text(toast.message),
                      ),
                    ],
                  ),
                ),
              ),
              if (action != null && run != null) ...[
                const SizedBox(width: 10),
                AuroraButton(
                  style: const AuroraStyle(
                    minimumSize: WidgetStatePropertyAll(Size(32, 32)),
                    padding: WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                    ),
                  ),
                  onPressed: run,
                  child: action,
                ),
              ],
              const SizedBox(width: 4),
              AuroraIconButton.plain(
                style: const AuroraStyle(
                  minimumSize: WidgetStatePropertyAll(Size(32, 32)),
                  iconSize: WidgetStatePropertyAll(16),
                ),
                icon: const AuroraIcon(AuroraIcons.close),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .closeButtonLabel,
                onPressed: details.dismiss,
              ),
            ],
          ),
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
/// showAuroraToast(
///   context,
///   const Text('Task deleted'),
///   actionLabel: const Text('Undo'),
///   onAction: restore,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showAuroraToast(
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
