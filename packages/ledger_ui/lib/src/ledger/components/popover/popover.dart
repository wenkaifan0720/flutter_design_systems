/// A small card that opens from a button.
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

/// A small card that opens from a button, such as with an explanation.
///
/// Build the button in [anchor], and call its `toggle` when it is pressed.
///
/// ```dart
/// LedgerPopover(semanticLabel: 'How this is worked out', title: Text('Safe to spend'), anchor: (context, a) => LedgerButton.text(Text('How?'), onPressed: a.toggle), child: Text('Your balance less bills due before payday.'))
/// ```
class LedgerPopover extends StatelessWidget {
  /// A card with [child] that opens from [anchor].
  const LedgerPopover({
    required this.anchor,
    required this.child,
    required this.semanticLabel,
    this.title,
    this.width = 320,
    this.alignEnd = false,
    this.onOpenChanged,
    this.style,
    super.key,
  }) : assert(width > 0);

  /// Builds the button that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) anchor;

  /// What is in the card.
  final Widget child;

  /// The title of the card.
  final Widget? title;

  /// The name of the card for a screen reader.
  final String semanticLabel;

  /// Its greatest width.
  final double width;

  /// Whether it is aligned with the end of the button instead of the start.
  final bool alignEnd;

  /// Called with whether it is open, as it opens and as it begins to close.
  final ValueChanged<bool>? onOpenChanged;

  /// Its style, over [LedgerComponentThemes.popover].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'))
      ..add(ObjectFlagProperty<Object>.has('anchor', anchor))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      );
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
      onOpenChanged: onOpenChanged,
      placement: RawPopoverPlacement(
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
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
              RawBoxDecoration(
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
