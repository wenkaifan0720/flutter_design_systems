import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/hct.dart';

import 'motion.dart';
import 'shapes.dart';

/// Draws under or over a part's content at its [states], as Material's
/// `ButtonStyle.backgroundBuilder` and `foregroundBuilder` do: [child] is
/// what the part would draw there (its face's content for a foreground
/// builder; null, or the look's own plate, for a background builder).
///
/// {@category Styles & themes}
typedef RawStyleWidgetBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
);

/// The key of a look's own slot on a [RawStyle] ([RawStyle.slots]): a value
/// no other look has (Neumorphism's relief, Brutal's shadow fill), kept
/// through [RawStyle.copyWith], [RawStyle.merge], [RawStyle.layered] and
/// [RawStyle.lerp], and read with [RawStyleOf.slot], so no look subclasses
/// [RawStyle] for it. Keys are equal only to themselves: a look declares
/// each once, as a constant.
///
/// [lerp] blends two values; null switches at the middle.
///
/// ```dart
/// const relief = RawStyleSlot<double>('demo.relief');
/// const raised = RawStyle(slots: {relief: WidgetStatePropertyAll(2.0)});
/// final depth = const RawStyleOf([raised], {}).slot(relief);
/// ```
///
/// {@category Styles & themes}
@immutable
final class RawStyleSlot<T> {
  /// A slot named [name] (for diagnostics), blended by [lerp].
  const RawStyleSlot(this.name, {this.lerp});

  /// Its name in diagnostics: the look's name, a dot, the slot's.
  final String name;

  /// Blends two of its values; null: the one nearer the end wins.
  final T Function(T a, T b, double t)? lerp;

  // Between [a] and [b], each a value of this slot or null.
  Object? _lerp(Object? a, Object? b, double t) {
    final blend = lerp;
    if (blend == null || a is! T || b is! T) return t < .5 ? a : b;
    return blend(a, b, t);
  }

  // [value] as this slot's type.
  T? _cast(Object? value) => value as T?;

  @override
  String toString() => 'RawStyleSlot<$T>($name)';
}

/// How one part of a look looks, as Material's `ButtonStyle` is: every slot
/// that can change with the part's state resolves for its states
/// ([WidgetState.disabled], [WidgetState.hovered], [WidgetState.focused],
/// [WidgetState.pressed], [WidgetState.selected], [WidgetState.error]); the
/// rest ([alignment], [tapTargetSize], [motion], the builders) hold for
/// every state.
///
/// A part reads each slot from its own `style:` first, then from its
/// component theme, then from the theme-wide values (shapes, strokes,
/// density, typeface, motion), then from the look's own default: instance,
/// part theme, theme, default. A slot that is null, or resolves to null for
/// the states at hand, falls through to the next. [RawStyleOf] reads the
/// first two layers for a part.
///
/// | slot | what it sets |
/// |---|---|
/// | [backgroundColor] | the face or plate |
/// | [foregroundColor] | the words and icons on it |
/// | [iconColor] | an icon's colour, where it differs from [foregroundColor] |
/// | [sideColor] | the rim's colour, at the look's width |
/// | [overlayColor] | the wash over the face in the states it names |
/// | [side] | the whole rim, colour and width, the width drawn as given; it wins over [sideColor] |
/// | [shape] | the outline: any [OutlinedBorder], drawn as given; it wins over [borderRadius] and [corners] |
/// | [borderRadius] | each corner's radius, drawn in the look's corner style; it wins over [corners] |
/// | [corners] | the step each corner takes on the look's scale |
/// | [padding] | the room between the rim and what stands inside |
/// | [minimumSize] | the least the face stands |
/// | [maximumSize] | the most the face stands |
/// | [fixedSize] | the face's size, between the least and the most |
/// | [alignment] | where the content stands in the face |
/// | [textStyle] | the words' style, merged over the look's (its colour comes from [foregroundColor]) |
/// | [iconSize] | an icon's size |
/// | [mouseCursor] | the pointer's cursor over the part |
/// | [depth] | the look's own relief, 1 its design, 0 flat |
/// | [shadows] | raw shadows; they win over [depth] |
/// | [tapTargetSize] | the least area a tap reaches; [Size.zero] hugs the face |
/// | [motion] | how the part moves between states; [RawMotion.none] lands at once |
/// | [backgroundBuilder] | drawn under the content |
/// | [foregroundBuilder] | drawn over the content |
///
/// Every value is drawn as given: a look holds no slot to its own ranges.
/// Each part's doc says which slots it reads. A look names this class as its
/// own (`typedef LookStyle = RawStyle;`), so every look's parts take the
/// same style, read the same way, and builds one from a colour with
/// [RawStyle.from] (its `styleFrom`, in its own state tones).
///
/// ```dart
/// final style = RawStyle(
///   backgroundColor: WidgetStateProperty.resolveWith(
///     (states) => states.contains(WidgetState.pressed)
///         ? const Color(0xFF1D4ED8)
///         : const Color(0xFF2563EB),
///   ),
///   padding: const WidgetStatePropertyAll(
///     EdgeInsets.symmetric(horizontal: 20),
///   ),
/// );
/// ```
///
/// A look that needs a slot of its own (a groove's depth, a glow) keys it
/// with a [RawStyleSlot] in [slots] and reads it with [RawStyleOf.slot]: the
/// slot goes through [copyWith], [merge], [lerp] and `==` as the others do,
/// so no look subclasses this class for one.
///
/// See also:
///
///  * [RawStyleOf], a part's layers read at its states.
///  * [RawStateTones], the state tones [RawStyle.from] derives.
///  * `ButtonStyle`, Material's counterpart, which this follows.
///
/// {@category Styles & themes}
@immutable
class RawStyle with Diagnosticable {
  /// Every slot null: the next layer's, down to the look's own.
  ///
  /// [fill], [foreground], [edge] and [overlay] are the old names of
  /// [backgroundColor], [foregroundColor], [sideColor] and [overlayColor]:
  /// give one of each pair.
  const RawStyle({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    this.iconColor,
    WidgetStateProperty<Color?>? sideColor,
    WidgetStateProperty<Color?>? overlayColor,
    this.side,
    this.shape,
    this.borderRadius,
    this.corners,
    this.padding,
    this.minimumSize,
    this.maximumSize,
    this.fixedSize,
    this.alignment,
    this.textStyle,
    this.iconSize,
    this.mouseCursor,
    this.depth,
    this.shadows,
    this.tapTargetSize,
    this.motion,
    this.backgroundBuilder,
    this.foregroundBuilder,
    this.slots = const {},
    @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? fill,
    @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? foreground,
    @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? edge,
    @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? overlay,
  }) : assert(
         backgroundColor == null || fill == null,
         'fill is the old name of backgroundColor: give one',
       ),
       assert(
         foregroundColor == null || foreground == null,
         'foreground is the old name of foregroundColor: give one',
       ),
       assert(
         sideColor == null || edge == null,
         'edge is the old name of sideColor: give one',
       ),
       assert(
         overlayColor == null || overlay == null,
         'overlay is the old name of overlayColor: give one',
       ),
       backgroundColor = backgroundColor ?? fill,
       foregroundColor = foregroundColor ?? foreground,
       sideColor = sideColor ?? edge,
       overlayColor = overlayColor ?? overlay;

