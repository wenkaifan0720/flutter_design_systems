// How a styled part reads its style and draws its shape: the layers in
// order, a shape that animates to each new one, and the ease every part's
// face rides from one state to the next.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder;
import 'package:ui_core/ui_core.dart' show RawTapTargetScope, RawTapTargets;

import 'parts/corners.dart' show fluent2RadiusOutline;
import 'parts/signal.dart' show fluent2StateBorder;
import 'parts/sizes.dart' show fluent2Sized;
import 'parts/windows.dart';
import 'theme.dart';

/// Builds [builder] with [shape], easing to each new shape over Fluent's `durationNormal` (a cut under Reduce
/// Motion). Rounded shapes morph into each other; other shapes snap at the middle. A null shape builds at once with
/// null: the part draws its own.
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
  /// Eases to [shape] whenever it changes.
  const AnimatedFluent2Shape({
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

/// Builds [builder] with [value], easing to each new value as Fluent's
/// controls ease their fill, stroke and text colours: over [duration] (Fluent's
/// `durationFaster` unless set; on Windows, WinUI's 83 ms
/// `BrushTransition` in its place) on [curve] (`curveEasyEase` unless set). A
/// change that comes mid-way turns from where the value stands, with no jump
/// back; under Reduce Motion each change is a cut.
///
/// The one way a Fluent 2 part animates a change of state: it resolves its
/// whole surface for its states (a [Fluent2ButtonColors], its text colours) and eases that
/// surface with its [lerp], never a tween per colour. A part of your own does the
/// same.
///
/// ```dart
/// Fluent2Eased<Color>(value: hovered ? hoverFill : restFill, lerp: (a, b, t) => Color.lerp(a, b, t)!, builder: (context, fill) => ColoredBox(color: fill))
/// ```
class Fluent2Eased<T> extends StatefulWidget {
  /// Eases to [value] whenever it changes.
  const Fluent2Eased({
    super.key,
    required this.value,
    required this.lerp,
    required this.builder,
    this.same,
    this.duration = Fluent2Motion.faster,
    this.curve = Fluent2Motion.easyEase,
  });

  /// Where the surface is going.
  final T value;

  /// The surface a share `t` of the way from `a` to `b`.
  final T Function(T a, T b, double t) lerp;

  /// What draws the surface, given the surface at this frame.
  final Widget Function(BuildContext context, T value) builder;

  /// Whether two surfaces are the same, so no ease starts; null is `==`.
  final bool Function(T a, T b)? same;

  /// How long an ease takes.
  final Duration duration;

  /// How an ease runs.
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

/// A part's text colours eased together: [colors] (a fill, a stroke, the text's and the
/// glyph's colours, in the part's own order) given to [builder] as they stand
/// this frame. Plumbing of the parts that resolve their text colours inline.
Widget fluent2EasedColors(
  List<Color> colors,
  Widget Function(BuildContext context, List<Color> colors) builder,
) => Fluent2Eased<List<Color>>(
  value: colors,
  lerp: (a, b, t) => [
    for (var i = 0; i < b.length; i++)
      i < a.length ? Color.lerp(a[i], b[i], t)! : b[i],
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

/// The same as [fluent2EasedColors].
@Deprecated(
  'Use fluent2EasedColors. This was deprecated in fluent2_design_ui 4.1.0.',
)
Widget fluent2EasedInks(
  List<Color> inks,
  Widget Function(BuildContext context, List<Color> inks) builder,
) => fluent2EasedColors(inks, builder);

// Material's ShapeBorderTween, without Material.
class _ShapeTween extends Tween<ShapeBorder?> {
  _ShapeTween({super.end});

  @override
  ShapeBorder? lerp(double t) => ShapeBorder.lerp(begin, end, t);
}

/// A styled part's layers for its states: its own `style:`, then its component theme. Each getter is the first layer's
/// value for the states, or null, so the part goes on to its own Fluent default. It is ui_core's [RawStyleOf].
///
/// ```dart
/// final look = Fluent2StyleOf([style, Fluent2Theme.of(context).tagTheme], states);
/// final fill = look.backgroundColor ?? surface;
/// ```
typedef Fluent2StyleOf = RawStyleOf;

/// A styled surface: [fill] inside [side] at Fluent's [radius], or along
/// [shape] when one is styled, in [shadows], [child] inside [padding] and
/// clipped to the outline when [clip]. What a card, a menu, a popover, a
/// dialog, a sheet, a toast and a tooltip stand on.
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
  /// A plate of [fill] holding [child].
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

  /// The plate's colour.
  final Color fill;

  /// Its border; [BorderSide.none] draws none.
  final BorderSide side;

  /// Fluent's corner, drawn when [shape] is null.
  final BorderRadiusGeometry radius;

  /// A styled outline; it wins over [radius].
  final OutlinedBorder? shape;

  /// Its elevation's shadows.
  final List<BoxShadow>? shadows;

  /// The space inside the plate.
  final EdgeInsetsGeometry padding;

  /// Whether [child] is clipped to the outline.
  final bool clip;

  /// What stands on the plate.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final drawn = shape;
    Widget inner = Padding(padding: padding, child: child);
    if (drawn == null) {
      if (clip) inner = ClipRRect(borderRadius: radius, child: inner);
      return DecoratedBox(
        decoration: BoxDecoration(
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
      decoration: ShapeDecoration(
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

/// The corner radius a styled [shape] stands for at [height]: a rounded
/// rectangle's (its top start corner), a stadium's or a circle's half
/// height, [fallback] for any other outline (and for none). What a part
/// that draws Fluent's own strokes along a rounded rectangle (a field's
/// accessible bottom and brand underline, a split button's halves) rounds
/// to. A [height] of [double.infinity] asks for a pill the painter clamps
/// to its own half height.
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
      RawCornerBorder(:final full, :final borderRadius) =>
        full ? height / 2 : borderRadius.resolve(TextDirection.ltr).topLeft.x,
      _ => fallback,
    };

/// The border a styled part draws: the look's `side` when set, else its `edge` (or
/// [fallback]) at [own] (the theme's thin stroke unless given).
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

/// The same as [fluent2Border].
@Deprecated(
  'Use fluent2Border. This was deprecated in fluent2_design_ui 4.1.0.',
)
BorderSide fluent2Rim(
  Fluent2ThemeData theme,
  Fluent2StyleOf look,
  Color fallback, [
  double? own,
]) => fluent2Border(theme, look, fallback, own);

/// What the nearest part's style asks of the text and icons the part sets
/// itself (`fluent2Text`, `fluent2IconSlot`): [textStyle] over the part's own
/// type and text colour, [iconColor] and [iconSize] over its icons'. Plumbing of
/// [Fluent2Styled]; a part with no style of its own clears it for its text.
typedef Fluent2PartContentStyle = Fluent2PartInk;

/// The same as [Fluent2PartContentStyle], under its old name.
@Deprecated(
  'Use Fluent2PartContentStyle. This was deprecated in fluent2_design_ui 4.1.0.',
)
class Fluent2PartInk extends InheritedWidget {
  /// The style's asks over [child]'s own words and icons.
  const Fluent2PartInk({
    super.key,
    TextStyle? textStyle,
    @Deprecated(
      'Use textStyle. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    TextStyle? words,
    this.iconColor,
    this.iconSize,
    required super.child,
  }) : textStyle = textStyle ?? words;

  /// Over the part's own words' style.
  final TextStyle? textStyle;

  /// The same as [textStyle].
  @Deprecated('Use textStyle. This was deprecated in fluent2_design_ui 4.1.0.')
  TextStyle? get words => textStyle;

  /// Over the part's own icons' text colour.
  final Color? iconColor;

  /// Over the part's own icons' size.
  final double? iconSize;

  /// The nearest part's asks, if a style above set any.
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

/// A part's `style:` and component theme where the part draws no surface of its
/// own to hand them to: [layers] in order (the part's style, then its
/// component theme), resolved for [states], drawn round [child]. Its slots:
///
/// | slot | what it sets |
/// |---|---|
/// | `fill` | a plate under the whole part |
/// | `side`, `edge` | the plate's border (`edge` at the theme's thin stroke) |
/// | `shape`, `borderRadius`, `corners` | the plate's outline (square unless given) |
/// | `padding` | space between the plate and the part |
/// | `minimumSize`, `maximumSize`, `fixedSize` | the least, the most and the size the whole part stands, as a Material button's |
/// | `tapTargetSize` | the least tap area of each control in the part, raised over the platform's minimum, never lowered |
/// | `foreground`, `textStyle`, `iconSize` | the part's words and icons: its own over their type and text colour, an app's own widgets in its slots |
///
/// Empty layers build [child] as it is, so an untouched part draws exactly
/// as it did.
///
/// ```dart
/// Fluent2Styled(
///   layers: [style, context.fluent2Theme.components.rating],
///   child: stars,
/// )
/// ```
class Fluent2Styled extends StatelessWidget {
  /// [child] in [layers].
  const Fluent2Styled({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  });

  /// The part's style, then its component theme.
  final List<Fluent2Style?> layers;

  /// The states the slots resolve for.
  final Set<WidgetState> states;

  /// The part.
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
