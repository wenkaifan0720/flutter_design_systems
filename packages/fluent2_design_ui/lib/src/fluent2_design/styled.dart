// How a styled part reads its style and draws its shape: the layers in
// order, a shape that animates to each new one, and the ease every part's
// face rides from one state to the next.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawBoxDecoration, RawCornerBorder, RawShapeDecoration;
import 'package:ui_core/ui_core.dart' show RawTapTargetScope, RawTapTargets;

import 'parts/corners.dart' show fluent2RadiusOutline;
import 'parts/signal.dart' show fluent2StateBorder;
import 'parts/sizes.dart' show fluent2Sized;
import 'parts/windows.dart';
import 'theme.dart';

/// Builds with [shape] and animates to a new one. Rounded shapes change smoothly, other shapes at the middle. With
/// reduced motion the change is immediate.
///
/// ```dart
/// AnimatedFluent2Shape(
///   shape: pressed ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))) : const RoundedRectangleBorder(),
///   builder: (context, shape) => DecoratedBox(
///     decoration: ShapeDecoration(color: fill, shape: shape!),
///   ),
/// )
/// ```
class AnimatedFluent2Shape extends StatelessWidget {
  /// Animates to [shape] whenever it changes.
  const AnimatedFluent2Shape({
    super.key,
    required this.shape,
    required this.builder,
  });

  /// The current shape; when null, [builder] gets null.
  final OutlinedBorder? shape;

  /// Builds the widget with the shape at this moment.
  final Widget Function(BuildContext context, OutlinedBorder? shape) builder;

  @override
  Widget build(BuildContext context) {
    final shape = this.shape;
    if (shape == null) return builder(context, null);
    return TweenAnimationBuilder<ShapeBorder?>(
      tween: _ShapeTween(end: shape),
      duration: Fluent2Motion.of(
        context,
        Fluent2Theme.of(context).motion.normal,
      ),
      curve: Fluent2Theme.of(context).motion.easyEase,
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

/// Builds with [value] and animates to a new one, as Fluent's controls do with their colours. With reduced motion the
/// change is immediate.
///
/// ```dart
/// Fluent2Eased<Color>(value: hovered ? hoverFill : restFill, lerp: (a, b, t) => Color.lerp(a, b, t)!, builder: (context, fill) => ColoredBox(color: fill))
/// ```
class Fluent2Eased<T> extends StatefulWidget {
  /// Animates to [value] whenever it changes.
  const Fluent2Eased({
    super.key,
    required this.value,
    required this.lerp,
    required this.builder,
    this.same,
    this.duration = Fluent2Motion.faster,
    this.curve = Fluent2Motion.easyEase,
  });

  /// The current value.
  final T value;

  /// Blends `a` into `b`, with `t` from 0 to 1.
  final T Function(T a, T b, double t) lerp;

  /// Builds the widget with the value at this moment.
  final Widget Function(BuildContext context, T value) builder;

  /// Whether two values are the same, so nothing animates; `==` when null.
  final bool Function(T a, T b)? same;

  /// How long a change takes. The default follows the theme's motion.
  final Duration duration;

  /// The curve of a change. The default follows the theme's motion.
  final Curve curve;

  @override
  State<Fluent2Eased<T>> createState() => _Fluent2EasedState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        ObjectFlagProperty<T Function(T a, T b, double t)>.has('lerp', lerp),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T value)>.has(
          'builder',
          builder,
        ),
      )
      ..add(ObjectFlagProperty<bool Function(T a, T b)?>.has('same', same))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: Fluent2Motion.faster,
        ),
      )
      ..add(
        DiagnosticsProperty<Curve>(
          'curve',
          curve,
          defaultValue: Fluent2Motion.easyEase,
        ),
      );
  }
}

class _Fluent2EasedState<T> extends State<Fluent2Eased<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    value: 1,
  );
  late T _from = widget.value;
  late T _to = widget.value;
  late Curve _curve = widget.curve;

  T get _now => _run.value >= 1
      ? _to
      : widget.lerp(_from, _to, _curve.transform(_run.value));

  bool _same(T a, T b) => widget.same?.call(a, b) ?? a == b;

  @override
  void didUpdateWidget(Fluent2Eased<T> old) {
    super.didUpdateWidget(old);
    if (_same(widget.value, _to)) return;
    final theme = Fluent2Theme.maybeOf(context);
    // The default ease follows the theme's motion tokens.
    final own = widget.duration == Fluent2Motion.faster;
    final windows = own && theme != null && fluent2OnWindows(theme);
    final duration = Fluent2Motion.of(
      context,
      windows && theme.motion == Fluent2MotionTokens.standard
          ? Fluent2WinMetrics.faster
          : own
          ? theme?.motion.faster ?? widget.duration
          : widget.duration,
    );
    _curve = widget.curve == Fluent2Motion.easyEase
        ? theme?.motion.easyEase ?? widget.curve
        : widget.curve;
    _from = _now;
    _to = widget.value;
    if (duration == Duration.zero) {
      _run.value = 1;
      return;
    }
    _run
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _run,
    builder: (context, _) => widget.builder(context, _now),
  );
}

