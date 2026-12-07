import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// What a surface is in one set of states, whole: its [decoration] (the fill, the
/// border and the drop as one decoration), the [foregroundColor] of its text and glyphs,
/// the [quiet] text colour beside them (a count's) and the [rule] under its text
/// (an underline's colour; null for none).
/// Plumbing of the controls; pages never make one.
// ignore: deprecated_member_use_from_same_package
typedef LedgerSurfaceStyle = LedgerFaceStyle;

/// The same as [LedgerSurfaceStyle].
@Deprecated('Use LedgerSurfaceStyle. This was deprecated in ledger_ui 4.1.0.')
@immutable
class LedgerFaceStyle {
  /// A surface of [foregroundColor] on [decoration].
  const LedgerFaceStyle({
    Color? foregroundColor,
    @Deprecated('Use foregroundColor. This was deprecated in ledger_ui 4.1.0.')
    Color? ink,
    BoxDecoration decoration = const BoxDecoration(),
    @Deprecated('Use decoration. This was deprecated in ledger_ui 4.1.0.')
    BoxDecoration? ground,
    this.quiet,
    this.rule,
  }) : decoration = ground ?? decoration,
       assert(
         foregroundColor != null || ink != null,
         'foregroundColor is required',
       ),
       foregroundColor = (foregroundColor ?? ink) as Color;

  /// The fill, the border and the drop.
  final BoxDecoration decoration;

  /// The fill, the border and the shadow.
  @Deprecated('Use decoration. This was deprecated in ledger_ui 4.1.0.')
  BoxDecoration get ground => decoration;

  /// The text's and the glyphs' colour.
  final Color foregroundColor;

  /// The colour of the text and icons.
  @Deprecated('Use foregroundColor. This was deprecated in ledger_ui 4.1.0.')
  Color get ink => foregroundColor;

  /// The more muted text colour beside the text (a count's); null for none.
  final Color? quiet;

  /// The text colour of the rule under the text; null draws none.
  final Color? rule;

  /// The style [t] of the way from [a] to [b]: every part of it at once.
  static LedgerFaceStyle lerp(LedgerFaceStyle a, LedgerFaceStyle b, double t) =>
      LedgerFaceStyle(
        ground: BoxDecoration.lerp(a.ground, b.ground, t)!,
        ink: Color.lerp(a.ink, b.ink, t)!,
        quiet: Color.lerp(a.quiet, b.quiet, t),
        rule: Color.lerp(a.rule, b.rule, t),
      );

  @override
  bool operator ==(Object other) =>
      other is LedgerFaceStyle &&
      other.ground == ground &&
      other.ink == ink &&
      other.quiet == quiet &&
      other.rule == rule;

  @override
  int get hashCode => Object.hash(ground, ink, quiet, rule);
}

/// Ledger's one motion for a change of state. A surface resolves its
/// [LedgerSurfaceStyle] for its states and hands it here; when the states
/// change, the surface goes from the style it shows to the new one whole (the
/// fill, the border, the drop and the text colour together), as text colour fades in on paper,
/// in [duration] (null: the theme's [LedgerMotion.fast]) on its curve. A change that comes mid-way turns
/// from where the surface is, never jumping back; with the platform's reduced
/// motion on, it switches at once. [builder] draws the
/// surface in the style of the moment. Plumbing of the controls; pages never
/// place one.
class LedgerSurface extends StatelessWidget {
  /// A surface in [style], drawn by [builder].
  const LedgerSurface({
    required this.style,
    required this.builder,
    this.duration,
    this.child,
    super.key,
  });

  /// The style the surface is going to.
  final LedgerSurfaceStyle style;

  /// Draws the surface in the style of the moment, round [child].
  final Widget Function(
    BuildContext context,
    LedgerSurfaceStyle style,
    Widget? child,
  )
  builder;

  /// How long a change takes; null: the theme's [LedgerMotion.fast].
  final Duration? duration;

  /// What stands inside the surface and never changes with its style.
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

/// The same as [LedgerSurface].
@Deprecated('Use LedgerSurface. This was deprecated in ledger_ui 4.1.0.')
class LedgerFace extends LedgerSurface {
  /// The same as [LedgerSurface.new].
  const LedgerFace({
    required super.style,
    required super.builder,
    super.duration,
    super.child,
    super.key,
  });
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

/// The impression a held surface takes, as a stamp pressed harder leaves more
/// text colour: every mark [child] paints (its fill, its rule, its text and
/// glyphs) goes [depth] of the way toward [color], where it stands. With a
/// [borderRadius], the bare paper of the surface (its box, its corners [borderRadius] round)
/// takes the same text colour under the marks, so a surface drawn in the text colour itself,
/// whose marks can go no deeper, still shows its press; without one the
/// paper round the marks keeps its colour. Nothing moves, so a pressed
/// control stays registered to the page. At a [depth] of 0 [child] paints
/// as it is, with no layer of its own.
///
/// [LedgerPressable] lays [pressed] over a held surface, eased in and out in
/// Ledger's one motion ([LedgerEase]). Plumbing of the controls; pages
/// never place one.
class LedgerImpression extends SingleChildRenderObjectWidget {
  /// [child]'s marks taken [depth] of the way toward [foregroundColor].
  const LedgerImpression({
    Color? color,
    @Deprecated('Use color. This was deprecated in ledger_ui 4.1.0.')
    Color? ink,
    required this.depth,
    BorderRadius? borderRadius,
    @Deprecated('Use borderRadius. This was deprecated in ledger_ui 4.1.0.')
    BorderRadius? wash,
    super.child,
    super.key,
  }) : borderRadius = borderRadius ?? wash,
       assert(color != null || ink != null, 'color is required'),
       color = (color ?? ink) as Color,
       assert(depth >= 0 && depth <= 1);

  /// How far a held surface's marks go toward the text colour: 12%, about as deep as
  /// Material's 10% pressed state layer.
  static const double pressed = .12;

  /// The text colour the marks deepen toward: the theme's text text colour.
  final Color color;

  /// The colour the marks deepen toward: the theme's text colour.
  @Deprecated('Use color. This was deprecated in ledger_ui 4.1.0.')
  Color get ink => color;

  /// How far, from 0 (as drawn) to 1 (all text colour).
  final double depth;

  /// The corners of the surface's paper, which takes the text colour under the marks
  /// as deep as they go; null leaves the paper as it is.
  final BorderRadius? borderRadius;

  /// The corners of the surface's paper, which takes the colour under the marks
  /// as deep as they go; null leaves the paper as it is.
  @Deprecated('Use borderRadius. This was deprecated in ledger_ui 4.1.0.')
  BorderRadius? get wash => borderRadius;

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

/// A value on its way to [value], moving in Ledger's one motion (as
/// [LedgerSurface] moves a whole surface): a press's impression, a rule drawn in. A
/// change mid-way turns from where it is; with reduced motion on, it lands
/// at once. Plumbing of the controls.
class LedgerEase extends StatelessWidget {
  /// [builder] at the moment's value on its way to [value].
  const LedgerEase({
    required this.value,
    required this.builder,
    this.duration,
    this.child,
    super.key,
  });

  /// Where it is going.
  final double value;

  /// Draws [child] at the moment's value.
  final ValueWidgetBuilder<double> builder;

  /// How long a change takes; null: the theme's [LedgerMotion.fast].
  final Duration? duration;

  /// What stands inside and never changes with the value.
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
