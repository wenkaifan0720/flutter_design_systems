/// Expressive's component themes, as Material's are: per-part colours an
/// app sets once on [ExpressiveThemeData] (`copyWith(buttonTheme: …)`)
/// instead of at every call. Each property is a [WidgetStateProperty]: it
/// resolves for the states the part is in ([WidgetState.disabled],
/// [WidgetState.selected], [WidgetState.dragged], [WidgetState.focused] and
/// [WidgetState.error] where the part has them) and falls back to the part's own Compose
/// default when it, or what it resolves to, is null. Hover, focus and press
/// still draw their state layers over what the properties give, as Compose's
/// ripple draws over a component's colours.
///
/// What each property paints, per part:
///
/// | part | [ExpressiveComponentThemeData.backgroundColor] | [ExpressiveComponentThemeData.foregroundColor] | [ExpressiveComponentThemeData.outline] |
/// |---|---|---|---|
/// | button, toggle button | the container | the label and icon | the outline, where the style draws one |
/// | icon button, icon toggle button | the container | the icon | the outline, where the style draws one |
/// | segmented button | a segment's container | a segment's label and icon | a segment's outline, where the style draws one |
/// | chip | the container | the label and icons | the outline, where the chip draws one |
/// | list tile | the row (a row's own `containerColor` wins) | every word and icon on it | (none) |
/// | app bar | the bar ([WidgetState.scrolledUnder] once content passes under it) | the title, the subtitle and the icons | (none) |
/// | menu | the menu's surface, and a selected item's container (resolved with [WidgetState.selected]) | the group labels, an item's label and icons | (none) |
/// | snackbar | the bar | the message and the close icon (the action keeps `inversePrimary`) | (none) |
/// | alert dialog | the dialog | the title and the body (the hero icon keeps `secondary`) | (none) |
/// | text field | the container (outlined fields have none until given one) | the input, label, placeholder, icons and affixes | the indicator line or the outline (the tonal filled field draws none) |
///
/// A toggle button's own `colors:` wins over its theme, as a Material
/// widget's `style:` wins over its component theme; a danger button keeps
/// its error tones.
///
/// ```dart
/// final data = ExpressiveThemeData.baseline().copyWith(
///   chipTheme: ExpressiveComponentThemeData(
///     backgroundColor: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.selected)
///           ? const Color(0xFFFFD8E4)
///           : null,
///     ),
///   ),
/// );
/// ```
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A component style with state-dependent properties, resolved before the look's tokens.
///
/// ```dart
/// const style = ExpressiveComponentThemeData(
///   backgroundColor: WidgetStatePropertyAll(Color(0xff6750a4)),
///   shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
/// );
/// ```
@immutable
class ExpressiveComponentThemeData with Diagnosticable {
  /// Unset properties preserve the component's existing appearance.
  const ExpressiveComponentThemeData({
    this.backgroundColor,
    this.foregroundColor,
    this.outline,
    this.overlayColor,
    this.side,
    this.shape,
    this.corners,
    this.padding,
    this.minimumSize,
    this.textStyle,
    this.iconSize,
    this.iconColor,
    this.borderRadius,
    this.maximumSize,
    this.fixedSize,
    this.alignment,
    this.mouseCursor,
    this.elevation,
    this.shadows,
    this.tapTargetSize,
    this.motion,
    this.backgroundBuilder,
    this.foregroundBuilder,
  });

