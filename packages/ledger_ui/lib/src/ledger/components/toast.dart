import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../parts/corners.dart';
import '../parts/end_glyph.dart';
import '../parts/footer_band.dart';
import '../parts/styled.dart';
import '../style.dart';
import '../theme.dart';
import 'host.dart';
import 'pressable/pressable.dart';
import '../parts/content.dart';

/// Short messages that go away by themselves.
///
/// A toast is shown for 4 seconds, or for 10 if it has a button. A new one takes the place of the one before. A
/// [LedgerHost] is needed for it.
///
/// ```dart
/// LedgerToast.show(context, 'Moved to Groceries', actionLabel: 'Undo', onActionPressed: undo);
/// ```
abstract final class LedgerToast {
  /// Shows [message].
  ///
  /// [actionLabel] and [onActionPressed] add a button, which also closes the toast.
  ///
  /// It returns the toast: `dismiss()` closes it, and `closed` completes when it is gone. In an app without a
  /// [LedgerHost] it returns null for the first toast, which is shown a frame later.
  ///
  /// [icon] is before the text. [duration] is how long it is shown; null: 4 seconds, or 10 with a button.
  static RawToastController? show(
    BuildContext context,
    String message, {
    Widget icon = const Icon(LucideIcons.check),
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration? duration,
  }) {
    final toaster =
        context.findAncestorStateOfType<_LedgerToasterState>() ??
        _rootToaster(context);
    // Where it stands is read here, at the caller: the toaster stands above
    // the navigator, where no page's tab bar is in sight.
    final place = _placeFor(context, toaster);
    final toast = RawToast(
      message: message,
      actionLabel: actionLabel,
      onAction: actionLabel == null ? null : (onActionPressed ?? () {}),
      duration:
          duration ??
          (actionLabel == null
              ? LedgerChromeMetrics.toastDwell
              : LedgerChromeMetrics.toastDwellAction),
      id: _oneAtATime,
      data: icon,
    );
    if (toaster != null) return toaster._show(toast, place);
    // The fallback toaster builds next frame; the first toast waits for it.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _fallbacks[LedgerHost.navigatorOf(context).overlay!]?.currentState
          ?._show(toast, place),
    );
    return null;
  }

  /// The id that every toast has, so that a new one replaces the last.
  static const Object _oneAtATime = #ledgerToast;

  /// Where a toast from [context] is shown.
  static _Place _placeFor(BuildContext context, _LedgerToasterState? toaster) {
    final wide = LedgerLayout.isWide(context);
    if (wide) return const _Place(LedgerChromeMetrics.toastEdgeWide, true);
    final box = toaster?.context.findRenderObject();
    final stands = math.max(
      RawShellInsets.of(context),
      box is RenderBox ? LedgerBottomStand.reachOf(context, box) : 0.0,
    );
    // Ledger stands it 96 over a tab's foot, 12 clear of the 84 bar,
    // and 24 over any other.
    const clear =
        LedgerChromeMetrics.toastOverBar - LedgerChromeMetrics.tabBarHeight;
    return _Place(
      stands > 0
          ? stands + clear
          : math.max(
              LedgerChromeMetrics.toastFoot,
              MediaQuery.paddingOf(context).bottom + clear,
            ),
      false,
    );
  }
}

/// How far above the bottom of the window a toast is.
@immutable
class _Place {
  const _Place(this.bottom, this.wide);

  final double bottom;
  final bool wide;
}

/// The toasts of an app without a [LedgerHost].
final Expando<GlobalKey<_LedgerToasterState>> _fallbacks = Expando();

_LedgerToasterState? _rootToaster(BuildContext context) {
  final overlay = LedgerHost.navigatorOf(context).overlay!;
  final known = _fallbacks[overlay];
  if (known != null) return known.currentState;
  final made = _fallbacks[overlay] = GlobalKey<_LedgerToasterState>();
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  overlay.insert(
    OverlayEntry(
      builder: (_) =>
          themes.wrap(LedgerToaster(key: made, child: const SizedBox.expand())),
    ),
  );
  return null;
}

/// Holds the toasts that [LedgerToast.show] shows over [child].
///
/// A [LedgerHost] has one already.
///
/// ```dart
/// LedgerToaster(child: app)
/// ```
class LedgerToaster extends StatefulWidget {
  /// A toaster over [child].
  const LedgerToaster({required this.child, super.key});

  /// What the toasts are shown over.
  final Widget child;

  @override
  State<LedgerToaster> createState() => _LedgerToasterState();
}

class _LedgerToasterState extends State<LedgerToaster> {
  final GlobalKey<RawToasterState> _toaster = GlobalKey();
  _Place _place = const _Place(LedgerChromeMetrics.toastFoot, false);

  RawToastController? _show(RawToast toast, _Place place) {
    if (place.bottom != _place.bottom || place.wide != _place.wide) {
      setState(() => _place = place);
    }
    return _toaster.currentState?.show(toast);
  }

