import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'face.dart';

/// What a surface shows under a mouse pointer: it goes two thirds of a
/// press's impression ([LedgerImpression.pressed]) toward the text colour,
/// about Material's 8% hover layer ([depth]). [LedgerPressable] and
/// [LedgerStateSurface] lay that on a surface as a lighter impression, its
/// marks and its paper together; a part that answers in a ground of its own
/// takes [depth] in that ground. This widget washes the bare paper of a
/// surface's box (its corners [borderRadius]) alone, under its marks, for a
/// surface that fades under a press instead of taking the impression. The
/// wash eases in and out in Ledger's one motion.
class LedgerPointerWash extends StatelessWidget {
  /// The pointer's wash under [child] in [states].
  const LedgerPointerWash({
    required this.states,
    required this.borderRadius,
    required this.child,
    super.key,
  });

  /// How deep the paper goes toward the text colour under a pointer.
  static const double depth = LedgerImpression.pressed * 2 / 3;

  /// Whether [states] are a pointer's: over the surface, which is live and
  /// not held.
  static bool shows(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.pressed) &&
      !states.contains(WidgetState.disabled);

  /// The surface's states.
  final Set<WidgetState> states;

  /// The corners of the surface's paper.
  final BorderRadiusGeometry borderRadius;

  /// The surface.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>('borderRadius', borderRadius),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ink = context.ledgerTheme.textPrimary;
    final corners = borderRadius.resolve(Directionality.of(context));
    return LedgerEase(
      value: shows(states) ? depth : 0,
      builder: (context, depth, child) => CustomPaint(
        painter: depth > 0
            ? _Wash(ink.withValues(alpha: ink.a * depth), corners)
            : null,
        child: child,
      ),
      child: child,
    );
  }
}

/// The pressable under it answers the pointer in a ground of its own (a
/// button's fill lifts toward its words, a ringed one's paper is washed), so
/// its dress lays no impression for the pointer over that, and a press goes
/// no deeper for the pointer being there.
class LedgerOwnPointerAnswer extends InheritedWidget {
  /// [child], which answers the pointer itself.
  const LedgerOwnPointerAnswer({required super.child, super.key});

  /// Whether the pressable at [context] answers the pointer itself.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerOwnPointerAnswer>() !=
      null;

  @override
  bool updateShouldNotify(LedgerOwnPointerAnswer oldWidget) => false;
}

class _Wash extends CustomPainter {
  const _Wash(this.color, this.corners);

  final Color color;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    corners.toRRect(Offset.zero & size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Wash old) => old.color != color || old.corners != corners;
}
