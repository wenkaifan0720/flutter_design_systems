import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../format.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/dashed.dart';
import '../seal/seal.dart';
import '../../theme.dart';
import '../../parts/end_glyph.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';

/// How a [LedgerGlyph] is coloured: [plain] on the light paper in a fine
/// ring, [move] (a move between the owner's own accounts) dashed and
/// open, [moneyIn] on the green overlay, [inked] ringed in the text colour (a firm
/// state: declined), [selected] ringed in the green on its overlay (the chosen
/// option of a list).
enum LedgerGlyphTone {
  /// On the light paper, in a fine ring.
  plain,

  /// Dashed and open: a move between the owner's own accounts.
  move,

  /// On the green overlay: money in.
  moneyIn,

  /// Ringed in the text colour: a firm state (declined).
  inked,

  /// `.opt.is-on .glyph`: border, glyph and overlay all the green's.
  selected,
}

/// How large a [LedgerGlyph] stands, and its glyph, as Ledger sizes
/// `.glyph` where it stands.
enum LedgerGlyphSize {
  /// 40, its glyph 18: a row's lead.
  row(40, 18),

  /// 36, its glyph 16: a day group's row, a freeze's effect.
  dense(36, 16),

  /// 36, its glyph 17: a cheque's pick line, a category option.
  pick(36, 17),

  /// 32, its glyph 15: a goal's line, a category's tile.
  small(32, 15),

  /// 56, 64 on the desktop, its glyph 22: a record's head.
  record(56, 22, 64);

  const LedgerGlyphSize(this.phone, this.glyph, [double? desk])
    : desk = desk ?? phone;

  /// Its round on a phone.
  final double phone;

  /// Its round from 1024.
  final double desk;

  /// The glyph inside.
  final double glyph;
}

/// A round mark wearing one Lucide glyph: an account's, a
/// category's, a goal's, a move's (dashed). It names nothing to a screen
/// reader; the row it leads says what it is.
///
/// ```dart
/// LedgerGlyph(Icon(LucideIcons.wallet))
/// ```
///
/// ```dart
/// LedgerGlyph(Icon(LucideIcons.arrowRightLeft), tone: LedgerGlyphTone.move, size: LedgerGlyphSize.dense)
/// ```
class LedgerGlyph extends StatelessWidget {
  /// A round mark wearing [icon].
  const LedgerGlyph(
    this.icon, {
    this.tone = LedgerGlyphTone.plain,
    this.size = LedgerGlyphSize.row,
    this.style,
    super.key,
  });

  /// The Lucide glyph it wears.
  final Widget icon;

  /// How it is coloured.
  final LedgerGlyphTone tone;

  /// How large it stands.
  final LedgerGlyphSize size;

  /// Its look, over `components.avatar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(EnumProperty<LedgerGlyphTone>('tone', tone))
      ..add(EnumProperty<LedgerGlyphSize>('size', size));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final round = LedgerLayout.isWide(context) ? size.desk : size.phone;
    final (ring, fill, ink) = switch (tone) {
      LedgerGlyphTone.plain => (t.border, t.surface, t.textPrimary),
      LedgerGlyphTone.move => (t.textFaint, null, t.textSecondary),
      LedgerGlyphTone.moneyIn => (t.accentRule, t.accentSubtle, t.accent),
      LedgerGlyphTone.inked => (t.textPrimary, t.surface, t.textPrimary),
      LedgerGlyphTone.selected => (t.accent, t.accentSubtle, t.accent),
    };
    final so = LedgerStyleOf([style, t.components.avatar], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: ring),
        ),
      ),
    );
    final glyph = ledgerIcon(
      context,
      icon,
      size: so.iconSize ?? size.glyph,
      color: face.foregroundColor,
    );
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: so.sized(BoxConstraints.tight(Size.square(round))),
        child: tone == LedgerGlyphTone.move
            // Dashed as Chrome dashes a border: 3 on, about 2 off, fitted.
            ? CustomPaint(
                painter: LedgerDashedOutline(
                  radius: ledgerOwnRadius(
                    t,
                    so,
                    RawCorner.full,
                    BorderRadius.circular(round / 2),
                  ).resolve(Directionality.of(context)),
                  color: so.side?.color ?? so.sideColor ?? ring,
                ),
                child: Center(child: glyph),
              )
            : DecoratedBox(
                decoration: face.decoration,
                child: Center(child: glyph),
              ),
      ),
    );
  }
}

