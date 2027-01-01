/// How a sheet's shadow leaves the window with it. Not exported.
library;

/// How much further than its own size a sheet has gone, in logical pixels, at
/// [presence] of its way (0 closed, 1 open).
///
/// A sheet that ends at the window's edge leaves its shadow in the window. It
/// stood there until the route had ended, and then vanished. So the sheet goes
/// further in the last part of its way, until the shadow is out, too.
double rawShadowWay(double presence) {
  const room = 56.0, part = 0.15;
  final t = (1 - presence / part).clamp(0.0, 1.0);
  return room * t * t;
}
