import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'dressed.dart' show cornerOf, roundEnd;
import 'moulding.dart';
import 'relief.dart';
import 'selection.dart';
import 'surface.dart';

/// An item inside a component, such as a row of a menu or a day of a calendar.
///
/// It is clear until the pointer is over it or presses it. When [selected], its
/// background has the colour of main buttons.
class MouldedItem extends StatelessWidget {
  /// An item with [child] in the given [states].
  const MouldedItem({
    super.key,
    required this.states,
    required this.child,
    this.selected = false,
    this.radius,
    this.inset = 3,
    this.circle = false,
    this.nested = true,
    this.ground,
    this.hovered = false,
    this.hoverLoads = true,
    this.marked = false,
  });

  /// Whether the pointer is over the space around the item, for an item that is
  /// smaller than its cell.
  final bool hovered;

  /// Whether the colours show under a mouse that is over it.
  final bool hoverLoads;

  /// Whether Enter chooses this item although the keyboard focus isn't on it.
  final bool marked;

  /// The states of the item, for the keyboard focus and for disabled.
  final Set<WidgetState> states;

  /// Whether the item is selected.
  final bool selected;

  /// The corner radius when the item isn't inside a component; one in
  /// proportion to the theme's when null.
  final double? radius;

  /// The space between the edge of the item and its background.
  final double inset;

  /// Whether the item is round, such as a day of a calendar.
  final bool circle;

  /// Whether its corners fit those of the component around it. Those of a
  /// [circle] never do.
  final bool nested;

  /// The colour of the plastic; that of what is behind it when null.
  final Color? ground;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final off = states.contains(WidgetState.disabled);
    final theme = PolariscopeTheme.of(context);
    final r = circle
        ? roundEnd(theme)
        : math.max(0.0, (radius ?? cornerOf(theme, 9)) - inset);
    // A chosen round item is small and all print: the pointer's field spans
    // it wherever the pointer rests, so its fringes end at the print's own
    // edge, never in a circle drawn inside it. One tree either way, so a
    // press that chooses the item eases back to the resting load.
    if (circle) {
      return LayoutBuilder(
        builder: (context, box) => _build(
          context,
          off,
          r,
          selected
              ? math.max(0.0, box.biggest.shortestSide - 2 * inset) / 1.6 * 1.2
              : null,
        ),
      );
    }
    return _build(context, off, r, null);
  }

  Widget _build(BuildContext context, bool off, double r, double? span) {
    // Clear until loaded: only the holder shows at rest, and the load
    // relaxes before the item goes clear again. The pointer is heard over
    // the whole item, its plastic kept inside it by the inset.
    final item = Moulding(
      core: span,
      mould: Mould(
        ground:
            ground ??
            Relief.maybeOf(context) ??
            PolariscopeTheme.of(context).colors.stage,
        radius: r,
        residual: 0,
        nested: nested && !circle,
        clear: true,
      ),
      focused: states.contains(WidgetState.focused) && !off,
      enabled: !off,
      hovered: hovered,
      hoverLoads: hoverLoads,
      marked: marked,
      // Its words keep a halo of its plastic (the tinted face while it has
      // the keyboard's focus), readable over the rings.
      inset: inset,
      inside: selected
          ? SelectionPrint(
              radius: r,
              inset: 0,
              // A row is wide: a wider band finds it at a glance.
              pull: circle ? kTintPull : 5,
              nested: nested && !circle,
            )
          : const SizedBox.expand(),
      // A chosen item's words keep a halo of the print's ink.
      child: selected
          ? NestedBox(
              inset: inset,
              radius: r,
              clip: true,
              child: Relief(
                ground: PolariscopeTheme.of(context).colors.key,
                printed: true,
                child: child,
              ),
            )
          : child,
    );
    return item;
  }
}
