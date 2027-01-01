import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../format.dart';
import '../../parts/button_ends.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/engraving.dart';
import '../../parts/even_acts.dart';
import '../../parts/face.dart';
import '../../parts/menu_marks.dart';
import '../../parts/narrow.dart';
import '../../parts/option_paper.dart';
import '../../parts/per_line.dart';
import '../../parts/whole_pixel.dart';
import '../../theme.dart';
import '../gauge/gauge.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

// --- The menu ----------------------------------------------------------------

/// An entry of a [LedgerMenu].
///
/// ```dart
/// LedgerMenuItem(value: 10, label: 'October 2026', amount: 2486.12)
/// ```
///
/// ```dart
/// LedgerMenuItem(value: 10, label: 'October 2026', key: const ValueKey('keep-month'))
/// ```
@immutable
class LedgerMenuItem<T> {
  /// An entry labelled [label].
  const LedgerMenuItem({
    required this.value,
    required this.label,
    this.leading,
    this.amount,
    this.enabled = true,
    this.key,
  });

  /// What [LedgerMenu.onChanged] is called with.
  final T value;

  /// Its label.
  final String label;

  /// What is before the label, usually an icon.
  final Widget? leading;

  /// An amount at its end.
  final num? amount;

  /// Whether it can be chosen.
  final bool enabled;

  /// The key of the widget that is pressed.
  final Key? key;
}

