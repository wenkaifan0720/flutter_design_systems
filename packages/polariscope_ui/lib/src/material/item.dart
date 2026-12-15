import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'moulding.dart';
import 'relief.dart';
import 'selection.dart';
import 'surface.dart';

/// An item inside a composite part (a menu's row, a calendar's day, a
/// swatch, a list's row, a bar's entry): a piece of the part's plastic of its
/// own, its corners concentric with its holder's ([nestedRadius]) or round.
///
/// At rest it is clear: only its holder shows. A mouse resting on it loads
/// it lightly ([kPolariscopeHover]) at the pointer, and a press raises the
/// same load to a press's ([kPolariscopePress]), its fringes closing inside
/// the item's outline; the load follows the pointer. Keyboard focus slides the tint plate over it. A [selected] item is printed in the
/// key ink ([SelectionPrint]), the loads still showing through the ink.
/// None of its states is a flat tint or a plain disc.
class MouldedItem extends StatelessWidget {
  /// The item [child] with its [states] from the part.
  const MouldedItem({
    super.key,
    required this.states,
    required this.child,
    this.selected = false,
    this.radius = 9,
    this.inset = 3,
    this.circle = false,
    this.ground,
    this.hovered = false,
  });

  /// Whether a mouse rests on the item's whole cell, where the cell is
  /// wider than the item (a heading's cell round its small key): the item
  /// takes the resting load at its centre. Over its own box it hears the
  /// mouse itself.
  final bool hovered;

  /// The item's states as the part reports them: focused (from the keys)
  /// and disabled. The pointer the item hears itself, so a touch a scroll
  /// view never reports as a press still loads it.
  final Set<WidgetState> states;

  /// Whether the item is the chosen one: printed in the key ink.
  final bool selected;

  /// The item box's corner radius when no part holds it: its plastic's, and
  /// its print's, are this less [inset], or nested in the part it sits in.
  final double radius;

  /// How far inside the item's box its plastic keeps.
  final double inset;

  /// Whether the item is round (a calendar's day): its corners are its own,
  /// not its holder's.
  final bool circle;

  /// The plastic's colour; the face behind it when null (the part's, or
  /// the stage).
  final Color? ground;

  /// The item's face, over its plastic.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final off = states.contains(WidgetState.disabled);
    final r = circle ? 1e4 : (radius - inset).clamp(0.0, double.infinity);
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
        nested: !circle,
        clear: true,
      ),
      focused: states.contains(WidgetState.focused) && !off,
      enabled: !off,
      hovered: hovered,
      // Its words keep a halo of its plastic (the tinted face while it has
      // the keyboard's focus), readable over the rings.
      inset: inset,
      inside: selected
          ? SelectionPrint(radius: r, inset: 0, nested: !circle)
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