  /// A style from single values, as Material's `ButtonStyle.styleFrom`: each
  /// colour as given at rest, and its hovered, focused, pressed and disabled
  /// tones from [tones] (Material's state layer by default). A look's own
  /// `styleFrom` calls this with its own tones.
  ///
  /// [backgroundColor] is the face at rest; [tones] gives it hovered, focused, pressed
  /// and disabled ([disabledBackgroundColor] wins when disabled). [foregroundColor],
  /// [iconColor] and [sideColor] are as given while enabled and take [tones]'
  /// disabled ink ([disabledForegroundColor] wins). The overlay is [tones]' wash
  /// of [foregroundColor]. A cursor is [enabledMouseCursor] while enabled and
  /// [disabledMouseCursor] when disabled. Every other value holds for every
  /// state. A value left null leaves its slot null, so it falls through to
  /// the next layer.
  ///
  /// ```dart
  /// RawStyle.from(
  ///   backgroundColor: const Color(0xFF2563EB),
  ///   foregroundColor: const Color(0xFFFFFFFF),
  ///   borderRadius: const BorderRadius.all(Radius.circular(10)),
  /// )
  /// ```
  factory RawStyle.from({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Color? sideColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
    RawStateTones tones = const RawStateTones.layer(),
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
    @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
    Color? fill,
    @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
    Color? foreground,
    @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
    Color? edge,
    @Deprecated(
      'Use disabledBackgroundColor. This was renamed in ui_core 3.1.0.',
    )
    Color? disabledFill,
    @Deprecated(
      'Use disabledForegroundColor. This was renamed in ui_core 3.1.0.',
    )
    Color? disabledForeground,
  }) => _from(
    backgroundColor: backgroundColor ?? fill,
    foregroundColor: foregroundColor ?? foreground,
    iconColor: iconColor,
    sideColor: sideColor ?? edge,
    disabledBackgroundColor: disabledBackgroundColor ?? disabledFill,
    disabledForegroundColor: disabledForegroundColor ?? disabledForeground,
    tones: tones,
    side: side,
    shape: shape,
    borderRadius: borderRadius,
    corners: corners,
    padding: padding,
    minimumSize: minimumSize,
    maximumSize: maximumSize,
    fixedSize: fixedSize,
    alignment: alignment,
    textStyle: textStyle,
    iconSize: iconSize,
    enabledMouseCursor: enabledMouseCursor,
    disabledMouseCursor: disabledMouseCursor,
    depth: depth,
    shadows: shadows,
    tapTargetSize: tapTargetSize,
    motion: motion,
  );

