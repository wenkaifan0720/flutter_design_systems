/// A short message at the bottom of the screen.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'feedback.dart' show MinimalCircularProgressIndicator;
import 'pressable.dart';
import 'shell_frame.dart' show MinimalShellInsets;

/// Shows a short message at the bottom of the screen, which goes away by
/// itself. A new one takes the place of the one that shows. For a message that
/// stays, use a `MinimalBanner`.
///
/// [actionLabel] and [onAction] add a button, such as "Undo"; the message then
/// stays longer. [icon] is before the text.
///
/// It returns the message: `dismiss()` closes it, and `closed` completes when it
/// is gone. In an app without a `MinimalHost` it returns null for the first
/// message, which is shown a frame later.
///
/// ```dart
/// showMinimalSnackBar(context, 'Habit archived', actionLabel: 'Undo', onAction: restore);
/// ```
RawToastController? showMinimalSnackBar(
  BuildContext context,
  String message, {
  Widget? icon,
  String? actionLabel,
  VoidCallback? onAction,
  MinimalStyle? style,
}) => minimalMessage(
  context,
  RawToast(
    message: message,
    actionLabel: actionLabel,
    onAction: actionLabel == null ? null : (onAction ?? () {}),
    duration: actionLabel == null
        ? MinimalChromeMetrics.toast
        : MinimalChromeMetrics.toastWithAction,
    id: _oneAtATime,
    data: _ToastLook(icon, style),
  ),
);

/// Says that something is being done, until the next message or for half a minute.
RawToastController? minimalBusyMessage(BuildContext context, String message) =>
    minimalMessage(
      context,
      RawToast(
        message: message,
        duration: const Duration(seconds: 30),
        id: _oneAtATime,
        data: const _ToastLook(
          // The message says it.
          ExcludeSemantics(child: MinimalCircularProgressIndicator(size: 14)),
          null,
        ),
      ),
    );

/// Shows [toast] in the toaster around [context].
RawToastController? minimalMessage(BuildContext context, RawToast toast) {
  final toaster = context.findAncestorStateOfType<_MinimalToasterState>();
  // A toaster above the page knows the bars along its foot (they report to it
  // through RawToasterKeepClear). The root overlay's fallback is above no bar,
  // so it stands over the shell's bar as the shell publishes it.
  final show = toaster == null
      ? _rootToaster(context, MinimalShellInsets.of(context))
      : toaster._show;
  return show(toast);
}

/// The id of all messages, so that a new one takes the place of the last.
const Object _oneAtATime = #minimalToast;

/// The icon and the style of a message.
@immutable
class _ToastLook {
  const _ToastLook(this.icon, this.style);

  final Widget? icon;
  final MinimalStyle? style;
}

/// Shows the messages of an app without a [MinimalHost].
final Expando<GlobalKey<_MinimalToasterState>> _fallbacks = Expando();

RawToastController? Function(RawToast toast) _rootToaster(
  BuildContext context,
  double floor,
) {
  final overlay = Overlay.of(context, rootOverlay: true);
  var key = _fallbacks[overlay];
  if (key == null) {
    final made = key = GlobalKey<_MinimalToasterState>();
    _fallbacks[overlay] = made;
    final fallback = context.minimalTheme;
    overlay.insert(
      OverlayEntry(
        builder: (context) {
          final toaster = MinimalToaster(
            key: made,
            child: const SizedBox.expand(),
          );
          return MinimalTheme.maybeOf(context) == null
              ? MinimalTheme(data: fallback, child: toaster)
              : toaster;
        },
      ),
    );
  }
  final known = key.currentState;
  if (known != null) return (toast) => known._show(toast, floor);
  // The entry builds next frame; the first toast waits for it.
  return (toast) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => key?.currentState?._show(toast, floor),
    );
    return null;
  };
}

/// The place where [showMinimalSnackBar] shows its messages. A `MinimalHost`
/// and a `MinimalApp` have it already.
///
/// ```dart
/// MinimalToaster(child: app)
/// ```
class MinimalToaster extends StatefulWidget {
  /// Shows messages over [child].
  const MinimalToaster({super.key, required this.child});

  /// The app.
  final Widget child;

  @override
  State<MinimalToaster> createState() => _MinimalToasterState();
}

class _MinimalToasterState extends State<MinimalToaster> {
  final GlobalKey<RawToasterState> _toaster = GlobalKey();

  // How far the fallback toaster's toasts stand up from the foot: the shell's
  // bar, which reports to no toaster below it.
  double _floor = 0;

  RawToastController? _show(RawToast toast, [double floor = 0]) {
    if (floor != _floor) setState(() => _floor = floor);
    return _toaster.currentState?.show(toast);
  }

