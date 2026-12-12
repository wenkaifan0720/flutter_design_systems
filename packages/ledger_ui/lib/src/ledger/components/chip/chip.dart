import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/end_glyph.dart';
import '../../parts/content.dart';

/// A choice token: a pill ringed in the rule on the raised paper, 32 tall
/// (4 off each density step, as the controls beside it step),
/// its [label] in the mono medium; the chosen one is set in the text colour with
/// the paper's text. An [icon] stands before the text and a [count] (how
/// many things it matches) after them, in the mono. A null [onTap] shows it
/// without letting it change. Says its label, its count and whether it is
/// chosen. Set several in a [LedgerChipRow].
///
/// ```dart
/// LedgerChip(Text('Groceries'), count: 12, selected: filter == 'Groceries', onTap: () => pick('Groceries'))
/// ```
class LedgerChip extends StatelessWidget {
  /// A chip worded [label].
  const LedgerChip(
    this.label, {
    this.selected = false,
    this.onTap,
    this.icon,
    this.count,
    this.style,
    super.key,
  }) : assert(count == null || count >= 0);

  /// The chip's text.
  final Widget label;

  /// Whether it is the chosen one.
  final bool selected;

  /// What a press does; null shows it without letting it change.
  final VoidCallback? onTap;

  /// A glyph before the text, drawn at 14.
  final Widget? icon;

  /// How many things it matches, after the text.
  final int? count;

  /// This chip's look, over `components.chip`. `selected` is among its states.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // Shown without letting it change, it is in pencil: the third ink.
    final ink = selected
        ? t.surface
        : onTap == null
        ? t.textTertiary
        : t.textSecondary;
    // The chosen fill and its ink come and go in Ledger's one motion.
    final face = Builder(
      builder: (context) {
        final so = LedgerStyleOf(
          [style, t.components.chip],
          {
            ...LedgerPressStates.of(context),
            if (selected) WidgetState.selected,
            if (onTap == null) WidgetState.disabled,
          },
        );
        final least = so.minimumSize;
        return LedgerSurface(
          style: so.dress(
            LedgerSurfaceStyle(
              foregroundColor: ink,
              quiet: selected
                  ? t.surface.withValues(alpha: _countOnInk)
                  : t.textTertiary,
              decoration: BoxDecoration(
                color: selected ? t.textPrimary : t.surface,
                borderRadius: ledgerRadius(t, so, RawCorner.full),
                border: Border.all(color: selected ? t.textPrimary : t.border),
              ),
            ),
          ),
          builder: (context, s, _) {
            final words = so.textStyleIn(
              t.meta.medium.sized(11).line(_labelLine).tracked(.02),
              s.foregroundColor,
            );
            final tall = RawControlBox.grownHeight(
              context,
              math.max(heightOf(t), least?.height ?? 0),
              words,
            );
            return Container(
              constraints: so.sized(
                BoxConstraints(
                  minWidth: least?.width ?? 0,
                  minHeight: tall,
                  maxHeight: tall,
                ),
              ),
              padding:
                  so.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(
                    start: icon == null ? _pad : _padGlyph,
                    end: count == null ? _pad : _padGlyph,
                  ),
              decoration: s.decoration,
              // Its own width under a loose one: a Container's alignment would
              // stretch it.
              child: Center(
                widthFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [
                    if (icon != null)
                      ledgerIcon(
                        context,
                        icon!,
                        size: so.iconSize ?? LedgerIconSize.i14,
                        color: s.foregroundColor,
                      ),
                    Flexible(
                      child: ledgerCapCenter(
                        words,
                        ledgerText(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: words,
                        ),
                      ),
                    ),
                    if (count != null)
                      ledgerCapCenter(
                        t.meta,
                        Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(count!),
                          softWrap: false,
                          style: t.meta
                              .sized(11)
                              .line(_labelLine)
                              .colored(s.quiet ?? t.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    final rest = LedgerStyleOf([style, t.components.chip], const {});
    return RawTapTargetPadding(
      minSize: rest.tapTargetSize,
      child: LedgerPressable(
        onTap: onTap,
        semanticLabel: ledgerTextOf(label),
        value: count == null
            ? null
            : RawWidgetsLocalizations.of(context).formatDecimal(count!),
        selected: selected,
        borderRadius: ledgerRadius(t, rest, RawCorner.full),
        child: face,
      ),
    );
  }

  // DERIVED from the filter pill (`.filter`: 32 tall, 0 13, 500 11/30).
  /// How tall a chip's surface stands at [t]'s density: 32 at standard, 4 off
  /// each step, never under 24.
  static double heightOf(LedgerThemeData t) =>
      t.density.height(_height, least: _floor);

  static const double _height = 32;
  static const double _floor = 24;
  // The words on a line of their own, inside the pill: RawCapCenter sets
  // their capitals on its middle, and the ring stays out of their box.
  static const double _labelLine = 16;
  static const double _pad = 12;
  static const double _padGlyph = 10;
  static const double _gap = 6;
  static const double _countOnInk = .72;
}

/// Chips set in a row that wraps rather than overflows, 6 apart each way,
/// naming the set to a screen reader by [semanticLabel]. Each chip keeps its own
/// press and lays out at the minimum tap target; the row only lays them out and holds
/// them together.
///
/// ```dart
/// LedgerChipRow(semanticLabel: 'Categories', children: [for (final c in categories) LedgerChip(Text(c.name), count: c.count, selected: picked.contains(c), onTap: () => toggle(c))])
/// ```
class LedgerChipRow extends StatelessWidget {
  /// A wrapping row of [children], named [semanticLabel].
  const LedgerChipRow({required this.children, this.semanticLabel, super.key});

  /// The chips, usually [LedgerChip]s.
  final List<Widget> children;

  /// What the set chooses, spoken before its chips.
  final String? semanticLabel;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticLabel,
    // The chips' faces stand the gap apart, their targets reaching into the
    // room between (ui_core's RawChipGroup).
    child: RawChipGroup(
      spacing: _gap,
      runSpacing: _gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    ),
  );

  // DERIVED from `.filters`, 6 apart.
  static const double _gap = 6;
}
