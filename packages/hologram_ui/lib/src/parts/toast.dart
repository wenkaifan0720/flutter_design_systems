import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'button.dart';

/// Shows toasts over [child], at the bottom of the window. [HologramHost] has one, and [showHologramToast] shows a
/// toast in it.
///
/// {@category Parts}
class HologramToaster extends StatelessWidget {
  /// Toasts over [child].
  const HologramToaster({super.key, required this.child, this.style});

  /// The app or page.
  final Widget child;

  /// The style of the toasts, over [HologramThemeData.toastStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `textStyle` for the text, and `padding`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawToaster(
      motion: theme.motion.materialize,
      padding: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 440),
      gap: 8,
      toastBuilder: (context, details) => _Toast(details, style),
      child: child,
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final words = RawWidgetsLocalizations.of(context);
    final tone = t.data is HologramTone ? t.data! as HologramTone : null;
    final title = t.titleWidget ?? (t.title == null ? null : Text(t.title!));
    final action =
        t.actionWidget ?? (t.actionLabel == null ? null : Text(t.actionLabel!));
    final run = details.runAction;
    final look = RawStyleOf(
      [style, theme.toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final said =
        (title == null ? theme.textTheme.body : theme.textTheme.secondary)
            .copyWith(color: title == null ? c.ink : c.inkMuted)
            .merge(look.textStyle);
    final glyph = switch (tone) {
      HologramTone.success => RawGlyph.success,
      HologramTone.warning => RawGlyph.warning,
      HologramTone.danger => RawGlyph.error,
      _ => RawGlyph.info,
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: HologramSurface(
        kind: HologramSurfaceKind.float,
        states: {if (details.focused) WidgetState.focused},
        tone: tone,
        color: look.sideColor,
        effects: look.effects,
        build: details.animation,
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.fromSTEB(16, 10, 6, 10),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: c.toneLight(tone), size: 20),
                child: HologramTheme.glyph(context, glyph),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      DefaultTextStyle(
                        style: theme.textTheme.heading.copyWith(color: c.ink),
                        child: title,
                      ),
                    DefaultTextStyle(
                      style: said,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      child: t.messageWidget ?? Text(t.message),
                    ),
                  ],
                ),
              ),
              if (action != null && run != null) ...[
                const SizedBox(width: 8),
                // On one line with the words, and as large as they are.
                HologramButton.text(
                  style: RawStyle(
                    textStyle: WidgetStatePropertyAll(
                      TextStyle(
                        fontSize: said.fontSize,
                        height: said.height,
                        leadingDistribution: TextLeadingDistribution.even,
                      ),
                    ),
                  ),
                  onPressed: run,
                  child: action,
                ),
              ],
              HologramIconButton(
                icon: HologramTheme.glyph(context, RawGlyph.close),
                semanticLabel: words.closeButtonLabel,
                onPressed: details.dismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a [message] at the bottom of the window.
///
/// It goes away after [duration], or after 4 seconds, 10 with an action, unless [persist] is true. [tone] gives it the
/// colour and the icon of a status. [actionLabel] and [onAction] add a button.
///
/// ```dart
/// showHologramToast(context, const Text('2 orders assigned to Mia'), tone: HologramTone.success)
/// ```
///
/// {@category Parts}
RawToastController showHologramToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  HologramTone? tone,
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
      titleWidget: title,
      messageWidget: message,
      actionWidget: actionLabel,
      onAction: onAction,
      duration: persist
          ? null
          : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
      data: tone,
    ),
  );
}
