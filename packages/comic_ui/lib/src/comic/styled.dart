// How a styled part reads its style and draws its shape: the layers in order, and a shape that animates to each new
// one, as a Material 3 button's does when a state changes it.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'press.dart' show comicDisabledScreen, comicDisabledFillScreen;
import 'theme.dart';
import 'parts/style_guard.dart' show ComicAnsweredSide;

/// The concentric shape inside [shape], with each corner reduced by [inset]: a rounded, bevelled, continuous or
/// superellipse rectangle keeps its kind with each radius less [inset] (never below square), so what stands nested in a
/// frame follows an app's outline. Circles and capsules remain circles and capsules in their smaller bounds.
///
/// ```dart
/// comicInsetShape(theme.shapes.medium, 3)
/// ```
OutlinedBorder comicInsetShape(OutlinedBorder shape, double inset) {
  BorderRadiusGeometry less(BorderRadiusGeometry given) {
    Radius corner(Radius r) =>
        Radius.elliptical(math.max(0, r.x - inset), math.max(0, r.y - inset));
    final radius = given.resolve(TextDirection.ltr);
    return given is BorderRadiusDirectional
        ? BorderRadiusDirectional.only(
            topStart: corner(radius.topLeft),
            topEnd: corner(radius.topRight),
            bottomStart: corner(radius.bottomLeft),
            bottomEnd: corner(radius.bottomRight),
          )
        : BorderRadius.only(
            topLeft: corner(radius.topLeft),
            topRight: corner(radius.topRight),
            bottomLeft: corner(radius.bottomLeft),
            bottomRight: corner(radius.bottomRight),
          );
  }

  return switch (shape) {
    RoundedRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    BeveledRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    ContinuousRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    _ => shape,
  };
}

/// [shape] with no corner above [most]: a rounded rectangle's corners are
/// reduced by the same inset, so the result stays concentric with [shape];
/// other shapes are returned as they are.
///
/// ```dart
/// comicCappedShape(theme.shapes.small, 7)
/// ```
OutlinedBorder comicCappedShape(OutlinedBorder shape, double most) {
  if (shape is! RoundedRectangleBorder) return shape;
  final r = shape.borderRadius.resolve(TextDirection.ltr);
  final largest = [
    r.topLeft.x,
    r.topRight.x,
    r.bottomLeft.x,
    r.bottomRight.x,
  ].reduce(math.max);
  return largest <= most ? shape : comicInsetShape(shape, largest - most);
}

/// The concentric shape [gap] outside [shape], for a mark round a part: each rounded corner grows by [gap], a square corner
/// stays square, and circles and capsules stay circles and capsules in their larger bounds.
///
/// ```dart
/// comicOutsetShape(theme.shapes.small, theme.focus.gap)
/// ```
OutlinedBorder comicOutsetShape(OutlinedBorder shape, double gap) {
  if (shape is RoundedRectangleBorder) {
    Radius corner(Radius r) =>
        Radius.elliptical(r.x <= 0 ? 0 : r.x + gap, r.y <= 0 ? 0 : r.y + gap);
    final radius = shape.borderRadius.resolve(TextDirection.ltr);
    return shape.copyWith(
      borderRadius: shape.borderRadius is BorderRadiusDirectional
          ? BorderRadiusDirectional.only(
              topStart: corner(radius.topLeft),
              topEnd: corner(radius.topRight),
              bottomStart: corner(radius.bottomLeft),
              bottomEnd: corner(radius.bottomRight),
            )
          : BorderRadius.only(
              topLeft: corner(radius.topLeft),
              topRight: corner(radius.topRight),
              bottomLeft: corner(radius.bottomLeft),
              bottomRight: corner(radius.bottomRight),
            ),
    );
  }
  return shape;
}

/// Builds [builder] with [shape], easing to each new shape over the motion's state duration (a cut under Reduce
/// Motion). Flutter interpolates the border and its corner sizes. A null shape builds at once with
/// null: the part draws its own.
///
/// ```dart
/// AnimatedComicShape(
///   shape: pressed ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))) : const RoundedRectangleBorder(),
///   builder: (context, shape) => DecoratedBox(
///     decoration: ShapeDecoration(color: fill, shape: shape!),
///   ),
/// )
/// ```
class AnimatedComicShape extends StatelessWidget {
  /// Eases to [shape] whenever it changes.
  const AnimatedComicShape({
    super.key,
    required this.shape,
    required this.builder,
  });

  /// The shape to ease to.
  final OutlinedBorder? shape;

  /// What draws the shape, given the shape at this frame.
  final Widget Function(BuildContext context, OutlinedBorder? shape) builder;

