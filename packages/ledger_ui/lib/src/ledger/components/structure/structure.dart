import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../parts/cap_center.dart';
import '../../parts/content.dart';
import '../../parts/end_glyph.dart';
import '../../parts/leader.dart';
import '../../parts/whole_pixel.dart';
import '../../theme.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';

import '../../book_marks.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

import '../../parts/face.dart';

/// [text] with its `**strong**` runs set in [strong]: how a page's text
/// mark the part set in bold.
TextSpan ledgerMarked(String text, TextStyle base, TextStyle strong) {
  final parts = text.split('**');
  return TextSpan(
    style: base,
    children: [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(text: parts[i], style: i.isOdd ? strong : null),
    ],
  );
}

/// [slot] as [ledgerMarked] sets it: a Text's text marked so, under its
/// own style over [base]; a rich Text's span; any other widget on the line.
///
/// ```dart
/// Text.rich(ledgerMarkedOf(const Text('Spent **\$84.25**'), t.bodySmall, t.bodySmall.copyWith(fontWeight: FontWeight.w600)))
/// ```
InlineSpan ledgerMarkedOf(Widget slot, TextStyle base, TextStyle strong) =>
    switch (slot) {
      Text(data: final data?, :final style) => ledgerMarked(
        data,
        style == null ? base : base.merge(style),
        strong,
      ),
      _ => TextSpan(style: base, children: [ledgerSpanOf(slot)]),
    };

/// A section's head: the dark rule across the column, 11 under it
/// the [label] in the tracked capitals, a footnote mark beside it, and at
/// its end a mono [note] (Balance, Day 28 of 31), the note as a green link
/// with its chevron when [onTap] is set (All bills, View all), or a
/// [trailing] control (the range chips). [LedgerHead.hero], a page's first
/// head, centres its parts 10 under the rule; a [faintRule] head draws its
/// rule in the hairline's colour. The label is read as a heading.
///
/// ```dart
/// LedgerHead(Text('Accounts'), note: Text('Balance'))
/// ```
///
/// ```dart
/// LedgerHead(Text('Upcoming · 15 days'), note: Text('All bills'), onTap: () => open('/bills'))
/// ```
///
/// ```dart
/// LedgerHead.hero(Text('Net worth'), footnote: Text('1'), trailing: range)
/// ```
class LedgerHead extends StatelessWidget {
  /// A section's head.
  const LedgerHead(
    this.label, {
    this.note,
    this.onTap,
    this.linkLabel,
    this.footnote,
    this.trailing,
    this.faintRule = false,
    this.linkKey,
    this.style,
    super.key,
  }) : _hero = false;

  /// A page's first head: its parts centred, 10 under the rule.
  const LedgerHead.hero(
    this.label, {
    this.note,
    this.onTap,
    this.linkLabel,
    this.footnote,
    this.trailing,
    this.faintRule = false,
    this.linkKey,
    this.style,
    super.key,
  }) : _hero = true;

  /// The rubric, set in capitals.
  final Widget label;

  /// The text at the head's end; a link's text when [onTap] is set.
  final Widget? note;

  /// Makes the [note] a link to where the section goes on.
  final VoidCallback? onTap;

  /// The link's spoken name when the note alone says too little.
  final String? linkLabel;

  /// A footnote's mark after the label (`1`), its note under the page.
  final Widget? footnote;

  /// A control at the head's end in place of the note.
  final Widget? trailing;

  final bool _hero;

  /// Ruled in the hairline's colour rather than the text colour.
  final bool faintRule;

  /// The walkthrough key set on the link's hit target (the note with
  /// [onTap]), not on the whole head.
  final Key? linkKey;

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
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(StringProperty('linkLabel', linkLabel, defaultValue: null))
      ..add(ledgerSlotProperty('footnote', footnote, defaultValue: null))
      ..add(FlagProperty('faintRule', value: faintRule, ifTrue: 'faintRule'))
      ..add(DiagnosticsProperty<Key>('linkKey', linkKey, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.head], const {});
    final rubric = Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          style: so.textStyleOver(t.label),
          children: [
            ledgerSpanOf(
              label,
              upper: true,
              locale: Localizations.maybeLocaleOf(context),
            ),
            if (footnote case final mark?)
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: _markGap),
                  child: Transform.translate(
                    offset: const Offset(0, -_markRise),
                    // A mark, not a figure: it grows to 130% at most.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: _markScale,
                      child: ledgerText(mark, style: t.footnote),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final Widget? end =
        trailing ??
        switch (note) {
          null => null,
          final words when onTap != null => _HeadLink(
            words: words,
            label: linkLabel ?? ledgerTextOf(words),
            onTap: onTap!,
            linkKey: linkKey,
            headBox: _takesAfter(context)
                ? (
                    box: RawTapTargets.of(context).sizeOn().height,
                    top: LedgerChromeMetrics.headTop,
                  )
                : null,
          ),
          final words => ledgerText(
            words,
            upper: true,
            textAlign: TextAlign.end,
            style: t.meta,
          ),
        };
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    return Container(
      constraints: so.sized(const BoxConstraints()),
      decoration: BoxDecoration(
        color: so.backgroundColor,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        boxShadow: so.lift(null),
        border: Border(
          top:
              so.side ??
              BorderSide(
                color: so.sideColor ?? (faintRule ? t.border : t.headRule),
              ),
        ),
      ),
      // A link that takes the head's room starts its press at the rule and
      // sets its words, and the rubric beside them, the 11 under it.
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.only(
            top: _hero
                ? _heroTop
                : _takesAfter(context)
                ? 0
                : LedgerChromeMetrics.headTop,
          ),
      // At a large text size the note turns under the rubric when the two
      // do not fit one line, rather than squeeze the rubric's words apart.
      // The rubric's sans and the note's mono on one baseline stand 16.12
      // tall: held to a whole pixel, so the section under it is too.
      child: larger && end != null
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: LedgerChromeMetrics.headGap,
              runSpacing: _runGap,
              children: [rubric, end],
            )
          : LedgerWholeHeight(
              child: Row(
                crossAxisAlignment: _hero
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: LedgerChromeMetrics.headGap,
                // A note longer than its room turns onto more lines at the
                // end rather than run past the page; a control or a link
                // keeps its own width.
                children: [
                  Flexible(child: rubric),
                  if (end != null)
                    trailing == null && onTap == null
                        ? Flexible(child: end)
                        : end,
                ],
              ),
            ),
    );
  }

  /// Whether the head's link takes the head's space, from its rule down to
  /// the minimum tap target: when the minimum is taller than the 11 over the line, the
  /// line and the 8 under it ([LedgerChromeMetrics.headAfter]) together, so
  /// a tap anywhere a finger lands beside the link reaches it. Its section
  /// then sets no gap of its own under the head.
  bool _takesAfter(BuildContext context) =>
      !_hero &&
      trailing == null &&
      note != null &&
      onTap != null &&
      MediaQuery.textScalerOf(context).scale(1) <= 1 &&
      RawTapTargets.of(context).sizeOn().height >
          LedgerChromeMetrics.headTop + _line + LedgerChromeMetrics.headAfter;

  // The rubric's and the note's line, held to a whole pixel.
  static const double _line = 17;

  // `.hero .head`: centred, 10 under the rule; `.fn`: 3 after the label,
  // raised 5 (vertical-align: 5px).
  static const double _heroTop = 10;
  static const double _runGap = 4;
  static const double _markGap = 2;
  static const double _markRise = 5;
  static const double _markScale = 1.3;
}

