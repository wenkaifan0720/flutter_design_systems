import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'moulding.dart';
import 'relief.dart';
import 'selection.dart';
import 'stress.dart';
import 'surface.dart';

/// The hover cue of one piece of a one-piece part (a segment of a track, a
/// tab, a bar's destination, a field's segment): the piece's fine rim,
/// concentric with its holder's corners or round, laid over the part's
/// plastic and drawn only where it differs from it, so the part's loads
/// under the pointer and its print still show. The press loads the part,
/// never the cue.
class ItemCue extends StatefulWidget {
  /// The cue of the piece [child], shown while [hovered].
  const ItemCue({
    super.key,
    required this.hovered,
    required this.child,
    this.enabled = true,
    this.radius = 9,
    this.inset = 3,
    this.circle = false,
    this.over = false,
    this.ground,
  });

  /// The plastic's colour under the cue; the face behind it when null.
  final Color? ground;

  /// Whether a mouse rests on the piece, as its control reports it.
  final bool hovered;

  /// Whether the piece can be worked: a disabled piece shows no cue.
  final bool enabled;

  /// The piece's corner radius when no part holds it.
  final double radius;

  /// How far inside the piece's box its rim keeps.
  final double inset;

  /// Whether the piece is round: its corners are its own.
  final bool circle;

  /// Whether the cue lies over [child] rather than under it: over a chosen
  /// item's print, which would hide it.
  final bool over;

  /// The piece's face.
  final Widget child;

  @override
  State<ItemCue> createState() => _ItemCueState();
}

class _ItemCueState extends State<ItemCue> with SingleTickerProviderStateMixin {
  // Never loaded: the part under the cue takes the pointer.
  late final PolariscopeStress _stress = PolariscopeStress(vsync: this);

  @override
  void dispose() {
    _stress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final optics = opticsOf(context);
    final mould = Mould(
      ground:
          widget.ground ??
          Relief.maybeOf(context) ??
          PolariscopeTheme.of(context).colors.stage,
      radius: widget.circle
          ? 1e4
          : (widget.radius - widget.inset).clamp(0.0, double.infinity),
      residual: 0,
      nested: !widget.circle,
      clear: true,
      overlay: true,
    );
    final cue = Positioned.fill(
      child: IgnorePointer(
        child: Padding(
          padding: EdgeInsets.all(widget.inset),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.hovered && widget.enabled ? 1 : 0),
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            builder: (context, cue, _) => PolariscopeSurface(
              mould: mould,
              optics: optics,
              stress: _stress,
              cue: cue,
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: widget.over ? [widget.child, cue] : [cue, widget.child],
    );
  }
}

/// Builds its child with whether a mouse rests on it, for a part whose
/// control does not report it (a field's window).
class MouseOver extends StatefulWidget {
  /// Calls [builder] with whether a mouse rests on it.
  const MouseOver({super.key, required this.builder});

  /// Builds the part for the mouse resting on it or not.
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<MouseOver> createState() => _MouseOverState();
}

class _MouseOverState extends State<MouseOver> {
  bool _over = false;

  void _set(bool over) {
    if (mounted && over != _over) setState(() => _over = over);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    // Solid, as a part is: an opaque: false region reports its subtree as
    // missed, and a tap on a radio's label went to no radio.
    onEnter: (e) => _set(e.kind == PointerDeviceKind.mouse),
    onExit: (_) => _set(false),
    child: widget.builder(context, _over),
  );
}

/// An item inside a composite part (a menu's row, a calendar's day, a
/// swatch, a list's row, a bar's entry): a piece of the part's plastic of its
/// own, its corners concentric with its holder's ([nestedRadius]) or round.
///
/// At rest it is clear: only its holder shows. A mouse resting on it shows
/// its cue in the moulding, no interference colour; a press loads it at the
/// pointer ([kPolariscopePlatePress]), rings that close inside the item's
/// outline, and a drag carries the load. Keyboard
/// focus slides the tint plate over it. A [selected] item is printed in the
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
    this.hovered,
    this.words,
  });

  /// Whether words sit on the item's own plastic, so its focus tint keeps
  /// to the share their halo is relieved to; null decides by size, as
  /// [Mould.words].
  final bool? words;

  /// Whether a mouse rests on the item's whole cell, where the cell is
  /// wider than the item (a heading's cell round its small key); the item
  /// hears the mouse over its own box itself. Not the part's hovered state:
  /// a menu reports its highlighted row hovered, keys or no mouse.
  final bool? hovered;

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
    // A chosen round item is small and all print: the fingertip's field
    // spans it wherever the pointer rests, so its rings end at the print's
    // own edge, never in a circle drawn inside it.
    if (circle && selected) {
      return LayoutBuilder(
        builder: (context, box) => _build(
          context,
          off,
          r,
          math.max(0.0, box.biggest.shortestSide - 2 * inset) / 1.6 * 1.2,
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
        words: words,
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
                child: child,
              ),
            )
          : child,
    );
    if (!selected) return item;
    // A chosen item is all print over its plastic, which would hide its own
    // cue: the cue lies over the print, as a chosen segment's does.
    return MouseOver(
      builder: (context, over) => ItemCue(
        hovered: (hovered ?? false) || over,
        enabled: !off,
        radius: radius,
        inset: inset,
        circle: circle,
        over: true,
        ground: ground,
        child: item,
      ),
    );
  }
}
