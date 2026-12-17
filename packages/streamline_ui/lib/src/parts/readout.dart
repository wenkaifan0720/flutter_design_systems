import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import 'common.dart';

/// How far above the baseline the middle of Jost's figures stands, in ems:
/// they rise 711 of its 1000 units.
const double _figureMiddle = 0.3555;

/// A value behind glass in a chrome bezel, its figures lit from behind: an
/// instrument's window, for a clock, a counter or a total.
///
/// It takes no input. Its [child], usually a [Text], is set in the display
/// style with figures of even width, in the lamp's near-white, or dim when
/// [lit] is false. Its child keeps its own semantics.
///
/// ```dart
/// StreamlineReadout(
///   child: Text('01:42:05'),
/// )
/// ```
///
/// {@category Display}
class StreamlineReadout extends StatelessWidget {
  /// A window showing [child].
  const StreamlineReadout({
    super.key,
    required this.child,
    this.lit = true,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 12),
  });

  /// The value shown, usually a [Text].
  final Widget child;

  /// Whether the lamp behind the dial is on: off, the figures are dim (as a
  /// stopped clock's).
  final bool lit;

  /// The room between the glass's edge and [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final style = m.theme.textTheme.display.copyWith(
      color: m.figures(lit: lit),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 25);
    return InkPaint(
      painter: _ReadoutPainter(m, streamlineSeated(context, StreamlineReadout)),
      child: _FiguresCentred(
        padding: padding.resolve(Directionality.of(context)),
        middle: size * _figureMiddle,
        child: DefaultTextStyle.merge(
          style: style,
          // A clock's figures change every second: only they repaint.
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('lit', value: lit, ifFalse: 'dim', defaultValue: true),
    );
  }
}

class _ReadoutPainter extends CustomPainter {
  _ReadoutPainter(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) =>
      m.instrument(c, rr(Offset.zero & s, 14), seated);

  @override
  bool shouldRepaint(_ReadoutPainter old) => old.m != m || old.seated != seated;
}

/// [child] padded by [padding], shifted so that its figures, [middle] above
/// its baseline at their middle, stand in the middle of the box.
class _FiguresCentred extends SingleChildRenderObjectWidget {
  const _FiguresCentred({
    required this.padding,
    required this.middle,
    super.child,
  });

  final EdgeInsets padding;
  final double middle;

  @override
  _RenderFiguresCentred createRenderObject(BuildContext context) =>
      _RenderFiguresCentred(padding, middle);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFiguresCentred renderObject,
  ) => renderObject
    ..padding = padding
    ..middle = middle;
}

class _RenderFiguresCentred extends RenderShiftedBox {
  _RenderFiguresCentred(this._padding, this._middle) : super(null);

  EdgeInsets get padding => _padding;
  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  double get middle => _middle;
  double _middle;
  set middle(double value) {
    if (value == _middle) return;
    _middle = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height) ?? 0) + padding.horizontal;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) + padding.horizontal;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width) ?? 0) + padding.vertical;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width) ?? 0) + padding.vertical;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final inner = child?.getDryLayout(constraints.deflate(padding).loosen());
    return constraints.constrain(
      (inner ?? Size.zero) + Offset(padding.horizontal, padding.vertical),
    );
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.constrain(Size(padding.horizontal, padding.vertical));
      return;
    }
    c.layout(constraints.deflate(padding).loosen(), parentUsesSize: true);
    size = constraints.constrain(
      c.size + Offset(padding.horizontal, padding.vertical),
    );
    final baseline = c.getDistanceToBaseline(
      TextBaseline.alphabetic,
      onlyReal: true,
    );
    final data = c.parentData! as BoxParentData;
    data.offset = Offset(
      padding.left,
      baseline == null
          ? (size.height - c.size.height) / 2
          : size.height / 2 - (baseline - middle),
    );
  }
}