/// How a [LedgerMonogram] is coloured: [plain] on the light paper, [moneyIn]
/// green on the green overlay (who paid the owner), [inked] the paper's
/// letters on a disc of the text colour, ringed 3 out in the slip's paper and 1 in
/// the text colour (the account holder's, on the member card).
enum LedgerMonogramTone {
  /// On the light paper.
  plain,

  /// Green on the green overlay: who paid the owner.
  moneyIn,

  /// Dark background, raised-paper letters, ringed 3 in the raised paper and 1
  /// in the text colour past it: the member card's.
  inked,
}

/// How large a [LedgerMonogram] stands, and its letters, as Ledger
/// sizes `.mg` where it stands.
enum LedgerMonogramSize {
  /// 40, its letters 16: a row's lead.
  row(40, 16),

  /// 36, its letters 15: a day group's row, a memo's foot.
  dense(36, 15),

  /// 56, its letters 21: a person to send to or split with.
  person(56, 21),

  /// 56 in the text colour's ring, 64 on the desktop, its letters 22 (24): a
  /// record's head.
  record(56, 22, 64, 24),

  /// 72, 84 on the desktop, its letters 30 (32): the account holder's on
  /// the member card (72, italic 30/1; 84 and 32 from 1024).
  member(72, 30, 84, 32);

  const LedgerMonogramSize(
    this.phone,
    this.letters, [
    double? desk,
    double? deskLetters,
  ]) : desk = desk ?? phone,
       deskLetters = deskLetters ?? letters;

  /// Its round on a phone.
  final double phone;

  /// Its round from 1024.
  final double desk;

  /// Its letters' size on a phone.
  final double letters;

  /// Its letters' size from 1024.
  final double deskLetters;
}

/// A merchant's or a person's initials in the italic serif inside a fine
/// ring: "BF" for Blue Fern Café, green on its overlay for who paid
/// the owner, the paper's letters on the text colour for the account holder
/// ([LedgerMonogramTone.inked]). [selected] rings a chosen person in the
/// green, the paper between. It names nothing to a screen reader; the row
/// says who.
///
/// ```dart
/// LedgerMonogram('Blue Fern Café')
/// ```
///
/// ```dart
/// LedgerMonogram('Northwind Studio', tone: LedgerMonogramTone.moneyIn)
/// ```
///
/// ```dart
/// LedgerMonogram('Maren Holt', tone: LedgerMonogramTone.inked, size: LedgerMonogramSize.member)
/// ```
class LedgerMonogram extends StatelessWidget {
  /// The initials of [name], or [initials].
  const LedgerMonogram(
    this.name, {
    this.initials,
    this.tone = LedgerMonogramTone.plain,
    this.size = LedgerMonogramSize.row,
    this.selected = false,
    this.maxTextScale = LedgerTag.textScale,
    this.style,
    super.key,
  });

  /// Whose initials: the first letters of its first and last text.
  final String name;

  /// The letters, when not the name's own (a person's chosen pair).
  final String? initials;

  /// How it is coloured.
  final LedgerMonogramTone tone;

  /// How large it stands.
  final LedgerMonogramSize size;

  /// Whether the person is the one chosen.
  final bool selected;

  /// The most the disc and its letters grows with the reader's text: [LedgerTag.textScale]
  /// (130%) by default, null to follow the app's text all the way.
  final double? maxTextScale;

