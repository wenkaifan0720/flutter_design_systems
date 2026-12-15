import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../theme.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A notification's row: its glyph, its [title] on the dot
/// leader to [when] (the time today, else the date) and its [body] under
/// it, the title free to wrap. An [unread] one stands on the green overlay
/// fading across (14 by 12 inside, 6 round), its glyph green, its title
/// semibold and tagged, its time green. One link, read as its title (and
/// unread).
///
/// ```dart
/// LedgerNoteRow(icon: Icon(LucideIcons.receipt), title: Text('Rent is due in 4 days'), body: Text('\$1,150.00 to Linden Court Apartments on Nov 1.'), when: Text('9:00 AM'), unread: true, onTap: () {})
/// ```
class LedgerNoteRow extends StatelessWidget {
  /// A notification titled [title], from [when], saying [body].
  const LedgerNoteRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.when,
    this.unread = false,
    this.unreadTag,
    this.unreadLabel = 'unread',
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The notification's glyph.
  final Widget icon;

  /// What happened.
  final Widget title;

  /// More of it, under the title.
  final Widget body;

  /// The time today, else the date.
  final Widget when;

  /// Whether the owner has not seen it yet.
  final bool unread;

  /// The tag after an unread title's text (New).
  /// Null says `LedgerLocalizations.unread` ("New" in English).
  final Widget? unreadTag;

  /// What a screen reader says after an unread title.
  final String unreadLabel;

  /// Opens what the notification is about.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.notice`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('body', body))
      ..add(ledgerSlotProperty('when', when))
      ..add(FlagProperty('unread', value: unread, ifTrue: 'unread'))
      ..add(ledgerSlotProperty('unreadTag', unreadTag, defaultValue: null))
      ..add(StringProperty('unreadLabel', unreadLabel))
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
    final so = LedgerStyleOf(
      [style, t.components.notice],
      {if (unread) WidgetState.selected},
    );
    final name = Text.rich(
      TextSpan(
        children: [
          ledgerSpanOf(title),
          if (unread)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: LedgerSpacing.s8,
                ),
                child: LedgerTag(
                  unreadTag ?? Text(LedgerLocalizations.of(context).unread),
                  tone: LedgerTagTone.unread,
                ),
              ),
            ),
        ],
      ),
      style: so.textStyleOver(unread ? t.rowTitle.semibold : t.rowTitle),
    );
    final time = ledgerText(
      when,
      upper: true,
      softWrap: false,
      style: t.meta
          .line(20)
          .copyWith(
            fontWeight: unread ? FontWeight.w500 : FontWeight.w400,
            color: so.sideColor ?? (unread ? t.accent : t.textTertiary),
          ),
    );
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LedgerSpacing.s14,
      children: [
        LedgerGlyph(
          icon,
          tone: unread ? LedgerGlyphTone.moneyIn : LedgerGlyphTone.plain,
          style: so.iconSize == null
              ? null
              : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LedgerLeaderLine(start: name, end: time),
              const SizedBox(height: LedgerSpacing.s4),
              ledgerText(body, style: so.textStyleOver(t.bodySmall)),
            ],
          ),
        ),
      ],
    );
    return LedgerPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: onTap,
      role: LedgerPressRole.link,
      semanticLabel: unread
          ? '${ledgerTextOf(title) ?? ''}, ${unreadLabel == 'unread' ? LedgerLocalizations.of(context).unreadState : unreadLabel}'
          : ledgerTextOf(title),
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding:
            so.padding(Directionality.of(context)) ??
            (unread
                ? const EdgeInsets.symmetric(
                    vertical: LedgerSpacing.s14,
                    horizontal: LedgerSpacing.s12,
                  )
                : const EdgeInsets.symmetric(vertical: LedgerSpacing.s14)),
        decoration: unread || so.backgroundColor != null || so.side != null
            ? BoxDecoration(
                color: so.backgroundColor,
                borderRadius: ledgerRadius(t, so, RawCorner.small),
                gradient: so.backgroundColor != null || !unread
                    ? null
                    : LinearGradient(
                        colors: [
                          t.accentSubtle.withValues(alpha: .85),
                          t.accentSubtle.withValues(alpha: .25),
                        ],
                      ),
                border: so.side == null
                    ? null
                    : Border.fromBorderSide(so.side!),
                boxShadow: so.lift(null),
              )
            : null,
        child: row,
      ),
    );
  }
}