  /// [layers] in priority order, as one style: each property is the first
  /// layer's that resolves to a value for the states at hand, as ui_core's
  /// `RawStyle.layered`. How a part lays its own `style:` over its
  /// component theme. Unlike [merge], which keeps a whole property, this falls
  /// through inside a property, state by state.
  ///
  /// ```dart
  /// final pressedOnly = ExpressiveComponentThemeData(
  ///   backgroundColor: WidgetStateProperty.resolveWith(
  ///     (states) => states.contains(WidgetState.pressed)
  ///         ? const Color(0xff4f378b)
  ///         : null,
  ///   ),
  /// );
  /// final style = ExpressiveComponentThemeData.layered([
  ///   pressedOnly,
  ///   const ExpressiveComponentThemeData(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xff6750a4)),
  ///   ),
  /// ]);
  /// ```
  factory ExpressiveComponentThemeData.layered(
    List<ExpressiveComponentThemeData?> layers,
  ) {
    final source = layers.whereType<ExpressiveComponentThemeData>().toList(
      growable: false,
    );
    if (source.isEmpty) return const ExpressiveComponentThemeData();
    if (source.length == 1) return source.single;
    WidgetStateProperty<T?>? combine<T>(
      WidgetStateProperty<T?>? Function(ExpressiveComponentThemeData) slot,
    ) {
      final values = source
          .map(slot)
          .whereType<WidgetStateProperty<T?>>()
          .toList(growable: false);
      if (values.isEmpty) return null;
      if (values.length == 1) return values.single;
      return WidgetStateProperty.resolveWith((states) {
        for (final property in values) {
          final value = property.resolve(states);
          if (value != null) return value;
        }
        return null;
      });
    }

    // A property that holds for every state: the first layer's that gives one.
    T? first<T>(T? Function(ExpressiveComponentThemeData) slot) {
      for (final layer in source) {
        final value = slot(layer);
        if (value != null) return value;
      }
      return null;
    }

    return ExpressiveComponentThemeData(
      backgroundColor: combine((s) => s.backgroundColor),
      foregroundColor: combine((s) => s.foregroundColor),
      outline: combine((s) => s.outline),
      overlayColor: combine((s) => s.overlayColor),
      side: combine((s) => s.side),
      shape: combine((s) => s.shape),
      corners: combine((s) => s.corners),
      padding: combine((s) => s.padding),
      minimumSize: combine((s) => s.minimumSize),
      textStyle: combine((s) => s.textStyle),
      iconSize: combine((s) => s.iconSize),
      iconColor: combine((s) => s.iconColor),
      borderRadius: combine((s) => s.borderRadius),
      maximumSize: combine((s) => s.maximumSize),
      fixedSize: combine((s) => s.fixedSize),
      alignment: first((s) => s.alignment),
      mouseCursor: combine((s) => s.mouseCursor),
      elevation: combine((s) => s.elevation),
      shadows: combine((s) => s.shadows),
      tapTargetSize: first((s) => s.tapTargetSize),
      motion: first((s) => s.motion),
      backgroundBuilder: first((s) => s.backgroundBuilder),
      foregroundBuilder: first((s) => s.foregroundBuilder),
    );
  }

  /// The container colour, as `ButtonStyle.backgroundColor`.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// The content colour (label, icons), as `ButtonStyle.foregroundColor`.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// The outline colour when no explicit side is supplied. One that is the
  /// same out of disabled fades in a disabled part as a plain [side] does.
  final WidgetStateProperty<Color?>? outline;

  /// The state layer's colour (hover, focus, press), as
  /// `ButtonStyle.overlayColor`.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The outline stroke. A plain side (the same out of disabled) draws in a
  /// disabled part in its own colour faded as Expressive fades that part's
  /// edge (an outline or a switch's track to 12%; a checkbox's box, a radio's
  /// ring, a slider's handle and a filled field's indicator to 38%), at its
  /// own width; a side that resolves a disabled value of its own draws it.
  final WidgetStateProperty<BorderSide?>? side;

  /// The outline; any Flutter OutlinedBorder is accepted. It wins over
  /// [corners] and is drawn as given.
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// The part's own corners: a step of the theme's scale at each corner
  /// (ui_core's `RawCorners`), start and end as the text reads, drawn as
  /// given. A corner left null keeps the part's
  /// own, and its press and selection morphs with it.
  final WidgetStateProperty<RawCorners?>? corners;

  /// The foregroundColor padding before the outline safe inset.
  final WidgetStateProperty<EdgeInsetsGeometry?>? padding;

  /// The minimum visual size; touch targets keep their minimum size.
  final WidgetStateProperty<Size?>? minimumSize;

  /// The foregroundColor text style.
  final WidgetStateProperty<TextStyle?>? textStyle;

  /// The foregroundColor icon size.
  final WidgetStateProperty<double?>? iconSize;

  /// The glyphs' colour, where it differs from [foregroundColor], as
  /// `ButtonStyle.iconColor`; null: [foregroundColor]'s.
  final WidgetStateProperty<Color?>? iconColor;

  /// Each corner's radius, drawn in the theme's corner style
  /// (`shapeScheme.corners.style`), every corner free and drawn as given.
  /// Wins over [corners]; [shape] wins over it.
  final WidgetStateProperty<BorderRadiusGeometry?>? borderRadius;

  /// The most size of the container, as `ButtonStyle.maximumSize`;
  /// [Size.infinite] or null: no most.
  final WidgetStateProperty<Size?>? maximumSize;

  /// The container's size, held between [minimumSize] and [maximumSize], as
  /// `ButtonStyle.fixedSize`: an infinite side is the least on that side.
  final WidgetStateProperty<Size?>? fixedSize;

