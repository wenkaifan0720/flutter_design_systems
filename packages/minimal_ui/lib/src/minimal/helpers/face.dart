/// Minimal's one motion for a change of state: a part's box lerps.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A part's box, which moves to each new state the way Minimal moves: a
/// short plain fade. The box's whole style (its decoration, so its fill,
/// border, focus ring and any shadow, and the [foregroundColor] its text and
/// icon are drawn in) lerps from where it is to where the new state puts it,
/// in [MinimalMotion.base] on [MinimalMotion.curve]. It is an implicit
/// animation over the style, not a tween per widget, so a change that comes
/// mid-way turns from where the box is, with no jump back; with reduced
/// motion ([MinimalMotionContext.minimalStill]) it switches at once.
///
/// It lays out as a [Container] with the same box fields. [builder] draws
/// the content, in the [foregroundColor] of the moment.
class MinimalAnimatedBox extends StatelessWidget {
  /// A box wearing [decoration], its text in [foregroundColor].
  const MinimalAnimatedBox({
    super.key,
    this.decoration,
    this.foregroundDecoration,
    this.foregroundColor,
    this.width,
    this.height,
    this.constraints,
    this.padding,
    this.alignment,
    this.duration,
    this.clipBehavior = Clip.none,
    required this.builder,
  });

  /// The box's fill, border, focus ring and shadow.
  final Decoration? decoration;

  /// What is painted over the box.
  final Decoration? foregroundDecoration;

  /// The colour the box's text and icon are drawn in.
  final Color? foregroundColor;

  /// The box's width.
  final double? width;

  /// The box's height.
  final double? height;

  /// The box's constraints.
  final BoxConstraints? constraints;

  /// The padding inside the box.
  final EdgeInsetsGeometry? padding;

  /// Where the content stands in the box.
  final AlignmentGeometry? alignment;

  /// How long a change takes; null is [MinimalMotion.base].
  final Duration? duration;

  /// Whether the box clips its content to its outline.
  final Clip clipBehavior;

  /// The box's content, drawn in the [foregroundColor] of the moment.
  final Widget Function(BuildContext context, Color? foregroundColor) builder;

  @override
  Widget build(BuildContext context) => _FaceMotion(
    face: this,
    duration: context.minimalStill
        ? Duration.zero
        : (duration ?? MinimalMotion.of(context).base),
    curve: MinimalMotion.of(context).curve,
  );
}

class _FaceMotion extends ImplicitlyAnimatedWidget {
  const _FaceMotion({required this.face, required super.duration, super.curve});

  final MinimalAnimatedBox face;

  @override
  AnimatedWidgetBaseState<_FaceMotion> createState() => _FaceMotionState();
}

class _FaceMotionState extends AnimatedWidgetBaseState<_FaceMotion> {
  DecorationTween? _decoration;
  DecorationTween? _foreground;
  ColorTween? _ink;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    final face = widget.face;
    _decoration = visitor(
      _decoration,
      face.decoration,
      (value) => DecorationTween(begin: value as Decoration),
    ) as DecorationTween?;
    _foreground = visitor(
      _foreground,
      face.foregroundDecoration,
      (value) => DecorationTween(begin: value as Decoration),
    ) as DecorationTween?;
    _ink = visitor(
      _ink,
      face.foregroundColor,
      (value) => ColorTween(begin: value as Color),
    ) as ColorTween?;
  }

  /// A box that is only a clear fill (a row's selection faded out) paints
  /// nothing at all, rather than an invisible rect over the page's rules.
  static Decoration? _visible(Decoration? d) =>
      d is BoxDecoration &&
          (d.color == null || d.color!.a == 0) &&
          d.border == null &&
          d.boxShadow == null &&
          d.gradient == null &&
          d.image == null
      ? null
      : d;

  @override
  Widget build(BuildContext context) {
    final face = widget.face;
    return Container(
      width: face.width,
      height: face.height,
      constraints: face.constraints,
      padding: face.padding,
      alignment: face.alignment,
      // A clipping face keeps its decoration: the clip is its outline.
      decoration: face.clipBehavior == Clip.none
          ? _visible(_decoration?.evaluate(animation))
          : _decoration?.evaluate(animation),
      foregroundDecoration: _visible(_foreground?.evaluate(animation)),
      clipBehavior: face.clipBehavior,
      child: face.builder(
        context,
        _ink?.evaluate(animation) ?? face.foregroundColor,
      ),
    );
  }
}

/// A part's box that moves to each new state; the same as
/// [MinimalAnimatedBox].
@Deprecated('Use MinimalAnimatedBox. This was deprecated in minimal_ui 4.1.0.')
class MinimalFace extends MinimalAnimatedBox {
  /// A box wearing [decoration], its text in [ink].
  const MinimalFace({
    super.key,
    super.decoration,
    super.foregroundDecoration,
    Color? ink,
    super.width,
    super.height,
    super.constraints,
    super.padding,
    super.alignment,
    super.duration,
    super.clipBehavior,
    required super.builder,
  }) : super(foregroundColor: ink);

  /// The colour the box's text and icon are drawn in.
  @Deprecated('Use foregroundColor. This was deprecated in minimal_ui 4.1.0.')
  Color? get ink => foregroundColor;
}
