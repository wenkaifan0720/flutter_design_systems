/// A well under a resting pointer: Clay's hover for what is typed in.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [well] with a pointer resting on it: the clay gives a little under the
/// hand. By day it deepens: its floor a touch nearer its shade, its shade
/// twice as strong. By night, where a well is as dark as clay gets, its
/// floor catches a little light, half of what a pressed part's does, and
/// its lip three times its light: its shade has no darker clay to reach
/// for, so the light carries the dent. A well the keys hold, or one in
/// error, keeps its glow or its tint alone.
ClaySurfaceDecoration clayPointedWell(
  ClayColors c,
  ClaySurfaceDecoration well,
) => well.focus > 0
    ? well
    : c.brightness == Brightness.dark
    ? well.copyWith(
        color: Color.lerp(well.color, c.risen, 0.16),
        lightOpacity: math.min(1, well.lightOpacity * 3),
      )
    : well.copyWith(
        color: Color.lerp(well.color, well.shade, 0.07),
        shadeOpacity: math.min(1, well.shadeOpacity * 2),
        lightOpacity: math.min(1, well.lightOpacity * 1.3),
      );

/// Rebuilds [builder] as a pointer comes to rest on it and leaves: for a
/// field of several wells that answer as one (a code's boxes).
class ClayPointer extends StatefulWidget {
  /// [builder], told whether a pointer rests on what it builds.
  const ClayPointer({super.key, required this.builder});

  /// Builds the part: pointed while a pointer rests on it.
  final Widget Function(BuildContext context, bool pointed) builder;

  @override
  State<ClayPointer> createState() => _ClayPointerState();
}

class _ClayPointerState extends State<ClayPointer> {
  bool _pointed = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    // The parts inside keep their own cursors and pointers.
    opaque: false,
    onEnter: (_) => setState(() => _pointed = true),
    onExit: (_) => setState(() => _pointed = false),
    child: widget.builder(context, _pointed),
  );
}

/// An [AnimatedClaySurface] for a well that is typed in: it deepens, as
/// [clayPointedWell] says, while a pointer rests on it.
class ClayPointedWell extends StatefulWidget {
  /// [child] in a well that moves to [decoration].
  const ClayPointedWell({
    super.key,
    required this.decoration,
    this.enabled = true,
    this.child,
  });

  /// The well to arrive at, with no pointer on it.
  final ClaySurfaceDecoration decoration;

  /// Whether it answers a pointer: a field that is off does not.
  final bool enabled;

  /// What stands in the well.
  final Widget? child;

  @override
  State<ClayPointedWell> createState() => _ClayPointedWellState();
}

class _ClayPointedWellState extends State<ClayPointedWell> {
  @override
  Widget build(BuildContext context) => ClayPointer(
    builder: (context, pointed) => AnimatedClaySurface(
      decoration: pointed && widget.enabled
          ? clayPointedWell(ClayTheme.of(context).colors, widget.decoration)
          : widget.decoration,
      child: widget.child,
    ),
  );
}