  /// Its look, over `components.avatar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(EnumProperty<LedgerMonogramTone>('tone', tone))
      ..add(EnumProperty<LedgerMonogramSize>('size', size))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        DoubleProperty(
          'maxTextScale',
          maxTextScale,
          defaultValue: LedgerTag.textScale,
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    // With a larger text the disc and its letters grow with the words, to
    // [maxTextScale] at most.
    final most = maxTextScale ?? double.infinity;
    final grow = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: most)
        .scale(1);
    final round = (wide ? size.desk : size.phone) * grow;
    final green = tone == LedgerMonogramTone.moneyIn || selected;
    final inked = tone == LedgerMonogramTone.inked && !selected;
    final record = size == LedgerMonogramSize.record;
    // `.mg-l` rings itself in the ink (in the green when money came in).
    final ring = green
        ? (record || selected ? t.accent : t.accentRule)
        : (record ? t.textPrimary : t.border);
    final so = LedgerStyleOf(
      [style, t.components.avatar],
      {if (selected) WidgetState.selected},
    );
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: green
            ? t.accent
            : inked
            ? t.textInverse
            : t.textPrimary,
        decoration: BoxDecoration(
          color: green
              ? t.accentSubtle
              : inked
              ? t.surfaceInverse
              : t.surface,
          shape: BoxShape.circle,
          // `.member-mg` has no border: its ring is its shadow.
          border: inked ? null : Border.all(color: ring),
          // The chosen person: 3 of the paper, then 1 of the green (CSS
          // lays its first shadow on top; Flutter paints them in order).
          // The inked disc: 3 of the slip's paper, then 1 of the ink.
          boxShadow: selected
              ? [
                  BoxShadow(color: t.accent, spreadRadius: _ringGap + 1),
                  BoxShadow(color: t.background, spreadRadius: _ringGap),
                ]
              : inked
              ? [
                  BoxShadow(
                    color: t.surfaceInverse,
                    spreadRadius: _ringGap + 1,
                  ),
                  BoxShadow(color: t.surface, spreadRadius: _ringGap),
                ]
              : null,
        ),
      ),
    );
    final letters = so.textStyleIn(
      t.monogram
          .sized(wide ? size.deskLetters : size.letters)
          .line(wide ? size.deskLetters : size.letters),
      face.foregroundColor,
    );
    return ExcludeSemantics(
      child: Container(
        constraints: so.sized(BoxConstraints.tight(Size.square(round))),
        padding: so.padding(Directionality.of(context)),
        alignment: Alignment.center,
        decoration: face.decoration,
        // Its capitals on the disc's middle, as every face's label stands,
        // growing with the disc (a screen reader hears the row's name, not
        // these).
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: most,
          child: ledgerCapCenter(
            letters,
            Text(
              initials ??
                  LedgerFormat.initials(
                    name,
                    locale: Localizations.maybeLocaleOf(context),
                  ),
              maxLines: 1,
              softWrap: false,
              style: letters,
            ),
          ),
        ),
      ),
    );
  }

  // `.person.is-on .mg`: box-shadow 0 0 0 3px paper, 0 0 0 4px green;
  // `.member-mg` the same 3 and 4 in the paper-hi and the ink.
  static const double _ringGap = 2;
}

/// A frame of the faint text colour's dashes round its [child] (`border: 1px
/// dashed var(--text colour-4)`, 6 round): what is not yet there. A new goal's
/// tile, the blank goal a form previews, the empty mark of a row before
/// it is saved. Dashed as Chrome dashes a border, 3 on about 2 off, fitted
/// round its corners. It says nothing; its child speaks.
///
/// ```dart
/// LedgerDashedFrame(padding: const EdgeInsets.all(18), child: Text('New goal'))
/// ```
class LedgerDashedFrame extends StatelessWidget {
  /// A dashed frame round [child].
  const LedgerDashedFrame({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.style,
    super.key,
  });

  /// What the frame holds.
  final Widget child;

  /// Inside the dashes: 18 for a new goal's tile, 16 18 for
  /// a goal's blank preview.
  final EdgeInsetsGeometry padding;

  /// Its look, over `components.card`.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // `.goal-new`, `.goal-blank`, `.glyph-before`: 1px dashed --ink-4,
    // radius --r-sheet (6).
    final so = LedgerStyleOf([style, t.components.card], const {});
    return CustomPaint(
      painter: LedgerDashedOutline(
        radius: ledgerRadius(
          t,
          so,
          RawCorner.medium,
        ).resolve(Directionality.of(context)),
        color: so.side?.color ?? so.sideColor ?? t.textFaint,
      ),
      child: Padding(
        padding: so.padding(Directionality.of(context)) ?? padding,
        child: child,
      ),
    );
  }
}

