import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../theme.dart';

/// How a control looks in a state, for a [LedgerSurface]: its background,
/// border, shadow and colours.
@immutable
class LedgerSurfaceStyle {
  /// A style with [foregroundColor] on [decoration].
  const LedgerSurfaceStyle({
    required this.foregroundColor,
    this.decoration = const BoxDecoration(),
    this.quiet,
    this.rule,
  });

  /// The background, the border and the shadow.
  final BoxDecoration decoration;

  /// The colour of the text and the icons.
  final Color foregroundColor;

  /// A lighter colour for what is beside the text, such as a number; null for none.
  final Color? quiet;

  /// The colour of a line below the text; null for none.
  final Color? rule;

  /// Between [a] and [b] at [t].
  static LedgerSurfaceStyle lerp(
    LedgerSurfaceStyle a,
    LedgerSurfaceStyle b,
    double t,
  ) => LedgerSurfaceStyle(
    decoration: _between(a.decoration, b.decoration, t),
    foregroundColor: Color.lerp(a.foregroundColor, b.foregroundColor, t)!,
    quiet: Color.lerp(a.quiet, b.quiet, t),
    rule: Color.lerp(a.rule, b.rule, t),
  );

  /// Between a circle and a box with corners.
  static BoxDecoration _between(BoxDecoration a, BoxDecoration b, double t) {
    final mixed = BoxDecoration.lerp(a, b, t)!;
    if (mixed.shape != BoxShape.circle || mixed.borderRadius == null) {
      return mixed;
    }
    return RawBoxDecoration(
      color: mixed.color,
      image: mixed.image,
      border: mixed.border,
      boxShadow: mixed.boxShadow,
      gradient: mixed.gradient,
      backgroundBlendMode: mixed.backgroundBlendMode,
      shape: mixed.shape,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LedgerSurfaceStyle &&
      other.decoration == decoration &&
      other.foregroundColor == foregroundColor &&
      other.quiet == quiet &&
      other.rule == rule;

  @override
  int get hashCode => Object.hash(decoration, foregroundColor, quiet, rule);
}

/// Fades a control from one [LedgerSurfaceStyle] to the next, for a control of
/// your own.
///
/// It draws nothing itself: [builder] gets the style of the moment, and uses
/// its decoration and its colours.
///
/// ```dart
/// LedgerSurface(
///   style: LedgerSurfaceStyle(
///     decoration: BoxDecoration(
///       color: chosen ? theme.textPrimary : theme.surface,
///     ),
///     foregroundColor: chosen ? theme.surface : theme.textPrimary,
///   ),
///   builder: (context, style, _) => DecoratedBox(
///     decoration: style.decoration,
///     child: Text('Q3', style: TextStyle(color: style.foregroundColor)),
///   ),
/// )
/// ```
class LedgerSurface extends StatelessWidget {
  /// A control that [builder] draws in [style].
  const LedgerSurface({
    required this.style,
    required this.builder,
    this.duration,
    this.child,
    super.key,
  });

  /// The style it goes to.
  final LedgerSurfaceStyle style;

  /// Draws the control in the style of the moment.
  final Widget Function(
    BuildContext context,
    LedgerSurfaceStyle style,
    Widget? child,
  )
  builder;

  /// How long a change takes; null takes [LedgerMotion.fast] of the theme.
  final Duration? duration;

  /// What doesn't change with the style.
  final Widget? child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LedgerSurfaceStyle>('style', style))
      ..add(DiagnosticsProperty<Duration>('duration', duration));
  }

  @override
  Widget build(BuildContext context) {
    final motion = LedgerMotion.of(context);
    return _AnimatedFace(
      style: style,
      builder: builder,
      duration: LedgerMotion.isReduced(context)
          ? Duration.zero
          : duration ?? motion.fastDuration,
      curve: motion.fastCurve,
      child: child,
    );
  }
}

class _AnimatedFace extends ImplicitlyAnimatedWidget {
  const _AnimatedFace({
    required this.style,
    required this.builder,
    required super.duration,
    required super.curve,
    this.child,
  });

