/// A slip of detail anchored to the control that opens it, in Ledger's hand,
/// on ui_core's anchored overlay.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

export 'package:ui_core/ui_core.dart' show RawOverlayAnchor;

/// A slip of detail anchored to a control (how a figure was reached, a
/// payee's details beside its name): the raised paper in the rule, at most
/// [width] wide, its [title] in the medium over the [child], below the
/// anchor (above it when there is no space), lining up with its reading
/// start. [anchor] builds the control from its [RawOverlayAnchor]: its
/// press calls `toggle`, and its `isOpen` is the control's expanded state.
/// The slip fades and settles in on Ledger's spring (at once with reduced
/// motion); a tap outside, Escape or the anchor again closes it, focus
/// going back to the anchor.
///
/// ```dart
/// LedgerPopover(semanticLabel: 'How this is worked out', title: Text('Safe to spend'), anchor: (context, a) => LedgerButton.text(Text('How?'), onPressed: a.toggle), child: Text('Your balance less bills due before payday.'))
/// ```
class LedgerPopover extends StatelessWidget {
  /// A slip of [child] anchored to [anchor].
  const LedgerPopover({
    required this.anchor,
    required this.child,
    required this.semanticLabel,
    this.title,
    this.width = 320,
    this.style,
    super.key,
  }) : assert(width > 0);

  /// Builds the control that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) anchor;

  /// The slip's body.
  final Widget child;

  /// The slip's head, in the medium.
  final Widget? title;

  /// What a screen reader calls the slip.
  final String semanticLabel;

  /// The most it is wide.
  final double width;

  /// Its look, over `components.popover`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('width', width))
      ..add(ObjectFlagProperty<Object>.has('anchor', anchor));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final reduced = LedgerMotion.isReduced(context);
    final so = LedgerStyleOf([style, t.components.popover], const {});
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: 1,
        stiffness: reduced ? 1e6 : 1400,
      ),
      semanticLabel: semanticLabel,
      placement: const RawPopoverPlacement(
        gap: LedgerSpacing.s6,
        matchAnchorWidth: false,
      ),
      anchorBuilder: anchor,
      overlayBuilder: (context, info) => FadeTransition(
        opacity: info.animation,
        child: ConstrainedBox(
          constraints: so.sized(
            BoxConstraints(
              maxWidth: width.clamp(0, info.maxSize.width),
              maxHeight: info.maxSize.height,
            ),
          ),
          child: DecoratedBox(
            decoration: so.paper(
              BoxDecoration(
                color: t.surface,
                borderRadius: ledgerRadius(t, so, RawCorner.small),
                border: Border.all(color: t.border),
                boxShadow: t.menuShadow,
              ),
            ),
            child: SingleChildScrollView(
              padding:
                  so.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(LedgerSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: LedgerSpacing.s6,
                children: [
                  if (title case final head?)
                    ledgerText(
                      head,
                      style: so.textStyleIn(
                        t.rowTitle,
                        so.foregroundColor ?? t.textPrimary,
                      ),
                    ),
                  DefaultTextStyle.merge(
                    style: so.textStyleOver(
                      t.bodySmall.colored(t.textSecondary),
                    ),
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
