import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../format.dart';
import '../../parts/narrow.dart';
import '../../theme.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../structure/structure.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

import 'package:ui_core/ui_core.dart';

/// Which of the desktop's columns a [LedgerRegister] keeps: all of them,
/// no account's (one account holds every row), no category's (a
/// category's own register), or neither.
enum LedgerRegisterColumns {
  /// Every column.
  full,

  /// No account column: one account holds every row.
  oneAccount,

  /// No category column: a category's own register.
  noCategory,

  /// Neither the account nor the category column.
  noCategoryOneAccount,
}

typedef _Widths = ({
  double when,
  double lead,
  double? category,
  double? account,
  double amount,
});

/// [w] in a [room] narrower than its columns: `.tx`'s fixed columns need
/// 760 with the day and time, which Ledger's 1024 to 1180 board lacks
/// (its grid spills to the right). Here the category and account columns
/// give way first, then the time's, never below [_cellMin], so the
/// merchant keeps [_nameMin] and the amount stands whole; a space wide
/// enough keeps [w] as it is.
_Widths _fit(_Widths w, double room) {
  final cells = [w.category, w.account].whereType<double>();
  final gaps = _cellGap * (3 + cells.length);
  final need =
      w.when + w.lead + cells.fold(0.0, (a, b) => a + b) + w.amount + gaps;
  var short = need + _nameMin - room;
  if (!room.isFinite || short <= 0) return w;
  double give(double? cell) {
    if (cell == null || short <= 0) return cell ?? 0;
    final take = (cell - _cellMin).clamp(0.0, short);
    short -= take;
    return cell - take;
  }

  final category = w.category == null ? null : give(w.category);
  final account = w.account == null ? null : give(w.account);
  final when = give(w.when);
  return (
    when: when,
    lead: w.lead,
    category: category,
    account: account,
    amount: w.amount,
  );
}

const double _cellGap = 16;
const double _cellMin = 72;
const double _nameMin = 120;

class _RegisterScope extends InheritedWidget {
  const _RegisterScope({
    required this.columns,
    required this.search,
    required this.dayAndTime,
    required this.dense,
    required super.child,
  });

  final LedgerRegisterColumns columns;
  final bool search;
  final bool dayAndTime;
  final bool dense;

  static _RegisterScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RegisterScope>();

  /// The desktop's columns, as `.tx` and its variants grid them.
  _Widths get widths {
    final cat =
        columns == LedgerRegisterColumns.full ||
        columns == LedgerRegisterColumns.oneAccount;
    final acct =
        columns == LedgerRegisterColumns.full ||
        columns == LedgerRegisterColumns.noCategory;
    final lead = dense ? 36.0 : 40.0;
    if (search) {
      return acct
          ? (when: 96, lead: lead, category: 112, account: 96, amount: 104)
          : (when: 96, lead: lead, category: 128, account: null, amount: 104);
    }
    return (
      when: dayAndTime ? 176 : 132,
      lead: lead,
      category: cat ? 200 : null,
      // A category's own register stands the account in the 200 column.
      account: acct ? (cat ? 132 : 200) : null,
      amount: 132,
    );
  }

  @override
  bool updateShouldNotify(_RegisterScope old) =>
      old.columns != columns ||
      old.search != search ||
      old.dayAndTime != dayAndTime ||
      old.dense != dense;
}

/// The register: the transactions as a statement, its day
/// groups 20 apart (28 on the desktop), a month rule where it runs back
/// into an earlier month. On the desktop its rows stand in columns (time,
/// mark, merchant, category, account, amount, as [columns] keeps them)
/// under the column [heads] (their text, the mark's column left blank);
/// [searchResults] narrows the columns to the search's main column; [showDay]
/// widens the first for rows that carry their day (Home's recent
/// activity, with no day groups).
///
/// ```dart
/// LedgerRegister(heads: const ['Time', 'Merchant', 'Category', 'Account', 'Amount'], children: [for (final d in days) LedgerDayGroup(Text(d.label), net: d.net, rows: d.rows)])
/// ```
class LedgerRegister extends StatelessWidget {
  /// A register of [children].
  const LedgerRegister({
    required this.children,
    this.columns = LedgerRegisterColumns.full,
    this.heads,
    this.searchResults = false,
    this.showDay = false,
    this.style,
    super.key,
  });

