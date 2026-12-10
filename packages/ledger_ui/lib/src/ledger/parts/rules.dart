import 'package:flutter/widgets.dart';

import '../book_marks.dart';
import '../chrome_metrics.dart';
import '../theme.dart';

/// The rule over a total, as the theme's [LedgerRules.totals] draws it: two
/// rules 4 apart (Ledger's own), one, or none, in the head rule's colour,
/// standing 4 tall either way so the total keeps its place. Says nothing.
/// [color] draws it in another ink (a picker in error closes on the danger
/// red). Plumbing of the totals.
Widget ledgerTotalRule(LedgerThemeData t, {Color? color}) => ExcludeSemantics(
  child: Container(
    height: LedgerChromeMetrics.doubleRule,
    decoration: switch (t.marks.rules.totals) {
      LedgerTotalRule.double => BoxDecoration(
        border: Border(
          top: BorderSide(color: color ?? t.headRule),
          bottom: BorderSide(color: color ?? t.headRule),
        ),
      ),
      LedgerTotalRule.single => BoxDecoration(
        border: Border(top: BorderSide(color: color ?? t.headRule)),
      ),
      LedgerTotalRule.none => null,
    },
  ),
);

/// [figure] closed as an accountant closes a column, where the theme asks
/// for it ([LedgerRules.underlineTotals]): two rules under it, 2 apart, in
/// the head rule's colour. Plumbing of the totals.
Widget ledgerClosedFigure(LedgerThemeData t, Widget figure) =>
    !t.marks.rules.underlineTotals
    ? figure
    : Container(
        padding: const EdgeInsets.only(bottom: _apart),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.headRule)),
        ),
        child: Container(
          padding: const EdgeInsets.only(bottom: _under),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.headRule)),
          ),
          child: figure,
        ),
      );

const double _apart = 2;
const double _under = 1;

/// The paper under a page, as the theme's [LedgerPaper.grain] lays it, and
/// the red double margin rule down its start ([LedgerRules.margin]) at
/// [margin] from the start edge: laid lines (close lines across, chain
/// lines down), feint lines every 24, or a grid every 16, in the faint
/// rule's colour. Plumbing of the screen.
class LedgerPaperPainter extends CustomPainter {
  /// The paper's [grain] in [color], with the margin rule in [marginColor]
  /// at [margin] from the start ([rtl]: from the right).
  const LedgerPaperPainter({
    required this.grain,
    required this.color,
    required this.marginColor,
    required this.rtl,
    this.margin,
  });

  /// The grain.
  final LedgerPaperGrain grain;

  /// The grain's colour.
  final Color color;

  /// Where the margin rule stands from the start edge; null draws none.
  final double? margin;

  /// The margin rule's colour.
  final Color marginColor;

  /// Whether the start is the right edge.
  final bool rtl;

  /// Whether the [paper] (and [rules]) under a page draw anything.
  static bool draws(LedgerPaper paper, LedgerRules rules) =>
      paper.grain != LedgerPaperGrain.plain || rules.margin;

  @override
  void paint(Canvas canvas, Size size) {
    final hair = Paint()
      ..color = color
      ..strokeWidth = 1;
    switch (grain) {
      case LedgerPaperGrain.plain:
        break;
      case LedgerPaperGrain.laid:
        final close = Paint()
          ..color = color.withValues(alpha: color.a * .5)
          ..strokeWidth = 1;
        for (var y = 1.5; y < size.height; y += 3) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), close);
        }
        for (var x = 13.5; x < size.width; x += 26) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), hair);
        }
      case LedgerPaperGrain.feint:
        for (var y = 23.5; y < size.height; y += 24) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), hair);
        }
      case LedgerPaperGrain.quadrille:
        for (var y = 15.5; y < size.height; y += 16) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), hair);
        }
        for (var x = 15.5; x < size.width; x += 16) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), hair);
        }
    }
    final at = margin;
    if (at != null) {
      final rule = Paint()
        ..color = marginColor
        ..strokeWidth = 1;
      for (final x in [at + .5, at + _marginApart + .5]) {
        final dx = rtl ? size.width - x : x;
        canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), rule);
      }
    }
  }

  static const double _marginApart = 3;

  @override
  bool shouldRepaint(LedgerPaperPainter old) =>
      old.grain != grain ||
      old.color != color ||
      old.margin != margin ||
      old.marginColor != marginColor ||
      old.rtl != rtl;
}