class _HeadLink extends StatelessWidget {
  const _HeadLink({
    required this.words,
    required this.label,
    required this.onTap,
    this.linkKey,
    this.headBox,
  });

  /// The press's box under the head's rule, when it takes the head's space.
  final ({double box, double top})? headBox;
  final Widget words;
  final String? label;
  final VoidCallback onTap;
  final Key? linkKey;

  @override
  Widget build(BuildContext context) {
    // `.head-link` hung its chevron 3 past the column (margin-right -3);
    // the link's chevron now sets its own ink on the column's end
    // (LedgerEndGlyph), so the link stands in the column.
    final box = headBox;
    return box == null
        ? LedgerMoreLink(
            ledgerText(words),
            key: linkKey,
            semanticLabel: label,
            onTap: onTap,
          )
        : LedgerMoreLink._inHead(
            ledgerText(words),
            box,
            key: linkKey,
            semanticLabel: label,
            onTap: onTap,
          );
  }
}

/// A link standing on its own under what it closes (`a.head-link.more`:
/// "See all 13 visits"): its [child] in
/// the green mono capitals (500 11 on 16, tracked .04em), the 14 chevron 2
/// after them; the link a head's note draws, outside a head. [semanticLabel] names
/// it when its text says too little; its key sits on its hit target.
///
/// ```dart
/// LedgerMoreLink(Text('See all 13 visits'), onTap: () => open('/activity/search'))
/// ```
class LedgerMoreLink extends StatelessWidget {
  /// A link showing [child] that calls [onTap].
  const LedgerMoreLink(
    this.child, {
    required this.onTap,
    this.semanticLabel,
    this.style,
    super.key,
  }) : _headBox = null;

  /// A head's link: its press the [box] tall from the head's rule, its text
  /// [top] under it, so the head's rubric and the link share a baseline.
  const LedgerMoreLink._inHead(
    this.child,
    this._headBox, {
    required this.onTap,
    this.semanticLabel,
    super.key,
  }) : style = null;

  final ({double box, double top})? _headBox;

  /// The link's label, set in capitals.
  final Widget child;

  /// Where it goes; null draws it inert.
  final VoidCallback? onTap;

  /// Its spoken name; null speaks its text.
  final String? semanticLabel;

  /// Its look, over `components.head`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', child))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.head],
      {if (onTap == null) WidgetState.disabled},
    );
    final face = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LedgerChromeMetrics.linkGap,
      children: [
        // `.head-link`: white-space nowrap.
        Flexible(
          child: ledgerText(
            child,
            upper: true,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: so.textStyleOver(t.link),
          ),
        ),
        LedgerEndGlyph(
          LucideIcons.chevronRight,
          role: RawGlyph.chevronEnd,
          size: so.iconSize ?? LedgerChromeMetrics.linkGlyph,
          color: so.foregroundColor ?? t.accentText,
        ),
      ],
    );
    final box = _headBox;
    final link = LedgerPressable(
      onTap: onTap,
      role: LedgerPressRole.link,
      semanticLabel: semanticLabel ?? ledgerTextOf(child),
      ringInsets: box == null ? EdgeInsets.zero : EdgeInsets.only(top: box.top),
      child: box == null
          ? face
          : SizedBox(
              height: box.box,
              child: Padding(
                padding: EdgeInsets.only(top: box.top),
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  widthFactor: 1,
                  heightFactor: null,
                  child: face,
                ),
              ),
            ),
    );
    // A link standing alone is laid out at the tap floor round its words.
    final room = so.padding(Directionality.of(context));
    final placed = so.bounded(
      room == null ? link : Padding(padding: room, child: link),
    );
    return box == null
        ? RawTapTargetPadding(minSize: so.tapTargetSize, child: placed)
        : placed;
  }
}

/// A section of a page: its [head], then 8 under it what it holds.
///
/// ```dart
/// LedgerSection(head: const LedgerHead(Text('Goals'), note: Text('3 active')), child: goals)
/// ```
class LedgerSection extends StatelessWidget {
  /// A section: [head] over [child].
  const LedgerSection({required this.head, required this.child, super.key});

  /// The section's head, usually a [LedgerHead].
  final Widget head;

  /// What the section holds.
  final Widget child;

  // Its rows start on its edge and end on its other, so the
  // keyline check reads it as one region, named by its head.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      head,
      if (!(head is LedgerHead && (head as LedgerHead)._takesAfter(context)))
        const SizedBox(height: LedgerChromeMetrics.headAfter),
      child,
    ],
  );
}

/// A ledger's rows: one under another, the hairline between
/// each, none after the last. [divided] false stands them with no rules
/// (a list of highlighted rows).
///
/// ```dart
/// LedgerRows(children: [for (final a in accounts) LedgerRow(title: Text(a.name), value: LedgerAmount(a.balance))])
/// ```
class LedgerRows extends StatelessWidget {
  /// Rows, the hairline between each unless not [divided].
  const LedgerRows({
    required this.children,
    this.divided = true,
    this.style,
    super.key,
  });

  /// The rows, usually [LedgerRow]s.
  final List<Widget> children;

  /// Whether a hairline stands between the rows.
  final bool divided;

  /// Its look, over `components.row`.
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: each row keeps
  /// its own height; `side` sets the rule's width.
  ///
  /// Reads only `edge` and `side`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('divided', value: divided, ifTrue: 'divided'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final so = LedgerStyleOf([
      style,
      context.ledgerTheme.components.row,
    ], const {});
    final rule = so.side?.color ?? so.sideColor ?? context.ledgerTheme.hairline;
    final thick = so.side?.width ?? LedgerLayout.hairline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0 && divided)
            ColoredBox(
              color: rule,
              child: SizedBox(height: thick),
            ),
          children[i],
        ],
      ],
    );
  }
}