  /// Where the content stands in the container when the container is larger than it
  /// (a [minimumSize] or [fixedSize] past the content), for every state.
  final AlignmentGeometry? alignment;

  /// The cursor over the part; a `WidgetStateMouseCursor` resolves per
  /// state as well.
  final WidgetStateProperty<MouseCursor?>? mouseCursor;

  /// The shadow's elevation, in dp, as `ButtonStyle.elevation`: drawn as
  /// the theme draws elevation (its `shapeScheme.depth` scales it), and
  /// springing between states as the part's own does. [shadows] win over it.
  final WidgetStateProperty<double?>? elevation;

  /// Raw shadows round the container, drawn as given in place of the elevation's.
  final WidgetStateProperty<List<BoxShadow>?>? shadows;

  /// The least area a tap reaches round the container, for every state:
  /// [Size.zero] hugs the container (Material's shrink-wrap), null takes the
  /// minimum of the nearest `RawTapTargetScope` (48 × 48 under the theme,
  /// Compose's `minimumInteractiveComponentSize`).
  final Size? tapTargetSize;

  /// How the part moves between its states (its shape, colours and
  /// elevation), for every state: a spring (`RawMotion.spring`), a duration
  /// on a curve (`RawMotion.timed`, or `RawMotion.fromAnimationStyle` of a
  /// Flutter `AnimationStyle`), or `RawMotion.none`; null takes the
  /// theme's springs. A `RawMotionScope` or the reader's Reduce Motion
  /// still holds.
  final RawMotion? motion;

  /// Drawn under the part's content, inside its outline, as
  /// `ButtonStyle.backgroundBuilder`: `child` is null, the container's fill
  /// being drawn by the part.
  final RawStyleWidgetBuilder? backgroundBuilder;

  /// Drawn over or round the part's content, as
  /// `ButtonStyle.foregroundBuilder`: `child` is the content.
  final RawStyleWidgetBuilder? foregroundBuilder;

  /// Whether every property is unset.
  bool get isEmpty =>
      backgroundColor == null &&
      foregroundColor == null &&
      outline == null &&
      overlayColor == null &&
      side == null &&
      shape == null &&
      corners == null &&
      padding == null &&
      minimumSize == null &&
      textStyle == null &&
      iconSize == null &&
      iconColor == null &&
      borderRadius == null &&
      maximumSize == null &&
      fixedSize == null &&
      alignment == null &&
      mouseCursor == null &&
      elevation == null &&
      shadows == null &&
      tapTargetSize == null &&
      motion == null &&
      backgroundBuilder == null &&
      foregroundBuilder == null;

  /// A colour property for the states, falling through when it resolves to null.
  static Color resolve(
    WidgetStateProperty<Color?>? slot,
    Set<WidgetState> states,
    Color fallback,
  ) => slot?.resolve(states) ?? fallback;