  /// Its day groups and month rules, or its rows ([showDay]).
  final List<Widget> children;

  /// Which of the desktop's columns stand.
  final LedgerRegisterColumns columns;

  /// The desktop's column heads, in order.
  final List<String>? heads;

  /// Whether it lists search results: the columns narrow to the search's main
  /// column.
  final bool searchResults;

  /// Whether each row carries its day, the first column widened (no day
  /// groups).
  final bool showDay;

  /// The least space its desktop columns stand in with the payee whole (a
  /// name and its tag, 200): under it, in a column beside another (Home's
  /// recent activity, a 1024 window's page), the register takes its phone
  /// form, as a receipt does, rather than cut every payee short.
  static const double _deskFrom = 720;

  /// Its look, over `components.row`.
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: the register is rows
  /// between rules, with no surface to round.
  ///
  /// Reads only `edge`, `side`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerRegisterColumns>('columns', columns))
      ..add(IterableProperty<String>('heads', heads, defaultValue: null))
      ..add(
        FlagProperty(
          'searchResults',
          value: searchResults,
          ifTrue: 'searchResults',
        ),
      )
      ..add(FlagProperty('showDay', value: showDay, ifTrue: 'showDay'));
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
    final so = LedgerStyleOf([style, t.components.row], const {});
    final wide = LedgerLayout.isWide(context);
    final scope = _RegisterScope(
      columns: columns,
      search: searchResults,
      dayAndTime: showDay,
      dense: false,
      child: const SizedBox.shrink(),
    );
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      final c = children[i];
      if (i > 0) {
        if (c is LedgerDayGroup && children[i - 1] is LedgerDayGroup) {
          items.add(SizedBox(height: wide ? _groupGapWide : _groupGap));
        } else if (c is LedgerDayGroup && children[i - 1] is LedgerMonthRule) {
          items.add(const SizedBox(height: _monthAfter));
        } else if (c is LedgerMonthRule) {
          items.add(const SizedBox(height: _monthGap));
        } else if (showDay) {
          items.add(
            ColoredBox(
              color: so.side?.color ?? so.sideColor ?? t.hairline,
              child: SizedBox(height: so.side?.width ?? LedgerLayout.hairline),
            ),
          );
        }
      }
      items.add(c);
    }
    return _RegisterScope(
      columns: columns,
      search: searchResults,
      dayAndTime: showDay,
      dense: false,
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding: so.padding(Directionality.of(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide && heads != null)
              _ColumnHeads(
                heads!,
                scope.widths,
                type: so.textStyle,
                rule: so.side,
              ),
            ...items,
          ],
        ),
      ),
    );
  }

  // `.daygroup + .daygroup` 20 (28); `.month-rule` 28 over it,
  // `.month-rule + .daygroup` 4 under it.
  static const double _groupGap = 20;
  static const double _groupGapWide = 28;
  static const double _monthGap = 28;
  static const double _monthAfter = 4;
}

class _ColumnHeads extends StatelessWidget {
  const _ColumnHeads(this.words, this.widths, {this.type, this.rule});

  final List<String> words;
  final _Widths widths;

  // The register's words and rule, from its style.
  final TextStyle? type;
  final BorderSide? rule;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) => _heads(context, _fit(widths, room.maxWidth)),
  );

  Widget _heads(BuildContext context, _Widths widths) {
    final t = context.ledgerTheme;
    Text head(String w, {bool end = false}) => Text(
      upperCaseFor(w, Localizations.maybeLocaleOf(context)),
      semanticsLabel: w,
      maxLines: 1,
      softWrap: false,
      textAlign: end ? TextAlign.right : null,
      style: type == null ? t.meta : t.meta.merge(type),
    );
    var i = 0;
    String next() => i < words.length ? words[i++] : '';
    final when = next(), name = next();
    final cat = widths.category == null ? null : next();
    final acct = widths.account == null ? null : next();
    final amount = next();
    return Container(
      padding: const EdgeInsets.only(bottom: LedgerSpacing.s8),
      decoration: BoxDecoration(
        border: Border(bottom: rule ?? BorderSide(color: t.border)),
      ),
      child: Row(
        spacing: _gap,
        children: [
          SizedBox(width: widths.when, child: head(when)),
          // The heads' mark column is 36 wide in every register.
          const SizedBox(width: LedgerSpacing.s36),
          Expanded(child: head(name)),
          if (cat != null) SizedBox(width: widths.category, child: head(cat)),
          if (acct != null) SizedBox(width: widths.account, child: head(acct)),
          SizedBox(width: widths.amount, child: head(amount, end: true)),
        ],
      ),
    );
  }

  static const double _gap = 16;
}

