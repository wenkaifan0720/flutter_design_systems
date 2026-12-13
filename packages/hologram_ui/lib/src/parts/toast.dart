import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';

/// Shows toasts over [child]: each builds up from its emitter line at the
/// foot of the view, stays, and goes back into it. [HologramHost] puts one
/// under every page; [showHologramToast] shows one.
///
/// {@category Parts}
class HologramToaster extends StatelessWidget {
  /// Toasts over [child].
  const HologramToaster({super.key, required this.child, this.style});

  /// What the toasts float over.
  final Widget child;

  /// The toasts' style over the theme's.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawToaster(
      motion: theme.motion.materialize,
      padding: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 440),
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
                      style:
                          (title == null
                                  ? theme.textTheme.body
                                  : theme.textTheme.secondary)
                              .copyWith(
                                color: title == null ? c.ink : c.inkMuted,
                              )
                              .merge(look.textStyle),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      child: t.messageWidget ?? Text(t.message),
                    ),
                  ],
                ),
              ),
              if (action != null && run != null) ...[
                const SizedBox(width: 8),
                HologramButton.text(onPressed: run, child: action),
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

/// Shows a toast of [message] over the page: it builds up from its emitter
/// line, and goes after [duration] (4 s, or 10 s with an action) unless
/// [persist]. [tone] colours its light and glyph; an
/// [actionLabel] with [onAction] adds one action.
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