  static RawStyle _from({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Color? sideColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
    required RawStateTones tones,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
  }) {
    WidgetStateProperty<T?>? all<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll<T?>(value);
    bool off(Set<WidgetState> states) => states.contains(WidgetState.disabled);
    WidgetStateProperty<Color?>? ink(Color? base) =>
        base == null && disabledForegroundColor == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => off(states) && disabledForegroundColor != null
                ? disabledForegroundColor
                : (base == null ? null : tones.foreground(base, states)),
          );
    return RawStyle(
      backgroundColor:
          backgroundColor == null && disabledBackgroundColor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) => off(states) && disabledBackgroundColor != null
                  ? disabledBackgroundColor
                  : (backgroundColor == null
                        ? null
                        : tones.fill(backgroundColor, states)),
            ),
      foregroundColor: ink(foregroundColor),
      iconColor: iconColor == null ? null : ink(iconColor),
      sideColor: sideColor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) => tones.foreground(sideColor, states),
            ),
      overlayColor: foregroundColor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) => tones.overlay(foregroundColor, states),
            ),
      side: all(side),
      shape: all(shape),
      borderRadius: all(borderRadius),
      corners: all(corners),
      padding: all(padding),
      minimumSize: all(minimumSize),
      maximumSize: all(maximumSize),
      fixedSize: all(fixedSize),
      alignment: alignment,
      textStyle: all(textStyle),
      iconSize: all(iconSize),
      mouseCursor: enabledMouseCursor == null && disabledMouseCursor == null
          ? null
          : WidgetStateProperty.resolveWith(
              (states) =>
                  off(states) ? disabledMouseCursor : enabledMouseCursor,
            ),
      depth: all(depth),
      shadows: all(shadows),
      tapTargetSize: tapTargetSize,
      motion: motion,
    );
  }

  /// [layers] in priority order, as one style: each slot is the first
  /// layer's that resolves to a value for the states at hand (the first
  /// non-null for a slot that holds for every state). How a composite part
  /// forwards its own style and its component theme to a part inside it.
  /// Unlike [merge], which keeps a whole slot, this falls through inside a
  /// slot, state by state.
  ///
  /// ```dart
  /// final forwarded = RawStyle.layered([style, themed]);
  /// ```
  factory RawStyle.layered(List<RawStyle?> layers) {
    final source = List<RawStyle>.unmodifiable(layers.whereType<RawStyle>());
    WidgetStateProperty<T?>? combine<T>(
      WidgetStateProperty<T?>? Function(RawStyle) slot,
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

    T? firstOf<T>(T? Function(RawStyle) slot) {
      for (final layer in source) {
        final value = slot(layer);
        if (value != null) return value;
      }
      return null;
    }

    return RawStyle(
      backgroundColor: combine((s) => s.backgroundColor),
      foregroundColor: combine((s) => s.foregroundColor),
      iconColor: combine((s) => s.iconColor),
      sideColor: combine((s) => s.sideColor),
      overlayColor: combine((s) => s.overlayColor),
      side: combine((s) => s.side),
      shape: combine((s) => s.shape),
      borderRadius: combine((s) => s.borderRadius),
      corners: combine((s) => s.corners),
      padding: combine((s) => s.padding),
      minimumSize: combine((s) => s.minimumSize),
      maximumSize: combine((s) => s.maximumSize),
      fixedSize: combine((s) => s.fixedSize),
      alignment: firstOf((s) => s.alignment),
      textStyle: combine((s) => s.textStyle),
      iconSize: combine((s) => s.iconSize),
      mouseCursor: combine((s) => s.mouseCursor),
      depth: combine((s) => s.depth),
      shadows: combine((s) => s.shadows),
      tapTargetSize: firstOf((s) => s.tapTargetSize),
      motion: firstOf((s) => s.motion),
      backgroundBuilder: firstOf((s) => s.backgroundBuilder),
      foregroundBuilder: firstOf((s) => s.foregroundBuilder),
      slots: {
        for (final key in {for (final s in source) ...s.slots.keys})
          key: combine((s) => s.slots[key])!,
      },
    );
  }

  /// The face or plate.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// What stands on the face: the words and icons, a tick, a lever.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// An icon's colour on the face, where it differs from [foregroundColor]; null:
  /// [foregroundColor]'s.
  final WidgetStateProperty<Color?>? iconColor;

  /// The rim's colour, drawn at the look's width.
  final WidgetStateProperty<Color?>? sideColor;

  /// The wash over the face in the states it names, drawn in the part's
  /// outline. Each look says which states its own wash covers.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The old name of [backgroundColor].
  @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get fill => backgroundColor;

  /// The old name of [foregroundColor].
  @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get foreground => foregroundColor;

  /// The old name of [sideColor].
  @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get edge => sideColor;

  /// The old name of [overlayColor].
  @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get overlay => overlayColor;

  /// The whole rim, colour and width; the width is drawn as given. Wins over
  /// [sideColor].
  final WidgetStateProperty<BorderSide?>? side;

  /// The outline, as Material's `ButtonStyle.shape`: any [OutlinedBorder]
  /// (a look's own, Flutter's, or one an app writes), drawn as given. It wins
  /// over [borderRadius] and [corners].
  ///
  /// A look insets a [RawCornerBorder] or one of Flutter's rounded, bevelled,
  /// superellipse or stadium borders concentrically for its inner panes and
  /// focus ([RawCornerBorder.maybeFrom]); any other border's inner parts use
  /// the same border on the inset rect, which may not be concentric.
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// Each corner's radius, drawn in the look's own corner style (a
  /// [RawCornerBorder] of the theme's [RawCornerStyle]), every corner free.
  /// Wins over [corners]; [shape] wins over it.
  final WidgetStateProperty<BorderRadiusGeometry?>? borderRadius;

  /// The step each corner takes ([RawCorners]) on the look's corner scale,
  /// over the part's own, drawn as given ([RawCornerScale.borderOf]), so it
  /// follows the theme. Start and end mirror in a right-to-left app. A lerp
  /// switches it halfway; a part whose design moves its shapes morphs the
  /// border it resolves to. [shape] and [borderRadius] win over it.
  final WidgetStateProperty<RawCorners?>? corners;

  /// The room between the rim and what stands inside.
  final WidgetStateProperty<EdgeInsetsGeometry?>? padding;

  /// The least size of the face.
  final WidgetStateProperty<Size?>? minimumSize;

  /// The most size of the face; [Size.infinite] or null: no most.
  final WidgetStateProperty<Size?>? maximumSize;

  /// The face's size, held between [minimumSize] and [maximumSize], as
  /// `ButtonStyle.fixedSize`: an infinite side is the least on that side.
  final WidgetStateProperty<Size?>? fixedSize;

  /// Where the content stands in the face, for every state.
  final AlignmentGeometry? alignment;

  /// The words' style, merged over the look's.
  final WidgetStateProperty<TextStyle?>? textStyle;

  /// An icon's size.
  final WidgetStateProperty<double?>? iconSize;

  /// The cursor over the part: a [WidgetStateMouseCursor] resolves per
  /// state as well.
  final WidgetStateProperty<MouseCursor?>? mouseCursor;

  /// The look's own relief, offset or shadow for the part, as a multiple of
  /// its design: 1 the design, 0 flat. Each look says what it scales.
  /// [shadows] win over it.
  final WidgetStateProperty<double?>? depth;

  /// Raw shadows round the face, drawn as given; they win over [depth] (and
  /// replace a look's own relief where the look draws shadows). A look keeps
  /// room for them by [rawShadowExtent].
  final WidgetStateProperty<List<BoxShadow>?>? shadows;

  /// The least area a tap reaches round the face, for every state:
  /// [Size.zero] hugs the face (Material's shrink-wrap), null takes the
  /// floor of the nearest `RawTapTargetScope`.
  final Size? tapTargetSize;

  /// How the part moves between its states, for every state: a spring, a
  /// duration on a curve, or [RawMotion.none]; null takes the look's own.
  /// The mode in force ([RawMotionScope.of]) still holds: off lands at once.
  final RawMotion? motion;

  /// Drawn under the part's content, in its outline's box.
  final RawStyleWidgetBuilder? backgroundBuilder;

  /// Drawn over (or round) the part's content: the child is the content.
  final RawStyleWidgetBuilder? foregroundBuilder;

  /// A look's own slots, each by its key ([RawStyleSlot]): what a look draws
  /// that no other does. Each resolves per state, falls through the layers
  /// key by key, and blends by its key's lerp.
  final Map<RawStyleSlot<Object?>, WidgetStateProperty<Object?>> slots;

  /// Whether every slot is null.
  bool get isEmpty => _slots.every((slot) => slot == null) && slots.isEmpty;

  /// [slot] for [states], or [fallback].
  static Color resolve(
    WidgetStateProperty<Color?>? slot,
    Set<WidgetState> states,
    Color fallback,
  ) => slot?.resolve(states) ?? fallback;

  /// The first of [layers] whose [slot] gives a value for [states]: how a
  /// part reads its `style:`, then its component theme. Null when none
  /// does, so the part goes on to the theme-wide values and its own default.
  ///
  /// ```dart
  /// final fill =
  ///     RawStyle.first([style, themed], (s) => s.backgroundColor, states) ??
  ///     const Color(0xFFFFFFFF);
  /// ```
  static T? first<T>(
    Iterable<RawStyle?> layers,
    WidgetStateProperty<T?>? Function(RawStyle style) slot,
    Set<WidgetState> states,
  ) {
    for (final layer in layers) {
      if (layer == null) continue;
      final value = slot(layer)?.resolve(states);
      if (value != null) return value;
    }
    return null;
  }

  /// This with the named slots changed.
  RawStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<Color?>? sideColor,
    WidgetStateProperty<Color?>? overlayColor,
    WidgetStateProperty<BorderSide?>? side,
    WidgetStateProperty<OutlinedBorder?>? shape,
    WidgetStateProperty<BorderRadiusGeometry?>? borderRadius,
    WidgetStateProperty<RawCorners?>? corners,
    WidgetStateProperty<EdgeInsetsGeometry?>? padding,
    WidgetStateProperty<Size?>? minimumSize,
    WidgetStateProperty<Size?>? maximumSize,
    WidgetStateProperty<Size?>? fixedSize,
    AlignmentGeometry? alignment,
    WidgetStateProperty<TextStyle?>? textStyle,
    WidgetStateProperty<double?>? iconSize,
    WidgetStateProperty<MouseCursor?>? mouseCursor,
    WidgetStateProperty<double?>? depth,
    WidgetStateProperty<List<BoxShadow>?>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
    RawStyleWidgetBuilder? backgroundBuilder,
    RawStyleWidgetBuilder? foregroundBuilder,
    Map<RawStyleSlot<Object?>, WidgetStateProperty<Object?>>? slots,
    @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? fill,
    @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? foreground,
    @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? edge,
    @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
    WidgetStateProperty<Color?>? overlay,
  }) => RawStyle(
    backgroundColor: backgroundColor ?? fill ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? foreground ?? this.foregroundColor,
    iconColor: iconColor ?? this.iconColor,
    sideColor: sideColor ?? edge ?? this.sideColor,
    overlayColor: overlayColor ?? overlay ?? this.overlayColor,
    side: side ?? this.side,
    shape: shape ?? this.shape,
    borderRadius: borderRadius ?? this.borderRadius,
    corners: corners ?? this.corners,
    padding: padding ?? this.padding,
    minimumSize: minimumSize ?? this.minimumSize,
    maximumSize: maximumSize ?? this.maximumSize,
    fixedSize: fixedSize ?? this.fixedSize,
    alignment: alignment ?? this.alignment,
    textStyle: textStyle ?? this.textStyle,
    iconSize: iconSize ?? this.iconSize,
    mouseCursor: mouseCursor ?? this.mouseCursor,
    depth: depth ?? this.depth,
    shadows: shadows ?? this.shadows,
    tapTargetSize: tapTargetSize ?? this.tapTargetSize,
    motion: motion ?? this.motion,
    backgroundBuilder: backgroundBuilder ?? this.backgroundBuilder,
    foregroundBuilder: foregroundBuilder ?? this.foregroundBuilder,
    slots: slots ?? this.slots,
  );

  /// This, with [other]'s slots where this has none, as `ButtonStyle.merge`:
  /// a slot is kept whole. [RawStyle.layered] falls through within one.
  RawStyle merge(RawStyle? other) {
    if (other == null) return this;
    return copyWith(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      iconColor: iconColor ?? other.iconColor,
      sideColor: sideColor ?? other.sideColor,
      overlayColor: overlayColor ?? other.overlayColor,
      side: side ?? other.side,
      shape: shape ?? other.shape,
      borderRadius: borderRadius ?? other.borderRadius,
      corners: corners ?? other.corners,
      padding: padding ?? other.padding,
      minimumSize: minimumSize ?? other.minimumSize,
      maximumSize: maximumSize ?? other.maximumSize,
      fixedSize: fixedSize ?? other.fixedSize,
      alignment: alignment ?? other.alignment,
      textStyle: textStyle ?? other.textStyle,
      iconSize: iconSize ?? other.iconSize,
      mouseCursor: mouseCursor ?? other.mouseCursor,
      depth: depth ?? other.depth,
      shadows: shadows ?? other.shadows,
      tapTargetSize: tapTargetSize ?? other.tapTargetSize,
      motion: motion ?? other.motion,
      backgroundBuilder: backgroundBuilder ?? other.backgroundBuilder,
      foregroundBuilder: foregroundBuilder ?? other.foregroundBuilder,
      slots: {...other.slots, ...slots},
    );
  }

  /// Between [a] and [b], slot by slot, as `ButtonStyle.lerp`: colours,
  /// sides, radii, insets, sizes, alignments, depths, shadows and type blend;
  /// shapes morph where their borders can (`OutlinedBorder.lerp`) and snap
  /// at the middle where they cannot; a value on one side only snaps at the
  /// middle. [corners] are steps, which switch at the middle; a part whose
  /// design moves its shapes morphs the border they resolve to. Cursors and
  /// builders switch at the middle. A look's own [slots] blend by their
  /// keys' lerp, state by state.
  static RawStyle? lerp(RawStyle? a, RawStyle? b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    T? either<T>(T? x, T? y, T Function(T, T) f) =>
        x == null || y == null ? (t < .5 ? x : y) : f(x, y);
    WidgetStateProperty<T?>? l<T>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T Function(T, T) f,
    ) => WidgetStateProperty.lerp<T?>(x, y, t, (p, q, t) => either<T>(p, q, f));
    Color color(Color x, Color y) => Color.lerp(x, y, t)!;
    return RawStyle(
      backgroundColor: l<Color>(a?.backgroundColor, b?.backgroundColor, color),
      foregroundColor: l<Color>(a?.foregroundColor, b?.foregroundColor, color),
      iconColor: l<Color>(a?.iconColor, b?.iconColor, color),
      sideColor: l<Color>(a?.sideColor, b?.sideColor, color),
      overlayColor: l<Color>(a?.overlayColor, b?.overlayColor, color),
      side: l<BorderSide>(a?.side, b?.side, (x, y) => BorderSide.lerp(x, y, t)),
      shape: l<OutlinedBorder>(
        a?.shape,
        b?.shape,
        (x, y) => OutlinedBorder.lerp(x, y, t)!,
      ),
      borderRadius: l<BorderRadiusGeometry>(
        a?.borderRadius,
        b?.borderRadius,
        (x, y) => BorderRadiusGeometry.lerp(x, y, t)!,
      ),
      corners: t < .5 ? a?.corners : b?.corners,
      padding: l<EdgeInsetsGeometry>(
        a?.padding,
        b?.padding,
        (x, y) => EdgeInsetsGeometry.lerp(x, y, t)!,
      ),
      minimumSize: l<Size>(
        a?.minimumSize,
        b?.minimumSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      maximumSize: l<Size>(
        a?.maximumSize,
        b?.maximumSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      fixedSize: l<Size>(
        a?.fixedSize,
        b?.fixedSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      alignment: either<AlignmentGeometry>(
        a?.alignment,
        b?.alignment,
        (x, y) => AlignmentGeometry.lerp(x, y, t)!,
      ),
      textStyle: l<TextStyle>(
        a?.textStyle,
        b?.textStyle,
        (x, y) => TextStyle.lerp(x, y, t)!,
      ),
      iconSize: l<double>(
        a?.iconSize,
        b?.iconSize,
        (x, y) => lerpDouble(x, y, t)!,
      ),
      mouseCursor: t < .5 ? a?.mouseCursor : b?.mouseCursor,
      depth: l<double>(a?.depth, b?.depth, (x, y) => lerpDouble(x, y, t)!),
      shadows: l<List<BoxShadow>>(
        a?.shadows,
        b?.shadows,
        (x, y) => BoxShadow.lerpList(x, y, t)!,
      ),
      tapTargetSize: either<Size>(
        a?.tapTargetSize,
        b?.tapTargetSize,
        (x, y) => Size.lerp(x, y, t)!,
      ),
      motion: RawMotion.lerp(a?.motion, b?.motion, t),
      backgroundBuilder: t < .5 ? a?.backgroundBuilder : b?.backgroundBuilder,
      foregroundBuilder: t < .5 ? a?.foregroundBuilder : b?.foregroundBuilder,
      slots: {
        for (final key in {...?a?.slots.keys, ...?b?.slots.keys})
          key: WidgetStateProperty.resolveWith(
            (states) => key._lerp(
              a?.slots[key]?.resolve(states),
              b?.slots[key]?.resolve(states),
              t,
            ),
          ),
      },
    );
  }

  List<Object?> get _slots => [
    backgroundColor,
    foregroundColor,
    iconColor,
    sideColor,
    overlayColor,
    side,
    shape,
    borderRadius,
    corners,
    padding,
    minimumSize,
    maximumSize,
    fixedSize,
    alignment,
    textStyle,
    iconSize,
    mouseCursor,
    depth,
    shadows,
    tapTargetSize,
    motion,
    backgroundBuilder,
    foregroundBuilder,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is RawStyle &&
          listEquals(other._slots, _slots) &&
          mapEquals(other.slots, slots);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(_slots),
    Object.hashAllUnordered([
      for (final e in slots.entries) Object.hash(e.key, e.value),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    void add<T>(String name, WidgetStateProperty<T?>? value) => properties.add(
      DiagnosticsProperty<WidgetStateProperty<T?>>(
        name,
        value,
        defaultValue: null,
      ),
    );
    add('backgroundColor', backgroundColor);
    add('foregroundColor', foregroundColor);
    add('iconColor', iconColor);
    add('sideColor', sideColor);
    add('overlayColor', overlayColor);
    add('side', side);
    add('shape', shape);
    add('borderRadius', borderRadius);
    add('corners', corners);
    add('padding', padding);
    add('minimumSize', minimumSize);
    add('maximumSize', maximumSize);
    add('fixedSize', fixedSize);
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>(
        'alignment',
        alignment,
        defaultValue: null,
      ),
    );
    add('textStyle', textStyle);
    add('iconSize', iconSize);
    add('mouseCursor', mouseCursor);
    add('depth', depth);
    add('shadows', shadows);
    properties
      ..add(
        DiagnosticsProperty<Size>(
          'tapTargetSize',
          tapTargetSize,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<RawStyleWidgetBuilder>.has(
          'backgroundBuilder',
          backgroundBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawStyleWidgetBuilder>.has(
          'foregroundBuilder',
          foregroundBuilder,
        ),
      )
      ..add(
        IterableProperty<String>(
          'slots',
          slots.isEmpty ? null : [for (final key in slots.keys) key.name],
          defaultValue: null,
        ),
      );
  }
}

/// How a look tones one colour for a part's states: the fill, the ink and
/// the wash over it hovered, focused, pressed and disabled.
/// [RawStyle.from] reads it, so a look's `styleFrom` turns one colour an
/// app gives into every state in the look's own manner.
///
/// Two come with ui_core: [RawStateTones.layer], Material's state layer (a
/// wash of the ink over the face), and [RawStateTones.tone], steps of HCT
/// tone in the face itself. A look with a rule of its own (a ramp of
/// shades, a lift of light, a glaze) subclasses this.
///
/// ```dart
/// const RawStateTones.tone(
///   hovered: 3,
///   pressed: 6,
/// ).fill(const Color(0xFF2563EB), {WidgetState.pressed})
/// ```
///
/// {@category Styles & themes}
abstract class RawStateTones {
  /// For subclasses.
  const RawStateTones();

  /// Material's state layer: the face as given in every enabled state, a
  /// wash of the ink over it at [hovered] (8 %), [focused] (10 %) or
  /// [pressed] (10 %) of its alpha, pressed first, then hovered, then
  /// focused; disabled, the face at [disabledFill] (12 %) and the ink at
  /// [disabledForeground] (38 %) of their alpha.
  const factory RawStateTones.layer({
    double hovered,
    double focused,
    double pressed,
    double disabledFill,
    double disabledForeground,
  }) = _LayerTones;

  /// Steps of HCT tone in the face itself, toward its ink: a face of tone
  /// under 50 (light ink on it) lightens, any other darkens, by [hovered]
  /// (4), [focused] (6) or [pressed] (8) tones, the largest of the states
  /// it is in; no wash. Disabled, the face at [disabledFill] (12 %) and the
  /// ink at [disabledForeground] (38 %) of their alpha. Near tone 0 or 100
  /// a step stops at the end, so pressed may equal hovered.
  const factory RawStateTones.tone({
    double hovered,
    double focused,
    double pressed,
    double disabledFill,
    double disabledForeground,
  }) = _HctTones;

  /// The face at [states], from [base], its colour at rest.
  Color fill(Color base, Set<WidgetState> states);

  /// The ink (words, icons, a rim) at [states], from [base], its colour at
  /// rest.
  Color foreground(Color base, Set<WidgetState> states);

  /// The wash over the face at [states], from the ink [foreground]; null:
  /// none.
  Color? overlay(Color foreground, Set<WidgetState> states);
}

Color _alpha(Color color, double factor) =>
    color.withValues(alpha: color.a * factor);

final class _LayerTones extends RawStateTones {
  const _LayerTones({
    this.hovered = .08,
    this.focused = .10,
    this.pressed = .10,
    this.disabledFill = .12,
    this.disabledForeground = .38,
  });

  final double hovered, focused, pressed, disabledFill, disabledForeground;

  @override
  Color fill(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? _alpha(base, disabledFill) : base;

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? _alpha(base, disabledForeground)
      : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.pressed)) {
      return _alpha(foreground, pressed);
    }
    if (states.contains(WidgetState.hovered)) {
      return _alpha(foreground, hovered);
    }
    if (states.contains(WidgetState.focused)) {
      return _alpha(foreground, focused);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is _LayerTones &&
      other.hovered == hovered &&
      other.focused == focused &&
      other.pressed == pressed &&
      other.disabledFill == disabledFill &&
      other.disabledForeground == disabledForeground;

  @override
  int get hashCode =>
      Object.hash(hovered, focused, pressed, disabledFill, disabledForeground);

  @override
  String toString() =>
      'RawStateTones.layer($hovered, $focused, $pressed, $disabledFill, '
      '$disabledForeground)';
}

final class _HctTones extends RawStateTones {
  const _HctTones({
    this.hovered = 4,
    this.focused = 6,
    this.pressed = 8,
    this.disabledFill = .12,
    this.disabledForeground = .38,
  });

  final double hovered, focused, pressed, disabledFill, disabledForeground;

  @override
  Color fill(Color base, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return _alpha(base, disabledFill);
    }
    var step = 0.0;
    if (states.contains(WidgetState.hovered)) step = hovered;
    if (states.contains(WidgetState.focused) && focused > step) step = focused;
    if (states.contains(WidgetState.pressed) && pressed > step) step = pressed;
    if (step == 0) return base;
    final hct = Hct.fromInt(base.withValues(alpha: 1).toARGB32());
    final to = (hct.tone < 50 ? hct.tone + step : hct.tone - step).clamp(
      0.0,
      100.0,
    );
    return Color(Hct.from(hct.hue, hct.chroma, to).toInt())
        .withValues(alpha: base.a);
  }

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? _alpha(base, disabledForeground)
      : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;

  @override
  bool operator ==(Object other) =>
      other is _HctTones &&
      other.hovered == hovered &&
      other.focused == focused &&
      other.pressed == pressed &&
      other.disabledFill == disabledFill &&
      other.disabledForeground == disabledForeground;

  @override
  int get hashCode =>
      Object.hash(hovered, focused, pressed, disabledFill, disabledForeground);

  @override
  String toString() =>
      'RawStateTones.tone($hovered, $focused, $pressed, $disabledFill, '
      '$disabledForeground)';
}

/// A part's style layers read at its states: its own `style:`, then its
/// component theme (first wins). Each getter is the first layer's value for
/// [states], or null, so the part goes on to the theme-wide values and its
/// own default.
///
/// ```dart
/// final look = RawStyleOf([style, themed], states);
/// final fill = look.backgroundColor ?? const Color(0xFFFFFFFF);
/// ```
///
/// {@category Styles & themes}
@immutable
class RawStyleOf {
  /// The [layers] read at [states].
  const RawStyleOf(this.layers, this.states);

  /// The styles, first wins.
  final List<RawStyle?> layers;

  /// The part's states.
  final Set<WidgetState> states;

  T? _first<T>(WidgetStateProperty<T?>? Function(RawStyle s) slot) =>
      RawStyle.first(layers, slot, states);

  T? _given<T>(T? Function(RawStyle s) slot) {
    for (final layer in layers) {
      if (layer == null) continue;
      final value = slot(layer);
      if (value != null) return value;
    }
    return null;
  }

  /// The face.
  Color? get backgroundColor => _first((s) => s.backgroundColor);

  /// The words and icons.
  Color? get foregroundColor => _first((s) => s.foregroundColor);

  /// An icon's colour; null: [foregroundColor]'s.
  Color? get iconColor => _first((s) => s.iconColor);

  /// The rim's colour.
  Color? get sideColor => _first((s) => s.sideColor);

  /// The old name of [backgroundColor].
  @Deprecated('Use backgroundColor. This was renamed in ui_core 3.1.0.')
  Color? get fill => backgroundColor;

  /// The old name of [foregroundColor].
  @Deprecated('Use foregroundColor. This was renamed in ui_core 3.1.0.')
  Color? get foreground => foregroundColor;

  /// The old name of [sideColor].
  @Deprecated('Use sideColor. This was renamed in ui_core 3.1.0.')
  Color? get edge => sideColor;

  /// The old name of [overlayColor].
  @Deprecated('Use overlayColor. This was renamed in ui_core 3.1.0.')
  WidgetStateProperty<Color?>? get overlay => overlayColor;

  /// The whole rim.
  BorderSide? get side => _first((s) => s.side);

  /// The outline.
  OutlinedBorder? get shape => _first((s) => s.shape);

  /// Each corner's radius, in the look's corner style.
  BorderRadiusGeometry? get borderRadius => _first((s) => s.borderRadius);

  /// The step each corner takes.
  RawCorners? get corners => _first((s) => s.corners);

  /// The room inside, resolved for [direction].
  EdgeInsets? padding(TextDirection direction) =>
      _first((s) => s.padding)?.resolve(direction);

  /// The least size of the face.
  Size? get minimumSize => _first((s) => s.minimumSize);

  /// The most size of the face.
  Size? get maximumSize => _first((s) => s.maximumSize);

  /// The face's size.
  Size? get fixedSize => _first((s) => s.fixedSize);

  /// Where the content stands in the face.
  AlignmentGeometry? get alignment => _given((s) => s.alignment);

  /// The words' style.
  TextStyle? get textStyle => _first((s) => s.textStyle);

  /// An icon's size.
  double? get iconSize => _first((s) => s.iconSize);

  /// The cursor.
  MouseCursor? get mouseCursor => _first((s) => s.mouseCursor);

  /// The look's own relief, as a multiple of its design.
  double? get depth => _first((s) => s.depth);

  /// Raw shadows, which win over [depth].
  List<BoxShadow>? get shadows => _first((s) => s.shadows);

  /// The least tap area.
  Size? get tapTargetSize => _given((s) => s.tapTargetSize);

  /// How the part moves.
  RawMotion? get motion => _given((s) => s.motion);

  /// Drawn under the content.
  RawStyleWidgetBuilder? get backgroundBuilder =>
      _given((s) => s.backgroundBuilder);

  /// Drawn over the content.
  RawStyleWidgetBuilder? get foregroundBuilder =>
      _given((s) => s.foregroundBuilder);

  /// A look's own slot [key]: the first layer's value for [states].
  T? slot<T>(RawStyleSlot<T> key) =>
      key._cast(RawStyle.first(layers, (s) => s.slots[key], states));

  /// The overlay for any states, as a press reads it for its wash; null
  /// when no layer has one.
  WidgetStateProperty<Color?>? get overlayColor =>
      layers.any((l) => l?.overlayColor != null)
      ? WidgetStateProperty.resolveWith(
          (states) => RawStyle.first(layers, (s) => s.overlayColor, states),
        )
      : null;

  /// The same layers at other [states].
  RawStyleOf at(Set<WidgetState> states) => RawStyleOf(layers, states);

  /// The shape for any states, as a press reads it for its ring and wash;
  /// [fallback] when no layer gives one.
  WidgetStateProperty<OutlinedBorder?> shapes(OutlinedBorder? fallback) =>
      WidgetStateProperty.resolveWith((states) => at(states).shape ?? fallback);

  /// The values resolved at [states], as one style, so a grouped part can
  /// hand its states to a part inside it (a list row's checkbox drawn as the
  /// row is pressed).
  RawStyle freeze() {
    WidgetStateProperty<T?>? fixed<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll(value);
    return RawStyle(
      backgroundColor: fixed(backgroundColor),
      foregroundColor: fixed(foregroundColor),
      iconColor: fixed(iconColor),
      sideColor: fixed(sideColor),
      overlayColor: fixed(_first((s) => s.overlayColor)),
      side: fixed(side),
      shape: fixed(shape),
      borderRadius: fixed(borderRadius),
      corners: fixed(corners),
      padding: fixed(_first((s) => s.padding)),
      minimumSize: fixed(minimumSize),
      maximumSize: fixed(maximumSize),
      fixedSize: fixed(fixedSize),
      alignment: alignment,
      textStyle: fixed(textStyle),
      iconSize: fixed(iconSize),
      mouseCursor: fixed(mouseCursor),
      depth: fixed(depth),
      shadows: fixed(shadows),
      tapTargetSize: tapTargetSize,
      motion: motion,
      backgroundBuilder: backgroundBuilder,
      foregroundBuilder: foregroundBuilder,
      slots: {
        for (final key in {for (final l in layers) ...?l?.slots.keys})
          if (RawStyle.first(layers, (s) => s.slots[key], states)
              case final value?)
            key: WidgetStatePropertyAll<Object?>(value),
      },
    );
  }
}
