import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import 'cap_center.dart';
import 'corners.dart';
import 'face.dart';
import 'content.dart';

import 'end_glyph.dart';
import 'styled.dart';

/// The raised paper a suggestion list stands on, as the select's: the
/// surface in the rule, the small radius, the menu's shadow. Plumbing of
/// the combobox and the tag input.
Widget ledgerOptionPaper(BuildContext context, Widget list, {RawStyle? style}) {
  final t = context.ledgerTheme;
  final so = RawStyleOf([style, t.components.menu], const {});
  final paper = ledgerMenuPaper(t, so);
  return so.bounded(
    DecoratedBox(
      decoration: paper,
      child: ClipRRect(
        borderRadius: paper.borderRadius ?? BorderRadius.zero,
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(vertical: LedgerSpacing.s4),
          child: list,
        ),
      ),
    ),
  );
}

/// The menu's paper under [so] (over `components.menu`): the surface in the
/// rule, the medium corners, the menu's shadow, each as the style sets it.
BoxDecoration ledgerMenuPaper(LedgerThemeData t, RawStyleOf so) => so.paper(
  BoxDecoration(
    color: t.surface,
    borderRadius: ledgerRadius(t, so, RawCorner.medium),
    border: Border.all(color: t.border),
    boxShadow: t.menuShadow,
  ),
);

/// One suggestion on the paper, 48 tall: its text in the medium, a
/// hairline over it after the first. The one that is the value stands on
/// the menu's paper, its text semibold, the green tick at its end; the
/// pointer's or the keyboard's marks run under its text alone
/// ([LedgerOptionLabel]).
class LedgerOptionRow extends StatelessWidget {
  /// A suggestion worded [label] for [states].
  const LedgerOptionRow({
    required this.label,
    required this.states,
    this.note,
    super.key,
  });

  /// Its text.
  final Widget label;

  /// The note at its end, in the mono (a balance, a count).
  final Widget? note;

  /// Highlighted (focused), hovered, pressed, selected.
  final Set<WidgetState> states;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ledgerSlotProperty('note', note, defaultValue: null))
      ..add(IterableProperty<WidgetState>('states', states));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = t.rowTitle.copyWith(
      leadingDistribution: TextLeadingDistribution.even,
    );
    final chosen = states.contains(WidgetState.selected);
    return LedgerSurface(
      style: LedgerSurfaceStyle(
        foregroundColor: t.textPrimary,
        decoration: BoxDecoration(color: chosen ? t.menuSelected : null),
      ),
      builder: (context, s, _) => Container(
        constraints: BoxConstraints(
          minHeight: t.density.height(_row, least: 24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: _pad),
        decoration: s.decoration,
        child: Row(
          spacing: _gap,
          children: [
            Expanded(
              child: ledgerCapCenter(
                words,
                LedgerOptionLabel(
                  label,
                  states: states,
                  style: words.colored(t.textPrimary),
                  maxLines: 2,
                ),
              ),
            ),
            if (note case final n?)
              ledgerText(n, upper: true, style: t.meta.colored(t.textTertiary)),
            if (chosen)
              LedgerRoleGlyph(
                RawGlyph.check,
                LucideIcons.check,
                size: _glyph,
                color: t.accent,
              )
            else
              const SizedBox(width: _glyph),
          ],
        ),
      ),
    );
  }

  static const double _row = 48;
  static const double _pad = LedgerSpacing.s16;
  static const double _glyph = 18;
  static const double _gap = LedgerSpacing.s12;
}

/// An option's text in an open list (a select's, a menu's, a combobox's or
/// a tag field's), marked for its [states] on its own row: semibold when
/// it is the chosen one (its row on the menu's paper, the green tick at
/// its end); under a pointer or a finger they take the text colour underline, as a
/// frameless action's text does, drawn twice as heavy while the pointer is
/// held down; while the keyboard is on the option they stand on the
/// accountant's double rule, Ledger's focus. The marks run
/// under the text alone, inside their row, so neither reads as a rule
/// between options or as a second choice, and each comes and goes in
/// Ledger's one motion. Plumbing of the lists.
class LedgerOptionLabel extends StatelessWidget {
  /// [label] marked for [states].
  const LedgerOptionLabel(
    this.label, {
    required this.states,
    required this.style,
    this.maxLines = 1,
    super.key,
  });

  /// The text.
  final Widget label;

  /// Highlighted (focused, the keyboard's), hovered, pressed, selected.
  final Set<WidgetState> states;

  /// The text's style, in their text colour.
  final TextStyle style;

  /// The most lines the text takes before they end in an ellipsis; null
  /// lets them wrap whole.
  final int? maxLines;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(IntProperty('maxLines', maxLines));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final ink = style.color ?? t.textPrimary;
    final focused = states.contains(WidgetState.focused);
    final held = states.contains(WidgetState.pressed);
    final marked =
        focused ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    final words = states.contains(WidgetState.selected)
        ? style.semibold
        : style;
    return LedgerSurface(
      style: LedgerSurfaceStyle(
        foregroundColor: ink,
        rule: marked ? ink : null,
      ),
      builder: (context, s, _) => LedgerEase(
        value: held && !focused ? _heldRule : 1,
        builder: (context, weight, _) => ledgerText(
          label,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: words.copyWith(
            color: s.foregroundColor,
            decoration: s.rule == null ? null : TextDecoration.underline,
            decorationColor: s.rule,
            decorationStyle: focused
                ? TextDecorationStyle.double
                : TextDecorationStyle.solid,
            decorationThickness: weight,
          ),
        ),
      ),
    );
  }

  // The held pointer's underline, as a multiple of the font's own.
  static const double _heldRule = 2;
}

/// The same as [LedgerOptionLabel].
@Deprecated('Use LedgerOptionLabel. This was deprecated in ledger_ui 4.1.0.')
class LedgerOptionWords extends LedgerOptionLabel {
  /// The same as [LedgerOptionLabel.new].
  const LedgerOptionWords(
    super.label, {
    required super.states,
    required super.style,
    super.maxLines = 1,
    super.key,
  });
}

/// The paper's line when nothing matches: the text in the tertiary text colour.
class LedgerNoOption extends StatelessWidget {
  /// The line worded [label].
  const LedgerNoOption(this.label, {super.key});

  /// What it says.
  final Widget label;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ledgerSlotProperty('label', label));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LedgerSpacing.s16,
        vertical: LedgerSpacing.s12,
      ),
      child: ledgerText(label, style: t.bodySmall.colored(t.textTertiary)),
    );
  }
}