/// A menu that chooses one of its [items], drawn in place.
///
/// For a menu that opens from a button, use a [LedgerMenuAnchor].
///
/// ```dart
/// LedgerMenu<int>(head: Text('Spent by month'), semanticLabel: 'Months', value: 10, onChanged: (month) {}, items: const [LedgerMenuItem(value: 10, label: 'October 2026', amount: 2486.12), LedgerMenuItem(value: 9, label: 'September 2026', amount: 2310.4)])
/// ```
class LedgerMenu<T> extends StatelessWidget {
  /// A menu of [items].
  const LedgerMenu({
    required this.items,
    this.value,
    this.onChanged,
    this.head,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The entries.
  final List<LedgerMenuItem<T>> items;

  /// The value of the chosen entry; null checks none.
  final T? value;

  /// Called with the value of the entry that is pressed, also of the chosen one; null disables the menu.
  final ValueChanged<T>? onChanged;

  /// The heading; it is shown in capitals.
  final Widget? head;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.menu].
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerMenuItem<T>>('items', items))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(ledgerSlotProperty('head', head, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    ledgerWatchInput();
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.menu], const {});
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    // A menu of words is as wide as they are; one with figures at its end or
    // a head keeps its measure.
    final words = head == null && items.every((item) => item.amount == null);
    // The tick's column stands only where an item is ticked.
    final ticks = items.any((item) => item.value == value);
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head case final h?)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: _padX,
              vertical: _headPad,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.hairline)),
            ),
            // `.menu-head` is a block of running copy holding a `.meta`
            // span: its line is the body's 21.75.
            child: ledgerText(
              h,
              upper: true,
              style: so.textStyleOver(t.meta),
              strutStyle: StrutStyle.fromTextStyle(t.body),
            ),
          ),
        for (final (i, item) in items.indexed)
          _item(context, t, item, first: i == 0, larger: larger, ticks: ticks),
      ],
    );
    return RawMenuSemantics(
      semanticLabel: semanticLabel,
      child: Container(
        constraints: so.sized(
          BoxConstraints(minWidth: words ? _least : _width, maxWidth: _width),
        ),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: _padY),
        decoration: so.paper(
          RawBoxDecoration(
            color: t.surface,
            borderRadius: ledgerStep(t, RawCorner.medium),
            boxShadow: t.menuShadow,
          ),
        ),
        child: LedgerMenuMarks(
          child: RawTypeToFind(
            inMenu: true,
            child: words ? IntrinsicWidth(child: rows) : rows,
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    LedgerThemeData t,
    LedgerMenuItem<T> item, {
    required bool first,
    required bool larger,
    required bool ticks,
  }) {
    final on = item.value == value;
    final so = LedgerStyleOf(
      [style, t.components.menu],
      {if (on) WidgetState.selected},
    );
    final choose = onChanged;
    final onTap = choose == null || !item.enabled
        ? null
        : () => choose(item.value);
    final amount = item.amount;
    // The chosen item's words are semibold; a pointer or the keyboard marks
    // the words alone, under them on their own row ([LedgerOptionLabel]).
    Widget words(Set<WidgetState> states, {int? maxLines}) => LedgerOptionLabel(
      Text(item.label),
      states: {...states, if (on) WidgetState.selected},
      style: so.textStyleOver(t.rowTitle),
      maxLines: maxLines,
    );
    // At a large text size the item grows rather than cut its label: the
    // label wraps whole, and the amount turns under it when the two do not
    // fit one line.
    final sign = switch (item.leading) {
      null => null,
      final leading => ExcludeSemantics(
        child: IconTheme.merge(
          data: IconThemeData(
            size: LedgerIconSize.i18,
            color: onTap == null ? t.textTertiary : t.textSecondary,
          ),
          child: leading,
        ),
      ),
    };
    Widget body(Set<WidgetState> states) => larger
        ? Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: _gap,
            children: [
              if (sign == null)
                words(states)
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [
                    sign,
                    Flexible(child: words(states)),
                  ],
                ),
              if (amount != null)
                LedgerAmount(amount, size: LedgerAmountSize.small),
            ],
          )
        : Row(
            spacing: _gap,
            children: [
              ?sign,
              Expanded(
                child: ledgerCapCenter(t.rowTitle, words(states, maxLines: 1)),
              ),
              if (amount != null)
                ledgerCapCenter(
                  t.amount,
                  LedgerAmount(amount, size: LedgerAmountSize.small),
                ),
            ],
          );
    return LedgerPressable(
      key: item.key,
      onTap: onTap,
      semanticLabel: item.label,
      value: amount == null ? null : LedgerFormat.money(context, amount),
      // Entries of which none is the chosen one are commands.
      selected: value == null && !ticks ? null : on,
      rulesFocus: false,
      child: Builder(
        builder: (context) => LedgerMenuRow(
          states: LedgerPressStates.of(context),
          enabled: onTap != null,
          builder: (context, marks) => Container(
            height: larger ? null : _itemHeight,
            constraints: larger
                ? const BoxConstraints(minHeight: _itemHeight)
                : null,
            padding: larger
                ? const EdgeInsets.symmetric(
                    horizontal: _padX,
                    vertical: _grownPad,
                  )
                : const EdgeInsets.symmetric(horizontal: _padX),
            color: on ? t.menuSelected : null,
            // The rule between items drawn over the item's top, so its row keeps
            // the item's whole 46 and stands on its middle.
            foregroundDecoration: first
                ? null
                : BoxDecoration(
                    border: Border(top: BorderSide(color: t.hairline)),
                  ),
            child: Row(
              spacing: _gap,
              children: [
                if (ticks)
                  SizedBox(
                    width: _check,
                    child: on
                        ? LedgerRoleGlyph(
                            RawGlyph.check,
                            LucideIcons.check,
                            size: so.iconSize ?? _checkGlyph,
                            color: t.accent,
                          )
                        : null,
                  ),
                Expanded(child: body(marks)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // `.menu`: 300 wide, 6 0; `.menu-head` 8 16 8; `.menu-item` 46 tall,
  // 0 16, 12 apart; `.menu-check` 18 wide, its glyph 16.
  static const double _width = 300;
  static const double _least = 180;
  static const double _padY = 6;
  static const double _padX = 16;
  static const double _headPad = 8;
  static const double _itemHeight = 46;
  static const double _gap = 12;
  // Grown with a large text, an item's words stand 4 clear of its rules (a
  // label of one line keeps the 46).
  static const double _grownPad = 4;
  static const double _check = 18;
  static const double _checkGlyph = 16;
}

/// A [LedgerMenu] that opens from a button.
///
/// Build the button in [anchor], and call its `toggle` when it is pressed.
///
/// ```dart
/// LedgerMenuAnchor<String>(semanticLabel: 'Sort by', value: 'Date', onChanged: (order) {}, items: const [LedgerMenuItem(value: 'Date', label: 'Date'), LedgerMenuItem(value: 'Amount', label: 'Amount')], anchor: (context, a) => LedgerButton(Text('Sort'), onPressed: a.toggle))
/// ```
class LedgerMenuAnchor<T> extends StatelessWidget {
  /// A menu of [items] that opens from [anchor].
  const LedgerMenuAnchor({
    required this.anchor,
    required this.items,
    required this.semanticLabel,
    this.value,
    this.onChanged,
    this.head,
    this.alignEnd = false,
    this.style,
    super.key,
  });

  /// Builds the button that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) anchor;

  /// The entries.
  final List<LedgerMenuItem<T>> items;

  /// The name of the menu for a screen reader.
  final String semanticLabel;

  /// The value of the chosen entry; null checks none.
  final T? value;

  /// Called with the value of the entry that is pressed, also of the chosen one, as the menu closes; null disables its entries.
  final ValueChanged<T>? onChanged;

  /// The heading; it is shown in capitals.
  final Widget? head;

  /// Whether it is aligned with the end of the button instead of the start.
  final bool alignEnd;

  /// Its style, over [LedgerComponentThemes.menu].
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerMenuItem<T>>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(ledgerSlotProperty('head', head, defaultValue: null))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'))
      ..add(ObjectFlagProperty<Object>.has('anchor', anchor));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    arrowKeyNavigation: true,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: LedgerSpacing.s6,
      matchAnchorWidth: false,
    ),
    motion: RawMotion.spring(
      dampingRatio: 1,
      stiffness: LedgerMotion.isReduced(context) ? 1e6 : 1400,
    ),
    anchorBuilder: anchor,
    overlayBuilder: (context, info) {
      final choose = onChanged;
      return FadeTransition(
        opacity: info.animation,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: info.maxSize.width,
            maxHeight: info.maxSize.height,
          ),
          child: SingleChildScrollView(
            child: LedgerMenu<T>(
              semanticLabel: semanticLabel,
              items: items,
              value: value,
              head: head,
              style: style,
              onChanged: choose == null
                  ? null
                  : (chosen) {
                      info.close();
                      choose(chosen);
                    },
            ),
          ),
        ),
      );
    },
  );
}

// --- The suggestion ----------------------------------------------------------

/// A suggested [amount] with a button that takes it.
///
/// ```dart
/// LedgerSuggestion(amount: 275, text: Text('Your September and October average, rounded to \$5.'), onTap: () {})
/// ```
class LedgerSuggestion extends StatelessWidget {
  /// A suggestion of [amount].
  const LedgerSuggestion({
    required this.amount,
    required this.text,
    required this.onTap,
    this.title,
    this.action,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The amount; it is shown in whole units.
  final num amount;

  /// Where the amount comes from.
  final Widget text;

  /// Called when pressed; null disables it.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// The title; null takes [LedgerLocalizations.suggested].
  final Widget? title;

  /// The label of the button; null takes [LedgerLocalizations.use].
  final Widget? action;

  /// The name for a screen reader; null reads such as "Use the suggested $275".
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.notice].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(ledgerSlotProperty('text', text))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ledgerSlotProperty('title', title, defaultValue: null))
      ..add(ledgerSlotProperty('action', action, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.notice], const {});
    final figureText = LedgerFormat.money(context, amount, showCents: false);
    final words = so.textStyleOver(t.bodySmall);
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    final figure = Text(
      figureText,
      maxLines: 1,
      softWrap: false,
      style: t.figureSmall
          .sized(_figure)
          .line(_figure)
          .tracked(0)
          .colored(t.accent),
    );
    final why = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ledgerText(
          title ?? Text(LedgerLocalizations.of(context).suggested),
          style: words.semibold.colored(t.textPrimary),
        ),
        ledgerText(text, style: words.colored(t.textSecondary)),
      ],
    );
    final goWords = t.link.tracked(_goTracking).colored(t.accent);
    // At a large text size the act grows with its word rather than cut it.
    final go = Container(
      height: larger ? null : _goHeight,
      constraints: larger ? const BoxConstraints(minHeight: _goHeight) : null,
      padding: const EdgeInsets.symmetric(horizontal: _goPad),
      decoration: BoxDecoration(
        border: Border.all(color: t.accent),
        borderRadius: ledgerStep(t, RawCorner.full),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: larger ? 1 : null,
        child: ledgerText(
          action ?? Text(LedgerLocalizations.of(context).use),
          upper: true,
          maxLines: 1,
          softWrap: false,
          style: larger ? goWords : goWords.line(_goHeight - 2),
        ),
      ),
    );
    return LedgerPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: onTap,
      semanticLabel:
          semanticLabel ??
          LedgerLocalizations.of(context).suggestionLabel(
            ledgerTextOf(action) ?? LedgerLocalizations.of(context).use,
            ledgerTextOf(title) ?? LedgerLocalizations.of(context).suggested,
            figureText,
          ),
      borderRadius: ledgerRadius(
        t,
        so,
        RawCorner.medium,
      ).resolve(Directionality.of(context)),
      child: Container(
        width: double.infinity,
        constraints: so.sized(const BoxConstraints()),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: _padY, horizontal: _padX),
        decoration: so.paper(
          BoxDecoration(
            // rgba(222, 231, 221, .55): the green's wash at .55.
            color: t.accentSubtle.withValues(alpha: _wash),
            border: Border.all(color: t.accentRule),
            borderRadius: ledgerStep(t, RawCorner.medium),
          ),
        ),
        // At a large text size the words stand under the figure and its act,
        // at the line's whole width, rather than squeezed between them.
        child: larger
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap / 2,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: _gap,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: figure,
                        ),
                      ),
                      go,
                    ],
                  ),
                  why,
                ],
              )
            : Row(
                spacing: _gap,
                children: [
                  figure,
                  Expanded(child: why),
                  go,
                ],
              ),
      ),
    );
  }

  // `.suggest`: 12 14, 14 apart, the wash at .55; `.suggest-fig` 400 32/1
  // serif; `.suggest-go` 32 tall, 0 14, 500 11/30 mono, .06em.
  static const double _padY = 12;
  static const double _padX = 14;
  static const double _gap = 14;
  static const double _wash = .55;
  static const double _figure = 32;
  static const double _goHeight = 32;
  static const double _goPad = 14;
  static const double _goTracking = .06;
}