/// What an action does, one line of it: a glyph (the text colour's ring
/// for what stops), its [title] in the semibold over its text in the
/// secondary text colour at 14; 12 above and below.
///
/// ```dart
/// LedgerEffect(icon: Icon(LucideIcons.ban), title: Text('Declined'), text: Text('New purchases and cash withdrawals.'), blocking: true)
/// ```
class LedgerEffect extends StatelessWidget {
  /// One thing an action does: [title] and its [text].
  const LedgerEffect({
    required this.icon,
    required this.title,
    required this.text,
    this.blocking = false,
    this.style,
    super.key,
  });

  /// The effect's glyph.
  final Widget icon;

  /// What it does, in the semibold.
  final Widget title;

  /// More of it, in the secondary text colour.
  final Widget text;

  /// Ringed in the text colour: something it stops.
  final bool blocking;

  /// Its look, over `components.notice`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('text', text))
      ..add(FlagProperty('blocking', value: blocking, ifTrue: 'blocking'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.notice],
      {if (blocking) WidgetState.error},
    );
    final words = so.textStyleOver(
      t.body.sized(14).line(20).colored(t.textSecondary),
    );
    return MergeSemantics(
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LedgerSpacing.s14,
          children: [
            LedgerGlyph(
              icon,
              tone: blocking ? LedgerGlyphTone.inked : LedgerGlyphTone.plain,
              size: LedgerGlyphSize.dense,
              style: so.iconSize == null
                  ? null
                  : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ledgerText(
                    title,
                    style: words.semibold.colored(
                      so.foregroundColor ?? t.textPrimary,
                    ),
                  ),
                  ledgerText(text, style: words),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What an action does, all of it: its [LedgerEffect]s one under
/// another, a hairline between each and the next (none
/// under the last); 6 under what leads it. A freeze dialog's body under
/// its lead, and the frozen card's notice ([ruled]: a hairline above the
/// effects, under the 6).
///
/// ```dart
/// LedgerEffects(children: [LedgerEffect(icon: Icon(LucideIcons.ban), title: Text('Declined'), text: Text('New purchases and cash withdrawals.'), blocking: true), LedgerEffect(icon: Icon(LucideIcons.check), title: Text('Still goes through'), text: Text('Autopay on Nov 12, refunds and payments.'))])
/// ```
class LedgerEffects extends StatelessWidget {
  /// The effects of an action, [children], one under another.
  const LedgerEffects({
    required this.children,
    this.ruled = false,
    this.style,
    super.key,
  });

  /// The effects, in order.
  final List<LedgerEffect> children;

  /// Whether a hairline stands above the first effect, under the 6.
  final bool ruled;

  /// Its look, over `components.notice`.
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: the effects are lines
  /// between hairlines, with no surface to round.
  ///
  /// Reads only `edge`, `side` and `padding`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerEffect>('children', children))
      ..add(FlagProperty('ruled', value: ruled, ifTrue: 'ruled'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.notice], const {});
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.hairline);
    return Padding(
      // `.effects`: margin-top 6px.
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(top: LedgerSpacing.s6),
      child: Container(
        decoration: ruled ? BoxDecoration(border: Border(top: rule)) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++)
              // `.effect`: border-bottom 1px solid var(--rule-2), under its
              // room (a Container insets by the rule, as CSS's border does);
              // `.effect:last-child`: none.
              Container(
                decoration: BoxDecoration(
                  border: i == children.length - 1
                      ? null
                      : Border(bottom: rule),
                ),
                child: children[i],
              ),
          ],
        ),
      ),
    );
  }
}
