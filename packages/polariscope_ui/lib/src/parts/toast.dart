import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';

/// Shows toasts over [child].
///
/// A [PolariscopeHost] has one already. Open a toast with
/// [showPolariscopeToast].
///
/// {@category Feedback}
class PolariscopeToaster extends StatelessWidget {
  /// Toasts over [child].
  const PolariscopeToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Its style, over [PolariscopeThemeData.toastStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    padding: const EdgeInsets.all(16),
    constraints: const BoxConstraints(maxWidth: 420),
    gap: 12,
    toastBuilder: (context, details) => dressed(
      context,
      [style, PolariscopeTheme.of(context).toastStyle],
      (context) => _Toast(details),
      ground: DressedGround.plate,
    ),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details);

  final RawToastDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final words = RawWidgetsLocalizations.of(context);
    final title = t.titleWidget ?? (t.title == null ? null : Text(t.title!));
    final action =
        t.actionWidget ?? (t.actionLabel == null ? null : Text(t.actionLabel!));
    final run = details.runAction;
    final said = title == null
        ? theme.textTheme.body
        : theme.textTheme.small.copyWith(color: c.inkSoft);
    return SlideTransition(
      position: details.animation.drive(
        Tween(begin: const Offset(0, 0.35), end: Offset.zero),
      ),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Moulding(
          mould: Mould(
            ground: c.raised,
            radius: theme.shapes.control,
            plate: true,
          ),
          focused: details.focused,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          relieved(title, theme.textTheme.label),
                        relieved(
                          t.messageWidget ?? Text(t.message),
                          said,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                  if (action != null && run != null) ...[
                    const Gap(8),
                    // On one line with the words, and as large as they are.
                    PolariscopeButton.text(
                      onPressed: run,
                      small: true,
                      style: PolariscopeStyle(
                        textStyle: WidgetStatePropertyAll(
                          TextStyle(
                            fontSize: said.fontSize,
                            height: said.height,
                            leadingDistribution: TextLeadingDistribution.even,
                          ),
                        ),
                      ),
                      child: action,
                    ),
                  ],
                  const Gap(4),
                  PolariscopeIconButton(
                    icon: const PolariscopeIcon(PolariscopeIcons.close),
                    semanticLabel: words.closeButtonLabel,
                    flat: true,
                    small: true,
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

/// Shows [message] for a short time, with an optional button [actionLabel] that
/// calls [onAction].
///
/// It stays for four seconds, or ten with a button, unless you set [duration].
/// With [persist] it stays until it is closed.
///
/// ```dart
/// showPolariscopeToast(context, const Text('Saved'))
/// ```
///
/// {@category Feedback}
RawToastController showPolariscopeToast(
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
