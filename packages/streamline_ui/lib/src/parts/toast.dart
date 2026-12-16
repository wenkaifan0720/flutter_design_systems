import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// Shows Streamline toasts over [child]: ui_core's toaster (a queue, timers
/// that pause on hover and focus, swipe and Escape to dismiss, a screen
/// reader's announcement) painting each toast as an indicator panel: dark
/// glass in a chrome bezel, a lamp and a line.
///
/// [StreamlineHost] puts one over every app.
///
/// {@category Feedback}
class StreamlineToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const StreamlineToaster({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToaster(
    padding: const EdgeInsets.all(16),
    constraints: const BoxConstraints(maxWidth: 440),
    toastBuilder: (context, details) => _Toast(details),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details);

  final RawToastDetails details;

  @override
  Widget build(BuildContext context) {
    final outer = StreamlineTheme.of(context);
    // The panel is dark glass by day and by night: its words and keys are
    // the night's.
    final theme = outer.copyWith(colors: const StreamlineColors.night());
    final m = Metal(theme);
    final c = theme.colors;
    final t = details.toast;
    final words = RawWidgetsLocalizations.of(context);
    final title = t.titleWidget ?? (t.title == null ? null : Text(t.title!));
    final action =
        t.actionWidget ?? (t.actionLabel == null ? null : Text(t.actionLabel!));
    final run = details.runAction;
    final focus = details.focused ? 1.0 : 0.0;
    return SlideTransition(
      position: details.animation.drive(
        Tween(begin: const Offset(0, 0.35), end: Offset.zero),
      ),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: StreamlineTheme(
          data: theme,
          child: CustomPaint(
            painter: _Panel(m, focus),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 8, 6),
                child: Row(
                  children: [
                    CustomPaint(
                      size: const Size.square(20),
                      painter: _Lamp(m, c.teal),
                    ),
                    const Gap(10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (title != null)
                            DefaultTextStyle.merge(
                              style: theme.textTheme.label,
                              child: title,
                            ),
                          DefaultTextStyle.merge(
                            style: title == null
                                ? theme.textTheme.body.copyWith(fontSize: 14.5)
                                : theme.textTheme.small,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            child: t.messageWidget ?? Text(t.message),
                          ),
                        ],
                      ),
                    ),
                    if (action != null && run != null) ...[
                      const Gap(6),
                      StreamlineButton.text(
                        onPressed: run,
                        small: true,
                        child: action,
                      ),
                    ],
                    StreamlineIconButton(
                      icon: const StreamlineIcon(StreamlineIcons.close),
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
      ),
    );
  }
}

class _Panel extends CustomPainter {
  _Panel(this.m, this.focus);

  final Metal m;
  final double focus;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, 28);
    if (focus > 0) m.footLamp(c, r, focus);
    final face = m.bezel(c, r, 3, shadow: 1.5);
    if (focus > 0) m.rimLamp(c, r, face, focus);
    c.drawRRect(face, fill(m.colors.slot));
    innerShadowAll(c, face, 2.4, const Color(0x99000000), dy: 1.4);
  }

  @override
  bool shouldRepaint(_Panel old) => old.m != m || old.focus != focus;
}

class _Lamp extends CustomPainter {
  _Lamp(this.m, this.color);

  final Metal m;
  final Color color;

  @override
  void paint(Canvas c, Size s) => m.pilot(c, s.center(Offset.zero), 6, color);

  @override
  bool shouldRepaint(_Lamp old) => old.m != m || old.color != color;
}

/// Shows a toast reading [message] from the nearest [StreamlineToaster].
///
/// ```dart
/// showStreamlineToast(context, const Text('Seat booked'))
/// ```
///
/// {@category Feedback}
RawToastController showStreamlineToast(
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