/// A day as a date tab: the month in tracked mono capitals over
/// the day in the serif, on a small slip of the light paper, 40 by 44.
/// It names nothing to a screen reader; its row says the date.
///
/// ```dart
/// LedgerDateTab(DateTime(2026, 11, 1))
/// ```
class LedgerDateTab extends StatelessWidget {
  /// A date tab for [date].
  const LedgerDateTab(this.date, {this.style, super.key});

  /// The day shown.
  final DateTime date;

  /// Its look, over `components.pill`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('date', date));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // The slip grows with the reader's text size, as its words do.
    final grow = MediaQuery.textScalerOf(context).scale(_day) / _day;
    final so = LedgerStyleOf([style, t.components.pill], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: t.textPrimary,
        decoration: BoxDecoration(
          color: t.surface,
          border: Border.all(color: t.border),
          borderRadius: ledgerRadius(t, so, RawCorner.small),
        ),
      ),
    );
    final month = t.meta
        .sized(_month)
        .line(_monthLine)
        .tracked(_monthTracking)
        .medium;
    return ExcludeSemantics(
      child: Container(
        constraints: so.sized(
          BoxConstraints.tight(
            Size(
              (_width * grow).roundToDouble(),
              (_height * grow).roundToDouble(),
            ),
          ),
        ),
        padding: so.padding(Directionality.of(context)),
        decoration: face.decoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              upperCaseFor(
                LedgerFormat.month(context, date, short: true),
                Localizations.maybeLocaleOf(context),
              ),
              semanticsLabel: LedgerFormat.month(context, date, short: true),
              style: so.textStyle == null
                  ? month
                  : so.textStyleIn(
                      month,
                      so.foregroundColor ?? month.color ?? face.foregroundColor,
                    ),
            ),
            Text(
              RawWidgetsLocalizations.of(context).formatDecimal(date.day),
              style: so.textStyleIn(
                t.figureSmall.sized(_day).line(_day).tracked(0),
                face.foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // `.when`: 40 by 44; `.m` 500 8.5/10 mono, .08em; `.d` the serif 20/20.
  static const double _width = 40;
  static const double _height = 44;
  static const double _month = 8.5;
  static const double _monthLine = 10;
  static const double _monthTracking = .08;
  static const double _day = 20;
}

/// How large a [LedgerPill] stands: [regular] 24 tall (a figure's
/// change), [small] 20 (a goal's status beside its note).
enum LedgerPillSize {
  /// 24 tall: a figure's change.
  regular,

  /// 20 tall: a goal's status beside its note.
  small,
}

/// A figure's change or a record's state in the mono on its overlay, round
///: +3.86%, −6% vs September, Autopay on. It never actions.
///
/// ```dart
/// LedgerPill(Text('+3.86%'))
/// ```
///
/// ```dart
/// LedgerPill(Text('Behind'), tone: LedgerSealTone.plain, size: LedgerPillSize.small)
/// ```
class LedgerPill extends StatelessWidget {
  /// A pill worded [text].
  const LedgerPill(
    this.text, {
    this.tone = LedgerSealTone.success,
    this.size = LedgerPillSize.regular,
    this.style,
    super.key,
  });

  /// The pill's text.
  final Widget text;

  /// Which overlay it stands on.
  final LedgerSealTone tone;

  /// How large it stands.
  final LedgerPillSize size;

  /// Its look, over `components.pill`.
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
      ..add(EnumProperty<LedgerSealTone>('tone', tone))
      ..add(EnumProperty<LedgerPillSize>('size', size));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final small = size == LedgerPillSize.small;
    final (ink, wash) = switch (tone) {
      LedgerSealTone.success => (t.accent, t.accentSubtle),
      LedgerSealTone.over => (t.over, t.dangerSubtle),
      LedgerSealTone.plain => (_plainInk(t), t.surfaceAlt),
    };
    final words = small ? t.pill.sized(_smallText).line(_smallText) : t.pill;
    // At a large text size the wash grows with its words rather than cut
    // them: its height is the least it stands.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final height = small ? _smallHeight : _height;
    final so = LedgerStyleOf([style, t.components.pill], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(
          color: wash,
          borderRadius: ledgerRadius(t, so, RawCorner.full),
        ),
      ),
    );
    return Container(
      constraints: so.sized(
        BoxConstraints(
          minHeight: height,
          maxHeight: larger ? double.infinity : height,
        ),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.symmetric(horizontal: small ? _smallPad : _pad),
      decoration: face.decoration,
      // Its own width under a loose one: a Container's alignment would stretch
      // it.
      child: Center(
        widthFactor: 1,
        heightFactor: larger ? 1 : null,
        child: ledgerText(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: so.textStyleIn(words, face.foregroundColor),
        ),
      ),
    );
  }

  // `.pill`: 24 tall, 0 10, 500 12/1 mono; `.goal-note .pill` 20, 0 8, 11.
  static const double _height = 24;
  static const double _pad = 10;
  static const double _smallHeight = 20;
  static const double _smallPad = 8;
  static const double _smallText = 11;
}

// A plain mark's words: the second ink, kept quiet. By day a preset's inks
// wear its accent's hue, and a plain mark in that ink stood within a glance
// of an unread or a paid one (ΔE 9 to 14); the hue stays and its colour goes
// to a tint, at the same tone, so it reads as it did on every paper.
Color _plainInk(LedgerThemeData t) {
  final ink = RawHct.fromColor(t.textSecondary);
  return ink.chroma > _plainChroma * 2
      ? ink.withChroma(_plainChroma).toColor()
      : t.textSecondary;
}

const double _plainChroma = 6;

/// How a [LedgerTag] is ringed: [plain] in the faint text colour (Pending), or
/// [unread] in the green (New).
enum LedgerTagTone {
  /// Ringed in the faint text colour (Pending).
  plain,

  /// Ringed in the green (New).
  unread,
}

/// A word ringed small after a title in mono capitals: Pending
/// after a purchase not yet posted, New after an unread notification.
///
/// ```dart
/// LedgerTag(Text('Pending'))
/// ```
class LedgerTag extends StatelessWidget {
  /// A tag worded [text].
  const LedgerTag(
    this.text, {
    this.tone = LedgerTagTone.plain,
    this.maxTextScale = textScale,
    this.style,
    super.key,
  });

  /// The tag's text, set in capitals.
  final Widget text;

  /// How it is ringed.
  final LedgerTagTone tone;

  /// The most its word grows with the reader's text: [LedgerTag.textScale]
  /// (130%) by default, null to follow the app's text all the way.
  final double? maxTextScale;

  /// Its look, over `components.tag`.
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
      ..add(EnumProperty<LedgerTagTone>('tone', tone))
      ..add(
        DoubleProperty('maxTextScale', maxTextScale, defaultValue: textScale),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final unread = tone == LedgerTagTone.unread;
    // At a large text size the ring grows with its word rather than cut it:
    // its 18 is the least it stands.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final so = LedgerStyleOf([style, t.components.tag], const {});
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: unread ? t.accent : _plainInk(t),
        decoration: BoxDecoration(
          borderRadius: ledgerRadius(t, so, RawCorner.full),
          border: Border.all(color: unread ? t.accentRule : t.textFaint),
        ),
      ),
    );
    return Container(
      constraints: so.sized(
        BoxConstraints(
          minHeight: _height,
          maxHeight: larger ? double.infinity : _height,
        ),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(horizontal: _pad),
      decoration: face.decoration,
      // Its own width under a loose one: a Container's alignment would stretch
      // it.
      child: Center(
        widthFactor: 1,
        heightFactor: larger ? 1 : null,
        // A mark beside a title, its word grows to [maxTextScale] at most:
        // at the page's 200% its tracked capitals would outweigh the title
        // and run into the row's figure.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: maxTextScale ?? double.infinity,
          child: ledgerText(
            text,
            upper: true,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: so.textStyleIn(t.tag, face.foregroundColor),
          ),
        ),
      ),
    );
  }

  /// The most a tag's word, a monogram and an avatar grow with the reader's
  /// text by default (130%).
  static const double textScale = 1.3;

  // `.tag`: 18 tall, 0 6, a 1 px ring.
  static const double _height = 18;
  static const double _pad = 6;
}