/// A day of the register: its head (the day in the capitals,
/// its date [note] for Today and Yesterday, its [net] at the end: what was
/// spent and received, moves between the owner's accounts left out) over
/// its [rows], denser than a page's rows (36 marks, 10 above and below).
///
/// ```dart
/// LedgerDayGroup(Text('Today'), note: Text('Wed, Oct 28'), net: -9.65, rows: [LedgerTransactionRow(title: Text('Blue Fern Café'), category: Text('Dining out'), when: Text('8:12 AM'), account: Text('Checking'), amount: -9.65)])
/// ```
class LedgerDayGroup extends StatelessWidget {
  /// A day worded [label], its [net] over its [rows].
  const LedgerDayGroup(
    this.label, {
    required this.net,
    required this.rows,
    this.note,
    this.style,
    super.key,
  });

  /// The day, in the capitals (Today).
  final Widget label;

  /// The day's date, for Today and Yesterday.
  final Widget? note;

  /// What the day spent and received, moves left out.
  final num net;

  /// The day's transactions.
  final List<Widget> rows;

  /// Its look, over `components.head`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ledgerSlotProperty('note', note, defaultValue: null))
      ..add(DiagnosticsProperty<num>('net', net));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final outer = _RegisterScope.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final so = LedgerStyleOf([style, t.components.head], const {});
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    // `.dayhead-net .amt`: 12.5 (13) on the amount's own 20 px line
    // (`.amt`'s 14px/20px keeps its px).
    final base = t.amount.sized(wide ? _netWide : _net).line(_netLine);
    // `.dayhead-net` is a span in the body's 15/1.45 line: that strut, deeper
    // than the amount's, sets the head's height (21.75 of words, 41.75 in all
    // on a phone).
    final strut = StrutStyle.fromTextStyle(t.body);
    final parts = LedgerFormat.moneyParts(context, net, showSign: true);
    final moneyIn = net > 0;
    final netInk = moneyIn ? t.moneyIn : t.textSecondary;
    final netText = net == 0
        ? Text.rich(
            TextSpan(
              text: '${parts.symbol}${parts.whole}',
              children: [
                TextSpan(
                  text: '${parts.decimalSeparator}${parts.cents}',
                  style: TextStyle(color: t.moveCents),
                ),
              ],
            ),
            strutStyle: strut,
            textDirection: TextDirection.ltr,
            style: base.copyWith(fontWeight: FontWeight.w400, color: t.move),
          )
        : Text.rich(
            TextSpan(
              text: '${parts.sign}${parts.symbol}${parts.whole}',
              children: [
                TextSpan(
                  text: '${parts.decimalSeparator}${parts.cents}',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: moneyIn ? t.moneyInCents : t.textTertiary,
                  ),
                ),
              ],
            ),
            strutStyle: strut,
            textDirection: TextDirection.ltr,
            style: base.colored(netInk),
          );
    final head = Container(
      constraints: so.sized(const BoxConstraints()),
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.only(
            top: wide ? _headTopWide : _headTop,
            bottom: wide ? _headFootWide : _headFoot,
          ),
      decoration: BoxDecoration(
        color: so.backgroundColor,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        boxShadow: so.lift(null),
        border: Border(
          bottom: so.side ?? BorderSide(color: so.sideColor ?? t.border),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: _headGap,
        children: [
          // At a large text size the note drops whole under the day when
          // the two don't fit side by side, never broken mid-date.
          if (larger && note != null)
            Expanded(
              child: Wrap(
                spacing: _headGap,
                children: [
                  Semantics(
                    header: true,
                    child: ledgerText(
                      label,
                      upper: true,
                      style: so.textStyleOver(t.label),
                    ),
                  ),
                  ledgerText(note!, upper: true, style: t.meta),
                ],
              ),
            )
          else ...[
            Semantics(
              header: true,
              child: ledgerText(
                label,
                upper: true,
                style: so.textStyleOver(t.label),
              ),
            ),
            // The note gives way to the net on a narrow head.
            if (note case final words?)
              Expanded(
                child: ledgerText(
                  words,
                  upper: true,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.meta,
                ),
              )
            else
              const Spacer(),
          ],
          Semantics(
            label: LedgerLocalizations.of(context)
                .netLabel(LedgerFormat.money(context, net, showSign: true)),
            excludeSemantics: true,
            // The amounts hang at their column's right in either direction;
            // in a right-to-left register's columns the day's net stands
            // over them there, not at the row's far end.
            child: wide && outer != null && rtl
                ? SizedBox(
                    width: outer.widths.amount,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: netText,
                    ),
                  )
                : netText,
          ),
        ],
      ),
    );
    return _RegisterScope(
      columns: outer?.columns ?? LedgerRegisterColumns.full,
      search: outer?.search ?? false,
      dayAndTime: false,
      dense: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head,
          LedgerRows(children: rows),
        ],
      ),
    );
  }

  // `.dayhead`: 10 0 9 (12 0 10), its parts 10 apart; the net 12.5 (13).
  static const double _headTop = 10;
  static const double _headFoot = 9;
  static const double _headTopWide = 12;
  static const double _headFootWide = 10;
  static const double _headGap = 10;
  static const double _net = 12.5;
  static const double _netWide = 13;
  static const double _netLine = 20;
}