/// The ledger row: a [leading] (a monogram, a glyph or a date tab),
/// the [title] joined to its [value] by the dot leader, and under them two sub
/// lines, [subtitle] and [trailingSubtitle] (in the mono, or green, as their
/// tones say), 14 above and below. [onTap] makes the whole row one link;
/// [semanticLabel] names it when its text says too little. Stand rows in
/// [LedgerRows] for the hairlines between them.
///
/// ```dart
/// LedgerRow(leading: const LedgerGlyph(Icon(LucideIcons.wallet)), title: Text('Everyday'), value: const LedgerAmount(6248.30), subtitle: Text('Checking ··4821'), subtitleMonospace: true)
/// ```
class LedgerRow extends StatelessWidget {
  /// A row titled [title].
  const LedgerRow({
    required this.title,
    this.leading,
    this.value,
    this.subtitle,
    this.trailingSubtitle,
    this.subtitleMonospace = false,
    this.subtitleTone = LedgerTone.plain,
    this.trailingSubtitleTone = LedgerTone.plain,
    this.tag,
    this.trailing,
    this.onTap,
    this.opensInPlace = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The row's text, joined to its [value] by the dot leader.
  final Widget title;

  /// A mark before the text (a glyph, a monogram).
  final Widget? leading;

  /// The value at the line's end, on the leader (a [LedgerAmount]).
  final Widget? value;

  /// The sub line's start text.
  final Widget? subtitle;

  /// The sub line's end text.
  final Widget? trailingSubtitle;

  /// The start text in the mono (an account's kind and mask).
  final bool subtitleMonospace;

  /// The text colour of the sub line's start text.
  final LedgerTone subtitleTone;

  /// The text colour of the sub line's end text.
  final LedgerTone trailingSubtitleTone;

  /// A tag after the title (Pending).
  final Widget? tag;

  /// A mark at the row's end (a chevron, a switch).
  final Widget? trailing;

  /// Makes the whole row one link.
  final VoidCallback? onTap;

  /// Whether [onTap] opens something on this page (a dialog, a sheet, a
  /// viewer) rather than going somewhere: a screen reader then hears the row
  /// as a button, not a link. It looks and presses the same.
  final bool opensInPlace;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// What a screen reader says when the row's text says too little.
  final String? semanticLabel;

  /// Its look, over `components.row`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('subtitle', subtitle, defaultValue: null))
      ..add(
        ledgerSlotProperty(
          'trailingSubtitle',
          trailingSubtitle,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'subtitleMonospace',
          value: subtitleMonospace,
          ifTrue: 'subtitleMonospace',
        ),
      )
      ..add(EnumProperty<LedgerTone>('subtitleTone', subtitleTone))
      ..add(
        EnumProperty<LedgerTone>('trailingSubtitleTone', trailingSubtitleTone),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        FlagProperty(
          'opensInPlace',
          value: opensInPlace,
          ifTrue: 'opens in place',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.row], const {});
    final name = ledgerTitle(
      context,
      title,
      tag: tag,
      style: so.textStyleOver(t.rowTitle),
    );
    final lead = leading;
    final line = value == null
        ? name
        : LedgerLeaderLine(start: name, end: value!);
    final sub = ledgerSubLine(
      context,
      start: subtitle,
      end: trailingSubtitle,
      startMono: subtitleMonospace,
      startTone: subtitleTone,
      endTone: trailingSubtitleTone,
    );
    final given =
        so.backgroundColor != null || so.side != null || so.shadows != null;
    // The row, with the [room] at its end that a trailing part stands on.
    Widget rowWith(Widget? room) => Container(
      constraints: so.sized(const BoxConstraints()),
      // 52 at the standard density, 4 off a step.
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.symmetric(
            vertical: math.max(0.0, _pad + t.density.paddingDelta),
          ),
      decoration: given || ledgerGivesCorners(so)
          ? BoxDecoration(
              color: so.backgroundColor,
              borderRadius: ledgerGivesCorners(so)
                  ? ledgerRadius(t, so, RawCorner.none)
                  : null,
              border: so.side == null ? null : Border(bottom: so.side!),
              boxShadow: so.lift(null),
            )
          : null,
      child: Row(
        spacing: _gap,
        children: [
          if (lead != null)
            so.iconSize == null && so.sideColor == null
                ? lead
                : IconTheme.merge(
                    data: IconThemeData(size: so.iconSize, color: so.sideColor),
                    child: lead,
                  ),
          Expanded(
            child: Column(
              // As tall as its lines: in a loose box (a swipe row's, a
              // page's) the row stands at its own height, not the room's.
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                line,
                if (sub != null) ...[const SizedBox(height: _subTop), sub],
              ],
            ),
          ),
          ?room,
        ],
      ),
    );
    // The row's words, its tag and its press are one node.
    Widget named(Widget? room) {
      final row = rowWith(room);
      if (onTap == null) {
        return semanticLabel == null
            ? MergeSemantics(child: row)
            : Semantics(
                label: semanticLabel,
                excludeSemantics: true,
                child: row,
              );
      }
      return MergeSemantics(
        child: LedgerPressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onTap: onTap,
          role: opensInPlace ? LedgerPressRole.button : LedgerPressRole.link,
          semanticLabel: semanticLabel,
          excludeChild: semanticLabel != null,
          child: ColoredBox(
            color: t.background.withValues(alpha: 0),
            child: row,
          ),
        ),
      );
    }

    final end = trailing;
    if (end == null) return named(null);
    // A trailing control keeps its own node, and its own press, on the row,
    // whose impression runs under it; it takes half the row at most.
    return LayoutBuilder(
      builder: (context, box) => RawListRow(
        control: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
          child: end,
        ),
        // The control may stand over the row's padding.
        builder: (context, room) => named(SizedBox(height: 0, child: room)),
      ),
    );
  }

  // `.row`: 14 0, its parts 14 apart; `.sub` 3 under the line.
  static const double _pad = 14;
  static const double _gap = 14;
  static const double _subTop = 3;
}

