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
import 'pointer_wash.dart';
import 'presence.dart';
import 'styled.dart';

/// The background, border and shadow of a list of suggestions around [list].
Widget ledgerOptionPaper(BuildContext context, Widget list, {RawStyle? style}) {
  final t = context.ledgerTheme;
  final so = RawStyleOf([style, t.components.menu], const {});
  final paper = ledgerMenuPaper(t, so);
  return so.bounded(
    ledgerOnPaper(
      paper,
      Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s4),
        child: list,
      ),
    ),
  );
}

/// [list] on [paper], clipped to its corners.
Widget ledgerOnPaper(BoxDecoration paper, Widget list) => DecoratedBox(
  decoration: RawBoxDecoration(
    color: paper.color,
    image: paper.image,
    borderRadius: paper.borderRadius,
    boxShadow: paper.boxShadow,
    gradient: paper.gradient,
    backgroundBlendMode: paper.backgroundBlendMode,
    shape: paper.shape,
  ),
  child: DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: paper.border,
      borderRadius: paper.borderRadius,
      shape: paper.shape,
    ),
    child: ClipRRect(
      borderRadius: paper.borderRadius ?? BorderRadius.zero,
      child: list,
    ),
  ),
);

/// As [ledgerOptionPaper], with the space to the field that opens it.
Widget ledgerFieldPaper(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s6),
  child: FadeTransition(
    opacity: RawCombobox.animationOf(context).drive(ledgerPresence),
    child: ledgerOptionPaper(context, list),
  ),
);

/// How that list opens and closes, as that of a [LedgerSelect].
const RawMotion ledgerListMotion = RawMotion.spring(
  dampingRatio: 1,
  stiffness: 1400,
);

/// The background, border and shadow of a menu in the style [so].
BoxDecoration ledgerMenuPaper(LedgerThemeData t, RawStyleOf so) => so.paper(
  RawBoxDecoration(
    color: t.surface,
    borderRadius: ledgerRadius(t, so, RawCorner.medium),
    border: Border.all(color: t.border),
    boxShadow: t.menuShadow,
  ),
);

/// A row in a list of suggestions.
class LedgerOptionRow extends StatelessWidget {
  /// A row called [label] in [states].
  const LedgerOptionRow({
    required this.label,
    required this.states,
    this.leading,
    this.note,
    this.trailing,
    super.key,
  });

  /// Its text.
  final Widget label;

  /// What is before the text.
  final Widget? leading;

  /// A small text after it, such as a number.
  final Widget? note;

  /// What is at the end of the row.
  final Widget? trailing;

  /// Its states, such as selected.
  final Set<WidgetState> states;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ledgerSlotProperty('leading', leading, defaultValue: null))
      ..add(ledgerSlotProperty('note', note, defaultValue: null))
      ..add(ledgerSlotProperty('trailing', trailing, defaultValue: null))
      ..add(IterableProperty<WidgetState>('states', states));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = t.rowTitle.copyWith(
      leadingDistribution: TextLeadingDistribution.even,
    );
    final chosen = states.contains(WidgetState.selected);
    final row = LedgerSurface(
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
            if (leading case final sign?)
              IconTheme.merge(
                data: IconThemeData(color: t.textPrimary, size: _glyph),
                child: sign,
              ),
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
            ?trailing,
          ],
        ),
      ),
    );
    return LedgerOptionWash(states: states, child: row);
  }

  static const double _row = 48;
  static const double _pad = LedgerSpacing.s16;
  static const double _glyph = 18;
  static const double _gap = LedgerSpacing.s12;
}

/// The background of a row in a list under a mouse, the keyboard's focus or a
/// press.
class LedgerOptionWash extends StatelessWidget {
  /// The background of [child] in [states].
  const LedgerOptionWash({
    required this.states,
    required this.child,
    super.key,
  });

  /// The states of the row.
  final Set<WidgetState> states;

  /// The row.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<WidgetState>('states', states));
  }

  @override
  Widget build(BuildContext context) => LedgerEase(
    value:
        (states.contains(WidgetState.pressed) ? LedgerImpression.pressed : 0) +
        (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)
            ? LedgerPointerWash.depth
            : 0),
    builder: (context, depth, row) => LedgerImpression(
      color: context.ledgerTheme.textPrimary,
      depth: depth,
      borderRadius: BorderRadius.zero,
      child: row,
    ),
    child: child,
  );
}

/// The text of a row in a list, bold when it is chosen and underlined when it
/// is highlighted.
class LedgerOptionLabel extends StatelessWidget {
  /// The text [label] in [states].
  const LedgerOptionLabel(
    this.label, {
    required this.states,
    required this.style,
    this.maxLines = 1,
    super.key,
  });

  /// The text.
  final Widget label;

  /// The states of the row.
  final Set<WidgetState> states;

  /// The text style.
  final TextStyle style;

  /// The most lines, the last one with "…"; null for no limit.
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

/// The text in a list that found nothing.
class LedgerNoOption extends StatelessWidget {
  /// A row that says [label].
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