/// One transaction in the register: its mark (the merchant's
/// monogram, green on its overlay for money in, a dashed [glyph] for a move
/// between the owner's accounts), its [title] (a [pending] one tagged),
/// under it its [category] and [when], its signed amount at the end; on
/// the desktop in the register's columns, its [account] among them. One
/// link to its record; read as one line.
///
/// ```dart
/// LedgerTransactionRow(title: Text('Blue Fern Café'), category: Text('Dining out'), when: Text('8:12 AM'), account: Text('Wren Card'), amount: -6.75, pending: true, onTap: () {})
/// ```
class LedgerTransactionRow extends StatelessWidget {
  /// A transaction: [title], [category], [when], [account] and [amount].
  const LedgerTransactionRow({
    required this.title,
    required this.category,
    required this.when,
    required this.account,
    required this.amount,
    this.initials,
    this.glyph,
    this.pending = false,
    this.pendingLabel,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The merchant or the payer.
  final Widget title;

  /// The transaction's category.
  final Widget category;

  /// When it happened.
  final Widget when;

  /// The account it was on, in its column on the desktop.
  final Widget account;

  /// The amount, signed.
  final num amount;

  /// The monogram's letters, when not the title's own.
  final String? initials;

  /// A move's glyph (a transfer's arrows, a card's payment): drawn dashed,
  /// its amount quiet.
  final Widget? glyph;

  /// Whether it has not settled yet, tagged.
  final bool pending;

  /// The pending tag's text.
  /// Null says `LedgerLocalizations.pending` ("Pending" in English).
  final Widget? pendingLabel;

  /// Opens the transaction's record.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.row`.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('category', category))
      ..add(ledgerSlotProperty('when', when))
      ..add(ledgerSlotProperty('account', account))
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(ledgerSlotProperty('glyph', glyph, defaultValue: null))
      ..add(FlagProperty('pending', value: pending, ifTrue: 'pending'))
      ..add(
        ledgerSlotProperty('pendingLabel', pendingLabel, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final scope = _RegisterScope.of(context);
    final dense = scope?.dense ?? false;
    final so = LedgerStyleOf([style, t.components.row], const {});
    final room = so.padding(Directionality.of(context));
    final moved = glyph != null;
    final lead = moved
        ? LedgerGlyph(
            glyph!,
            tone: LedgerGlyphTone.move,
            size: dense ? LedgerGlyphSize.dense : LedgerGlyphSize.row,
            style: so.iconSize == null
                ? null
                : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
          )
        : LedgerMonogram(
            ledgerTextOf(title) ?? '',
            initials: initials,
            tone: amount > 0
                ? LedgerMonogramTone.moneyIn
                : LedgerMonogramTone.plain,
            size: dense ? LedgerMonogramSize.dense : LedgerMonogramSize.row,
          );
    // One line, as Ledger sets it; at a large text size the name wraps,
    // whole.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final name = ledgerTitle(
      context,
      ledgerText(title),
      tag: pending
          ? LedgerTag(
              pendingLabel ?? Text(LedgerLocalizations.of(context).pending),
            )
          : null,
      maxLines: larger ? null : 1,
      style: so.textStyleOver(t.rowTitle),
    );
    final figure = LedgerAmount.entry(
      amount,
      moved: moved,
      textAlign: TextAlign.right,
    );
    final side = t.bodySmall;
    final timeStyle = t.meta.sized(wide ? 12 : 11).line(18).tracked(0);
    final Widget row;
    if (wide) {
      final widths = (scope ?? _phoneScope).widths;
      final cells = side.sized(14).colored(t.textSecondary);
      row = Padding(
        padding:
            room ??
            EdgeInsets.symmetric(
              vertical: dense ? LedgerSpacing.s8 : LedgerSpacing.s12,
            ),
        child: LayoutBuilder(
          builder: (context, room) {
            final w = _fit(widths, room.maxWidth);
            return Row(
              spacing: LedgerSpacing.s16,
              children: [
                SizedBox(
                  width: w.when,
                  child: ledgerText(
                    when,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: timeStyle,
                  ),
                ),
                SizedBox(
                  width: w.lead,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: lead,
                  ),
                ),
                Expanded(child: name),
                if (w.category != null)
                  SizedBox(
                    width: w.category,
                    child: ledgerText(
                      category,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: cells,
                    ),
                  ),
                if (w.account != null)
                  SizedBox(
                    width: w.account,
                    child: ledgerText(
                      account,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: cells,
                    ),
                  ),
                SizedBox(width: w.amount, child: figure),
              ],
            );
          },
        ),
      );
    } else {
      row = Padding(
        padding:
            room ??
            EdgeInsets.symmetric(
              vertical: dense ? LedgerSpacing.s10 : LedgerSpacing.s14,
            ),
        child: Row(
          spacing: LedgerSpacing.s14,
          children: [
            lead,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  name,
                  // `.tx-cat` and `.tx-when` are grid cells of one 18 row,
                  // top to top: on a shared baseline the mono's would stand
                  // 0.6 lower and the row 0.6 longer. `.tx-when` 14 after
                  // the category, pulled back 6; where the two do not fit
                  // one line (a large text size), the time turns under,
                  // whole.
                  Wrap(
                    spacing: LedgerSpacing.s8,
                    children: [
                      ledgerText(
                        category,
                        maxLines: larger ? null : 1,
                        overflow: larger ? null : TextOverflow.ellipsis,
                        style: side,
                      ),
                      ledgerText(when, style: timeStyle),
                    ],
                  ),
                ],
              ),
            ),
            figure,
          ],
        ),
      );
    }
    final words = [
      ledgerTextOf(title),
      if (pending)
        pendingLabel == null
            ? LedgerLocalizations.of(context).pending
            : ledgerTextOf(pendingLabel),
      ledgerTextOf(category),
      ledgerTextOf(when),
      if (wide) ledgerTextOf(account),
      LedgerFormat.money(context, amount, showSign: true),
    ].nonNulls.join(', ');
    return LedgerPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: onTap,
      role: LedgerPressRole.link,
      semanticLabel: words,
      borderRadius: ledgerGivesCorners(so)
          ? ledgerRadius(t, so, RawCorner.none)
          : BorderRadius.zero,
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        decoration:
            so.backgroundColor == null &&
                so.side == null &&
                so.shadows == null &&
                !ledgerGivesCorners(so)
            ? null
            : BoxDecoration(
                color: so.backgroundColor,
                borderRadius: ledgerGivesCorners(so)
                    ? ledgerRadius(t, so, RawCorner.none)
                    : null,
                border: so.side == null ? null : Border(bottom: so.side!),
                boxShadow: so.lift(null),
              ),
        child: row,
      ),
    );
  }

  static const _phoneScope = _RegisterScope(
    columns: LedgerRegisterColumns.full,
    search: false,
    dayAndTime: false,
    dense: false,
    child: SizedBox.shrink(),
  );
}