/// A row's title (`.title`, 500 15 on 20), a [tag] 8 after it raised 2,
/// as the rows set it. Plumbing of the rows.
Widget ledgerTitle(
  BuildContext context,
  Widget title, {
  Widget? tag,
  TextStyle? style,
  int? maxLines,
}) {
  final t = context.ledgerTheme;
  final words = Text.rich(
    TextSpan(
      children: [
        ledgerSpanOf(title),
        if (tag != null)
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: LedgerSpacing.s8,
              ),
              child: Transform.translate(
                offset: const Offset(0, -1),
                child: tag,
              ),
            ),
          ),
      ],
    ),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: style ?? t.rowTitle,
  );
  // A title cut to its lines ellipsizes; one that wraps breaks no word.
  return maxLines == null ? _WholeWords(child: words) : words;
}

/// Lays its text out no narrower than their longest word, as CSS breaks
/// no word: a lone word wider than the space stands
/// whole and runs past its box's end, into the leader's margin, where
/// Flutter would break it letter by letter. Its own box keeps the space it
/// was given, so the leader and the value stand where they would.
class _WholeWords extends SingleChildRenderObjectWidget {
  const _WholeWords({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWholeWords(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderWholeWords box) =>
      box.textDirection = Directionality.of(context);
}

class _RenderWholeWords extends RenderShiftedBox {
  _RenderWholeWords(this._textDirection) : super(null);

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// The space, widened to the longest word when that is wider.
  BoxConstraints _inner(RenderBox words, BoxConstraints c) {
    if (!c.hasBoundedWidth) return c;
    final word = words.getMinIntrinsicWidth(double.infinity);
    return word <= c.maxWidth ? c : c.copyWith(maxWidth: word);
  }

  @override
  void performLayout() {
    final words = child;
    if (words == null) {
      size = constraints.smallest;
      return;
    }
    words.layout(_inner(words, constraints), parentUsesSize: true);
    size = constraints.constrain(words.size);
    // The overflow runs past the end: right in a left-to-right line.
    (words.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? size.width - words.size.width : 0,
      0,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final words = child;
    if (words == null) return constraints.smallest;
    return constraints.constrain(
      words.getDryLayout(_inner(words, constraints)),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final words = child;
    return words?.getDryBaseline(_inner(words, constraints), baseline);
  }
}

/// A row's sub line (`.sub`, 13 on 18 in the tertiary text colour): its start text
/// and its end text at the far side, 12 apart at least; null with
/// neither. Plumbing of the rows.
Widget? ledgerSubLine(
  BuildContext context, {
  Widget? start,
  Widget? end,
  bool startMono = false,
  LedgerTone startTone = LedgerTone.plain,
  LedgerTone endTone = LedgerTone.plain,
}) {
  if (ledgerBlank(start) && ledgerBlank(end)) return null;
  final t = context.ledgerTheme;
  Color ink(LedgerTone tone) => switch (tone) {
    LedgerTone.moneyIn => t.moneyIn,
    LedgerTone.over => t.over,
    _ => t.textTertiary,
  };
  final base = t.bodySmall;
  final strong = base.medium.colored(t.textSecondary);
  // `.sub .mono`: the mono at 12, untracked, on the line's 18.
  final mono = t.amount
      .sized(_mono)
      .tracked(0)
      .line(base.fontSize! * base.height!)
      .copyWith(fontWeight: FontWeight.w400);
  final startSpan = start == null || ledgerBlank(start)
      ? null
      : ledgerMarkedOf(
          start,
          (startMono ? mono : base).colored(ink(startTone)),
          strong,
        );
  final endSpan = end == null || ledgerBlank(end)
      ? null
      : ledgerMarkedOf(end, base.colored(ink(endTone)), strong);
  // Each end's share of the row is its own width's (CSS's flex-shrink over
  // its flex-basis): both stand whole while they fit, and give way in
  // proportion, the end words wrapping against the row's end, when not.
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  int share(InlineSpan span) {
    // A widget on the line has no width a painter can read: the two share
    // the row evenly.
    if (ledgerSpanHoldsWidget(span)) return 1;
    final p = TextPainter(
      text: span,
      textDirection: direction,
      textScaler: scaler,
    )..layout();
    final w = p.width;
    p.dispose();
    return math.max(1, (w * 100).ceil());
  }

  // At a large text size the two give way by turning rather than squeezing
  // (a squeezed word breaks letter by letter): the end words stand under the
  // start's when both do not fit one line.
  if (scaler.scale(1) > 1 && startSpan != null && endSpan != null) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: _gap,
      children: [
        Text.rich(startSpan),
        Text.rich(endSpan, textAlign: TextAlign.end),
      ],
    );
  }
  // The mono and the sans on one baseline stand 18.23 tall: held to a whole
  // pixel, so the row, its rule and every row under it are too.
  return LedgerWholeHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (startSpan != null)
          Flexible(
            flex: endSpan == null ? 1 : share(startSpan),
            child: Text.rich(startSpan),
          ),
        if (endSpan != null) ...[
          const SizedBox(width: _gap),
          Flexible(
            flex: startSpan == null ? 1 : share(endSpan),
            child: Text.rich(endSpan, textAlign: TextAlign.end),
          ),
        ],
      ],
    ),
  );
}

const double _mono = 12;
const double _gap = 12;

/// A record's key and its value on the dot leader: the key in the
/// secondary text colour, the value medium (in the mono when [monospace]: a mask), and an
/// [action] 10 beside it (Change), 11 above and below. The key and the
/// value read as one line; the action is its own button beside it. Stand
/// them in [LedgerRows].
///
/// ```dart
/// LedgerKeyValue(Text('Status'), Text('Pending'))
/// ```
///
/// ```dart
/// LedgerKeyValue(Text('Account'), Text('··4821'), monospace: true)
/// ```
class LedgerKeyValue extends StatelessWidget {
  /// A detail: [name] and its [value].
  const LedgerKeyValue(
    this.name,
    this.value, {
    this.monospace = false,
    this.action,
    this.style,
    super.key,
  });

  /// The detail's name, in the secondary text colour.
  final Widget name;

  /// The detail's value.
  final Widget value;

  /// Whether the value is set in the mono (a mask, a number).
  final bool monospace;

  /// A quiet action beside the value (Change).
  final Widget? action;

