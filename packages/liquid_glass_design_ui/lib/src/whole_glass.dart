import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row of buttons or tabs [apart] from each other, with [edge] of its glass round them. A press on the glass beside one is the nearest one's,
/// as on Apple's bars, whose buttons meet: on a Mac (macOS 27.3) one takes a click on all 36 points of the glass, up to where the next one
/// begins, and on an iPhone (iOS 27.2) a tab takes a tap from the top of the tab bar's glass to its foot.
class WholeGlass extends SingleChildRenderObjectWidget {
  /// Leaves [edge] round [child].
  const WholeGlass({
    super.key,
    required this.edge,
    this.apart = 0,
    required Widget super.child,
  });

  /// How much of the glass shows round the row.
  final double edge;

  /// How far the buttons stand from each other.
  final double apart;

  @override
  _RenderWholeGlass createRenderObject(BuildContext context) =>
      _RenderWholeGlass(edge, apart);

  @override
  void updateRenderObject(BuildContext context, _RenderWholeGlass render) =>
      render
        ..edge = edge
        ..apart = apart;
}

class _RenderWholeGlass extends RenderPadding {
  _RenderWholeGlass(double edge, this.apart)
    : super(padding: EdgeInsets.all(edge));

  set edge(double value) => padding = EdgeInsets.all(value);
  double apart;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTestChildren(result, position: position)) return true;
    final row = padding.resolve(null).deflateRect(Offset.zero & size);
    if (row.isEmpty) return false;
    // The button is told where the pointer is, not where it was looked for: it is let go of from the same edge as another press.
    final near = Offset(
      position.dx.clamp(row.left, row.right - .01),
      position.dy.clamp(row.top, row.bottom - .01),
    );
    for (final aside in [0.0, -apart / 2, apart / 2]) {
      if (super.hitTestChildren(result, position: near.translate(aside, 0))) {
        return true;
      }
    }
    return false;
  }
}
