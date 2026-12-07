import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/dashed.dart';
import '../../parts/end_glyph.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../receipt/receipt.dart';
import '../seal/seal.dart';
import '../structure/structure.dart';
import '../../parts/content.dart';

import '../../style.dart';
import '../../parts/styled.dart';

/// The serif at [px] on a [line], tracked [em]: the slips' text in the
/// serif (`font: 400 <px>/<line> var(--serif)`).
TextStyle _serif(LedgerThemeData t, double px, double line, double em) =>
    t.title.sized(px).line(line).tracked(em);

/// A memo on its slip: a short verdict in the serif at 28 (its
/// [text], then its [over] text in the vermilion italic, then
/// [textAfter]) beside its [seal] (pressed at the memo's 92; under the text
/// at a large text size), and under a
/// hairline its foot: a [leading] (a monogram), the [note] (its [noteAmount]
/// in the semibold mono text colour, then [noteAfter]) and a chevron. With [onTap]
/// the foot is one link. Line breaks in the text is the caller's (\n).
///
/// ```dart
/// LedgerMemo(text: Text('Dining out is\n'), over: Text('\$36.40 over'), textAfter: Text('\nbudget.'), seal: const LedgerSeal(kicker: Text('Dining'), value: Text('Over'), foot: Text('+\$36.40'), tone: LedgerSealTone.over), leading: const LedgerMonogram('Blue Fern Café', size: LedgerMonogramSize.dense), note: Text('13 visits to Blue Fern Café\ncame to '), noteAmount: Text('\$84.25'), noteAfter: Text('.'), onTap: () {})
/// ```
class LedgerMemo extends StatelessWidget {
  /// A memo: its verdict's text beside its [seal], its [note] under them.
  const LedgerMemo({
    required this.text,
    required this.seal,
    required this.note,
    this.over,
    this.textAfter,
    this.leading,
    this.noteAmount,
    this.noteAfter,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The verdict's text before the over text.
  final Widget text;

  /// The text sets in the vermilion italic: how far over.
  final Widget? over;

  /// The verdict's text after them.
  final Widget? textAfter;

  /// The verdict, pressed at the memo's size.
  final LedgerSeal seal;

  /// The foot's mark before its text (a dense [LedgerMonogram]).
  final Widget? leading;

  /// The foot's text, then its amount and the text after it.
  final Widget note;

  /// The foot's amount, in the semibold mono text colour.
  final Widget? noteAmount;

  /// The foot's text after its amount.
  final Widget? noteAfter;

  /// Opens what the foot names (the merchant).
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.slip`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('text', text))
      ..add(ledgerSlotProperty('over', over, defaultValue: null))
      ..add(ledgerSlotProperty('textAfter', textAfter, defaultValue: null))
      ..add(DiagnosticsProperty<LedgerSeal>('seal', seal))
      ..add(ledgerSlotProperty('note', note))
      ..add(ledgerSlotProperty('noteAmount', noteAmount, defaultValue: null))
      ..add(ledgerSlotProperty('noteAfter', noteAfter, defaultValue: null))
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
    final so = LedgerStyleOf([style, t.components.slip], const {});
    // `.memo-text`: 400 28px/30px var(--serif), letter-spacing -.005em;
    // `.memo-text .over`: italic, var(--red).
    final words = so.textStyleOver(_serif(t, 28, 30, -.005));
    // `.memo-foot`: 13px/18px, var(--ink-2); `b.ink.mono`: 600, var(--ink),
    // the mono at 12, untracked.
    final foot = t.bodySmall.colored(t.textSecondary);
    final amount = t.amount
        .sized(12)
        .tracked(0)
        .line(18)
        .semibold
        .colored(t.textPrimary);
    final footRow = Container(
      // `.memo-foot`: margin-top 16px (the gap above), padding-top 14px,
      // border-top 1px solid var(--rule-2), gap 12px, align-items center.
      padding: const EdgeInsets.only(top: LedgerSpacing.s14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.hairline)),
      ),
      child: Row(
        spacing: LedgerSpacing.s12,
        children: [
          ?leading,
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  ledgerSpanOf(note),
                  if (noteAmount case final figure?)
                    TextSpan(style: amount, children: [ledgerSpanOf(figure)]),
                  if (noteAfter case final after?) ledgerSpanOf(after),
                ],
              ),
              style: foot,
            ),
          ),
          // `.memo-foot .go`: var(--ink-3), its glyph 16.
          ExcludeSemantics(
            child: LedgerEndGlyph(
              LucideIcons.chevronRight,
              role: RawGlyph.chevronEnd,
              size: 16,
              color: t.textTertiary,
            ),
          ),
        ],
      ),
    );
    final verdict = Text.rich(
      TextSpan(
        children: [
          ledgerSpanOf(text),
          if (over case final past?)
            TextSpan(
              style: words.italic.colored(t.over),
              children: [ledgerSpanOf(past)],
            ),
          if (textAfter case final after?) ledgerSpanOf(after),
        ],
      ),
      style: words,
    );
    // `.memo .seal`: 92 by 92.
    final stamp = LedgerSeal(
      kicker: seal.kicker,
      value: seal.value,
      foot: seal.foot,
      tone: seal.tone,
      size: LedgerSealSize.memo,
    );
    // At a large text size the seal is pressed under the verdict, at its
    // end, rather than squeeze the words down a narrow column beside it.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    return LedgerSlip(
      style: style,
      // `.memo`: padding 20px.
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.all(LedgerSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // `.memo-top`: flex, align-items center, space-between, gap 12px.
          if (larger)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LedgerSpacing.s12,
              children: [
                verdict,
                Align(alignment: AlignmentDirectional.centerEnd, child: stamp),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: LedgerSpacing.s12,
              children: [
                Flexible(child: verdict),
                stamp,
              ],
            ),
          const SizedBox(height: LedgerSpacing.s16),
          if (onTap == null)
            MergeSemantics(child: footRow)
          else
            MergeSemantics(
              child: LedgerPressable(
                focusNode: focusNode,
                autofocus: autofocus,
                onTap: onTap,
                role: LedgerPressRole.link,
                child: footRow,
              ),
            ),
        ],
      ),
    );
  }
}

/// A memo slip: a goal's standing as its [label] (in the
/// secondary text colour), the owner's own [note] in the serif at 22, and the
/// [actions] it offers (buttons, 10 apart, wrapping), on the light paper.
///
/// ```dart
/// LedgerMemoSlip(label: Text('On track'), note: Text('Flights in March, the rest by May.'), actions: [LedgerButton(Text('Add money'), icon: Icon(LucideIcons.plus), onPressed: () {})])
/// ```
class LedgerMemoSlip extends StatelessWidget {
  /// A goal's standing [label], the owner's [note] and its [actions].
  const LedgerMemoSlip({
    required this.label,
    required this.note,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The goal's standing (On track), in the secondary text colour.
  final Widget label;

  /// The owner's own note, in the serif.
  final Widget note;

  /// Its actions ([LedgerButton]s), in order.
  final List<Widget> actions;

  /// Its look, over `components.slip`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ledgerSlotProperty('note', note));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    return LedgerSlip(
      style: style,
      // `.goal-memo`: padding 18px 20px 20px.
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.fromLTRB(
            LedgerSpacing.s20,
            18,
            LedgerSpacing.s20,
            LedgerSpacing.s20,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // `.goal-memo .label`: var(--ink-2).
          ledgerText(
            label,
            upper: true,
            style: t.label.colored(t.textSecondary),
          ),
          // `.memo-note`: margin-top 8px, 400 22px/27px var(--serif),
          // letter-spacing -.003em.
          const SizedBox(height: LedgerSpacing.s8),
          ledgerText(note, style: so.textStyleOver(_serif(t, 22, 27, -.003))),
          if (actions.isNotEmpty) ...[
            // `.memo-acts`: flex-wrap, gap 10px, margin-top 16px.
            const SizedBox(height: LedgerSpacing.s16),
            Wrap(
              spacing: LedgerSpacing.s10,
              runSpacing: LedgerSpacing.s10,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// A dialog's lead: what the action does, said plainly in
/// the serif at 22 before what it does in detail; 12 above, 4 under. Each
/// line of [text] (split at \n) its own paragraph.
///
/// ```dart
/// LedgerDialogLead(Text('Freezing stops the card, not the account.\nUnfreeze it any time.'))
/// ```
class LedgerDialogLead extends StatelessWidget {
  /// A dialog's lead worded [text].
  const LedgerDialogLead(this.text, {this.style, super.key});

  /// What the action does; each line (split at \
  /// ) its own paragraph.
  final Widget text;

  /// Its look, over `components.slip`.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ledgerSlotProperty('text', text));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    return Padding(
      // `.dialog-lead`: padding 12px 0 4px; 400 22px/27px var(--serif),
      // letter-spacing -.003em, var(--ink).
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(
            top: LedgerSpacing.s12,
            bottom: LedgerSpacing.s4,
          ),
      child: ledgerText(
        text,
        style: so.textStyleOver(_serif(t, 22, 27, -.003)),
      ),
    );
  }
}

/// A done page's head: what happened and when in the green
/// mono ([meta]), then the [title] in the serif at 32 (44 from 1024)
/// ending in its [emphasis] in the green italic, kept on the title's last
/// line by a no-break space. The page's heading.
///
/// ```dart
/// LedgerDoneHead(meta: Text('Transfer sent · 9:41 AM'), title: Text('\$500.00 is on its way to'), emphasis: Text('Savings'))
/// ```
class LedgerDoneHead extends StatelessWidget {
  /// A done page's head: its [meta] over its [title] and [emphasis].
  const LedgerDoneHead({
    required this.meta,
    required this.title,
    this.emphasis,
    this.style,
    super.key,
  });

  /// What happened and when, in the green mono.
  final Widget meta;

  /// The title, in the serif, before its [emphasis].
  final Widget title;

  /// Where it went: set in the green italic.
  final Widget? emphasis;

  /// Its look, over `components.slip`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('meta', meta))
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('emphasis', emphasis, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    final wide = LedgerLayout.isWide(context);
    // `.done-t`: 400 32px/36px var(--serif), letter-spacing -.005em (44px/
    // 48px from 1024).
    final type = wide
        ? so.textStyleOver(_serif(t, 44, 48, -.005))
        : so.textStyleOver(_serif(t, 32, 36, -.005));
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // `.done-head .meta`: var(--green).
        ledgerText(meta, upper: true, style: t.meta.colored(t.accent)),
        // `.done-t`: margin-top 8px.
        const SizedBox(height: LedgerSpacing.s8),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              children: [
                ledgerSpanOf(title),
                if (emphasis case final words?)
                  TextSpan(
                    // `&nbsp;<em>`: italic, var(--green).
                    text: ' ',
                    style: type.italic.colored(t.accent),
                    children: [ledgerSpanOf(words)],
                  ),
              ],
            ),
            style: type,
          ),
        ),
      ],
    );
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: so.padding(Directionality.of(context)),
      child: head,
    );
  }
}

/// The row that sums what came before the rows shown: a
/// dashed box with its [icon] (40 by 44, the faint text colour), the [title] in
/// the secondary text colour on the dot leader to its [value], and its [subtitle] (how
/// many) under them; 14 above and below, as a ledger row.
///
/// ```dart
/// LedgerBeforeRow(title: Text('Saved before Jun 1'), value: const LedgerAmount(790, tone: LedgerTone.moneyIn, showSign: true), subtitle: Text('3 contributions'))
/// ```
class LedgerBeforeRow extends StatelessWidget {
  /// A row summing what came before: [title] and its [value].
  const LedgerBeforeRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.icon = const Icon(LucideIcons.archive),
    this.style,
    super.key,
  });

  /// The row's text, in the secondary text colour.
  final Widget title;

  /// The sum (a [LedgerAmount]).
  final Widget value;

  /// How many rows it sums, under the line (3 contributions).
  final Widget? subtitle;

  /// The glyph in the dashed box.
  final Widget icon;

  /// Its look, over `components.slip`.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('subtitle', subtitle, defaultValue: null))
      ..add(ledgerSlotProperty('icon', icon));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    final subLine = ledgerSubLine(context, start: subtitle);
    final radius = ledgerRadius(
      t,
      so,
      RawCorner.small,
    ).resolve(Directionality.of(context));
    final mark = so.sized(BoxConstraints.tight(const Size(40, 44)));
    return MergeSemantics(
      child: Padding(
        // `.row`: padding 14px 0, its parts 14px apart.
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s14),
        child: Row(
          spacing: LedgerSpacing.s14,
          children: [
            // `.glyph-before`: 40 by 44, 1px dashed var(--ink-4), radius
            // var(--r-sheet), var(--ink-3); its glyph 16.
            ExcludeSemantics(
              child: CustomPaint(
                painter: LedgerDashedOutline(
                  radius: radius,
                  color: so.side?.color ?? so.sideColor ?? t.textFaint,
                ),
                child: ConstrainedBox(
                  constraints: mark,
                  child: Center(
                    child: ledgerIcon(
                      context,
                      icon,
                      size: so.iconSize ?? 16,
                      color: t.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LedgerLeaderLine(
                    // `.row-before .title`: 500, var(--ink-2).
                    start: ledgerText(
                      title,
                      style: so.textStyleIn(
                        t.rowTitle.medium,
                        so.foregroundColor ?? t.textSecondary,
                      ),
                    ),
                    end: value,
                  ),
                  if (subLine != null) ...[
                    const SizedBox(height: LedgerSpacing.s4),
                    subLine,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