  Widget _toast(BuildContext context, RawToastDetails d) {
    final t = context.ledgerTheme;
    final still = LedgerMotion.isReduced(context);
    final icon = d.toast.data;
    // The keyboard's focus: the double rule beneath the slip, as under every
    // other part. No frame.
    final card = LedgerFocusRing(
      borderRadius: BorderRadius.zero,
      color: t.textPrimary,
      shown: d.focused,
      child: LedgerToastCard(
        Text(d.toast.message),
        icon: icon is Widget ? icon : const Icon(LucideIcons.check),
        actionLabel: switch (d.toast.actionLabel) {
          final words? => Text(words),
          null => null,
        },
        onActionPressed: d.runAction,
      ),
    );
    return IgnorePointer(
      // Without an action every tap must still reach the page beneath.
      ignoring: d.toast.actionLabel == null,
      child: still
          ? card
          : AnimatedBuilder(
              animation: d.animation,
              builder: (context, child) {
                final v = d.animation.value.clamp(0.0, 1.0);
                return Opacity(
                  opacity: v,
                  child: Transform.translate(
                    offset: Offset(0, (1 - v) * LedgerChromeMetrics.toastRise),
                    child: child,
                  ),
                );
              },
              child: card,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The toaster keeps the safe area; the place counts from the edge.
    final safe = MediaQuery.paddingOf(context).bottom;
    final bottom = math.max(_place.bottom - safe, 0.0);
    const side = LedgerChromeMetrics.toastSide;
    const edge = LedgerChromeMetrics.toastEdgeWide;
    return RawToaster(
      key: _toaster,
      maxVisible: 1,
      alignment: AlignmentDirectional.bottomCenter,
      padding: _place.wide
          ? EdgeInsetsDirectional.fromSTEB(edge, edge, edge, bottom)
          : EdgeInsetsDirectional.fromSTEB(side, side, side, bottom),
      // As wide as its words and its action need, on a phone at most from side to
      // side.
      constraints: LedgerLayout.keepsMeasure(context)
          ? const BoxConstraints(maxWidth: LedgerChromeMetrics.toastWidth)
          : const BoxConstraints(),
      swipeDirection: DismissDirection.horizontal,
      toastBuilder: _toast,
      child: widget.child,
    );
  }
}

/// A toast drawn in place, as for a picture of one. [LedgerToast.show] shows one over the page.
///
/// ```dart
/// LedgerToastCard(Text('Moved to Groceries'), actionLabel: Text('Undo'), onActionPressed: undo)
/// ```
class LedgerToastCard extends StatelessWidget {
  /// A toast that says [message].
  const LedgerToastCard(
    this.message, {
    super.key,
    this.icon = const Icon(LucideIcons.check),
    this.actionLabel,
    this.onActionPressed,
    this.style,
  });

  /// What it says.
  final Widget message;

  /// Its icon.
  final Widget icon;

  /// The label of its button; null shows none.
  final Widget? actionLabel;

  /// Called when its button is pressed.
  final VoidCallback? onActionPressed;

  /// Its style, over [LedgerComponentThemes.toast].
  ///
  /// Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('message', message))
      ..add(ledgerSlotProperty('icon', icon))
      ..add(ledgerSlotProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onActionPressed',
          onActionPressed,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    const mark = LedgerChromeMetrics.toastMark;
    const act = LedgerChromeMetrics.toastAction;
    // At a large text size the act grows with its word rather than cut it:
    // its height is the least it stands.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final so = LedgerStyleOf([style, t.components.toast], const {});
    final ink = so.foregroundColor ?? t.onToast;
    return Container(
      constraints: so.sized(
        const BoxConstraints(minHeight: LedgerChromeMetrics.toastMinHeight),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsetsDirectional.fromSTEB(
            LedgerChromeMetrics.toastStart,
            LedgerChromeMetrics.toastPad,
            // The last word ends as far from the edge as the mark begins, the
            // action's too.
            actionLabel == null
                ? LedgerChromeMetrics.toastStart
                : LedgerChromeMetrics.toastStart -
                      LedgerChromeMetrics.toastActionPadding,
            LedgerChromeMetrics.toastPad,
          ),
      decoration: so.paper(
        RawBoxDecoration(
          color: t.toast,
          borderRadius: ledgerRadius(t, so, RawCorner.medium),
          boxShadow: t.toastShadow,
        ),
      ),
      child: Row(
        spacing: LedgerChromeMetrics.toastGap,
        children: [
          Container(
            width: mark,
            height: mark,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: t.toastRing),
            ),
            child: ledgerIcon(
              context,
              icon,
              size: so.iconSize ?? LedgerChromeMetrics.toastGlyph,
              color: ink,
            ),
          ),
          Expanded(
            child: ledgerText(message, style: so.textStyleIn(t.toastText, ink)),
          ),
          if (actionLabel != null)
            // Its own button, beside the words rather than merged into
            // the toast's node.
            Semantics(
              container: true,
              child: RawTapTargetPadding(
                minSize: so.tapTargetSize,
                child: LedgerPressable(
                  onTap: onActionPressed,
                  semanticLabel: ledgerTextOf(actionLabel),
                  borderRadius: BorderRadius.circular(act / 2),
                  child: Container(
                    height: larger ? null : act,
                    constraints: larger
                        ? const BoxConstraints(minHeight: act)
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: LedgerChromeMetrics.toastActionPadding,
                    ),
                    // Its own width under a loose one: a Container's alignment
                    // would stretch it.
                    child: Center(
                      widthFactor: 1,
                      heightFactor: larger ? 1 : null,
                      child: ledgerText(
                        actionLabel!,
                        maxLines: 1,
                        softWrap: false,
                        // The word's line is the act's 36; grown, it sets
                        // on its own 20.
                        style: (larger ? t.toastAction.line(20) : t.toastAction)
                            .colored(t.onToastAction),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