  /// Its look, over `components.row`.
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('name', name))
      ..add(ledgerSlotProperty('value', value))
      ..add(FlagProperty('monospace', value: monospace, ifTrue: 'monospace'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.row], const {});
    final words = so.textStyleOver(t.rowTitle);
    final own = monospace
        ? t.amount.sized(_monoSize).tracked(0).line(_line)
        : words;
    final figure = switch (so.foregroundColor) {
      final ink? => own.colored(ink),
      null => own,
    };
    // The key and its value read as one node; the action (Change) stands
    // outside the merge as its own button, as Ledger's separate
    // "Change category" button, so a tap on its node
    // reaches it.
    final line = MergeSemantics(
      child: LedgerLeaderLine(
        start: ledgerText(
          name,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: words
              .copyWith(fontWeight: FontWeight.w400)
              .colored(so.sideColor ?? t.textSecondary),
        ),
        // A value of words wraps whole beside its key, its first line on
        // the key's (under its key at a large text size), rather than run
        // past the slip's edge; a mask stays one line and ends in an
        // ellipsis where it cannot stand whole.
        end: monospace
            ? ledgerText(
                value,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: figure,
              )
            : ledgerText(value, textAlign: TextAlign.end, style: figure),
        wrapsEnd: !monospace,
      ),
    );
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(vertical: _pad),
      child: action == null
          ? line
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: _actionGap,
              children: [
                Expanded(child: line),
                action!,
              ],
            ),
    );
  }

  // `.kv`: 12 0, 15/20; `.kv-v .mono` 13 medium; the action 10 after it.
  static const double _pad = 12;
  static const double _line = 20;
  static const double _monoSize = 13;
  static const double _actionGap = 10;
}

/// How a [LedgerFacts] stands its facts: [two] across (one under another
/// on the desktop's margin), [three] across (likewise), or [pair]: two
/// across everywhere, under the dark rule only where no head
/// stands over it ([LedgerFacts.ruled]), as on a phone.
enum LedgerFactColumns {
  /// Two across; one under another on the desktop's margin.
  two,

  /// Three across; one under another on the desktop's margin.
  three,

  /// Two across everywhere, under the dark rule only where no head stands over
  /// it.
  pair,
}

/// One fact of a [LedgerFacts]: its [label] in the capitals, its value in
/// the serif (money with its cents set smaller), and its [note].
///
/// ```dart
/// LedgerFact.money('Left', 213.88, note: '3 days to go')
/// ```
///
/// ```dart
/// LedgerFact('Pace', '90%', note: 'Day 28 of 31; 92% spent')
/// ```
class LedgerFact {
  /// A fact worded [text], under its [label] and over its [note].
  const LedgerFact(
    this.label,
    String this.text, {
    required this.note,
    this.tone = LedgerTone.plain,
  }) : amount = null,
       showSign = false,
       showCents = true;

  /// A sum: its dollars, and its cents set smaller (`fact_money`).
  const LedgerFact.money(
    this.label,
    num this.amount, {
    required this.note,
    this.showSign = false,
    this.showCents = true,
    this.tone = LedgerTone.plain,
  }) : text = null;

  /// The fact's name, in the capitals.
  final String label;

  /// The fact's text, when it is not money.
  final String? text;

  /// The fact's money, when it is ([LedgerFact.money]).
  final num? amount;

  /// Whether the money shows its sign.
  final bool showSign;

  /// Whether the money shows its cents.
  final bool showCents;

  /// A line under the fact.
  final String note;

  /// [LedgerTone.moneyIn] sets it green, [LedgerTone.over] vermilion.
  final LedgerTone tone;
}

/// A record's facts at a glance: each a label, a figure in the
/// serif and a note, ruled in a grid of [columns] (the dark rule over them
/// when [ruled]: no head stands above them), on a phone and in a desktop
/// column with space for them; one under another in a desktop's side column
/// narrower than [stackUnder] (a [LedgerFactColumns.pair] two across there
/// too, under the dark rule when [ruled]). Read fact by fact.
///
/// ```dart
/// LedgerFacts(facts: [LedgerFact.money('Left', 213.88, note: '3 days to go'), LedgerFact('Pace', '90%', note: 'Day 28 of 31')])
/// ```
class LedgerFacts extends StatelessWidget {
  /// The [facts], laid in [columns].
  const LedgerFacts({
    required this.facts,
    this.columns = LedgerFactColumns.two,
    this.ruled = false,
    this.style,
    super.key,
  });

  /// The facts, in order.
  final List<LedgerFact> facts;

  /// How the facts stand.
  final LedgerFactColumns columns;

  /// Whether the dark rule stands over them (no head stands above).
  final bool ruled;

  /// The space under which, on a desktop, the facts stand one under another:
  /// a side column's, not a page's.
  static const double stackUnder = 480;

  /// Its look, over `components.figure`.
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: the facts are cells
  /// between rules, with no surface to round.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerFact>('facts', facts))
      ..add(EnumProperty<LedgerFactColumns>('columns', columns))
      ..add(FlagProperty('ruled', value: ruled, ifTrue: 'ruled'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _laid(context, box.maxWidth));

  Widget _laid(BuildContext context, double room) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    // A desktop's side column stands them one under another; a column with
    // room keeps the grid. At a large text size a phone's facts stand one
    // under another too, rather than break their words to fit a third of a
    // line.
    final side = wide && room < stackUnder;
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final stacked = (side || larger) && columns != LedgerFactColumns.pair;
    final across = stacked
        ? 1
        : columns == LedgerFactColumns.three
        ? 3
        : 2;
    final (size, line, cents) = switch ((stacked, columns, wide)) {
      (true, _, _) => (32.0, 34.0, 18.0),
      (false, LedgerFactColumns.three, _) => (24.0, 28.0, 15.0),
      _ => (28.0, 30.0, 18.0),
    };
    final so = LedgerStyleOf([style, t.components.figure], const {});
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.border);
    Widget cell(int i) {
      final at = i % across;
      final last = at == across - 1;
      // The rule between two facts stands at a cell's end, so in a
      // right-to-left page it still parts them rather than close the row.
      final EdgeInsetsDirectional pad;
      if (stacked) {
        pad = EdgeInsetsDirectional.only(
          top: i == 0 ? _firstTop : _top,
          bottom: _top,
        );
      } else if (across == 3) {
        pad = EdgeInsetsDirectional.only(
          start: at == 0 ? 0 : _three,
          end: last ? 0 : _three,
          top: _cellTop,
          bottom: _cellFoot,
        );
      } else {
        pad = EdgeInsetsDirectional.only(
          start: at == 0 ? 0 : _two,
          end: at == 0 ? _two : 0,
          top: _cellTop,
          bottom: _cellFoot,
        );
      }
      return Container(
        padding: pad,
        decoration: BoxDecoration(
          border: BorderDirectional(
            bottom: rule,
            end: !stacked && !last ? rule : BorderSide.none,
          ),
        ),
        child: _Fact(
          facts[i],
          size: size,
          line: line,
          cents: cents,
          style: style,
        ),
      );
    }

