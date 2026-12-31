import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/corners.dart';
import '../parts/field_text.dart';
import '../parts/footer_band.dart';
import '../parts/relief.dart';
import '../parts/words.dart';
import '../styled.dart';
import '../theme.dart';
import 'host.dart';
import 'pressable/pressable.dart';

/// What a toast is about, shown by its icon.
enum Fluent2ToastIntent {
  /// Something worked.
  success,

  /// News.
  info,

  /// A warning.
  warning,

  /// Something failed.
  error,
}

/// A toast on the screen, returned by [showFluent2Toast].
abstract interface class Fluent2Raised {
  /// Removes the toast, also when it is still waiting.
  void dismiss();

  /// Completes when the toast is gone.
  Future<void> get closed;
}

class _Queued implements Fluent2Raised {
  _Queued(this.handle);

  final RawToastController handle;

  @override
  void dismiss() => handle.dismiss();

  @override
  Future<void> get closed => handle.closed;
}

class _Overlaid implements Fluent2Raised {
  final Completer<void> _left = Completer();
  VoidCallback? remove;

  @override
  void dismiss() {
    remove?.call();
    remove = null;
    if (!_left.isCompleted) _left.complete();
  }

  @override
  Future<void> get closed => _left.future;
}

_Overlaid? _up;

/// Shows a short message at the bottom for 4 seconds, or for 10 with a button ([actionLabel]). [duration] sets another
/// time.
///
/// With a [Fluent2Toaster] in the app several toasts can show at once. Without one, a new toast replaces the last.
///
/// [tone] is what it is about: success, news, a warning or an error.
///
/// ```dart
/// showFluent2Toast(context, 'File moved to Archive', actionLabel: 'Undo', onAction: undo)
/// ```
Fluent2Raised showFluent2Toast(
  BuildContext context,
  String message, {
  String? title,
  Fluent2ToastIntent tone = Fluent2ToastIntent.success,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final stays = duration ?? Duration(seconds: actionLabel == null ? 4 : 10);
  final toaster = RawToaster.maybeOf(context);
  if (toaster != null) {
    return _Queued(
      toaster.show(
        RawToast(
          message: message,
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
          duration: stays,
          data: tone,
        ),
      ),
    );
  }
  final moves = Fluent2Motion.on(context);
  final wide = Fluent2Layout.isWide(context), spans = _spans(context);
  final overlay = Fluent2Host.navigatorOf(context).overlay!;
  final double bottom;
  if (wide) {
    bottom = Fluent2ChromeMetrics.toastGap;
  } else {
    final stands = math.max(
      RawShellInsets.of(context),
      Fluent2BottomStand.reachOf(
        context,
        overlay.context.findRenderObject()! as RenderBox,
      ),
    );
    bottom = stands > 0
        ? stands + Fluent2ChromeMetrics.toastGap
        : MediaQuery.paddingOf(overlay.context).bottom +
              Fluent2ChromeMetrics.toastGap;
  }
  _up?.dismiss();
  final handle = _Overlaid();
  _up = handle;
  final timer = Timer(stays, handle.dismiss);
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  Widget card = Semantics(
    container: true,
    liveRegion: true,
    child: Fluent2Toast(
      Text(message),
      title: title == null ? null : Text(title),
      tone: tone,
      actionLabel: actionLabel == null ? null : Text(actionLabel),
      onAction: actionLabel == null
          ? null
          : () {
              handle.dismiss();
              onAction?.call();
            },
    ),
  );
  if (!spans) {
    // As wide as its words and its action need, as under a toaster.
    card = IntrinsicWidth(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Fluent2ChromeMetrics.toastWidth,
        ),
        child: card,
      ),
    );
  }
  final entry = OverlayEntry(
    // Torn down with its overlay (the app gone while it is up), it goes
    // too, so its time never runs on past the app.
    builder: (_) => _Standing(
      onGone: () {
        timer.cancel();
        scheduleMicrotask(handle.dismiss);
      },
      child: PositionedDirectional(
        bottom: bottom,
        start: spans ? Fluent2ChromeMetrics.gutter : null,
        end: spans
            ? Fluent2ChromeMetrics.gutter
            : Fluent2ChromeMetrics.toastGap,
        child: themes.wrap(
          IgnorePointer(
            ignoring: actionLabel == null,
            child: !moves
                ? card
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Fluent2Theme.of(context).motion.normal,
                    curve: Fluent2Theme.of(context).motion.decelerateMid,
                    builder: (_, v, child) => Opacity(
                      opacity: v,
                      child: Transform.translate(
                        offset: Offset(0, (1 - v) * 16),
                        child: child,
                      ),
                    ),
                    child: card,
                  ),
          ),
        ),
      ),
    ),
  );
  handle.remove = () {
    timer.cancel();
    entry.remove();
    entry.dispose();
    if (identical(_up, handle)) _up = null;
  };
  overlay.insert(entry);
  return handle;
}

// Whether a toast runs across the window: on a phone.
bool _spans(BuildContext context) =>
    MediaQuery.sizeOf(context).width < Fluent2Layout.medium;

/// Calls [onGone] when the toast is removed.
class _Standing extends StatefulWidget {
  const _Standing({required this.onGone, required this.child});

  final VoidCallback onGone;
  final Widget child;

  @override
  State<_Standing> createState() => _StandingState();
}