  Widget _toast(BuildContext context, RawToastDetails v) {
    final t = context.minimalTheme;
    final data = v.toast.data;
    final look = data is _ToastLook ? data : const _ToastLook(null, null);
    final shape = RawStyleOf([
      look.style,
      t.components.snackBar,
    ], const {}).outline(t, RawCorner.medium);
    final still = context.minimalStill;
    return AnimatedBuilder(
      animation: v.animation,
      builder: (context, child) {
        final p = v.animation.value;
        return Opacity(
          opacity: p.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              0,
              still ? 0 : (1 - math.min(p, 1.0)) * MinimalSpacing.s4,
            ),
            child: child,
          ),
        );
      },
      // Toasts stand outside any page; the card's own text default.
      child: DefaultTextStyle(
        style: minimalMaterialBody(context.minimalTheme),
        child: Container(
          foregroundDecoration: v.focused
              ? minimalStateLayer(t, shape, const {
                  WidgetState.focused,
                }, gapColor: minimalBackgroundColor(context))
              : null,
          child: MinimalSnackBar(
            Text(v.toast.message),
            icon: look.icon,
            actionLabel: v.toast.actionLabel,
            onAction: v.runAction,
            style: look.style,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // A bar along the foot (a tab bar, a page's footer) keeps the toasts
    // above it through ui_core's RawToasterKeepClear; the keyboard, less the
    // safe area the toaster keeps, lifts them here.
    final bottom =
        math.max(
          math.max(_floor, media.viewInsets.bottom) - media.padding.bottom,
          0.0,
        ) +
        MinimalChromeMetrics.floatingGap;
    return RawToaster(
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 900),
      key: _toaster,
      maxVisible: 1,
      padding: EdgeInsets.fromLTRB(
        MinimalChromeMetrics.gutter,
        MinimalChromeMetrics.gutter,
        MinimalChromeMetrics.gutter,
        bottom,
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      regionLabel: MinimalLocalizations.of(context).notifications,
      toastBuilder: _toast,
      child: widget.child,
    );
  }
}

/// The card of a short message, for a page that shows one all the time. Usually
/// call [showMinimalSnackBar].
///
/// ```dart
/// MinimalSnackBar(Text('Habit archived'), icon: Icon(LucideIcons.archive), actionLabel: 'Undo', onAction: restore)
/// ```
class MinimalSnackBar extends StatelessWidget {
  /// A card that says [message].
  const MinimalSnackBar(
    this.message, {
    super.key,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.style,
  });

  /// The message.
  final Widget message;

  /// An icon before the message.
  final Widget? icon;

  /// The label of the button; null for none.
  final String? actionLabel;

  /// Called when the button is pressed.
  final VoidCallback? onAction;

  /// Its style, over [MinimalComponentThemes.snackBar]. The button keeps the
  /// accent colour.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final icon = this.icon;
    final actionLabel = this.actionLabel;
    final so = RawStyleOf([style, t.components.snackBar], const {});
    final rim = so.borderSide(t.border, t.borderWidth);
    final ink = so.foregroundColor;
    final shape = so.outline(t, RawCorner.medium);
    final padding =
        so.paddingIn(context) ??
        const EdgeInsetsDirectional.only(
          start: MinimalSpacing.s12,
          end: MinimalSpacing.s4,
        );
    final direction = Directionality.of(context);
    final edges = padding.resolve(direction);
    final end = direction == TextDirection.ltr ? edges.right : edges.left;
    final row = Row(
      crossAxisAlignment: actionLabel == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      children: [
        if (icon != null) ...[
          Center(
            widthFactor: 1,
            heightFactor: 1,
            child: minimalGlyph(
              icon,
              size: so.iconSize ?? MinimalIconSize.i16,
              color: ink,
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8),
        ],
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: MinimalChromeMetrics.toastPad,
              ),
              child: minimalText(
                message,
                style: so.text(t.bodySmall, ink ?? t.bodySmall.color!),
              ),
            ),
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(width: MinimalSpacing.s8),
          MinimalBackgroundFill(
            fill: so.backgroundColor ?? t.card,
            child: MinimalPressable(
              onPressed: onAction ?? () {},
              focusInside: true,
              shape: MinimalShapes.inset(shape, rim.strokeInset + end),
              // Paint inside the action's full-height touch target.
              outset: EdgeInsets.only(
                top: -math.max(0.0, end - edges.top),
                bottom: -math.max(0.0, end - edges.bottom),
              ),
              tapTarget: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: minimalTapTargetHeight(context),
                  minHeight: minimalTapTargetHeight(context),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MinimalSpacing.s8,
                    vertical: MinimalChromeMetrics.toastActionPad,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: minimalCapLabel(
                      Text(
                        actionLabel,
                        style: t.bodySmall.medium.c(t.primaryText),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ] else
          const SizedBox.square(dimension: MinimalSpacing.s8),
      ],
    );
    return Container(
      // A row tall, or as a style's `minimumSize`, `fixedSize` and
      // `maximumSize` hold it.
      constraints: so.boxConstraints(
        BoxConstraints(minHeight: MinimalChromeMetrics.row + 2 * rim.width),
      ),
      padding: padding,
      decoration: minimalFrame(
        shape,
        fill: so.backgroundColor ?? t.card,
        side: rim,
        shadows: so.lift(t, t.shadowMd),
      ),
      child: actionLabel == null ? row : IntrinsicHeight(child: row),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(StringProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