// --- Categories: the tile, the option, the mini -------------------------------

/// One choice of a list, with an icon and a check mark.
///
/// Put several into a [LedgerRows].
///
/// ```dart
/// LedgerOption(icon: Icon(LucideIcons.utensils), label: Text('Dining out'), selected: true, onTap: () {})
/// ```
class LedgerOption extends StatelessWidget {
  /// A choice labelled [label].
  const LedgerOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its label.
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onTap;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Whether it is chosen.
  final bool selected;

  /// Its style, over [LedgerComponentThemes.row].
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(ledgerSlotProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.row],
      {if (selected) WidgetState.selected},
    );
    return LedgerPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: onTap,
      semanticLabel: ledgerTextOf(label),
      selected: selected,
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        decoration: so.paper(const BoxDecoration()),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: _pad),
        child: Row(
          spacing: _gap,
          children: [
            LedgerGlyph(
              icon,
              size: LedgerGlyphSize.pick,
              tone: selected ? LedgerGlyphTone.selected : LedgerGlyphTone.plain,
              style: so.iconSize == null
                  ? null
                  : LedgerStyle(iconSize: WidgetStatePropertyAll(so.iconSize)),
            ),
            Expanded(
              child: ledgerText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: so.textStyleOver(t.rowTitle),
              ),
            ),
            // The check fills green and its tick inks in, in Ledger's one
            // motion.
            LedgerSurface(
              style: LedgerSurfaceStyle(
                foregroundColor: selected
                    ? t.onAccent
                    : t.onAccent.withValues(alpha: 0),
                decoration: BoxDecoration(
                  color: selected ? t.accent : null,
                  shape: BoxShape.circle,
                ),
              ),
              builder: (context, s, _) => Container(
                width: _check,
                height: _check,
                decoration: s.decoration,
                // No tick at all once it has faded out: an unchosen option
                // carries none.
                child: s.foregroundColor.a == 0
                    ? null
                    : LedgerRoleGlyph(
                        RawGlyph.check,
                        LucideIcons.check,
                        size: _checkGlyph,
                        color: s.foregroundColor,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // `.opt`: 10 0, 14 apart; `.opt-check` 24 round, its glyph 14.
  static const double _pad = 10;
  static const double _gap = 14;
  static const double _check = 24;
  static const double _checkGlyph = 14;
}

// --- The icon picker ---------------------------------------------------------

/// An icon of a [LedgerIconPicker].
///
/// ```dart
/// LedgerIconChoice(LucideIcons.plane, 'plane')
/// ```
class LedgerIconChoice {
  /// An icon called [name].
  const LedgerIconChoice(this.icon, this.name);

  /// The icon.
  final IconData icon;

  /// Its name for a screen reader.
  final String name;
}

/// A choice of one icon.
///
/// ```dart
/// LedgerIconPicker(choices: const [LedgerIconChoice(LucideIcons.plane, 'plane'), LedgerIconChoice(LucideIcons.shield, 'shield')], value: LucideIcons.plane, onChanged: (glyph) {})
/// ```
class LedgerIconPicker extends StatelessWidget {
  /// A choice among [choices].
  const LedgerIconPicker({
    required this.choices,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The icons to choose from.
  final List<LedgerIconChoice> choices;

  /// The chosen icon; null for none.
  final IconData? value;

  /// Called with the icon that is pressed; null disables it.
  final ValueChanged<IconData>? onChanged;

  /// The name for a screen reader; null takes [LedgerLocalizations.icon].
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.toggleGroup].
  ///
  /// Doesn't use `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerIconChoice>('choices', choices))
      ..add(DiagnosticsProperty<IconData>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<IconData>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final onSelect = onChanged;
    final chosen = choices.indexWhere((c) => c.icon == value);
    Widget round(int i) {
      final c = choices[i];
      final on = i == chosen;
      final so = LedgerStyleOf(
        [style, t.components.toggleGroup],
        {
          if (on) WidgetState.selected,
          if (onSelect == null) WidgetState.disabled,
        },
      );
      return LedgerRadioPress<int>(
        value: i,
        enabled: onSelect != null,
        semanticLabel:
            '${semanticLabel ?? LedgerLocalizations.of(context).icon}: ${c.name.replaceAll('-', ' ')}',
        borderRadius: ledgerOwnRadius(
          t,
          so,
          RawCorner.full,
          BorderRadius.circular(_round / 2),
        ).resolve(Directionality.of(context)),
        child: Container(
          constraints: so.sized(
            BoxConstraints.tight(const Size.square(_round)),
          ),
          decoration: so.paper(
            RawBoxDecoration(
              color: on ? t.accentSubtle : t.background,
              shape: BoxShape.circle,
              border: Border.all(color: on ? t.accent : t.border),
              // `.icon-opt.is-on`: 0 0 0 3px paper-hi, 0 0 0 4px green (CSS
              // lays its first shadow on top; Flutter paints them in order).
              boxShadow: on
                  ? [
                      BoxShadow(color: t.accent, spreadRadius: _ringGap + 1),
                      BoxShadow(color: t.surface, spreadRadius: _ringGap),
                    ]
                  : null,
            ),
          ),
          child: Icon(
            c.icon,
            size: so.iconSize ?? _glyph,
            color: on ? t.accent : t.textSecondary,
          ),
        ),
      );
    }

    // From 600 the rounds stand 16 apart from the column's start; a phone's
    // spread across it.
    final packed =
        MediaQuery.widthOf(context) >= LedgerLayout.measuredFrom &&
        !LedgerNarrowScope.isIn(context);
    final so = LedgerStyleOf([style, t.components.toggleGroup], const {});
    final cell = so.sized(BoxConstraints.tight(const Size.square(_round)));
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(top: _padTop, bottom: _padBottom),
      // One choice, as RawSegmentedButton's: Flutter's radio group (its node a
      // radio group, named here) with ui_core's keyboard fix inside it, each
      // round a radio.
      child: RadioGroup<int>(
        groupValue: chosen < 0 ? null : chosen,
        onChanged: (next) {
          if (next != null && next != chosen) {
            onSelect?.call(choices[next].icon);
          }
        },
        child: Semantics(
          label: (semanticLabel ?? LedgerLocalizations.of(context).icon),
          child: RawRadioGroupTraversal<int>(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _rowGap,
              children: [
                for (var i = 0; i < choices.length; i += _columns)
                  Row(
                    mainAxisAlignment: packed
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.spaceBetween,
                    spacing: packed ? _packedGap : 0,
                    children: [
                      for (var j = i; j < i + _columns; j++)
                        j < choices.length
                            ? round(j)
                            // A short last line keeps the grid's columns.
                            : SizedBox(width: cell.maxWidth),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // `.icon-grid`: repeat(5, 48px) spread, row-gap 10, 8 0 6; `.icon-opt`
  // 48 round, its glyph 20. DERIVED: 16 apart from 600.
  static const double _packedGap = 16;
  static const int _columns = 5;
  static const double _round = 48;
  static const double _glyph = 20;
  static const double _rowGap = 10;
  static const double _padTop = 8;
  static const double _padBottom = 6;
  static const double _ringGap = 2;
}

// --- Move's ways ---------------------------------------------------------------

/// An entry of a [LedgerWays].
///
/// ```dart
/// LedgerWay(icon: Icon(LucideIcons.arrowRightLeft), title: 'Transfer', text: 'Between your accounts', onTap: () {})
/// ```
class LedgerWay {
  /// An entry called [title].
  const LedgerWay({
    required this.icon,
    required this.title,
    required this.text,
    this.onTap,
    this.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its title.
  final String title;

  /// A short text below the title.
  final String text;

  /// Called when pressed.
  final VoidCallback? onTap;

  /// The key of the widget that is pressed.
  final Key? key;
}

/// Large buttons for what somebody can do next, such as the ways to move money: two in a row on a phone, four from 1024
/// wide.
///
/// ```dart
/// LedgerWays(ways: const [LedgerWay(icon: Icon(LucideIcons.arrowRightLeft), title: 'Transfer', text: 'Between your accounts')])
/// ```
class LedgerWays extends StatelessWidget {
  /// A button for each of [ways].
  const LedgerWays({
    required this.ways,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The entries.
  final List<LedgerWay> ways;

  /// The name for a screen reader; null takes [LedgerLocalizations.waysToMoveMoney].
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.quickActions].
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerWay>('ways', ways))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.quickActions], const {});
    final wide = LedgerLayout.isWide(context);
    // Four to a line from 1024, two on a phone, none left alone on its
    // line (three stand one per line on a phone, on one line from 1024).
    // At a large text size, half as many: a way's title is never broken.
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final larger = scale > 1;
    final perLine = ledgerPerLine(
      ways.length,
      wide ? (larger ? 2 : 4) : (larger ? 1 : 2),
    );
    final lines = [
      for (var i = 0; i < ways.length; i += perLine)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = i; j < i + perLine; j++)
                Expanded(
                  child: j < ways.length
                      ? _way(
                          context,
                          t,
                          so,
                          ways[j],
                          j % perLine,
                          perLine,
                          wide,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ];
    final band = Container(
      decoration: BoxDecoration(
        border: Border(
          top: so.side ?? BorderSide(color: so.sideColor ?? t.headRule),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: lines,
      ),
    );
    // From 600 the band keeps to its ways' measure, each [cell] wide at
    // most, from the column's start: a wide column never draws them as
    // banners. A phone's share its width.
    final measured =
        MediaQuery.widthOf(context) >= LedgerLayout.measuredFrom &&
        !LedgerNarrowScope.isIn(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: (semanticLabel ?? LedgerLocalizations.of(context).waysToMoveMoney),
      child: measured
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: perLine * cell * (larger ? scale : 1),
                ),
                child: band,
              ),
            )
          : band,
    );
  }

  /// The greatest width of a button from 600 wide.
  static const double cell = 208;

  Widget _way(
    BuildContext context,
    LedgerThemeData t,
    RawStyleOf so,
    LedgerWay w,
    int at,
    int perLine,
    bool wide,
  ) {
    final first = at == 0;
    final last = at == perLine - 1;
    final ring = wide ? _deskRing : _ring;
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: so.foregroundColor ?? t.textPrimary,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: so.sideColor ?? t.textPrimary),
        ),
      ),
    );
    final glyph = Container(
      constraints: so.sized(BoxConstraints.tight(Size.square(ring))),
      decoration: face.decoration,
      child: IconTheme.merge(
        data: IconThemeData(
          size: so.iconSize ?? (wide ? _deskGlyph : _glyph),
          color: face.foregroundColor,
        ),
        child: w.icon,
      ),
    );
    final title = Text(
      w.title,
      style: so.textStyleOver(t.barTitle.line(_titleLine)),
    );
    final words = Text(w.text, style: t.bodySmall.colored(t.textTertiary));
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.border);
    final room = so.padding(Directionality.of(context));
    // Start and end, not left and right: in a right-to-left page the rule
    // between two ways still parts them rather than close the row.
    final EdgeInsetsDirectional pad;
    final Widget body;
    if (wide) {
      // `.big` from 1024: 20 18 18, the first's start 0 and the last's end.
      pad = EdgeInsetsDirectional.fromSTEB(
        first ? 0 : _deskSide,
        _deskTop,
        last ? 0 : _deskSide,
        _deskBottom,
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _deskGap,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: _deskRingBelow),
            child: glyph,
          ),
          title,
          words,
        ],
      );
    } else {
      // `.big:nth-child(odd)` keeps 14 at its end, `(even)` 16 at its start.
      pad = EdgeInsetsDirectional.fromSTEB(
        first ? 0 : _evenStart,
        _top,
        last ? 0 : _oddEnd,
        _bottom,
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _rowGap,
        children: [
          Row(
            spacing: _colGap,
            children: [
              glyph,
              Expanded(child: title),
            ],
          ),
          words,
        ],
      );
    }
    return LedgerPressable(
      key: w.key,
      onTap: w.onTap,
      role: LedgerPressRole.link,
      semanticLabel: '${w.title}, ${w.text}',
      child: Container(
        padding: room ?? pad,
        decoration: BoxDecoration(
          border: BorderDirectional(
            bottom: rule,
            end: last ? BorderSide.none : rule,
          ),
        ),
        child: body,
      ),
    );
  }

  // `.big`: 16 0 14, columns 36 and the rest 10 apart, rows 6; the odd's
  // end 14, the even's start 16; `.ring` 36, its glyph 17; `.big-t` 400
  // 24/26 serif. From 1024: 20 18 18, 3 apart, `.ring` 44 with 10 under,
  // its glyph 19.
  static const double _top = 16;
  static const double _bottom = 14;
  static const double _oddEnd = 14;
  static const double _evenStart = 16;
  static const double _colGap = 10;
  static const double _rowGap = 6;
  static const double _ring = 36;
  static const double _glyph = 17;
  static const double _titleLine = 26;
  static const double _deskTop = 20;
  static const double _deskSide = 18;
  static const double _deskBottom = 18;
  static const double _deskGap = 4;
  static const double _deskRing = 44;
  static const double _deskRingBelow = 10;
  static const double _deskGlyph = 19;
}

// --- Allocation and holdings ---------------------------------------------------

/// A share of a whole in a row: its pattern, its [name], its [amount] and its [share].
///
/// Put several into a [LedgerRows], below a [LedgerStackBar].
///
/// ```dart
/// LedgerAllocationRow(tone: LedgerStackTone.ink, name: Text('Stocks'), amount: 39432.60, share: Text('80.6%'))
/// ```
class LedgerAllocationRow extends StatelessWidget {
  /// A row for [name].
  const LedgerAllocationRow({
    required this.tone,
    required this.name,
    required this.amount,
    required this.share,
    this.style,
    super.key,
  });

  /// The pattern it has in the [LedgerStackBar].
  final LedgerStackTone tone;

  /// Its name.
  final Widget name;

  /// Its amount.
  final num amount;

  /// Its share, such as "80.6%".
  final Widget share;

  /// Its style, over [LedgerComponentThemes.row].
  ///
  /// Doesn't use `sideColor`, `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerStackTone>('tone', tone))
      ..add(ledgerSlotProperty('name', name))
      ..add(DiagnosticsProperty<num>('amount', amount))
      ..add(ledgerSlotProperty('share', share));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.row], const {});
    final pct = t.amount
        .sized(_pct)
        .tracked(0)
        .line(_line)
        .copyWith(fontWeight: FontWeight.w400)
        .colored(t.textTertiary);
    return MergeSemantics(
      child: Container(
        constraints: so.sized(const BoxConstraints()),
        decoration:
            so.backgroundColor == null &&
                so.side == null &&
                so.shadows == null &&
                !ledgerGivesCorners(so)
            ? null
            : RawBoxDecoration(
                color: so.backgroundColor,
                borderRadius: ledgerGivesCorners(so)
                    ? ledgerRadius(t, so, RawCorner.none)
                    : null,
                border: so.side == null ? null : Border(bottom: so.side!),
                boxShadow: so.lift(null),
              ),
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: _pad),
        child: Row(
          spacing: _gap,
          children: [
            ExcludeSemantics(
              child: CustomPaint(
                size: const Size.square(_swatch),
                painter: _AllocSwatch(tone, t),
              ),
            ),
            Expanded(
              // The sans, the mono and the share on one baseline stand
              // 20.96 tall: held to a whole pixel, as every row.
              child: LedgerWholeHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: _gap,
                  children: [
                    Expanded(
                      child: LedgerLeaderLine(
                        // `.alloc-row .leader { margin: 0 }`: the row's 10
                        // gap.
                        inset: _gap,
                        start: ledgerText(
                          name,
                          style: so.textStyleOver(t.rowTitle),
                        ),
                        end: LedgerAmount(amount),
                      ),
                    ),
                    // At a large text size the share grows past its 52
                    // rather than break inside its figure.
                    if (MediaQuery.textScalerOf(context).scale(1) > 1)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: _pctWidth),
                        child: ledgerText(
                          share,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.right,
                          style: pct,
                        ),
                      )
                    else
                      SizedBox(
                        width: _pctWidth,
                        child: ledgerText(
                          share,
                          textAlign: TextAlign.right,
                          style: pct,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // `.alloc-row`: 12 0, 10 apart; `.sw-alloc` 12 square; `.alloc-pct` 52
  // wide, 400 12/20 mono.
  static const double _pad = 12;
  static const double _gap = 10;
  static const double _swatch = 12;
  static const double _pct = 12;
  static const double _line = 20;
  static const double _pctWidth = 52;
}

/// Paints the pattern of a share.
class _AllocSwatch extends CustomPainter {
  _AllocSwatch(this.tone, this.t);

  final LedgerStackTone tone;
  final LedgerThemeData t;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final (deg, period, width, color) = switch (tone) {
      LedgerStackTone.ink => (120.0, 2.6, .7, t.textPrimary),
      LedgerStackTone.accent => (60.0, 3.0, .7, t.pace),
      LedgerStackTone.pale => (120.0, 4.4, .6, t.textFaint),
    };
    final a = deg * math.pi / 180;
    final u = Offset(math.sin(a), -math.cos(a));
    final half = (box.width * u.dx.abs() + box.height * u.dy.abs()) / 2;
    final start = box.center - u * half;
    final across = Offset(-u.dy, u.dx) * (box.width + box.height);
    final paint = ledgerStroke(color, width);
    canvas
      ..save()
      ..clipRect(box);
    for (var d = width / 2; d < 2 * half + width; d += period) {
      final c = start + u * d;
      canvas.drawLine(c - across, c + across, paint);
    }
    canvas
      ..restore()
      ..drawRect(box.deflate(.5), ledgerStroke(color, 1));
  }

  @override
  bool shouldRepaint(_AllocSwatch old) => old.tone != tone || old.t != t;
}

// --- A row of two acts -----------------------------------------------------------

/// Two buttons side by side, each half as wide as the row.
///
/// Give it [LedgerButton]s with `expand: true`.
///
/// ```dart
/// LedgerButtonRow(children: [LedgerButton.filled(Text('Back to Home'), icon: Icon(LucideIcons.house), expand: true, onPressed: () {}), LedgerButton(Text('View transfer'), icon: Icon(LucideIcons.receipt), expand: true, onPressed: () {})])
/// ```
class LedgerButtonRow extends StatelessWidget {
  /// A row of [children].
  const LedgerButtonRow({required this.children, super.key});

  /// The buttons.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LedgerLayout.atMeasure(
    context,
    // From 600 each act at most the measure: the row stands at the start
    // of its slot, never stretched across a wide column.
    most:
        children.length * LedgerLayout.fieldMeasure +
        (children.length - 1) * _gap,
    // Where an act's words would not fit its half, the two stand one
    // above the other, the first on top, rather than cut.
    LedgerButtonEnds(
      child: LedgerEvenActs(gap: _gap, lastOnTop: false, children: children),
    ),
  );

  // `.form-actions { gap: 12px }`, `.form-actions-row .btn { flex: 1;
  // padding: 0 16px }` (the 16 through LedgerButtonEnds).
  static const double _gap = 12;
}
