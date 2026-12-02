import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/narrow.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../engravings/engravings.dart';
import '../money/money.dart';
import '../seal/seal.dart';
import '../structure/structure.dart';
import '../../parts/content.dart';

/// A slip of the light paper: 6 round, lifted off the page by
/// its shadow. What a receipt, a cheque and a memo are printed on.
///
/// ```dart
/// LedgerSlip(child: memo)
/// ```
class LedgerSlip extends StatelessWidget {
  /// A slip holding [child].
  const LedgerSlip({required this.child, this.padding, this.style, super.key});

  /// What is printed on the slip.
  final Widget child;

  /// The room round [child]; null takes the style's, then the slip's own.
  final EdgeInsetsGeometry? padding;

  /// The slip's look, over `components.slip`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    final paper = so.paper(
      BoxDecoration(
        color: t.surface,
        borderRadius: ledgerRadius(t, so, RawCorner.medium),
        boxShadow: t.paperShadow,
      ),
    );
    // A card for the keyline check: what is printed on it starts and ends
    // on its side room.
    return RawKeylineRegion(
      label: 'slip',
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding: padding ?? so.padding(Directionality.of(context)),
        decoration: paper,
        child: _SlipCorners(
          corners: paper.borderRadius ?? BorderRadius.zero,
          child: child,
        ),
      ),
    );
  }
}

// The corners of the slip a band is printed on: its band's top corners
// are the slip's own, an app's included.
class _SlipCorners extends InheritedWidget {
  const _SlipCorners({required this.corners, required super.child});

  final BorderRadiusGeometry corners;

  // The top corners of the slip above [context], square at the foot; a
  // band outside a slip takes the slip's own step.
  static BorderRadius topOf(BuildContext context, LedgerThemeData t) {
    final slip = context.dependOnInheritedWidgetOfExactType<_SlipCorners>();
    final r = (slip?.corners ?? ledgerStep(t, RawCorner.medium)).resolve(
      Directionality.of(context),
    );
    return BorderRadius.only(topLeft: r.topLeft, topRight: r.topRight);
  }

  @override
  bool updateShouldNotify(_SlipCorners old) => old.corners != corners;
}

/// The slip's sides: 20 (36 from 1024), as a receipt and a cheque inset
/// their words.
double _side(bool wide) => wide ? 36 : 20;

/// A slip's band of guilloche across its head: 14 tall,
/// the green at .5, its top corners the slip's. It stands first on a
/// [LedgerSlip], edge to edge (outside the slip's side room), over a
/// [LedgerSlipHead]: how a page prints its own slip (a new goal's form, a
/// member's card) as the receipt, the cheque and the statement are
/// printed. It says nothing.
///
/// ```dart
/// LedgerSlip(child: Column(children: [const LedgerSlipBand(), Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(children: [const LedgerSlipHead(Text('Wren · New goal'), Text('Savings')), ...fields]))]))
/// ```
class LedgerSlipBand extends StatelessWidget {
  /// The band across a slip's head.
  const LedgerSlipBand({this.style, super.key});

  /// Its look, over `components.receipt`.
  ///
  /// `side` doesn't apply: the band is a strip of the guilloche with no edge of
  /// its own.
  ///
  /// Reads only `fill`, `shape`, `borderRadius`, `corners`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // `.receipt-band`: height 14, color var(--green), opacity .5, radius
    // var(--r-sheet) var(--r-sheet) 0 0.
    final so = LedgerStyleOf([style, t.components.receipt], const {});
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadiusOf(
                t,
                so,
                const RawCorners.only(
                  topStart: RawCorner.medium,
                  topEnd: RawCorner.medium,
                ),
                bottom: false,
              )
            : _SlipCorners.topOf(context, t),
        child: Opacity(
          opacity: .5,
          child: so.bounded(LedgerGuillocheBand(color: so.fill ?? t.accent)),
        ),
      ),
    );
  }
}

/// The tear line across a slip: a half-round notch cut from
/// each edge (9 by 18, the page's paper showing) and the perforation
/// between them, 14 in from each (22 from 1024). It says nothing.
///
/// ```dart
/// LedgerStub()
/// ```
class LedgerStub extends StatelessWidget {
  /// The tear line across a slip.
  const LedgerStub({this.style, super.key});

