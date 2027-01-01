/// A small text about a control.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/presence.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';

/// A small text about a control, shown by a mouse over it, a long press or the
/// focus.
///
/// ```dart
/// LedgerTooltip(message: 'Export as CSV', child: LedgerIconButton(Icon(LucideIcons.download), semanticLabel: 'Export', onPressed: () {}))
/// ```
class LedgerTooltip extends StatelessWidget {
  /// Explains [child] with [message].
  const LedgerTooltip({
    required this.message,
    required this.child,
    this.style,
    super.key,
  });

  /// The text.
  final String message;

  /// The control.
  final Widget child;

  /// Its style, over [LedgerComponentThemes.tooltip].
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `iconSize`, `depth` and
  /// `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.tooltip], const {});
    final corners = so.shape;
    return RawTooltipPlacement(
      placement: _placement,
      builder: (context, positionDelegate) => RawTooltipSemantics(
        child: RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          ignorePointer: true,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              child: FadeTransition(
                opacity: animation.drive(ledgerPresence),
                // At least 32 tall on a phone and 24 on a desktop, the words centred
                // (as Material's tooltip held Ledger's slip before 0.3.0).
                child: ConstrainedBox(
                  constraints: so.sized(
                    BoxConstraints(minHeight: _leastHeightOf(context)),
                  ),
                  child: DecoratedBox(
                    decoration: corners != null
                        ? ShapeDecoration(
                            color: so.backgroundColor ?? t.toast,
                            shape: so.side == null
                                ? corners
                                : corners.copyWith(side: so.side),
                          )
                        : BoxDecoration(
                            color: so.backgroundColor ?? t.toast,
                            borderRadius: ledgerRadius(t, so, RawCorner.small),
                            border: so.side == null
                                ? null
                                : Border.fromBorderSide(so.side!),
                          ),
                    child: Padding(
                      padding:
                          so.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: LedgerSpacing.s10,
                            vertical: LedgerSpacing.s6,
                          ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          message,
                          style: so.textStyleIn(
                            t.meta,
                            so.foregroundColor ?? t.onToast,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  static double _leastHeightOf(BuildContext context) =>
      switch (RawPlatformScope.of(context)) {
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => 24,
        _ => 32,
      };

  // Above the control and centred on it, 6 from it (Material's 28 from a 44
  // control's middle, as Ledger's tip stood before 0.3.0), 16 in from the
  // screen's edges.
  static const RawPopoverPlacement _placement = RawPopoverPlacement(
    side: RawPopoverSide.above,
    align: RawPopoverAlign.center,
    gap: 6,
    margin: LedgerSpacing.s16,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );
}
