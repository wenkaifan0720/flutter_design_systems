import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/shape.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'button.dart';
import 'common.dart';

/// The kind of a toast, which sets its colour and its icon.
///
/// {@category Feedback}
enum SpectrumToastVariant {
  /// Something that happened, in grey and without an icon.
  neutral,

  /// Something to know, in blue.
  informative,

  /// Something that worked, in green.
  positive,

  /// Something that went wrong, in red.
  negative;

  Color _fill(SpectrumColors c) => switch (this) {
    neutral => c.gray[c.isDark ? 500 : 700],
    informative => c.fill(c.informative),
    positive => c.fill(c.positive),
    negative => c.fill(c.negative),
  };

  SpectrumIconData? get _sign => switch (this) {
    neutral => null,
    informative => SpectrumIcons.infoCircle,
    positive => SpectrumIcons.checkmarkCircle,
    negative => SpectrumIcons.alertTriangle,
  };
}

/// Shows the messages of [showSpectrumToast] over the app. A [SpectrumApp] has
/// one already.
///
/// {@category Feedback}
class SpectrumToaster extends StatelessWidget {
  /// A place for messages over [child].
  const SpectrumToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style of the messages, over [SpectrumThemeData.toastStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 400),
      curve: Curves.ease,
      reverseCurve: FlippedCurve(Curves.ease),
      exact: true,
    ),
    constraints: BoxConstraints(
      maxWidth: 336 * SpectrumTheme.of(context).textTheme.scale.factor,
    ),
    gap: 8,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final variant = switch (toast.data) {
      final SpectrumToastVariant own => own,
      _ => SpectrumToastVariant.neutral,
    };
    final ink = part.ink(const Color(0xFFFFFFFF));
    final words = part.text(part.words, ink);
    final glyph = part.look.iconSize ?? part.px(20);
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) *
        (words.height ?? 1);
    final message = toast.messageWidget ?? Text(toast.message);
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final sign = variant._sign;
    final piece = SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: variant._fill(part.colors),
          radius: part.corners.menu,
          elevation: SpectrumElevation.elevated,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.px(56)),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Flexible(
                child: SpectrumWords(
                  style: words,
                  icon: part.iconInk(ink),
                  iconSize: glyph,
                  child: RawWrap(
                    spacing: 24,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      sign == null
                          ? message
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                SpectrumIcon(sign),
                                // Its first line in the middle of the sign.
                                Flexible(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      top: math.max(0, (glyph - line) / 2),
                                    ),
                                    child: message,
                                  ),
                                ),
                              ],
                            ),
                      if (action != null)
                        SpectrumButton(
                          onPressed: details.runAction,
                          variant: SpectrumButtonVariant.secondary,
                          fillStyle: SpectrumFillStyle.outline,
                          staticColor: SpectrumStaticColor.white,
                          child: action,
                        ),
                    ],
                  ),
                ),
              ),
              SpectrumCloseButton(
                staticColor: SpectrumStaticColor.white,
                onPressed: details.dismiss,
              ),
            ],
          ),
        ),
      ),
    );
    final still = rawReduceMotionOf(context);
    final way = details.animation;
    return Center(
      heightFactor: 1,
      child: FadeTransition(
        opacity: way,
        child: still
            ? piece
            // From its own height and 12 under its place.
            : AnimatedBuilder(
                animation: way,
                child: piece,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, 12 * (1 - way.value)),
                  child: FractionalTranslation(
                    translation: Offset(0, 1 - way.value),
                    child: child,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Shows [message] at the bottom of the window for a moment, such as "Saved".
///
/// It disappears after 5 seconds, or after [duration]. With a button
/// ([actionLabel]) it stays until the user closes it, unless you set a
/// [duration]; with [persist] it always stays.
///
/// Not everybody sees it in time, so show anything important on the page too.
///
/// ```dart
/// showSpectrumToast(
///   context,
///   const Text('The film is published'),
///   variant: SpectrumToastVariant.positive,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showSpectrumToast(
  BuildContext context,
  Widget message, {
  SpectrumToastVariant variant = SpectrumToastVariant.neutral,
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
      actionLabel: actionLabel == null ? null : words(actionLabel) ?? '',
      onAction: onAction,
      duration: persist
          ? null
          : duration ??
                (actionLabel == null ? const Duration(seconds: 5) : null),
      data: variant,
      messageWidget: message,
      actionWidget: actionLabel,
    ),
  );
}