  /// Its look, over `components.stub`.
  ///
  /// Reads only `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final so = LedgerStyleOf([style, t.components.stub], const {});
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: so.sized(const BoxConstraints.tightFor(height: 18)),
        child: Row(
          children: [
            CustomPaint(
              size: const Size(9, 18),
              painter: _NotchPainter(t, start: true),
            ),
            Expanded(
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(
                      horizontal: wide ? 22 : LedgerSpacing.s14,
                    ),
                child: const LedgerPerforation(),
              ),
            ),
            CustomPaint(
              size: const Size(9, 18),
              painter: _NotchPainter(t, start: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotchPainter extends CustomPainter {
  _NotchPainter(this.t, {required this.start});

  final LedgerThemeData t;
  final bool start;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    // The cut reaches over the slip's 1 px edge, so the edge stops at the
    // notch rather than running across its mouth.
    final shape = RRect.fromRectAndCorners(
      Rect.fromLTWH(start ? -1 : 0, 0, size.width + 1, size.height),
      topRight: start ? r : Radius.zero,
      bottomRight: start ? r : Radius.zero,
      topLeft: start ? Radius.zero : r,
      bottomLeft: start ? Radius.zero : r,
    );
    canvas.drawRRect(shape, Paint()..color = t.background);
    // `inset ∓1px 0 0 rgba(20, 26, 31, .08)`: a hair along its round edge.
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRRect(
        shape.shift(Offset(start ? -1 : 1, 0)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x14141A1F),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_NotchPainter old) => old.t != t || old.start != start;
}

/// A slip's head: what the slip is ([start]: its kind)
/// and its number, date or class at the far side ([end]), in the mono
/// capitals at 10; 12 under the [LedgerSlipBand] (16 from 1024), 18 over
/// what follows (26). Inside the slip's side room.
///
/// ```dart
/// LedgerSlipHead(Text('Wren · New goal'), Text('Savings'))
/// ```
class LedgerSlipHead extends StatelessWidget {
  /// A slip's head: [start] and [end].
  const LedgerSlipHead(this.start, this.end, {this.style, super.key});

  /// The slip's kind (Wren · Transaction), at its start.
  final Widget start;

  /// Its number, date or class (No. T280812BLUE, Savings), at its end.
  final Widget end;

  /// Its look, over `components.receipt`.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('start', start))
      ..add(ledgerSlotProperty('end', end));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    // `.receipt-head .meta`: set 11 (no words under
    // 11 px), on the meta's 16px line (`.meta`: 11px/16px);
    // `.receipt-head`: padding 12px 0 18px (16px 0 26px from 1024), gap 12px.
    final so = LedgerStyleOf([this.style, t.components.receipt], const {});
    final style = so.wordsOver(t.meta.sized(11).line(16));
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.only(
            top: wide ? LedgerSpacing.s16 : LedgerSpacing.s12,
            bottom: wide ? 26 : 18,
          ),
      // At a large text size the end turns under the start when the two do
      // not fit one line, rather than squeeze the kind's words apart.
      child: larger
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: LedgerSpacing.s12,
              runSpacing: LedgerSpacing.s2,
              children: [
                ledgerText(start, upper: true, style: style),
                ledgerText(end, upper: true, style: style),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: LedgerSpacing.s12,
              children: [
                Flexible(child: ledgerText(start, upper: true, style: style)),
                ledgerText(end, upper: true, style: style),
              ],
            ),
    );
  }
}

/// A transaction's receipt, printed on a [LedgerSlip]: the
/// guilloche band, its [kind] and [number], the [leading] beside the [name]
/// in the serif and its [subtitle], the engraved [figure] with the [seal]
/// pressed at its end (both sized for a receipt), the tear line, then its
/// [details] (key and value lines).
///
/// ```dart
/// LedgerReceipt(kind: Text('Wren · Transaction'), number: Text('No. T280812BLUE'), leading: const LedgerMonogram('Blue Fern Café', size: LedgerMonogramSize.record), name: Text('Blue Fern Café'), subtitle: Text('Dining out · Wren Card ··7730'), figure: const LedgerFigure(-6.75), seal: const LedgerSeal(kicker: Text('Wren Card'), value: Text('Pending'), foot: Text('Oct 28'), tone: LedgerSealTone.plain), details: const [LedgerKeyValue(Text('Status'), Text('Pending'))])
/// ```
class LedgerReceipt extends StatelessWidget {
  /// A receipt for [name]: [figure], [seal] and [details].
  const LedgerReceipt({
    required this.kind,
    required this.number,
    required this.leading,
    required this.name,
    required this.subtitle,
    required this.figure,
    required this.seal,
    required this.details,
    this.style,
    super.key,
  });

  /// What the slip is (Wren · Transaction).
  final Widget kind;

  /// The receipt's number (No. T280812BLUE).
  final Widget number;

  /// The mark beside the name, usually a [LedgerMonogram].
  final Widget leading;

  /// The merchant or the payer, in the serif.
  final Widget name;

  /// A line under the name (the category and the account).
  final Widget subtitle;

  /// The sum; printed at the receipt's size.
  final LedgerFigure figure;

  /// The verdict; pressed at the receipt's size.
  final LedgerSeal seal;

  /// The lines under the tear, usually [LedgerKeyValue]s.
  final List<Widget> details;

  /// The narrowest a receipt is set in its desktop form: in a narrower
  /// slot (a column beside a form) it takes the phone's.
  static const double _deskFrom = 520;

  /// Between the figure and its seal (Ledger's 12).
  static const double _figureSealGap = LedgerSpacing.s12;

  /// Its look, over `components.receipt`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('kind', kind))
      ..add(ledgerSlotProperty('number', number))
      ..add(ledgerSlotProperty('name', name))
      ..add(ledgerSlotProperty('subtitle', subtitle))
      ..add(DiagnosticsProperty<LedgerFigure>('figure', figure))
      ..add(DiagnosticsProperty<LedgerSeal>('seal', seal));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        LedgerLayout.isWide(context) && box.maxWidth < _deskFrom
        ? LedgerNarrowScope(child: Builder(builder: _build))
        : _build(context),
  );

  Widget _build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final side = _side(wide);
    final size = wide
        ? LedgerSealSize.receipt.desk
        : LedgerSealSize.receipt.phone;
    final stamp = LedgerSeal(
      kicker: seal.kicker,
      value: seal.value,
      foot: seal.foot,
      tone: seal.tone,
      size: LedgerSealSize.receipt,
    );
    // `.receipt .seal`: margin 0 -4px -6px 0 (0 4px 0 0 from 1024). Its
    // ring ends on the slip's side room here, as the details' values do:
    // Ledger's 4 past it on a phone (4 short from 1024) read as nearly
    // aligned, not as stamped. It still sinks 6 into the stub's room.
    // An oval or a box stamp stands wider than tall.
    final across = size * t.marks.stamp.shape.aspect;
    final pressed = wide
        ? SizedBox(width: across, height: size, child: stamp)
        : SizedBox(
            width: across,
            height: size - 6,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: across,
              maxWidth: across,
              minHeight: size,
              maxHeight: size,
              child: stamp,
            ),
          );
    final so = LedgerStyleOf([style, t.components.receipt], const {});
    final name0 = so.wordsOver(
      wide ? t.title.sized(40).line(42) : t.title.line(32),
    );
    return LedgerSlip(
      style: ledgerLayered(style, t.components.receipt),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LedgerSlipBand(),
          Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                EdgeInsets.fromLTRB(
                  side,
                  0,
                  side,
                  wide ? LedgerSpacing.s8 : LedgerSpacing.s6,
                ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LedgerSlipHead(kind, number),
                Row(
                  spacing: LedgerSpacing.s14,
                  children: [
                    leading,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: ledgerText(name, style: name0),
                          ),
                          const SizedBox(height: LedgerSpacing.s4),
                          ledgerText(subtitle, style: t.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: wide ? 36 : 28,
                    bottom: wide ? 30 : 22,
                  ),
                  child: LayoutBuilder(
                    builder: (context, row) => Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: _figureSealGap,
                      children: [
                        // The figure stands whole (`white-space: nowrap`);
                        // when it and the seal overrun the row, as a
                        // paycheck's +$3,412.50 does on a phone, the seal
                        // gives way into the slip's side (`.seal { flex:
                        // none }` overflowing), its round pressed in full.
                        // A figure wider than the row itself (seven
                        // figures at a large text size) is set smaller to
                        // fit, never cut.
                        LimitedBox(
                          maxWidth: math.max(0, row.maxWidth - _figureSealGap),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.bottomStart,
                            child: LedgerFigure(
                              figure.amount,
                              size: LedgerFigureSize.receipt,
                              tone: figure.tone,
                              showSign: figure.showSign,
                              showCents: figure.showCents,
                            ),
                          ),
                        ),
                        Flexible(child: pressed),
                      ],
                    ),
                  ),
                ),
                _Bleed(side: side, child: const LedgerStub()),
                Padding(
                  padding: const EdgeInsets.only(bottom: LedgerSpacing.s6),
                  child: LedgerRows(children: details),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A child stood across the slip's sides (CSS's negative side margins).
class _Bleed extends StatelessWidget {
  const _Bleed({required this.side, required this.child});

  final double side;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => OverflowBox(
      alignment: Alignment.center,
      minWidth: box.maxWidth + 2 * side,
      maxWidth: box.maxWidth + 2 * side,
      // Its own height is the child's: in a column (unbounded) the box
      // would otherwise try to be infinitely tall.
      fit: OverflowBoxFit.deferToChild,
      child: child,
    ),
  );
}
