/// A list the reader puts in order by a grip at each line's end, on ui_core's
/// reorderable list.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme.dart';
import '../pressable/pressable.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// A list the reader puts in order (the accounts on Home, a budget's
/// categories): each line ruled under, [itemBuilder]'s content beside a
/// grip at its end. A press on the grip, or a long press anywhere on the
/// line, lifts it on paper with the menu's shadow, the others making space
/// in Ledger's one motion as it is dragged. A screen reader offers Move up
/// and Move down on each line and hears where it landed. The list is only
/// as tall as its lines: put it in the page's scroll.
///
/// ```dart
/// LedgerReorderableList<String>(items: names, labelOf: (n) => n, onReorder: (from, to) => setState(() => names.insert(to, names.removeAt(from))), itemBuilder: (context, n) => Text(n))
/// ```
class LedgerReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order, each drawn by [itemBuilder].
  const LedgerReorderableList({
    required this.items,
    required this.onReorder,
    required this.labelOf,
    required this.itemBuilder,
    this.keyOf,
    this.style,
    super.key,
  });

  /// The items, in order.
  final List<T> items;

  /// Moves the item at `from` to `to` (both counted before the move).
  final void Function(int from, int to) onReorder;

  /// What a screen reader calls an item.
  final String Function(T item) labelOf;

  /// A line's content, beside its grip.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Tells items apart across moves; null: the item itself.
  final Object Function(T item)? keyOf;

  /// Its look, over `components.row`: each row's paper, rule, corners, space,
  /// height, handle glyph and touch target, and the lifted row's shadows.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('onReorder', onReorder));
    properties.add(ObjectFlagProperty<Object?>.has('labelOf', labelOf));
    properties.add(ObjectFlagProperty<Object?>.has('itemBuilder', itemBuilder));
    properties.add(ObjectFlagProperty<Object?>.has('keyOf', keyOf));
    properties.add(IterableProperty<T>('items', items));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.row], const {});
    final rule = so.side ?? BorderSide(color: so.sideColor ?? t.hairline);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      shrinkWrap: true,
      itemBuilder: (context, item, reorder) => so.bounded(
        DecoratedBox(
          decoration: BoxDecoration(
            color: so.backgroundColor ?? t.background,
            borderRadius: ledgerGivesCorners(so)
                ? ledgerRadius(t, so, RawCorner.none)
                : null,
            border: Border(bottom: rule),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(vertical: LedgerSpacing.s12),
                  child: itemBuilder(context, item),
                ),
              ),
              reorder.buildHandle(
                (context, states, _) => RawTapTargetPadding(
                  minSize: so.tapTargetSize,
                  alignment: AlignmentDirectional.centerEnd,
                  // The keyboard's focus: the double rule under the grip.
                  child: LedgerFocusRing(
                    borderRadius: BorderRadius.zero,
                    color: t.textPrimary,
                    shown: states.contains(WidgetState.focused),
                    child: LedgerRoleGlyph(
                      RawGlyph.dragHandle,
                      LucideIcons.gripVertical,
                      size: so.iconSize ?? LedgerIconSize.i18,
                      color: so.foregroundColor ?? t.textTertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      proxyDecorator: (child, index, animation) => DecoratedBox(
        decoration: BoxDecoration(
          color: so.backgroundColor ?? t.surface,
          borderRadius: ledgerGivesCorners(so)
              ? ledgerRadius(t, so, RawCorner.none)
              : null,
          boxShadow: so.lift(t.menuShadow),
        ),
        child: child,
      ),
    );
  }
}
