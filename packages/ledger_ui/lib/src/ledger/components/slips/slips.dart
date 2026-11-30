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

/// The serif at [px] on a [line], tracked [em]: the slips' words in the
/// serif (`font: 400 <px>/<line> var(--serif)`).
TextStyle _serif(LedgerThemeData t, double px, double line, double em) =>
    t.title.sized(px).line(line).tracked(em);

/// A memo on its slip: a short verdict in the serif at 28 (its
/// [text], then its [over] words in the vermilion italic, then
/// [textAfter]) beside its [seal] (pressed at the memo's 92; under the words
/// at a large text size), and under a
/// hairline its foot: a [leading] (a monogram), the [note] (its [noteAmount]
/// in the semibold mono ink, then [noteAfter]) and a chevron. With [onTap]
/// the foot is one link. Line breaks in the words are the caller's (\n).
///
/// ```dart
/// LedgerMemo(text: 'Dining out is\n', over: '\$36.40 over', textAfter: '\nbudget.', seal: const LedgerSeal(kicker: 'Dining', value: 'Over', foot: '+\$36.40', tone: LedgerSealTone.over), leading: const LedgerMonogram('Blue Fern Café', size: LedgerMonogramSize.dense), note: '13 visits to Blue Fern Café\ncame to ', noteAmount: '\$84.25', noteAfter: '.', onTap: () {})
/// ```
class LedgerMemo extends StatelessWidget {
  /// A memo: its verdict's words beside its [seal], its [note] under them.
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
    super.key,
  });

  /// The verdict's words before the over words.
  final String text;

  /// The words set in the vermilion italic: how far over.
  final String? over;

  /// The verdict's words after them.
  final String? textAfter;

  /// The verdict, pressed at the memo's size.
  final LedgerSeal seal;

  /// The foot's mark before its words (a dense [LedgerMonogram]).
  final Widget? leading;

  /// The foot's words, then its amount and the words after it.
  final String note;

  /// The foot's amount, in the semibold mono ink.
  final String? noteAmount;

  /// The foot's words after its amount.
  final String? noteAfter;

  /// Opens what the foot names (the merchant).
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(StringProperty('over', over, defaultValue: null))
      ..add(StringProperty('textAfter', textAfter, defaultValue: null))
      ..add(DiagnosticsProperty<LedgerSeal>('seal', seal))
      ..add(StringProperty('note', note))
      ..add(StringProperty('noteAmount', noteAmount, defaultValue: null))
      ..add(StringProperty('noteAfter', noteAfter, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // `.memo-text`: 400 28px/30px var(--serif), letter-spacing -.005em;
    // `.memo-text .over`: italic, var(--red).
    final words = _serif(t, 28, 30, -.005);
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
                text: note,
                children: [
                  if (noteAmount != null)
                    TextSpan(text: noteAmount, style: amount),
                  if (noteAfter != null) TextSpan(text: noteAfter),
                ],
              ),
              style: foot,
            ),
          ),
          // `.memo-foot .go`: var(--ink-3), its glyph 16.
          ExcludeSemantics(
            child: LedgerEndGlyph(
              LucideIcons.chevronRight,
              size: 16,
              color: t.textTertiary,
            ),
          ),
        ],
      ),
    );
    final verdict = Text.rich(
      TextSpan(
        text: text,
        children: [
          if (over != null)
            TextSpan(text: over, style: words.italic.colored(t.over)),
          if (textAfter != null) TextSpan(text: textAfter),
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
      // `.memo`: padding 20px.
      padding: const EdgeInsets.all(LedgerSpacing.s20),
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
/// second ink), the owner's own [note] in the serif at 22, and the
/// [actions] it offers (buttons, 10 apart, wrapping), on the light paper.
///
/// ```dart
/// LedgerMemoSlip(label: 'On track', note: 'Flights in March, the rest by May.', actions: [LedgerButton('Add money', icon: Icon(LucideIcons.plus), onPressed: () {})])
/// ```
class LedgerMemoSlip extends StatelessWidget {
  /// A goal's standing [label], the owner's [note] and its [actions].
  const LedgerMemoSlip({
    required this.label,
    required this.note,
    this.actions = const [],
    super.key,
  });

  /// The goal's standing (On track), in the second ink.
  final String label;

  /// The owner's own note, in the serif.
  final String note;

  /// Its acts ([LedgerButton]s), in order.
  final List<Widget> actions;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('note', note));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return LedgerSlip(
      // `.goal-memo`: padding 18px 20px 20px.
      padding: const EdgeInsets.fromLTRB(
        LedgerSpacing.s20,
        18,
        LedgerSpacing.s20,
        LedgerSpacing.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // `.goal-memo .label`: var(--ink-2).
          Text(label.toUpperCase(), style: t.label.colored(t.textSecondary)),
          // `.memo-note`: margin-top 8px, 400 22px/27px var(--serif),
          // letter-spacing -.003em.
          const SizedBox(height: LedgerSpacing.s8),
          Text(note, style: _serif(t, 22, 27, -.003)),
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

/// A dialog's lead: what the act does, said plainly in
/// the serif at 22 before what it does in detail; 12 above, 4 under. Each
/// line of [text] (split at \n) its own paragraph.
///
/// ```dart
/// LedgerDialogLead('Freezing stops the card, not the account.\nUnfreeze it any time.')
/// ```
class LedgerDialogLead extends StatelessWidget {
  /// A dialog's lead worded [text].
  const LedgerDialogLead(this.text, {super.key});

  /// What the act does; each line (split at \
  /// ) its own paragraph.
  final String text;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Padding(
      // `.dialog-lead`: padding 12px 0 4px; 400 22px/27px var(--serif),
      // letter-spacing -.003em, var(--ink).
      padding: const EdgeInsets.only(
        top: LedgerSpacing.s12,
        bottom: LedgerSpacing.s4,
      ),
      child: Text(text, style: _serif(t, 22, 27, -.003)),
    );
  }
}

/// A done page's head: what happened and when in the green
/// mono ([meta]), then the [title] in the serif at 32 (44 from 1024)
/// ending in its [emphasis] in the green italic, kept on the title's last
/// line by a no-break space. The page's heading.
///
/// ```dart
/// LedgerDoneHead(meta: 'Transfer sent · 9:41 AM', title: '\$500.00 is on its way to', emphasis: 'Savings')
/// ```
class LedgerDoneHead extends StatelessWidget {
  /// A done page's head: its [meta] over its [title] and [emphasis].
  const LedgerDoneHead({
    required this.meta,
    required this.title,
    this.emphasis,
    super.key,
  });

  /// What happened and when, in the green mono.
  final String meta;

  /// The title, in the serif, before its [emphasis].
  final String title;

  /// Where it went: set in the green italic.
  final String? emphasis;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('meta', meta))
      ..add(StringProperty('title', title))
      ..add(StringProperty('emphasis', emphasis, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    // `.done-t`: 400 32px/36px var(--serif), letter-spacing -.005em (44px/
    // 48px from 1024).
    final style = wide ? _serif(t, 44, 48, -.005) : _serif(t, 32, 36, -.005);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // `.done-head .meta`: var(--green).
        Text(meta.toUpperCase(), style: t.meta.colored(t.accent)),
        // `.done-t`: margin-top 8px.
        const SizedBox(height: LedgerSpacing.s8),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                if (emphasis != null)
                  TextSpan(
                    // `&nbsp;<em>`: italic, var(--green).
                    text: ' $emphasis',
                    style: style.italic.colored(t.accent),
                  ),
              ],
            ),
            style: style,
          ),
        ),
      ],
    );
  }
}