    final rows = <Widget>[
      for (var r = 0; r < facts.length; r += across)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = r; i < r + across; i++)
                Expanded(
                  child: i < facts.length ? cell(i) : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ];
    // `.facts` draws the ink rule; `.head:not(.desk) + .facts` drops it
    // under a head, the desktop's pair too (its
    // `.facts-2` rule, loses to that selector); the
    // desktop's stacked facts draw none.
    final topRule = ruled && (!side || columns == LedgerFactColumns.pair);
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: so.padding(Directionality.of(context)),
      decoration: topRule
          ? BoxDecoration(
              border: Border(
                top: so.side ?? BorderSide(color: so.sideColor ?? t.headRule),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }

  // `.fact`: 14 0 16, 16 either side of its rule; `.facts-3` 12; the
  // desktop's 16 0 (the first 6 over).
  static const double _cellTop = 14;
  static const double _cellFoot = 16;
  static const double _two = 16;
  static const double _three = 12;
  static const double _top = 16;
  static const double _firstTop = 6;
}

class _Fact extends StatelessWidget {
  const _Fact(
    this.fact, {
    required this.size,
    required this.line,
    required this.cents,
    this.style,
  });

  final LedgerFact fact;

  // The facts' style, over `components.figure`.
  final LedgerStyle? style;
  final double size;
  final double line;
  final double cents;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.figure], const {});
    final ink = switch (fact.tone) {
      LedgerTone.moneyIn => t.moneyIn,
      LedgerTone.over => t.over,
      _ => so.foregroundColor ?? t.textPrimary,
    };
    final figure = so.textStyleIn(
      t.figureSmall.sized(size).line(line).tracked(0),
      ink,
    );
    final InlineSpan value;
    if (fact.amount case final amount?) {
      final parts = LedgerFormat.moneyParts(
        context,
        amount,
        showSign: fact.showSign,
      );
      final whole = fact.showCents
          ? '${parts.sign}${parts.symbol}${parts.whole}'
          : LedgerFormat.money(
              context,
              amount,
              showCents: false,
              showSign: fact.showSign,
            );
      value = TextSpan(
        text: whole,
        children: [
          if (fact.showCents)
            TextSpan(
              text: '${parts.decimalSeparator}${parts.cents}',
              style: TextStyle(
                fontSize: cents,
                // `.fact .v .c` keeps the figure's line in px (`.v`'s
                // 28px/30px): the cents' own half-leading
                // drops the line's foot under the figure's, as CSS's
                // inline box does (3.4 deeper at 28/18).
                height: line / cents,
                // `.v.pos .c`: the green at .75; else the second ink.
                color: fact.tone == LedgerTone.moneyIn
                    ? t.moneyIn.withValues(alpha: .75)
                    : t.textSecondary,
              ),
            ),
        ],
      );
    } else {
      value = TextSpan(text: fact.text);
    }
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            upperCaseFor(fact.label, Localizations.maybeLocaleOf(context)),
            semanticsLabel: fact.label,
            style: t.label,
          ),
          const SizedBox(height: _valueTop),
          // A figure wider than its column is set smaller, never cut. It
          // reads left to right in any page, its sign before it ("−6%").
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              value,
              maxLines: 1,
              softWrap: false,
              textDirection: TextDirection.ltr,
              style: figure,
            ),
          ),
          const SizedBox(height: _noteTop),
          Text(fact.note, style: t.bodySmall),
        ],
      ),
    );
  }

  // `.fact .v` 6 under the label; `.s` 2 under the value.
  static const double _valueTop = 6;
  static const double _noteTop = 2;
}

/// One footnote of a [LedgerNotes]: its [mark] and its text.
///
/// ```dart
/// LedgerNote('1', 'Sum of five accounts.')
/// ```
class LedgerNote {
  /// A footnote marked [mark], worded [text].
  const LedgerNote(this.mark, this.text);

  /// The footnote's mark, matching a head's `footnote`.
  final String mark;

  /// Its text, `**strong**` runs set in the text colour.
  final String text;
}

/// A page's footnotes: each mark in the green mono hung in its
/// 10 wide column, its text in the secondary text colour, 8 apart: marginalia on the
/// desktop, under the section on a phone.
///
/// ```dart
/// LedgerNotes(notes: [LedgerNote('1', 'Sum of five accounts.')])
/// ```
class LedgerNotes extends StatelessWidget {
  /// A page's [notes].
  const LedgerNotes({required this.notes, this.style, super.key});

  /// The footnotes, in order.
  final List<LedgerNote> notes;

