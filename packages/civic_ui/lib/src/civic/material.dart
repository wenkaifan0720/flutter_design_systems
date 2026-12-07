/// Civic's material: the surface a button wears (a square fill on a solid edge
/// a press sinks onto), the well a field is (a square fill inside a text-coloured
/// edge), and the focus they share: the yellow plate over the text colour bar on a
/// surface, the doubled edge in a yellow ring on a well. Every Civic part is
/// drawn with them; they are public so an app's own part can wear the look.
///
/// The colours are the caller's; the edges' widths, the focus and the
/// springs that move them are the look's.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'parts/paint.dart';
import 'parts/spring.dart';
import 'theme.dart';

export 'parts/paint.dart' show CivicMetrics;

/// A button's surface round [child], for a part of your own: [fill] on a
/// solid edge [edgeHeight] tall in
/// [edgeColor], which a press sinks onto. [focused] floods it to the theme's
/// yellow plate over a [CivicMetrics.bar]-thick text colour bar; [pressed] sinks
/// it. Both move on Civic's press spring.
///
/// The surface's size is its child's, the edge included: leave [edgeHeight]
/// of space under the child for it.
///
/// ```dart
/// CivicSurface(
///   fill: context.civicTheme.action,
///   edgeColor: context.civicTheme.actionEdge,
///   edgeHeight: CivicMetrics.bar,
///   pressed: pressed,
///   focused: focused,
///   child: const Padding(
///     padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + CivicMetrics.bar),
///     child: Text('Continue'),
///   ),
/// )
/// ```
typedef CivicSurface = CivicFace;

/// The same as [CivicSurface], under its old name.
@Deprecated('Use CivicSurface. This was deprecated in civic_ui 4.1.0.')
class CivicFace extends StatelessWidget {
  /// A surface.
  const CivicFace({
    super.key,
    required this.fill,
    this.edgeColor,
    this.edgeHeight = 0,
    this.side,
    this.pressed = false,
    this.focused = false,
    this.child,
  });

  /// The surface's fill at rest.
  final Color fill;

  /// The solid edge under it; null is the text colour.
  final Color? edgeColor;

  /// The solid edge's height at rest; 0 for a surface with none.
  final double edgeHeight;

  /// An edge round the surface, inside its box: a secondary button's.
  final BorderSide? side;

  /// Whether it is pressed: the surface sinks onto its edge.
  final bool pressed;

  /// Whether it holds the keyboard's focus: the yellow plate and the bar.
  final bool focused;

  /// What stands on the surface.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: pressed ? 1 : 0,
      role: CivicMotionRole.press,
      builder: (context, press, _) => CivicSpringValue(
        value: focused ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) => CustomPaint(
          painter: CivicSurfacePainter(
            fill: fill,
            edgeColor: edgeColor ?? t.onFocus,
            edgeHeight: edgeHeight,
            press: press,
            focus: focus,
            focusColor: t.focus,
            barColor: t.focusBar,
            side: side,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('edgeColor', edgeColor, defaultValue: null))
      ..add(DoubleProperty('edgeHeight', edgeHeight, defaultValue: 0))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'));
  }
}

/// A field's box round [child], for a part of your own: [fill] inside a
/// [CivicMetrics.edge] edge in
/// [edgeColor], square, or round with [circle]. [focused] doubles the edge
/// in the text colour and rings it in the theme's yellow, on Civic's press spring.
///
/// Leave [CivicMetrics.edge] of space inside it for the edge, and the ring's
/// [CivicMetrics.focusRing] outside it where a clip could cut it.
///
/// ```dart
/// CivicWell(
///   focused: focused,
///   child: const Padding(
///     padding: EdgeInsets.all(CivicMetrics.edge + 12),
///     child: Text('42'),
///   ),
/// )
/// ```
class CivicWell extends StatelessWidget {
  /// A well.
  const CivicWell({
    super.key,
    this.fill,
    this.edgeColor,
    this.stateSide,
    this.focused = false,
    this.circle = false,
    this.edge,
    this.shape,
    this.child,
  });

  /// The well's fill; null is the page's.
  final Color? fill;

  /// The resolved error or disabled outline, retained while the focus ring animates.
  final BorderSide? stateSide;

  /// Its edge at rest; null is the text colour.
  final Color? edgeColor;

  /// Whether it holds the keyboard's focus: the doubled edge and the ring.
  final bool focused;

  /// Whether the well is round: a radio's.
  final bool circle;

  /// Its edge's width at rest; null is the field edge's.
  final double? edge;

  /// Its outline; null is Civic's square (or [circle]).
  final OutlinedBorder? shape;

  /// What stands in the well.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: focused ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      child: child,
      builder: (context, focus, child) => CustomPaint(
        painter: CivicWellPainter(
          fill: fill ?? t.background,
          edgeColor: edgeColor ?? civicFieldEdgeColor(t),
          edge: edge ?? civicFieldEdge(t),
          stateSide: stateSide,
          focus: focus,
          focusColor: t.focus,
          focusEdgeColor: t.border,
          circle: circle && shape == null,
          shape: shape,
          textDirection: Directionality.of(context),
        ),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(ColorProperty('edgeColor', edgeColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<BorderSide>(
          'stateSide',
          stateSide,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'))
      ..add(FlagProperty('circle', value: circle, ifTrue: 'round'))
      ..add(DoubleProperty('edge', edge, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}