  final LedgerSurfaceStyle style;
  final Widget Function(BuildContext, LedgerSurfaceStyle, Widget?) builder;
  final Widget? child;

  @override
  AnimatedWidgetBaseState<_AnimatedFace> createState() => _AnimatedFaceState();
}

class _AnimatedFaceState extends AnimatedWidgetBaseState<_AnimatedFace> {
  _FaceTween? _style;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _style = visitor(
      _style,
      widget.style,
      (value) => _FaceTween(begin: value as LedgerSurfaceStyle),
    ) as _FaceTween?;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _style!.evaluate(animation), widget.child);
}

class _FaceTween extends Tween<LedgerSurfaceStyle> {
  _FaceTween({super.begin});

  @override
  LedgerSurfaceStyle lerp(double t) => LedgerSurfaceStyle.lerp(begin!, end!, t);
}

/// Makes what it holds darker while it is pressed.
///
/// [LedgerPressable] does it already.
class LedgerImpression extends SingleChildRenderObjectWidget {
  /// Colours [child] by [depth] with [color].
  const LedgerImpression({
    required this.color,
    required this.depth,
    this.borderRadius,
    super.child,
    super.key,
  }) : assert(depth >= 0 && depth <= 1);

  /// The [depth] of a press.
  static const double pressed = .12;

  /// The colour it goes to.
  final Color color;

  /// How far it goes, from 0 to 1.
  final double depth;

  /// The corners of the background, which is coloured too; null leaves the background.
  final BorderRadius? borderRadius;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderImpression(color, depth, borderRadius);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderImpression)
      ..ink = color
      ..depth = depth
      ..wash = borderRadius;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(DoubleProperty('depth', depth))
      ..add(
        DiagnosticsProperty<BorderRadius>(
          'borderRadius',
          borderRadius,
          defaultValue: null,
        ),
      );
  }
}

class _RenderImpression extends RenderProxyBox {
  _RenderImpression(this._ink, this._depth, this._wash);

  Color _ink;
  set ink(Color value) {
    if (value == _ink) return;
    _ink = value;
    markNeedsPaint();
  }

  double _depth;
  set depth(double value) {
    if (value == _depth) return;
    final layered = _depth > 0;
    _depth = value;
    if (layered != (value > 0)) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  BorderRadius? _wash;
  set wash(BorderRadius? value) {
    if (value == _wash) return;
    _wash = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _depth > 0;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_depth <= 0) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    final ink = _ink.withValues(alpha: _ink.a * _depth.clamp(0.0, 1.0));
    // The paper's wash, under the marks: a face's own opaque ground covers
    // it, and the srcATop below deepens that ground instead.
    final wash = _wash;
    if (wash != null) {
      context.canvas.drawRRect(
        wash.toRRect(offset & size),
        Paint()..color = ink,
      );
    }
    // srcATop tints only the pixels the child paints, in their own
    // coverage: a mark's shape is kept.
    layer = context.pushColorFilter(
      offset,
      ColorFilter.mode(ink, BlendMode.srcATop),
      super.paint,
      oldLayer: layer as ColorFilterLayer?,
    );
  }
}

/// Animates a number to [value].
class LedgerEase extends StatelessWidget {
  /// Calls [builder] with the number of the moment.
  const LedgerEase({
    required this.value,
    required this.builder,
    this.duration,
    this.child,
    super.key,
  });

  /// Where it goes.
  final double value;

  /// Builds the widget for a number.
  final ValueWidgetBuilder<double> builder;

  /// How long a change takes; null takes [LedgerMotion.fast] of the theme.
  final Duration? duration;

  /// What doesn't change with the number.
  final Widget? child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueWidgetBuilder<double>>.has('builder', builder),
      )
      ..add(DiagnosticsProperty<Duration>('duration', duration));
  }

  @override
  Widget build(BuildContext context) {
    final motion = LedgerMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: LedgerMotion.isReduced(context)
          ? Duration.zero
          : duration ?? motion.fastDuration,
      curve: motion.fastCurve,
      builder: builder,
      child: child,
    );
  }
}