// As a browser does it, each counts for as much as it is seen. With Color.lerp
// the black of a transparent one shows on the way.
Color _mix(Color a, Color b, double t) {
  if (a.a == b.a) return Color.lerp(a, b, t)!;
  final now = lerpDouble(a.a, b.a, t)!;
  if (now <= 0) return b.withValues(alpha: 0);
  return Color.lerp(a, b, b.a * t / now)!.withValues(alpha: now.clamp(0, 1));
}

/// Animates several colours together and gives [builder] the ones of this moment, in the same order.
Widget fluent2EasedColors(
  List<Color> colors,
  Widget Function(BuildContext context, List<Color> colors) builder,
) => Fluent2Eased<List<Color>>(
  value: colors,
  lerp: (a, b, t) => [
    for (var i = 0; i < b.length; i++)
      i < a.length ? _mix(a[i], b[i], t) : b[i],
  ],
  same: (a, b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  },
  builder: builder,
);

// Material's ShapeBorderTween, without Material.
class _ShapeTween extends Tween<ShapeBorder?> {
  _ShapeTween({super.end});

  @override
  ShapeBorder? lerp(double t) => ShapeBorder.lerp(begin, end, t);
}

/// Resolves a component's styles for its states: the first style that sets a property wins, and null means none does.
/// This is ui_core's [RawStyleOf].
///
/// ```dart
/// final look = Fluent2StyleOf([style, Fluent2Theme.of(context).tagTheme], states);
/// final fill = look.backgroundColor ?? surface;
/// ```
typedef Fluent2StyleOf = RawStyleOf;

/// A surface with a colour, a border, rounded corners and shadows, as cards, menus and dialogs have.
///
/// ```dart
/// final look = Fluent2StyleOf([style, theme.cardTheme], const {});
/// Fluent2Plate(
///   fill: look.backgroundColor ?? theme.colors.neutralBackground1,
///   side: fluent2Border(theme, look, theme.colors.neutralStroke2),
///   radius: BorderRadius.circular(theme.radiusXLarge),
///   shape: look.shape,
///   child: body,
/// );
/// ```
class Fluent2Plate extends StatelessWidget {
  /// A surface around [child].
  const Fluent2Plate({
    super.key,
    required this.fill,
    required this.radius,
    required this.child,
    this.side = BorderSide.none,
    this.shape,
    this.shadows,
    this.padding = EdgeInsets.zero,
    this.clip = false,
  });

  /// The background colour.
  final Color fill;

  /// The border; none by default.
  final BorderSide side;

  /// The corners, used when [shape] is null.
  final BorderRadiusGeometry radius;

  /// The outline; it wins over [radius].
  final OutlinedBorder? shape;

  /// The shadows.
  final List<BoxShadow>? shadows;

  /// The space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// Whether [child] is clipped to the outline.
  final bool clip;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final drawn = shape;
    Widget inner = Padding(padding: padding, child: child);
    if (drawn == null) {
      if (clip) inner = ClipRRect(borderRadius: radius, child: inner);
      return DecoratedBox(
        decoration: RawBoxDecoration(
          color: fill,
          borderRadius: radius,
          border: side.style == BorderStyle.none
              ? null
              : Border.all(color: side.color, width: side.width),
          boxShadow: shadows,
        ),
        child: inner,
      );
    }
    if (clip) {
      inner = ClipPath(
        clipper: ShapeBorderClipper(
          shape: drawn,
          textDirection: Directionality.maybeOf(context),
        ),
        child: inner,
      );
    }
    return DecoratedBox(
      decoration: RawShapeDecoration(
        color: fill,
        shape: drawn.copyWith(side: side),
        shadows: shadows,
      ),
      child: inner,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(
        DiagnosticsProperty<BorderSide>(
          'side',
          side,
          defaultValue: BorderSide.none,
        ),
      )
      ..add(DiagnosticsProperty<BorderRadiusGeometry>('radius', radius))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('clip', value: clip, ifTrue: 'clip'));
  }
}

/// The corner radius of [shape] at [height], for a component that draws its own border: half the height for a stadium
/// or a circle, [fallback] for null and for other shapes.
///
/// ```dart
/// final r = fluent2CornerOf(look.shape, 32, 4);
/// ```
double fluent2CornerOf(OutlinedBorder? shape, double height, double fallback) =>
    switch (shape) {
      RoundedRectangleBorder(:final borderRadius) =>
        borderRadius.resolve(TextDirection.ltr).topLeft.x,
      ContinuousRectangleBorder(:final borderRadius) =>
        borderRadius.resolve(TextDirection.ltr).topLeft.x / 2,
      StadiumBorder() || CircleBorder() => height / 2,
      RawCornerBorder(:final full, :final maxRadius, :final borderRadius) =>
        full
            ? math.min(height / 2, maxRadius ?? double.infinity)
            : borderRadius.resolve(TextDirection.ltr).topLeft.x,
      _ => fallback,
    };

