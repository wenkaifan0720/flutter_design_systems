import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';
import '../link/link.dart';
import '../top-bar/top_bar.dart';

/// Hosts Civic's toasts over [child], for [CivicToast.show]. `CivicHost`
/// puts one over the app; an app that scopes Civic with [CivicTheme] alone
/// puts one above its navigator, under the theme. F6 moves the focus to the newest toast; Escape
/// dismisses it. Where the toasts are taller than the screen (a long
/// toast at twice the text, or one leaving as the next comes), they scroll,
/// the newest in sight at the foot, rather than run off it.
///
/// Its toasts read [CivicStyle]'s fill (the band), edge (its hairline in
/// dark mode), foreground (the text and the glyph) and textStyle: its
/// `style:`, then [CivicThemeData.toastStyle]. Keep the text plain to read
/// on the band.
///
/// In an app's `builder:` with no host, under its theme:
/// `builder: (context, child) => CivicTheme(data: CivicThemeData.light(), child: CivicToaster(child: child!))`.
class CivicToaster extends StatelessWidget {
  /// A toaster over [child].
  const CivicToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides for its toasts' look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `iconSize` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    maxVisible: 1,
    regionLabel: null,
    padding: const EdgeInsets.all(CivicSpacing.s16),
    // Nothing stands in the host while no toast shows; the scroll is never
    // the page's own.
    stackBuilder: (context, toasts) => toasts.isEmpty
        ? const SizedBox.shrink()
        : SingleChildScrollView(
            primary: false,
            reverse: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: toasts,
            ),
          ),
    toastBuilder: (context, details) =>
        _CivicToastView(details: details, style: style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
    );
  }
}

/// A short word that something happened (Saved, Link copied), on the text colour
/// band at the foot of the screen (in dark mode, where the band is as dark as
/// the page, on the raised band inside a hairline that reads, as what floats
/// stands), read out by a screen reader. Never the only place something
/// important is said: a change that matters is on the page.
///
/// ```dart
/// CivicToast.show(context, 'Your answers have been saved');
/// ```
abstract final class CivicToast {
  /// Shows [message], replacing any still showing, for [duration]: null is
  /// 6 seconds for a plain word, and 10 seconds for one with an action
  /// ([actionLabel]), long enough to reach it.
  static void show(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration? duration,
  }) {
    final toaster = RawToaster.maybeOf(context);
    assert(toaster != null, 'No CivicToaster above this context.');
    toaster?.show(
      RawToast(
        id: _id,
        message: message,
        actionLabel: actionLabel,
        onAction: onActionPressed,
        duration:
            duration ??
            (actionLabel == null
                ? const Duration(seconds: 6)
                : const Duration(seconds: 10)),
      ),
    );
  }

  static const Object _id = 'civic.toast';
}

class _CivicToastView extends StatelessWidget {
  const _CivicToastView({required this.details, required this.style});

  final RawToastDetails details;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.toastStyle], const {});
    // By night the top bar's band is as dark as the page under it: the
    // toast stands on the raised band inside the floating hairline instead,
    // so it reads as its own surface over the page.
    final night = t.isDark;
    final band =
        so.backgroundColor ?? (night ? t.surface : CivicTopBar.bandOf(t));
    final onBand = so.foregroundColor ?? CivicTopBar.onBandOf(t);
    final words = text.label.merge(so.textStyle).copyWith(color: onBand);
    final a = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    final run = details.runAction;
    return FadeTransition(
      opacity: a,
      child: Semantics(
        container: true,
        liveRegion: true,
        child: DecoratedBox(
          decoration: night
              ? civicFloating(
                  color: band,
                  hairline: so.sideColor ?? t.floatingEdge,
                  dark: true,
                  shape: civicShape(t, so, RawCorner.none),
                  shadows: so.shadows,
                  side: so.side,
                )
              : civicGivesOutline(so) || so.side != null || so.shadows != null
              ? ShapeDecoration(
                  color: band,
                  shape: civicShape(
                    t,
                    so,
                    RawCorner.none,
                    side: so.side ?? BorderSide.none,
                  ),
                  shadows: so.shadows,
                )
              : BoxDecoration(color: band),
          child: Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsetsDirectional.fromSTEB(
                  CivicSpacing.s20,
                  CivicSpacing.s8,
                  CivicSpacing.s4,
                  CivicSpacing.s8,
                ),
            child: IconTheme.merge(
              data: IconThemeData(color: onBand, size: so.iconSize),
              child: Row(
                spacing: CivicSpacing.s12,
                children: [
                  Expanded(child: Text(details.toast.message, style: words)),
                  if (run != null && details.toast.actionLabel != null)
                    CivicLink(
                      onPressed: run,
                      textStyle: words,
                      child: Text(details.toast.actionLabel!),
                    ),
                  CivicIconButton(
                    icon: const CivicGlyph(RawGlyph.close),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
                    tooltip: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawToastDetails>('details', details));
  }
}
