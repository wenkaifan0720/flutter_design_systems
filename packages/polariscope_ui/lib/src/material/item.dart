import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'moulding.dart';
import 'relief.dart';
import 'selection.dart';
import 'surface.dart';

/// How long an item stays moulded after the pointer leaves it: its load
/// relaxes in this time rather than vanishing.
const Duration kItemRelax = Duration(milliseconds: 320);

/// An item inside a composite part (a menu's row, a calendar's day, a
/// swatch, a list's row, a bar's entry): a piece of the part's plastic of its
/// own, its corners concentric with its holder's ([nestedRadius]) or round.
///
/// At rest it is clear: only its holder shows. The pointer over it loads it
/// where the pointer is, a fingertip's rings that follow the pointer and
/// close inside the item's outline ([kPolariscopeHover]); a press loads it
/// harder ([kPolariscopePlatePress]) and a drag carries the load. Keyboard
/// focus slides the tint plate over it. A [selected] item is printed in the
/// key ink ([SelectionPrint]), the loads still showing through the ink.
/// None of its states is a flat tint or a plain disc.
class MouldedItem extends StatefulWidget {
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
  });

  /// The item's states as the part reports them (hovered, pressed, dragged,
  /// focused, disabled).
  final Set<WidgetState> states;

  /// Whether the item is the chosen one: printed in the key ink.
  final bool selected;

  /// The item box's corner radius when no part holds it: its plastic's, and
  /// its print's, are this less [inset], or nested in the part it sits in.
  final double radius;

  /// How far inside the item's box its plastic keeps.
  final double inset;

  /// Whether the item is round (a calendar's day, a swatch): its corners
  /// are its own, not its holder's.
  final bool circle;

  /// The plastic's colour; the face round it when null.
  final Color? ground;

  /// The item's face, over its plastic.
  final Widget child;

  @override
  State<MouldedItem> createState() => _MouldedItemState();
}

class _MouldedItemState extends State<MouldedItem> {
  bool _shown = false;
  Timer? _relax;

  bool get _off => widget.states.contains(WidgetState.disabled);

  bool get _live =>
      !_off &&
      (widget.states.contains(WidgetState.hovered) ||
          widget.states.contains(WidgetState.pressed) ||
          widget.states.contains(WidgetState.dragged) ||
          widget.states.contains(WidgetState.focused));

  @override
  void initState() {
    super.initState();
    _shown = _live;
  }

  @override
  void didUpdateWidget(MouldedItem old) {
    super.didUpdateWidget(old);
    if (_live) {
      _relax?.cancel();
      _relax = null;
      _shown = true;
    } else if (_shown && _relax == null) {
      // Gone idle: the load relaxes before the plastic goes clear.
      _relax = Timer(kItemRelax, () {
        _relax = null;
        if (mounted && !_live) setState(() => _shown = false);
      });
    }
  }

  @override
  void dispose() {
    _relax?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.circle
        ? 1e4
        : (widget.radius - widget.inset).clamp(0.0, double.infinity);
    final face = widget.selected
        ? NestedBox(
            inset: widget.inset,
            radius: r,
            clip: true,
            child: widget.child,
          )
        : widget.child;
    final shown = _shown || widget.selected;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.all(widget.inset),
            child: Moulding(
              mould: Mould(
                ground:
                    widget.ground ??
                    Relief.maybeOf(context) ??
                    PolariscopeTheme.of(context).colors.plate,
                radius: r,
                residual: 0,
                nested: !widget.circle,
                opacity: shown ? 1 : 0,
              ),
              focused: widget.states.contains(WidgetState.focused) && !_off,
              enabled: !_off,
              relieve: false,
              child: widget.selected
                  ? SelectionPrint(radius: r, inset: 0, nested: !widget.circle)
                  : null,
            ),
          ),
        ),
        face,
      ],
    );
  }
}
