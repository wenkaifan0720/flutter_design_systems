/// The rules a ledger draws between its parts.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A rule between parts of a page: the hairline between rows, [strong] the
/// ink rule under a head, [total] the accountant's double rule over a sum.
/// With a [label] the rule breaks for it at the reading start, the words in
/// the mono capitals (OCTOBER, EARLIER), and a screen reader hears them as a
/// heading; without, it says nothing. [vertical] stands it upright between
/// columns, as tall as its row.
///
/// ```dart
/// LedgerDivider(label: Text('Earlier'))
/// ```
class LedgerDivider extends StatelessWidget {
  /// A hairline rule, broken for [label] when given.
  const LedgerDivider({
    this.label,
    this.strong = false,
    this.total = false,
    this.vertical = false,
    this.style,
    super.key,
  }) : assert(!(vertical && label != null));

  /// The words the rule breaks for.
  final Widget? label;

  /// Whether it is the ink rule.
  final bool strong;

  /// Whether it is the double rule over a sum.
  final bool total;

  /// Whether it stands upright between columns.
  final bool vertical;

  /// Its look, over `components.divider`.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(FlagProperty('strong', value: strong, ifTrue: 'strong'))
      ..add(FlagProperty('total', value: total, ifTrue: 'total'))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.divider], const {});
    final ink =
        so.side?.color ??
        so.sideColor ??
        (strong || total ? t.headRule : t.hairline);
    final thick = so.side?.width ?? 1;
    if (vertical) {
      return ExcludeSemantics(
        child: Padding(
          padding: so.padding(Directionality.of(context)) ?? EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: so.sized(BoxConstraints.tightFor(width: thick)),
            child: ColoredBox(color: ink),
          ),
        ),
      );
    }
    final rule = total
        ? Column(
            mainAxisSize: MainAxisSize.min,
            spacing: LedgerChromeMetrics.focusGap,
            children: [
              for (var i = 0; i < 2; i++)
                SizedBox(
                  height: thick,
                  width: double.infinity,
                  child: ColoredBox(color: ink),
                ),
            ],
          )
        : ConstrainedBox(
            constraints: so.sized(
              BoxConstraints.tightFor(height: thick, width: double.infinity),
            ),
            child: ColoredBox(color: ink),
          );
    final room = so.padding(Directionality.of(context));
    final words = label;
    if (words == null) {
      return ExcludeSemantics(
        child: room == null ? rule : Padding(padding: room, child: rule),
      );
    }
    return Semantics(
      header: true,
      label: ledgerTextOf(words),
      excludeSemantics: true,
      child: Padding(
        padding: room ?? EdgeInsets.zero,
        child: Row(
          spacing: LedgerSpacing.s12,
          children: [
            ledgerText(
              words,
              upper: true,
              style: so.textStyleIn(
                t.meta,
                so.foregroundColor ?? t.textSecondary,
              ),
            ),
            Expanded(child: rule),
          ],
        ),
      ),
    );
  }
}