class _StandingState extends State<_Standing> {
  @override
  void dispose() {
    widget.onGone();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shows several toasts at once and lets the others wait. Put it once around the app, inside the theme;
/// [showFluent2Toast] then uses it.
///
/// ```dart
/// MaterialApp(home: home, builder: (context, child) => Fluent2Theme(data: theme, child: Fluent2Toaster(child: child!)))
/// ```
class Fluent2Toaster extends StatelessWidget {
  /// A place for toasts over [child].
  const Fluent2Toaster({super.key, required this.child, this.maxVisible = 3});

  /// The app.
  final Widget child;

  /// How many toasts show at once.
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final spans = _spans(context);
    return RawToaster(
      maxVisible: maxVisible,
      regionLabel: Fluent2Localizations.of(context).notifications,
      alignment: spans
          ? AlignmentDirectional.bottomCenter
          : AlignmentDirectional.bottomEnd,
      // Across a phone, from gutter to gutter, as Fluent 2 has it there.
      constraints: spans
          ? const BoxConstraints.tightFor(width: 560)
          : const BoxConstraints(maxWidth: Fluent2ChromeMetrics.toastWidth),
      toastBuilder: (context, v) => AnimatedBuilder(
        animation: v.animation,
        builder: (context, toast) {
          final p = v.animation.value.clamp(0.0, 1.0);
          return Opacity(
            opacity: p,
            child: Transform.translate(
              offset: Offset(0, 16 * (1 - p)),
              child: toast,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.only(top: Fluent2Spacing.s),
          child: Fluent2Toast(
            Text(v.toast.message),
            title: v.toast.title == null ? null : Text(v.toast.title!),
            tone: v.toast.data is Fluent2ToastIntent
                ? v.toast.data! as Fluent2ToastIntent
                : Fluent2ToastIntent.success,
            actionLabel: v.toast.actionLabel == null
                ? null
                : Text(v.toast.actionLabel!),
            onAction: v.runAction,
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('maxVisible', maxVisible, defaultValue: 3));
  }
}

/// Only the surface of a toast, drawn in place. To show one, call [showFluent2Toast].
///
/// ```dart
/// Fluent2Toast(Text('File moved to Archive'), actionLabel: Text('Undo'), onAction: undo)
/// ```
class Fluent2Toast extends StatelessWidget {
  /// A toast with [message].
  const Fluent2Toast(
    this.message, {
    this.style,
    super.key,
    this.title,
    this.tone = Fluent2ToastIntent.success,
    this.actionLabel,
    this.onAction,
  });

  /// Its style, over [Fluent2ThemeData.toastTheme].
  ///
  /// Doesn't use `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The text.
  final Widget message;

  /// A title above the text.
  final Widget? title;

  /// What it is about: success, news, a warning or an error.
  final Fluent2ToastIntent tone;

  /// The label of the button; null shows none.
  final Widget? actionLabel;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final (IconData glyph, Color ink) = switch (tone) {
      Fluent2ToastIntent.success => (
        Fluent2Icons.checkmarkCircleFilled,
        t.colors.statusSuccessForeground1,
      ),
      Fluent2ToastIntent.info => (
        Fluent2Icons.infoFilled,
        t.colors.neutralForeground2,
      ),
      Fluent2ToastIntent.warning => (
        Fluent2Icons.warningFilled,
        t.colors.statusWarningForeground3,
      ),
      Fluent2ToastIntent.error => (
        Fluent2Icons.errorCircleFilled,
        t.colors.statusDangerForeground1,
      ),
    };
    final head = title;
    final label = actionLabel;
    final look = Fluent2StyleOf([style, t.toastTheme], const {});
    final glyphSize = look.iconSize ?? Fluent2ChromeMetrics.toastGlyph;
    // The glyph stands in the middle of the first line.
    final first = t.body1Strong.merge(look.textStyle);
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(first.fontSize!) *
        (first.height ?? 1);
    return DefaultTextStyle(
      // What an app puts here reads Fluent 2's typeface.
      style: fluent2MaterialBodyStyle(context.fluent2Theme),
      child: Fluent2Plate(
        fill: look.backgroundColor ?? t.colors.neutralBackground1,
        side: fluent2Border(
          t,
          look,
          fluent2FloatingLine(t, fluent2Shadows(look, t.shadows.shadow8)),
        ),
        radius: BorderRadius.circular(t.radiusMedium),
        shape: look.outline(t, RawCorner.small),
        shadows: fluent2Shadows(look, t.shadows.shadow8),
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.all(Fluent2ChromeMetrics.toastPadding),
        child: DefaultTextStyle(
          style: t.body1.merge(look.textStyle),
          // The action stands on the line of the words.
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: t.spacing.s,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: t.spacing.s,
                  children: [
                    IgnoreBaseline(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: math.max(0, (lineHeight - glyphSize) / 2),
                        ),
                        child: Icon(glyph, size: glyphSize, color: ink),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: t.spacing.xs,
                        children: [
                          if (head != null)
                            fluent2Text(
                              head,
                              style: t.body1Strong.merge(look.textStyle),
                            ),
                          fluent2Text(
                            message,
                            style: (head == null ? t.body1Strong : t.body1)
                                .merge(look.textStyle),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (label != null)
                Padding(
                  // Clear of the words, which it stands close behind.
                  padding: EdgeInsetsDirectional.only(start: t.spacing.s),
                  child: Fluent2Pressable(
                    onPressed: onAction,
                    semanticLabel: fluent2PlainText(label),
                    radius: t.radiusSmall,
                    builder: (context, states) => fluent2Text(
                      label,
                      maxLines: 1,
                      style: t.body1Strong.c(
                        states.press.pick(
                          t.colors.brandForegroundLink,
                          t.colors.brandForegroundLinkHover,
                          t.colors.brandForegroundLinkPressed,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('message', message))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(
        EnumProperty<Fluent2ToastIntent>(
          'tone',
          tone,
          defaultValue: Fluent2ToastIntent.success,
        ),
      )
      ..add(
        fluent2WidgetProperty('actionLabel', actionLabel, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction));
  }
}
