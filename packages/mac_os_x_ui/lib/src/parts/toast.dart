import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// Shows the messages of [showMacOsXToast] over the pages of an app. A
/// [MacOsXApp] and a [MacOsXHost] have one already.
///
/// {@category Status}
class MacOsXToaster extends StatelessWidget {
  /// Shows messages over [child].
  const MacOsXToaster({super.key, this.style, required this.child});

  /// The style of the messages, over [MacOsXThemeData.toastStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOsXStyle? style;

  /// The app's pages.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final touched = MacOsXTheme.isTouched(context);
    return RawToaster(
      motion: RawMotionPolicy.of(context).reduceMotion
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 160),
              reverseDuration: Duration(milliseconds: 260),
              curve: Curves.easeOut,
            ),
      alignment: touched
          ? AlignmentDirectional.bottomCenter
          : AlignmentDirectional.bottomEnd,
      padding: EdgeInsets.all(touched ? 20 : 16),
      gap: 8,
      constraints: BoxConstraints(maxWidth: touched ? 400 : 340),
      toastBuilder: (context, details) =>
          _Message(details: details, style: style),
      child: child,
    );
  }
}

/// Shows [message] on a dark panel at the foot of the page, for four seconds or,
/// with an action, for ten. With [persist] it stays until it is closed.
///
/// A press on it closes it, and a screen reader reads it. Don't use it for
/// something that the user has to answer: that is a [MacOsXAlert].
///
/// ```dart
/// showMacOsXToast(
///   context,
///   const Text('Everybody on it has been told.'),
///   title: const Text('Task done'),
///   icon: const MacOsXIcon(MacOsXIcons.done),
///   actionLabel: const Text('Undo'),
///   onAction: reopen,
/// );
/// ```
///
/// {@category Status}
RawToastController showMacOsXToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? icon,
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
      data: icon,
      messageWidget: message,
      titleWidget: title,
      actionWidget: actionLabel,
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.details, required this.style});

  final RawToastDetails details;
  final MacOsXStyle? style;

  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .45, down: 4, soft: 5, radius: 14),
  ], corner: 14);

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final touched = MacOsXTheme.isTouched(context);
    final look = RawStyleOf([style, theme.toastStyle], const {});
    final ink = look.foregroundColor ?? const Color(0xFFFFFFFF);
    final toast = details.toast;
    final title = toast.titleWidget;
    final action = toast.actionWidget;
    final run = details.runAction;
    final text = macOsXLabel(
      toast.messageWidget ?? Text(toast.message),
      style: theme.textTheme.caption.merge(look.textStyle),
      color: title == null ? ink : ink.withValues(alpha: ink.a * .88),
      maxLines: null,
    );
    final body = Semantics(
      onDismiss: details.dismiss,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: details.dismiss,
        child: MacOsXPaint(
          minSize: const Size(0, 44),
          painter: (canvas) {
            final Size(:width, :height) = canvas.size;
            final box = const BorderRadius.all(Radius.circular(14))
                .toRRect(Offset.zero & canvas.size);
            canvas
              ..shadow(0, 0, width, height, _shadow)
              ..canvas.drawRRect(
                box,
                Paint()
                  ..color =
                      look.backgroundColor ??
                      canvas.either(
                        const Color(0xF222252D),
                        const Color(0xF74A4E58),
                      ),
              )
              ..canvas.drawRRect(
                box.deflate(.5),
                Paint()
                  ..style = PaintingStyle.stroke
                  ..color = const Color(0x24FFFFFF),
              );
            if (details.focused) {
              canvas.ring(
                0,
                0,
                width,
                height,
                MacOsXRing(theme.colors.focus, radius: 14),
              );
            }
          },
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              14,
              10,
              action == null ? 16 : 10,
              11,
            ),
            child: Row(
              mainAxisSize: touched ? MainAxisSize.max : MainAxisSize.min,
              spacing: 12,
              children: [
                if (toast.data case final Widget icon)
                  SizedBox.square(
                    dimension: touched ? 32 : 24,
                    child: FittedBox(child: icon),
                  ),
                Flexible(
                  fit: touched ? FlexFit.tight : FlexFit.loose,
                  child: title == null
                      ? text
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            macOsXLabel(
                              title,
                              style: theme.textTheme.heading.merge(
                                look.textStyle,
                              ),
                              color: ink,
                              maxLines: null,
                            ),
                            text,
                          ],
                        ),
                ),
                if (action != null && run != null)
                  MacOsXButton(
                    onPressed: run,
                    style: MacOsXStyle(
                      minimumSize: WidgetStatePropertyAll(
                        Size(touched ? 66 : 58, 0),
                      ),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.fromLTRB(14, 2, 14, 3),
                      ),
                    ),
                    child: action,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: details.animation,
      builder: (context, child) =>
          Opacity(opacity: details.animation.value.clamp(0, 1), child: child),
      child: body,
    );
  }
}