/// The row that sums what came before the rows shown: a
/// dashed box with its [icon] (40 by 44, the faint ink), the [title] in
/// the second ink on the dot leader to its [value], and its [subtitle] (how
/// many) under them; 14 above and below, as a ledger row.
///
/// ```dart
/// LedgerBeforeRow(title: 'Saved before Jun 1', value: const LedgerAmount(790, tone: LedgerTone.moneyIn, showSign: true), subtitle: '3 contributions')
/// ```
class LedgerBeforeRow extends StatelessWidget {
  /// A row summing what came before: [title] and its [value].
  const LedgerBeforeRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.icon = const Icon(LucideIcons.archive),
    super.key,
  });

  /// The row's words, in the second ink.
  final String title;

  /// The sum (a [LedgerAmount]).
  final Widget value;

  /// How many rows it sums, under the line (3 contributions).
  final String? subtitle;

  /// The glyph in the dashed box.
  final Widget icon;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final subLine = ledgerSubLine(context, start: subtitle);
    final radius = ledgerStep(t, RawCorner.small);
    return MergeSemantics(
      child: Padding(
        // `.row`: padding 14px 0, its parts 14px apart.
        padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s14),
        child: Row(
          spacing: LedgerSpacing.s14,
          children: [
            // `.glyph-before`: 40 by 44, 1px dashed var(--ink-4), radius
            // var(--r-sheet), var(--ink-3); its glyph 16.
            ExcludeSemantics(
              child: CustomPaint(
                painter: LedgerDashedOutline(
                  radius: radius,
                  color: t.textFaint,
                ),
                child: SizedBox(
                  width: 40,
                  height: 44,
                  child: ledgerIcon(
                    context,
                    icon,
                    size: 16,
                    color: t.textTertiary,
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
                    start: Text(
                      title,
                      style: t.rowTitle.medium.colored(t.textSecondary),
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