  @override
  Widget build(BuildContext context) {
    final shape = this.shape;
    if (shape == null) return builder(context, null);
    final motion = ComicMotion.of(context);
    return TweenAnimationBuilder<ShapeBorder?>(
      tween: _ShapeTween(end: shape),
      duration: motion.state,
      curve: motion.standard,
      builder: (context, now, _) =>
          builder(context, now is OutlinedBorder ? now : shape),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, OutlinedBorder? shape)
        >.has('builder', builder),
      );
  }
}

// Material's ShapeBorderTween, without Material.
class _ShapeTween extends Tween<ShapeBorder?> {
  _ShapeTween({super.end});

  @override
  ShapeBorder? lerp(double t) => ShapeBorder.lerp(begin, end, t);
}

/// A styled part's layers for its states: its own `style:`, then its component theme. Each getter is the first layer's
/// value for the states, or null, so the part goes on to the theme-wide knobs and its own default.
///
/// ```dart
/// final look = ComicStyleOf([style, ComicTheme.of(context).components.chipStyle], states);
/// final fill = look.backgroundColor ?? colors.card;
/// ```
///
/// An alias for [RawStyleOf].
typedef ComicStyleOf = RawStyleOf;

/// The border a styled part draws: [RawStyleOf.side] when set, else [RawStyleOf.sideColor] (or [fallback]) at the theme's
/// regular stroke.
///
/// ```dart
/// final look = ComicStyleOf([style, theme.components.cardStyle], const {});
/// final rim = comicBorderSide(theme, look, theme.colors.outline);
/// ```
BorderSide comicBorderSide(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback, [
  double own = 2.5,
]) => _comicBorderSide(theme, look, fallback, own, comicDisabledScreen);

/// A part's border.
@Deprecated('Use comicBorderSide. This was deprecated in comic_ui 4.1.0.')
BorderSide comicRim(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback, [
  double own = 2.5,
]) => comicBorderSide(theme, look, fallback, own);

/// The border of a filled action. Disabled, its line fades like the fill beneath it.
BorderSide comicFilledBorderSide(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback,
) => _comicBorderSide(theme, look, fallback, 2.5, comicDisabledFillScreen);

/// The border of a filled action.
@Deprecated('Use comicFilledBorderSide. This was deprecated in comic_ui 4.1.0.')
BorderSide comicFilledRim(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback,
) => comicFilledBorderSide(theme, look, fallback);

BorderSide _comicBorderSide(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback,
  double own,
  double screen,
) {
  final side = look.side;
  final edge = look.sideColor;
  final error = look.states.contains(WidgetState.error);
  final disabled = look.states.contains(WidgetState.disabled);
  if ((side == null && edge == null) || (!error && !disabled)) {
    return side ??
        BorderSide(color: edge ?? fallback, width: theme.borderWidth(own));
  }
  final rest = look.at(
    look.states.difference(const {WidgetState.error, WidgetState.disabled}),
  );
  final explicit = side != null && side.color != rest.side?.color
      ? side.color
      : (edge != null && edge != rest.sideColor ? edge : null);
  final geometry = side ?? BorderSide(width: theme.borderWidth(own));
  final danger = theme.colors.tones.danger;
  if (disabled) {
    final plain = side?.color ?? edge!;
    // Keep the paper visible through the app's line, including on a custom fill.
    final faded = plain.withValues(alpha: plain.a * (1 - screen));
    return ComicAnsweredSide(geometry, explicit ?? (error ? danger : faded));
  }
  return geometry.copyWith(color: explicit ?? danger);
}

/// The border on a disabled row when an app asks for one, in [color] (else the secondary text colour).
BorderSide? comicDisabledRowSide(
  ComicThemeData theme,
  ComicStyleOf look, {
  Color? color,
  @Deprecated('Use color. This was deprecated in comic_ui 4.1.0.') Color? ink,
}) {
  if (!look.states.contains(WidgetState.disabled) ||
      (look.side == null && look.sideColor == null)) {
    return null;
  }
  return comicBorderSide(
    theme,
    look,
    color ?? ink ?? theme.colors.textSecondary,
  );
}

/// Extra inset that keeps a rectangular content box clear of a rounded corner.
/// Border dimensions reserve its stroke; this reserves the curved corner area.
/// For a circle or capsule, pass the smaller side of its content bounds.
double comicCornerInset(
  OutlinedBorder? shape,
  TextDirection direction, {
  double? shortestSide,
}) {
  double radius = 0;
  if (shape is RoundedRectangleBorder) {
    final r = shape.borderRadius.resolve(direction);
    radius = [
      r.topLeft.x,
      r.topLeft.y,
      r.topRight.x,
      r.topRight.y,
      r.bottomLeft.x,
      r.bottomLeft.y,
      r.bottomRight.x,
      r.bottomRight.y,
    ].reduce(math.max);
    if (shortestSide != null) radius = math.min(radius, shortestSide / 2);
  } else if (shape is CircleBorder || shape is StadiumBorder) {
    radius = (shortestSide ?? 0) / 2;
  }
  return radius * (1 - math.sqrt(.5));
}