  /// This style with supplied properties replaced.
  ExpressiveComponentThemeData copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? outline,
    WidgetStateProperty<Color?>? overlayColor,
    WidgetStateProperty<BorderSide?>? side,
    WidgetStateProperty<OutlinedBorder?>? shape,
    WidgetStateProperty<RawCorners?>? corners,
    WidgetStateProperty<EdgeInsetsGeometry?>? padding,
    WidgetStateProperty<Size?>? minimumSize,
    WidgetStateProperty<TextStyle?>? textStyle,
    WidgetStateProperty<double?>? iconSize,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<BorderRadiusGeometry?>? borderRadius,
    WidgetStateProperty<Size?>? maximumSize,
    WidgetStateProperty<Size?>? fixedSize,
    AlignmentGeometry? alignment,
    WidgetStateProperty<MouseCursor?>? mouseCursor,
    WidgetStateProperty<double?>? elevation,
    WidgetStateProperty<List<BoxShadow>?>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
    RawStyleWidgetBuilder? backgroundBuilder,
    RawStyleWidgetBuilder? foregroundBuilder,
  }) => ExpressiveComponentThemeData(
    backgroundColor: backgroundColor ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    outline: outline ?? this.outline,
    overlayColor: overlayColor ?? this.overlayColor,
    side: side ?? this.side,
    shape: shape ?? this.shape,
    corners: corners ?? this.corners,
    padding: padding ?? this.padding,
    minimumSize: minimumSize ?? this.minimumSize,
    textStyle: textStyle ?? this.textStyle,
    iconSize: iconSize ?? this.iconSize,
    iconColor: iconColor ?? this.iconColor,
    borderRadius: borderRadius ?? this.borderRadius,
    maximumSize: maximumSize ?? this.maximumSize,
    fixedSize: fixedSize ?? this.fixedSize,
    alignment: alignment ?? this.alignment,
    mouseCursor: mouseCursor ?? this.mouseCursor,
    elevation: elevation ?? this.elevation,
    shadows: shadows ?? this.shadows,
    tapTargetSize: tapTargetSize ?? this.tapTargetSize,
    motion: motion ?? this.motion,
    backgroundBuilder: backgroundBuilder ?? this.backgroundBuilder,
    foregroundBuilder: foregroundBuilder ?? this.foregroundBuilder,
  );

  /// This style, with [other]'s properties where this has none, as
  /// `ButtonStyle.merge` and ui_core's `RawStyle.merge` do: a property is
  /// kept whole. [ExpressiveComponentThemeData.layered] falls through
  /// within a property, state by state.
  ///
  /// Before 0.2.0, [other] won: write `other.merge(this)` for that order,
  /// or `ExpressiveComponentThemeData.layered([other, this])` for its
  /// state-by-state fall-through.
  ExpressiveComponentThemeData merge(ExpressiveComponentThemeData? other) {
    if (other == null) return this;
    return ExpressiveComponentThemeData(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      outline: outline ?? other.outline,
      overlayColor: overlayColor ?? other.overlayColor,
      side: side ?? other.side,
      shape: shape ?? other.shape,
      corners: corners ?? other.corners,
      padding: padding ?? other.padding,
      minimumSize: minimumSize ?? other.minimumSize,
      textStyle: textStyle ?? other.textStyle,
      iconSize: iconSize ?? other.iconSize,
      iconColor: iconColor ?? other.iconColor,
      borderRadius: borderRadius ?? other.borderRadius,
      maximumSize: maximumSize ?? other.maximumSize,
      fixedSize: fixedSize ?? other.fixedSize,
      alignment: alignment ?? other.alignment,
      mouseCursor: mouseCursor ?? other.mouseCursor,
      elevation: elevation ?? other.elevation,
      shadows: shadows ?? other.shadows,
      tapTargetSize: tapTargetSize ?? other.tapTargetSize,
      motion: motion ?? other.motion,
      backgroundBuilder: backgroundBuilder ?? other.backgroundBuilder,
      foregroundBuilder: foregroundBuilder ?? other.foregroundBuilder,
    );
  }

  /// Interpolates each state-dependent property as Flutter's ButtonStyle does.
  static ExpressiveComponentThemeData lerp(
    ExpressiveComponentThemeData a,
    ExpressiveComponentThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return ExpressiveComponentThemeData(
      backgroundColor: WidgetStateProperty.lerp<Color?>(
        a.backgroundColor,
        b.backgroundColor,
        t,
        Color.lerp,
      ),
      foregroundColor: WidgetStateProperty.lerp<Color?>(
        a.foregroundColor,
        b.foregroundColor,
        t,
        Color.lerp,
      ),
      outline: WidgetStateProperty.lerp<Color?>(
        a.outline,
        b.outline,
        t,
        Color.lerp,
      ),
      overlayColor: WidgetStateProperty.lerp<Color?>(
        a.overlayColor,
        b.overlayColor,
        t,
        Color.lerp,
      ),
      side: WidgetStateProperty.lerp<BorderSide?>(
        a.side,
        b.side,
        t,
        (a, b, t) => a == null || b == null
            ? (t < .5 ? a : b)
            : BorderSide.lerp(a, b, t),
      ),
      shape: WidgetStateProperty.lerp<OutlinedBorder?>(
        a.shape,
        b.shape,
        t,
        (a, b, t) => ShapeBorder.lerp(a, b, t) as OutlinedBorder?,
      ),
      corners: WidgetStateProperty.lerp<RawCorners?>(
        a.corners,
        b.corners,
        t,
        (a, b, t) => t < .5 ? a : b,
      ),
      padding: WidgetStateProperty.lerp<EdgeInsetsGeometry?>(
        a.padding,
        b.padding,
        t,
        EdgeInsetsGeometry.lerp,
      ),
      minimumSize: WidgetStateProperty.lerp<Size?>(
        a.minimumSize,
        b.minimumSize,
        t,
        Size.lerp,
      ),
      textStyle: WidgetStateProperty.lerp<TextStyle?>(
        a.textStyle,
        b.textStyle,
        t,
        TextStyle.lerp,
      ),
      iconSize: WidgetStateProperty.lerp<double?>(
        a.iconSize,
        b.iconSize,
        t,
        lerpDouble,
      ),
      iconColor: WidgetStateProperty.lerp<Color?>(
        a.iconColor,
        b.iconColor,
        t,
        Color.lerp,
      ),
      borderRadius: WidgetStateProperty.lerp<BorderRadiusGeometry?>(
        a.borderRadius,
        b.borderRadius,
        t,
        BorderRadiusGeometry.lerp,
      ),
      maximumSize: WidgetStateProperty.lerp<Size?>(
        a.maximumSize,
        b.maximumSize,
        t,
        Size.lerp,
      ),
      fixedSize: WidgetStateProperty.lerp<Size?>(
        a.fixedSize,
        b.fixedSize,
        t,
        Size.lerp,
      ),
      alignment: AlignmentGeometry.lerp(a.alignment, b.alignment, t),
      mouseCursor: t < .5 ? a.mouseCursor : b.mouseCursor,
      elevation: WidgetStateProperty.lerp<double?>(
        a.elevation,
        b.elevation,
        t,
        lerpDouble,
      ),
      shadows: WidgetStateProperty.lerp<List<BoxShadow>?>(
        a.shadows,
        b.shadows,
        t,
        BoxShadow.lerpList,
      ),
      tapTargetSize: Size.lerp(a.tapTargetSize, b.tapTargetSize, t),
      motion: t < .5 ? a.motion : b.motion,
      backgroundBuilder: t < .5 ? a.backgroundBuilder : b.backgroundBuilder,
      foregroundBuilder: t < .5 ? a.foregroundBuilder : b.foregroundBuilder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpressiveComponentThemeData &&
          other.backgroundColor == backgroundColor &&
          other.foregroundColor == foregroundColor &&
          other.outline == outline &&
          other.overlayColor == overlayColor &&
          other.side == side &&
          other.shape == shape &&
          other.corners == corners &&
          other.padding == padding &&
          other.minimumSize == minimumSize &&
          other.textStyle == textStyle &&
          other.iconSize == iconSize &&
          other.iconColor == iconColor &&
          other.borderRadius == borderRadius &&
          other.maximumSize == maximumSize &&
          other.fixedSize == fixedSize &&
          other.alignment == alignment &&
          other.mouseCursor == mouseCursor &&
          other.elevation == elevation &&
          other.shadows == shadows &&
          other.tapTargetSize == tapTargetSize &&
          other.motion == motion &&
          other.backgroundBuilder == backgroundBuilder &&
          other.foregroundBuilder == foregroundBuilder;

  @override
  int get hashCode => Object.hashAll([
    backgroundColor,
    foregroundColor,
    outline,
    overlayColor,
    side,
    shape,
    corners,
    padding,
    minimumSize,
    textStyle,
    iconSize,
    iconColor,
    borderRadius,
    maximumSize,
    fixedSize,
    alignment,
    mouseCursor,
    elevation,
    shadows,
    tapTargetSize,
    motion,
    backgroundBuilder,
    foregroundBuilder,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'backgroundColor',
        backgroundColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'foregroundColor',
        foregroundColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'outline',
        outline,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'overlayColor',
        overlayColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<BorderSide?>>(
        'side',
        side,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
        'shape',
        shape,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<RawCorners?>>(
        'corners',
        corners,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<EdgeInsetsGeometry?>>(
        'padding',
        padding,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Size?>>(
        'minimumSize',
        minimumSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<TextStyle?>>(
        'textStyle',
        textStyle,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<double?>>(
        'iconSize',
        iconSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Color?>>(
        'iconColor',
        iconColor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<BorderRadiusGeometry?>>(
        'borderRadius',
        borderRadius,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Size?>>(
        'maximumSize',
        maximumSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<Size?>>(
        'fixedSize',
        fixedSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>(
        'alignment',
        alignment,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<MouseCursor?>>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<double?>>(
        'elevation',
        elevation,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<WidgetStateProperty<List<BoxShadow>?>>(
        'shadows',
        shadows,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<Size>(
        'tapTargetSize',
        tapTargetSize,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
    );
    properties.add(
      ObjectFlagProperty<RawStyleWidgetBuilder>.has(
        'backgroundBuilder',
        backgroundBuilder,
      ),
    );
    properties.add(
      ObjectFlagProperty<RawStyleWidgetBuilder>.has(
        'foregroundBuilder',
        foregroundBuilder,
      ),
    );
  }
}

/// The states a part is in, for its component theme.
Set<WidgetState> expressiveComponentStates({
  bool enabled = true,
  bool selected = false,
  bool focused = false,
  bool error = false,
}) => <WidgetState>{
  if (!enabled) WidgetState.disabled,
  if (selected) WidgetState.selected,
  if (focused) WidgetState.focused,
  if (error) WidgetState.error,
};
