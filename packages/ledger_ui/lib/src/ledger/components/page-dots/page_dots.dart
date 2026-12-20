/// Which page of a few a person is on, in Ledger's hand.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/face.dart';
import '../../parts/position_words.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// Which of a few pages shows (a welcome's cards, a carousel's slips): a
/// short rule for each page in the third text colour (3:1 at least on the
/// paper and on a sheet), the page shown a longer one
/// in the text colour that runs to the next in Ledger's one motion, as a ruler marks
/// its place. With [onChanged] each mark is a key laid out at the minimum tap target
/// that turns to its page, darkening under a pointer; without, the marks
/// only show the place. A screen reader hears "Page 2 of 5".
///
/// ```dart
/// LedgerPageDots(pageCount: 5, page: 1, onChanged: (i) {})
/// ```
class LedgerPageDots extends StatelessWidget {
  /// [pageCount] marks, [page] the one shown (from 0).
  const LedgerPageDots({
    required this.pageCount,
    required this.page,
    this.onChanged,
    this.style,
    super.key,
  }) : assert(pageCount > 0),
       assert(page >= 0 && page < pageCount);

  /// How many pages.
  final int pageCount;

  /// The page shown, from 0.
  final int page;

  /// Turns to a page; null: the marks only show the place.
  final ValueChanged<int>? onChanged;

  /// Its look, over `components.pagination`.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final change = onChanged;
    final so = LedgerStyleOf([style, t.components.pagination], const {});
    final picked = LedgerStyleOf(
      [style, t.components.pagination],
      const {WidgetState.selected},
    );
    Widget mark(int i, bool hot) => LedgerEase(
      value: i == page ? 1 : 0,
      builder: (context, at, _) {
        final box = so.sized(
          BoxConstraints.tightFor(
            width: _short + (_long - _short) * at.clamp(0.0, 1.0),
            height: _thick,
          ),
        );
        return Container(
          constraints: box,
          decoration: BoxDecoration(
            color: Color.lerp(
              // A page not shown in the third text colour, at 3:1 at least
              // on the paper and on a sheet, day and night: the rule's colour
              // read 1.3:1 and the marks were lost.
              so.sideColor ?? (hot ? t.textSecondary : t.textTertiary),
              picked.foregroundColor ?? t.textPrimary,
              at.clamp(0.0, 1.0),
            ),
            borderRadius: ledgerGivesCorners(so)
                ? ledgerRadius(t, so, RawCorner.full)
                : BorderRadius.circular(box.minHeight / 2),
            border: so.side == null ? null : Border.fromBorderSide(so.side!),
            boxShadow: so.lift(null),
          ),
        );
      },
    );
    // Each slot is its mark's length and one gap, the gap as wide as the
    // reach a finger or a pointer needs round a short mark, so the gaps
    // either side of the current page's long mark are the others' and the
    // row is centred on its marks. The slot grows with the mark.
    final reach =
        so.tapTargetSize?.width ?? RawTapTargets.of(context).sizeOn().width;
    final side = math.max(_gap / 2, (reach - _short) / 2);
    if (change == null) {
      return Semantics(
        label: ledgerPosition(context, 'Page', page + 1, pageCount),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [for (var i = 0; i < pageCount; i++) mark(i, false)],
        ),
      );
    }
    return Semantics(
      container: true,
      label: LedgerLocalizations.of(context).pages,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            RawTapTargetPadding(
              minSize: so.tapTargetSize,
              child: LedgerPressable(
                onTap: i == page ? _stay : () => change(i),
                semanticLabel: ledgerPosition(
                  context,
                  'Page',
                  i + 1,
                  pageCount,
                ),
                selected: i == page,
                borderRadius: BorderRadius.circular(_thick),
                child: Builder(
                  builder: (context) => Padding(
                    padding:
                        so.padding(Directionality.of(context)) ??
                        EdgeInsets.symmetric(
                          horizontal: side,
                          vertical: LedgerSpacing.s8,
                        ),
                    child: mark(i, LedgerPressStates.isHot(context)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static void _stay() {}

  static const double _short = 12;
  static const double _long = 28;
  static const double _thick = 3;
  static const double _gap = LedgerSpacing.s6;
}