  /// Its look, over `components.notice`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<LedgerNote>('notes', notes));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.notice], const {});
    final words = so.textStyleIn(
      t.bodySmall,
      so.foregroundColor ?? t.textSecondary,
    );
    final notesColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (final note in notes)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                SizedBox(
                  width: _markWidth,
                  child: Text(
                    note.mark,
                    style: t.footnote.line(words.fontSize! * words.height!),
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    ledgerMarked(
                      note.text,
                      words,
                      words.colored(t.textPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: so.padding(Directionality.of(context)),
      child: notesColumn,
    );
  }

  // `.notes` 8 apart; `.note` 8 after its 10 wide mark.
  static const double _gap = 8;
  static const double _markWidth = 10;
}

/// A record's head: its [leading] (a [LedgerGlyph] or a
/// [LedgerMonogram] at record size) and beside it the record's [name] in
/// the serif, 30 (40 on the desktop), its [subtitle] under it with a [mono]
/// part (the mask). The name is read as a heading.
///
/// ```dart
/// LedgerRecordHead(leading: const LedgerGlyph(Icon(LucideIcons.wallet), size: LedgerGlyphSize.record), name: Text('Everyday'), subtitle: Text('Checking ··4821'))
/// ```
class LedgerRecordHead extends StatelessWidget {
  /// A record's head: its [leading] beside its [name].
  const LedgerRecordHead({
    required this.leading,
    required this.name,
    this.subtitle,
    this.mono,
    this.style,
    super.key,
  });

  /// The record's mark before its name (a monogram, a glyph).
  final Widget leading;

  /// The record's name, read as a heading.
  final Widget name;

  /// The text under the name.
  final Widget? subtitle;

  /// Text set in the mono after the [subtitle] (`··9015`).
  final String? mono;

  /// Its look, over `components.head`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('name', name))
      ..add(ledgerSlotProperty('subtitle', subtitle, defaultValue: null))
      ..add(StringProperty('mono', mono, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.head], const {});
    final wide = LedgerLayout.isWide(context);
    final title = so.textStyleOver(
      wide
          ? t.title.sized(_nameWide).line(_nameLineWide)
          : t.title.line(_nameLine),
    );
    final base = t.bodySmall;
    final row = Row(
      spacing: _gap,
      children: [
        leading,
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: ledgerText(name, style: title)),
              if (subtitle != null || mono != null) ...[
                const SizedBox(height: _subTop),
                Text.rich(
                  TextSpan(
                    style: base,
                    children: [
                      // The space before the mask is the sub's
                      // (`APY · <span class=mono>··9015</span>`).
                      if (subtitle case final words?)
                        switch (words) {
                          Text(:final data?, :final style) when mono != null =>
                            TextSpan(text: '$data ', style: style),
                          _ => ledgerSpanOf(words),
                        },
                      if (subtitle != null && subtitle is! Text && mono != null)
                        const TextSpan(text: ' '),
                      if (mono case final code?)
                        TextSpan(
                          text: code,
                          style: t.amount
                              .sized(_monoSize)
                              .tracked(0)
                              .line(base.fontSize! * base.height!)
                              .copyWith(
                                fontWeight: FontWeight.w400,
                                color: base.color,
                              ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: so.padding(Directionality.of(context)),
      child: row,
    );
  }

  // `.rec-head` 14 apart; `.rec-name` 30/32 (40/42); `.rec-sub` 3 under,
  // its `.mono` 12.
  static const double _gap = 14;
  static const double _nameLine = 32;
  static const double _nameWide = 40;
  static const double _nameLineWide = 42;
  static const double _subTop = 3;
  static const double _monoSize = 12;
}

/// Where a register runs back into an earlier month: the
/// dark rule, 12 under it the month in the capitals and a mono [note] at
/// the end (Last month).
///
/// ```dart
/// LedgerMonthRule(Text('September 2026'), note: Text('Last month'))
/// ```
class LedgerMonthRule extends StatelessWidget {
  /// A rule naming [month], with an optional [note].
  const LedgerMonthRule(this.month, {this.note, this.style, super.key});

  /// The month, in the capitals.
  final Widget month;

  /// Text at the rule's end, in the mono (Last month).
  final Widget? note;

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
      ..add(ledgerSlotProperty('month', month))
      ..add(ledgerSlotProperty('note', note, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.head], const {});
    return Container(
      constraints: so.sized(const BoxConstraints()),
      decoration: BoxDecoration(
        color: so.backgroundColor,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        boxShadow: so.lift(null),
        border: Border(
          top: so.side ?? BorderSide(color: so.sideColor ?? t.headRule),
        ),
      ),
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(top: _top),
      // Two faces on one baseline, held to a whole pixel as the head is.
      child: LedgerWholeHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          // Never closer than the gap: at a large text size the month wraps.
          spacing: _gap,
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: ledgerText(
                  month,
                  upper: true,
                  style: so.textStyleOver(t.label),
                ),
              ),
            ),
            if (note case final words?)
              ledgerText(words, upper: true, style: t.meta),
          ],
        ),
      ),
    );
  }

  static const double _top = 12;
  static const double _gap = 12;
}

/// A flag under a section: a vermilion bead, the text with
/// their `**strong**` part in the vermilion (Dining out is **over by
/// $36.40**), and a chevron at the end; the whole line one link.
///
/// ```dart
/// LedgerFlag(Text('Dining out is **over by \$36.40**'), onTap: () {})
/// ```
class LedgerFlag extends StatelessWidget {
  /// A flag worded [text].
  const LedgerFlag(this.text, {this.onTap, this.style, super.key});

  /// The flag's text, their `**strong**` part in the vermilion.
  final Widget text;

  /// Makes the flag one link.
  final VoidCallback? onTap;

