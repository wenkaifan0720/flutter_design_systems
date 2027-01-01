import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';

/// Shows toasts over [child], one after the other. They wait while the pointer
/// or the focus is on them, a swipe or Escape closes them, and a screen reader
/// reads them.
///
/// [StreamlineHost] already has one for the whole app.
///
/// {@category Feedback}
class StreamlineToaster extends StatelessWidget {
  /// A toaster for [child].
  const StreamlineToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Its style, over [StreamlineThemeData.toastStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    padding: const EdgeInsets.all(16),
    constraints: const BoxConstraints(maxWidth: 440),
    gap: 12,
    toastBuilder: (context, details) => dressed(context, [
      style,
      StreamlineTheme.of(context).toastStyle,
    ], (_) => _Toast(details)),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details);

  final RawToastDetails details;

  @override
  Widget build(BuildContext context) {
    final outer = StreamlineTheme.of(context);
    // The panel is dark glass in light and dark mode: its words and keys are
    // the dark theme's.
    final theme = outer.copyWith(colors: const StreamlineColors.dark());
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
          child: StreamlinePaint(
            painter: _Panel(m, focus),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 8, 6),
                child: Row(
                  // As wide as its words need, up to the toaster's greatest width.
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamlinePaint(
                      size: const Size.square(20),
                      painter: _Lamp(m, c.teal),
                    ),
                    const Gap(10),
                    // The action stands on the line of the words, and in the middle of
                    // several.
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment:
                            title == null && !t.message.contains('\n')
                            ? CrossAxisAlignment.baseline
                            : CrossAxisAlignment.center,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: _MidLine(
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
                                        ? theme.textTheme.label
                                        : theme.textTheme.small,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    child: t.messageWidget ?? Text(t.message),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (action != null && run != null) ...[
                            const Gap(10),
                            StreamlineButton.text(
                              onPressed: run,
                              small: true,
                              child: action,
                            ),
                          ],
                        ],
                      ),
                    ),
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

class _Panel extends CustomPainter {
  _Panel(this.m, this.focus);

  final Metal m;
  final double focus;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, m.corner(28));
    if (focus > 0) m.footLamp(c, r, focus);
    final face = m.bezel(c, r, 3, shadow: 1.5);
    if (focus > 0) m.rimLamp(c, r, face, focus);
    c.rrect(face, Ink(m.colors.slot));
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

/// Shows a toast with [message] in the nearest [StreamlineToaster].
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