/// The border of a component: its style's `side`, or else the style's `sideColor` (or [fallback]) at the width [own],
/// the theme's thin stroke when null.
///
/// ```dart
/// final look = Fluent2StyleOf([style, theme.cardTheme], const {});
/// final border = fluent2Border(theme, look, theme.border);
/// ```
BorderSide fluent2Border(
  Fluent2ThemeData theme,
  Fluent2StyleOf look,
  Color fallback, [
  double? own,
]) => fluent2StateBorder(look, fallback, own ?? theme.strokes.thin);

/// Hands a style's text style, icon colour and icon size down to text and icons that a component sets itself.
class Fluent2PartContentStyle extends InheritedWidget {
  /// Hands these down to [child].
  const Fluent2PartContentStyle({
    super.key,
    this.textStyle,
    this.iconColor,
    this.iconSize,
    required super.child,
  });

  /// Merged over the component's own text style.
  final TextStyle? textStyle;

  /// Replaces the colour of the component's own icons.
  final Color? iconColor;

  /// Replaces the size of the component's own icons.
  final double? iconSize;

  /// The nearest one that sets anything, or null.
  static Fluent2PartContentStyle? maybeOf(BuildContext context) {
    final ink = context
        .dependOnInheritedWidgetOfExactType<Fluent2PartContentStyle>();
    if (ink == null ||
        ink.textStyle == null &&
            ink.iconColor == null &&
            ink.iconSize == null) {
      return null;
    }
    return ink;
  }

  @override
  bool updateShouldNotify(Fluent2PartContentStyle oldWidget) =>
      textStyle != oldWidget.textStyle ||
      iconColor != oldWidget.iconColor ||
      iconSize != oldWidget.iconSize;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('iconColor', iconColor, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null));
  }
}

/// Applies styles around a component that has no surface of its own. The first of [layers] that sets a property wins.
///
/// | property | what it sets |
/// |---|---|
/// | `backgroundColor` | a background under the whole component |
/// | `side`, `sideColor` | the background's border (`sideColor` at the theme's thin stroke) |
/// | `shape`, `borderRadius`, `corners` | the background's outline, square unless given |
/// | `padding` | the space between the background and the component |
/// | `minimumSize`, `maximumSize`, `fixedSize` | the size of the whole component, as for a Material button |
/// | `tapTargetSize` | the least tap area of each control inside, never under the platform's minimum |
/// | `foregroundColor`, `textStyle`, `iconSize` | the component's text and icons |
///
/// With empty layers it changes nothing.
///
/// ```dart
/// Fluent2Styled(
///   layers: [style, context.fluent2Theme.components.rating],
///   child: stars,
/// )
/// ```
class Fluent2Styled extends StatelessWidget {
  /// [child] with [layers].
  const Fluent2Styled({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  });

  /// The styles, the strongest first: the component's own, then its theme's.
  final List<Fluent2Style?> layers;

  /// The states the styles are resolved for.
  final Set<WidgetState> states;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (layers.every((l) => l == null || l.isEmpty)) {
      // A part inside a styled one sets its own words as it does unstyled.
      return Fluent2PartContentStyle.maybeOf(context) == null
          ? child
          : Fluent2PartContentStyle(child: child);
    }
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf(layers, states);
    Widget out = child;
    final asked = look.tapTargetSize;
    if (asked != null) {
      final floors = RawTapTargets.of(context);
      Size up(Size floor) => Size(
        asked.width > floor.width ? asked.width : floor.width,
        asked.height > floor.height ? asked.height : floor.height,
      );
      out = RawTapTargetScope(
        targets: floors.copyWith(
          touch: up(floors.touch),
          pointer: up(floors.pointer),
        ),
        child: out,
      );
    }
    final ink = look.foregroundColor;
    final words = look.textStyle;
    final icon = look.iconSize;
    out = Fluent2PartContentStyle(
      textStyle: ink == null && words == null
          ? null
          : (words ?? const TextStyle()).copyWith(color: ink),
      iconColor: ink,
      iconSize: icon,
      child: out,
    );
    if (ink != null || words != null) {
      out = DefaultTextStyle.merge(
        style: (words ?? const TextStyle()).copyWith(color: ink),
        child: out,
      );
    }
    if (ink != null || icon != null) {
      out = IconTheme.merge(
        data: IconThemeData(color: ink, size: icon),
        child: out,
      );
    }
    final padding = look.padding(Directionality.of(context));
    if (padding != null) out = Padding(padding: padding, child: out);
    final fill = look.backgroundColor;
    final edge = look.sideColor;
    final side =
        look.side ??
        (edge == null ? null : BorderSide(color: edge, width: t.strokes.thin));
    final corners = look.corners;
    final shape =
        look.shape ??
        fluent2RadiusOutline(t, look.borderRadius) ??
        (corners == null ? null : t.shapeScheme.corners.borderOf(corners));
    if (fill != null || side != null || shape != null) {
      final outline = shape ?? const RoundedRectangleBorder();
      out = DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: side == null ? outline : outline.copyWith(side: side),
        ),
        child: out,
      );
    }
    return fluent2Sized(look, out);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2Style?>('layers', layers))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}