  /// Its look, over `components.notice`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('text', text))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.notice],
      {WidgetState.error, if (onTap == null) WidgetState.disabled},
    );
    final words = so.textStyleIn(
      t.bodySmall,
      so.foregroundColor ?? t.textSecondary,
    );
    return Container(
      decoration: BoxDecoration(
        color: so.backgroundColor,
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadius(t, so, RawCorner.none)
            : null,
        boxShadow: so.lift(null),
        border: Border(
          top: so.side ?? BorderSide(color: so.sideColor ?? t.hairline),
        ),
      ),
      // The whole line is the link, from its hairline down to the tap
      // floor, its words 12 under the hairline as ever.
      child: MergeSemantics(
        child: LedgerPressable(
          onTap: onTap,
          role: LedgerPressRole.link,
          excludeChild: false,
          child: Container(
            constraints: so.sized(
              BoxConstraints(
                minHeight:
                    (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn())
                        .height,
              ),
            ),
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.only(top: _top),
            alignment: AlignmentDirectional.topStart,
            child: Row(
              spacing: _gap,
              children: [
                Container(
                  width: _bead,
                  height: _bead,
                  decoration: BoxDecoration(
                    color: t.danger,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    ledgerMarkedOf(text, words, words.semibold.colored(t.over)),
                  ),
                ),
                LedgerEndGlyph(
                  LucideIcons.chevronRight,
                  role: RawGlyph.chevronEnd,
                  size: so.iconSize ?? _chevron,
                  color: t.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // `.flag`: 12 under its hairline, its parts 10 apart; the bead 8, the
  // chevron 16.
  static const double _top = 12;
  static const double _gap = 10;
  static const double _bead = 8;
  static const double _chevron = 16;
}

/// One way of a [LedgerQuickActions]: its glyph, its text, where it
/// goes, and the walkthrough [key] its link carries (Ledger's
/// `.action` links).
///
/// ```dart
/// LedgerQuickAction(Icon(LucideIcons.arrowRightLeft), 'Transfer', onTap: () {}, key: const ValueKey('home-transfer'))
/// ```
class LedgerQuickAction {
  /// A way worded [label], with its [icon].
  const LedgerQuickAction(this.icon, this.label, {this.onTap, this.key});

  /// The way's glyph.
  final Widget icon;

  /// The way's text.
  final String label;

  /// Where the way goes.
  final VoidCallback? onTap;

  /// Set on the way's hit target (its whole link), on a phone and on the
  /// desktop alike.
  final Key? key;
}

/// The ways to move money: on a phone a strip ruled above
/// and below, each way a 44 text colour ring over its text, hairlines between;
/// in the desktop's margin a list, each a 36 ring, its text and a
/// chevron, the hairline under each. Every way is a link.
///
/// ```dart
/// LedgerQuickActions(actions: [LedgerQuickAction(Icon(LucideIcons.arrowRightLeft), 'Transfer', onTap: () {})])
/// ```
class LedgerQuickActions extends StatelessWidget {
  /// The [actions], laid out for the window.
  const LedgerQuickActions({required this.actions, this.style, super.key});

  /// The ways, in order.
  final List<LedgerQuickAction> actions;

  /// Its look, over `components.quickActions`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<LedgerQuickAction>('actions', actions));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.quickActions], const {});
    final room = so.padding(Directionality.of(context));
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.hairline);
    final wide = LedgerLayout.isWide(context);
    Widget ring(Widget icon, double round, double glyph) {
      final face = so.dress(
        LedgerSurfaceStyle(
          foregroundColor: so.foregroundColor ?? t.textPrimary,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: so.sideColor ?? t.textPrimary),
          ),
        ),
      );
      return Container(
        constraints: so.sized(BoxConstraints.tight(Size.square(round))),
        alignment: Alignment.center,
        decoration: face.decoration,
        child: ledgerIcon(
          context,
          icon,
          size: so.iconSize ?? glyph,
          color: face.foregroundColor,
        ),
      );
    }

    Widget press(LedgerQuickAction a, Widget child) => LedgerPressable(
      key: a.key,
      onTap: a.onTap,
      role: LedgerPressRole.link,
      semanticLabel: a.label,
      child: ColoredBox(color: t.background.withValues(alpha: 0), child: child),
    );
    // At a large text size a phone's strip becomes the desktop's list: a
    // quarter of the line would break each way's name.
    if (wide || MediaQuery.textScalerOf(context).scale(1) > 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in actions)
            press(
              a,
              Container(
                padding: room ?? const EdgeInsets.symmetric(vertical: _deskPad),
                // The rule under it drawn over its foot, so its row stands on
                // the middle of the whole box.
                foregroundDecoration: BoxDecoration(
                  border: Border(bottom: rule),
                ),
                child: Row(
                  spacing: _deskGap,
                  children: [
                    ring(a.icon, _deskRing, _deskGlyph),
                    Expanded(
                      child: ledgerCapCenter(
                        t.rowTitle,
                        Text(
                          a.label,
                          style: so.textStyleOver(
                            t.rowTitle.sized(_deskText).line(_line),
                          ),
                        ),
                      ),
                    ),
                    LedgerEndGlyph(
                      LucideIcons.chevronRight,
                      role: RawGlyph.chevronEnd,
                      size: _chevron,
                      color: t.textFaint,
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: so.side ?? BorderSide(color: so.sideColor ?? t.border),
          bottom: so.side ?? BorderSide(color: so.sideColor ?? t.border),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < actions.length; i++)
              Expanded(
                child: Container(
                  decoration: i == 0
                      ? null
                      : BoxDecoration(border: BorderDirectional(start: rule)),
                  child: press(
                    actions[i],
                    Padding(
                      padding:
                          room ??
                          const EdgeInsets.only(top: _top, bottom: _foot),
                      child: Column(
                        spacing: _gap,
                        children: [
                          ring(actions[i].icon, _ring, _glyph),
                          Text(
                            actions[i].label,
                            textAlign: TextAlign.center,
                            style: so.textStyleOver(
                              t.rowTitle.sized(_text).line(_line),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // `.action`: 16 0 14, 9 apart, 500 12.5/16; `.ring` 44, its glyph 19.
  // From 1024: 10 0, 14 apart, 14.5; the ring 36, its glyph 17; the
  // chevron 16.
  static const double _top = 16;
  static const double _foot = 14;
  static const double _gap = 10;
  static const double _text = 12.5;
  static const double _line = 16;
  static const double _ring = 44;
  static const double _glyph = 19;
  static const double _deskPad = 10;
  static const double _deskGap = 14;
  static const double _deskText = 14.5;
  static const double _deskRing = 36;
  static const double _deskGlyph = 17;
  static const double _chevron = 16;
}

/// A figure's change under it: an optional [rise] in the green
/// after its arrow, then each of [details] (their `**strong**` runs in the
/// text colour), then a [pill], wrapping 10 apart, in the secondary text colour at 15.
///
/// ```dart
/// LedgerDelta(rise: Text('\$2,904.18'), details: [Text('this month')], pill: LedgerPill(Text('+3.86%')))
/// ```
class LedgerDelta extends StatelessWidget {
  /// A change: a [rise], [details] and a [pill].
  const LedgerDelta({
    this.rise,
    this.details = const [],
    this.pill,
    this.style,
    super.key,
  });

  /// The amount the figure rose by, set green after the arrow.
  final Widget? rise;

  /// The text after the rise, their `**strong**` runs in the text colour.
  final List<Widget> details;

  /// A pill after the text (the percentage).
  final Widget? pill;

  /// Its look, over `components.figure`.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('rise', rise, defaultValue: null))
      ..add(IterableProperty<Widget>('details', details));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.figure], const {});
    final base = so.textStyleIn(t.body, so.foregroundColor ?? t.textSecondary);
    final line = Wrap(
      spacing: _gap,
      runSpacing: _runGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (rise case final up?)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _riseGap,
            children: [
              Icon(
                LucideIcons.arrowUpRight,
                size: so.iconSize ?? _arrow,
                color: t.moneyIn,
              ),
              ledgerText(up, style: base.semibold.colored(t.moneyIn)),
            ],
          ),
        for (final w in details)
          Text.rich(
            ledgerMarkedOf(w, base, base.semibold.colored(t.textPrimary)),
          ),
        ?pill,
      ],
    );
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: so.padding(Directionality.of(context)),
      child: line,
    );
  }

  // `.delta`: 6 10 apart; `.up` 4 after its 18 arrow, 600.
  static const double _gap = 10;
  static const double _runGap = 6;
  static const double _riseGap = 4;
  static const double _arrow = 18;
}

/// The dot leader alone, filling its width, centred on its line (a goal's
/// line, where the parts stand centred). Plumbing of the rows.
class LedgerLeaderFill extends StatelessWidget {
  /// The [leader] across its width.
  const LedgerLeaderFill({this.leader, this.style, super.key});

  /// What it draws; null takes the theme's ([LedgerMarks.leader]).
  final LedgerLeader? leader;

  /// Its look, over `components.leader`.
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LedgerLeader>('leader', leader, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.leader], const {});
    return ConstrainedBox(
      constraints: so.sized(
        const BoxConstraints.tightFor(height: LedgerChromeMetrics.leaderHeight),
      ),
      child: CustomPaint(
        painter: LedgerLeaderPainter(
          so.foregroundColor ?? t.textFaint,
          leader ?? t.marks.leader,
        ),
        size: Size.infinite,
      ),
    );
  }
}
