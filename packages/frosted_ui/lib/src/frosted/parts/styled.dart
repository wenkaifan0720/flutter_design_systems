import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corner.dart';

/// A part's style layers read at its states: its own `style:`, then its
/// component theme's ([FrostedComponentThemes]), the first value of each
/// slot winning; a slot neither sets returns null, and the part falls back
/// to the theme's knobs and then the look's own. Plumbing of the components.
@immutable
class FrostedStyleLayers {
  /// The layers of [own] over [theme], read at [states]; [look], the theme
  /// a style's `corners` are drawn in (none drawn without it).
  const FrostedStyleLayers(
    this.own,
    this.theme, [
    this.states = const <WidgetState>{},
    this.look,
  ]);

  /// The widget's own style.
  final FrostedStyle? own;

  /// The part's component theme.
  final FrostedStyle theme;

  /// The states the slots resolve against.
  final Set<WidgetState> states;

  /// The theme a style's `corners` are drawn in: its scale and Frosted's
  /// limits.
  final FrostedThemeData? look;

  /// These layers read at [states].
  FrostedStyleLayers at(Set<WidgetState> states) =>
      FrostedStyleLayers(own, theme, states, look);

  /// Whether neither layer sets a slot.
  bool get isEmpty => (own?.isEmpty ?? true) && theme.isEmpty;

  T? _first<T>(WidgetStateProperty<T?>? Function(FrostedStyle style) slot) =>
      FrostedStyle.first([own, theme], slot, states);

  /// The surface's fill.
  Color? get fill => _first((s) => s.backgroundColor);

  /// The text's, glyphs' or mark's colour.
  Color? get foreground => _first((s) => s.foregroundColor);

  /// The edge's colour.
  Color? get edge => _first((s) => s.sideColor);

  /// The overlay on the surface.
  Color? get overlay => _first((s) => s.overlayColor);

  /// The whole edge.
  BorderSide? get side => _first((s) => s.side);

  /// The outline the style gives (its `shape`), as given.
  OutlinedBorder? get shape => _first((s) => s.shape);

  /// The corner radii the style gives (its `borderRadius`).
  BorderRadiusGeometry? get borderRadius => _first((s) => s.borderRadius);

  /// The outline an app draws the part to: its [shape], else a rounded
  /// rectangle of its [borderRadius], else null.
  OutlinedBorder? get outline {
    final s = shape;
    if (s != null) return s;
    final r = borderRadius;
    return r == null ? null : RoundedRectangleBorder(borderRadius: r);
  }

  /// The shadows the style gives, in place of the part's own.
  List<BoxShadow>? get shadows => _first((s) => s.shadows);

  /// The relief the style asks of the look (its `depth`): 1 the design, 0
  /// flat.
  double? get depth => _first((s) => s.depth);

  /// The shadows a surface whose own are [look] draws: the style's [shadows]
  /// as given, else [look] at the style's [depth] ([frostedAtDepth]), else
  /// [look].
  List<BoxShadow> lift(List<BoxShadow> look) {
    final d = depth;
    return shadows ?? (d == null ? look : frostedAtDepth(look, d));
  }

  /// The corners the style gives (its `corners`), each its own step.
  RawCorners? get corners => _first((s) => s.corners);

  /// The outline an app gives a part whose own outline is [knob] (a
  /// [FrostedCorners] outline, or a stadium), [own] its radius where the
  /// part's differs from [knob]'s: the style's [shape], as given; else the
  /// style's [corners] over the part's own (each corner it leaves out keeps
  /// the part's), drawn as given in
  /// [look]'s scale, start and end following the reading direction; else
  /// null.
  ///
  /// A piece of a strip of them (a segment, the plate sliding under it)
  /// takes only the corners on the strip's ends: the start ones where it
  /// [starts] the strip, the end ones where it [ends] it; the joins keep the
  /// piece's own.
  OutlinedBorder? given(
    OutlinedBorder knob, {
    double? own,
    bool starts = true,
    bool ends = true,
  }) {
    final given = outline;
    if (given != null) return given;
    final t = look;
    final override = _sides(corners, starts: starts, ends: ends);
    if (override == null || override.isEmpty || t == null) return null;
    final step = frostedStepOf(knob);
    final scale = t.shapeScheme.corners;
    final at = own ?? t.corner(step, frostedCornerOf(knob) ?? 0);
    return _at(scale, step, at).borderOf(_held(override, step));
  }

  /// The outline of a piece standing [by] inside a part this style cuts
  /// ([knob] the part's own outline; [own] the piece's own corner), as a
  /// menu's row stands in its menu or a chosen plate in its strip, so the two
  /// run concentric: the style's shape or radius ([outline]) [by] less on
  /// every corner on the piece's sides ([tops], [bottoms], [starts], [ends],
  /// start and end read in [direction]), never below square; else each corner
  /// the style gives ([corners]) on those sides, [by] less. The piece keeps
  /// its own corner ([own]) on the other sides. A stadium or circle gives a
  /// piece [height] tall half its height. Null where the style gives none
  /// (the piece keeps the look's own outline).
  OutlinedBorder? within(
    OutlinedBorder knob, {
    required double own,
    required double by,
    bool tops = true,
    bool bottoms = true,
    bool starts = true,
    bool ends = true,
    double? height,
    TextDirection direction = TextDirection.ltr,
  }) {
    final t = look;
    final given = outline;
    if (given != null) {
      return _nestedIn(
        given,
        by: by,
        own: own,
        height: height,
        direction: direction,
        tops: tops,
        bottoms: bottoms,
        starts: starts,
        ends: ends,
      );
    }
    if (t == null) return null;
    final override = _sides(
      corners,
      tops: tops,
      bottoms: bottoms,
      starts: starts,
      ends: ends,
    );
    if (override == null || override.isEmpty) return null;
    final step = frostedStepOf(knob);
    final s = t.shapeScheme.corners;
    double less(double r) => math.max(0, r - by);
    final inner = s.copyWith(
      extraSmall: less(s.extraSmall),
      small: less(s.small),
      medium: less(s.medium),
      large: less(s.large),
      extraLarge: less(s.extraLarge),
    );
    return _at(inner, step, own).borderOf(_held(override, step));
  }

  // [given] [by] less on the named sides' corners, [own] on the others; its
  // side left to the piece.
  static OutlinedBorder? _nestedIn(
    OutlinedBorder given, {
    required double by,
    required double own,
    required double? height,
    required TextDirection direction,
    required bool tops,
    required bool bottoms,
    required bool starts,
    required bool ends,
  }) {
    final all = tops && bottoms && starts && ends;
    if (all) return around(given, -by)?.copyWith(side: BorderSide.none);
    final BorderRadius radii;
    switch (given) {
      case RoundedRectangleBorder(:final borderRadius) ||
          RoundedSuperellipseBorder(:final borderRadius) ||
          BeveledRectangleBorder(:final borderRadius) ||
          ContinuousRectangleBorder(:final borderRadius):
        radii = borderRadius.resolve(direction);
      case StadiumBorder() || CircleBorder() when height != null:
        radii = BorderRadius.circular(height / 2 + by);
      default:
        // An outline drawn otherwise (an app's own border): the piece keeps
        // its own.
        return null;
    }
    final lefts = direction == TextDirection.ltr ? starts : ends;
    final rights = direction == TextDirection.ltr ? ends : starts;
    final mine = Radius.circular(own);
    // A square corner stays square.
    Radius less(Radius r) => Radius.elliptical(
      r.x == 0 ? 0 : math.max(0, r.x - by),
      r.y == 0 ? 0 : math.max(0, r.y - by),
    );
    Radius at(Radius r, bool side, bool edge) => side && edge ? less(r) : mine;
    final mixed = BorderRadius.only(
      topLeft: at(radii.topLeft, tops, lefts),
      topRight: at(radii.topRight, tops, rights),
      bottomLeft: at(radii.bottomLeft, bottoms, lefts),
      bottomRight: at(radii.bottomRight, bottoms, rights),
    );
    return switch (given) {
      RoundedSuperellipseBorder() => RoundedSuperellipseBorder(
        borderRadius: mixed,
      ),
      BeveledRectangleBorder() => BeveledRectangleBorder(borderRadius: mixed),
      ContinuousRectangleBorder() => ContinuousRectangleBorder(
        borderRadius: mixed,
      ),
      _ => RoundedRectangleBorder(borderRadius: mixed),
    };
  }

  // [given] over [step] on every corner it leaves out, drawn as given.
  static RawCorners _held(RawCorners given, RawCorner step) =>
      given.over(RawCorners.all(step));

  // [scale] with [step] at [at]: a part's own corner where it is not its
  // step's.
  static RawCornerScale _at(RawCornerScale scale, RawCorner step, double at) =>
      switch (step) {
        RawCorner.extraSmall => scale.copyWith(extraSmall: at),
        RawCorner.small => scale.copyWith(small: at),
        RawCorner.medium => scale.copyWith(medium: at),
        RawCorner.large => scale.copyWith(large: at),
        RawCorner.extraLarge => scale.copyWith(extraLarge: at),
        RawCorner.none || RawCorner.full => scale,
      };

  // The corners of [c] on the sides named, the others left to the part.
  static RawCorners? _sides(
    RawCorners? c, {
    bool starts = true,
    bool ends = true,
    bool tops = true,
    bool bottoms = true,
  }) => c == null
      ? null
      : RawCorners(
          topStart: starts && tops ? c.topStart : null,
          topEnd: ends && tops ? c.topEnd : null,
          bottomStart: starts && bottoms ? c.bottomStart : null,
          bottomEnd: ends && bottoms ? c.bottomEnd : null,
        );

  /// The space inside the surface.
  EdgeInsetsGeometry? get padding => _first((s) => s.padding);

  /// The surface's least size.
  Size? get minimumSize => _first((s) => s.minimumSize);

  /// The surface's own size.
  Size? get fixedSize => _first((s) => s.fixedSize);

  /// The surface's largest size.
  Size? get maximumSize => _first((s) => s.maximumSize);

  /// The text's style.
  TextStyle? get textStyle => _first((s) => s.textStyle);

  /// The glyphs' size.
  double? get iconSize => _first((s) => s.iconSize);

  /// The outline the part is cut to: the style's, else [knob] (the look's
  /// corner the part reads, a [FrostedCorners] outline). Null for a stadium, which the
  /// part draws round by its own height as the look does.
  OutlinedBorder? cut(OutlinedBorder knob, {bool corners = true}) {
    final shape = (corners ? given(knob) : outline) ?? knob;
    return shape is StadiumBorder ? null : shape;
  }

  /// [knob] (a [FrostedCorners] outline) as [t]'s shapes move it
  /// ([FrostedThemeData.corner]): its corner at its step of [t]'s scale.
  static OutlinedBorder moved(FrostedThemeData t, OutlinedBorder knob) {
    final r = frostedCornerOf(knob);
    if (r == null || knob is! RoundedRectangleBorder) return knob;
    return knob.copyWith(
      borderRadius: BorderRadius.circular(t.corner(frostedStepOf(knob), r)),
    );
  }

  /// [FrostedCorners.medium]'s and [FrostedCorners.large]'s radii: what a
  /// surface's own corner is measured from.
  static const double stockMedium = 18, stockLarge = 22;

  /// The outline a surface the look rounds to [look] is cut to, and the
  /// radius it draws: the style's shape; else [step]'s kind of corner (a
  /// [FrostedCorners] outline), moved as far from [look] as the step stands
  /// from [stock], so a surface keeps the look's own corner. A rounded step is drawn as a
  /// radius (a null outline).
  (OutlinedBorder?, double) surface(
    OutlinedBorder step,
    double stock,
    double look,
  ) {
    final own = outline;
    if (own != null) return (own, radiusOf(own, 0, look));
    final cornered = given(step, own: look);
    if (cornered != null) return (cornered, look);
    final r = frostedCornerOf(step);
    if (r == null) return (step, look);
    final at = math.max(0.0, look + r - stock);
    final corners = BorderRadius.circular(at);
    return switch (step) {
      RoundedRectangleBorder() => (null, at),
      final RoundedSuperellipseBorder b => (
        b.copyWith(borderRadius: corners),
        at,
      ),
      final BeveledRectangleBorder b => (b.copyWith(borderRadius: corners), at),
      final ContinuousRectangleBorder b => (
        b.copyWith(borderRadius: corners * 2.3),
        at,
      ),
      _ => (step, at),
    };
  }

  /// The corner radius [cut] gives a surface of [height], for what draws a
  /// radius (a focus ring, a clip); [look] when it gives none.
  static double radiusOf(OutlinedBorder? cut, double height, double look) =>
      switch (cut) {
        null => look,
        RoundedRectangleBorder(:final borderRadius) ||
        RoundedSuperellipseBorder(:final borderRadius) ||
        BeveledRectangleBorder(
          :final borderRadius,
        ) => borderRadius.resolve(TextDirection.ltr).topLeft.x,
        StadiumBorder() || CircleBorder() => height / 2,
        _ => look,
      };

  /// [cut] grown by [by] all round (shrunk when [by] is negative, its
  /// corners no less than square), for the part that holds a surface cut to it
  /// (a strip round its segments, a knob inside its track), so the two run
  /// concentric; null stays null.
  static OutlinedBorder? around(OutlinedBorder? cut, double by) {
    BorderRadiusGeometry grow(BorderRadiusGeometry radius) {
      final r = radius.resolve(TextDirection.ltr);
      // A square corner stays square.
      double move(double r) => r == 0 ? 0 : math.max(0, r + by);
      Radius moved(Radius x) => Radius.elliptical(move(x.x), move(x.y));
      return BorderRadius.only(
        topLeft: moved(r.topLeft),
        topRight: moved(r.topRight),
        bottomLeft: moved(r.bottomLeft),
        bottomRight: moved(r.bottomRight),
      );
    }

    return switch (cut) {
      null => null,
      final RoundedRectangleBorder b => b.copyWith(
        borderRadius: grow(b.borderRadius),
      ),
      final RoundedSuperellipseBorder b => b.copyWith(
        borderRadius: grow(b.borderRadius),
      ),
      final BeveledRectangleBorder b => b.copyWith(
        borderRadius: grow(b.borderRadius),
      ),
      // An app's corners: concentric as ui_core draws them, a square corner
      // staying square.
      final RawCornerBorder b => b.outset(EdgeInsets.all(by)),
      _ => cut,
    };
  }

  /// The edge's colour and widths: the [side]'s when set (none when its
  /// style is none or its width 0), else [edge] or [look] at [width].
  (Color?, EdgeInsets) edgeOf(Color? look, double width) {
    final side = this.side;
    if (side != null) {
      return side.style == BorderStyle.none || side.width <= 0
          ? (null, EdgeInsets.zero)
          : (side.color, EdgeInsets.all(side.width));
    }
    return (edge ?? look, EdgeInsets.all(width));
  }

  /// [look] in the [foreground] colour and with the [textStyle] merged over
  /// it.
  TextStyle resolveTextStyle(TextStyle look) {
    final ink = foreground;
    final own = textStyle;
    final coloured = ink == null ? look : look.copyWith(color: ink);
    return own == null ? coloured : coloured.merge(own);
  }

  /// The same as [resolveTextStyle].
  @Deprecated('Use resolveTextStyle. This was deprecated in frosted_ui 4.1.0.')
  TextStyle words(TextStyle look) => resolveTextStyle(look);

  /// [child] in the space the style gives it, as Flutter's ButtonStyle
  /// sizes a button: its [fixedSize], else at least its [minimumSize] and at
  /// most its [maximumSize]; a dimension of [double.infinity] in [fixedSize]
  /// leaves that one to the others. The touch target round a control keeps
  /// its own minimum (40) whatever the space.
  Widget sized(Widget child) {
    final constraints = sizeConstraints;
    if (constraints == null) return child;
    return ConstrainedBox(constraints: constraints, child: child);
  }

  /// The constraints [sized] lays a part out in, or null where the style
  /// gives no size.
  BoxConstraints? get sizeConstraints {
    final fixed = fixedSize;
    final least = minimumSize;
    final most = maximumSize;
    if (fixed == null && least == null && most == null) return null;
    double? fixedOf(double? v) => v == null || v.isInfinite ? null : v;
    final fw = fixedOf(fixed?.width), fh = fixedOf(fixed?.height);
    return BoxConstraints(
      minWidth: fw ?? least?.width ?? 0,
      minHeight: fh ?? least?.height ?? 0,
      maxWidth: fw ?? most?.width ?? double.infinity,
      maxHeight: fh ?? most?.height ?? double.infinity,
    );
  }

  /// A control's surface height: the style's [fixedSize] height, else its
  /// [minimumSize] height (as Flutter's ButtonStyle sizes a button), else
  /// [look]; no taller than its [maximumSize] height.
  double heightOr(double look) {
    final fixed = fixedSize?.height;
    var h = fixed != null && fixed.isFinite
        ? fixed
        : minimumSize?.height ?? look;
    final most = maximumSize?.height;
    if (most != null) h = math.min(h, most);
    return h;
  }

  /// The space a field's well stands in: the style's [fixedSize], else at
  /// least its [minimumSize] (else [minHeight] tall) and at most its
  /// [maximumSize]; a well grows with larger text inside it.
  BoxConstraints constraintsOr(double minHeight) {
    double? finite(double? v) => v == null || v.isInfinite ? null : v;
    final fw = finite(fixedSize?.width), fh = finite(fixedSize?.height);
    final least = minimumSize, most = maximumSize;
    final maxWidth = fw ?? most?.width ?? double.infinity;
    final maxHeight = fh ?? most?.height ?? double.infinity;
    // A maximum under the look's least height lowers the least to it.
    return BoxConstraints(
      minWidth: math.min(fw ?? least?.width ?? 0, maxWidth),
      maxWidth: maxWidth,
      minHeight: math.min(fh ?? least?.height ?? minHeight, maxHeight),
      maxHeight: maxHeight,
    );
  }

  /// The same as [constraintsOr].
  @Deprecated('Use constraintsOr. This was deprecated in frosted_ui 4.1.0.')
  BoxConstraints roomOr(double minHeight) => constraintsOr(minHeight);

  /// The space inside the surface the style gives, read in [direction].
  EdgeInsets? paddingIn(TextDirection direction) =>
      _first((s) => s.padding)?.resolve(direction);
}

/// What a part's style asks of the text and glyphs inside it, handed down
/// by [FrostedStyled]: words a part sets in a slot (an app's own widgets
/// among them) take [textStyle] over their own type and text colour. Null fields ask
/// nothing.
typedef FrostedPartContentStyle = FrostedPartInk;

/// The same as [FrostedPartContentStyle], under its old name.
@Deprecated(
  'Use FrostedPartContentStyle. This was deprecated in frosted_ui 4.1.0.',
)
class FrostedPartInk extends InheritedWidget {
  /// Asks [textStyle], [iconColor] and [iconSize] of the text and glyphs in
  /// [child].
  const FrostedPartInk({
    super.key,
    TextStyle? textStyle,
    @Deprecated('Use textStyle. This was deprecated in frosted_ui 4.1.0.')
    TextStyle? words,
    this.iconColor,
    this.iconSize,
    required super.child,
  }) : textStyle = textStyle ?? words;

  /// The text's style over their own: its colour the style's foreground.
  final TextStyle? textStyle;

  /// The same as [textStyle].
  @Deprecated('Use textStyle. This was deprecated in frosted_ui 4.1.0.')
  TextStyle? get words => textStyle;

  /// The glyphs' colour.
  final Color? iconColor;

  /// The glyphs' size.
  final double? iconSize;

  /// What the nearest styled part asks, or null where no style above set
  /// any.
  static FrostedPartContentStyle? maybeOf(BuildContext context) {
    final ink = context
        .dependOnInheritedWidgetOfExactType<FrostedPartContentStyle>();
    if (ink == null ||
        ink.textStyle == null &&
            ink.iconColor == null &&
            ink.iconSize == null) {
      return null;
    }
    return ink;
  }

  /// [look] with what the nearest styled part asks of its text over it.
  static TextStyle textStyleOf(BuildContext context, TextStyle look) {
    final asked = maybeOf(context)?.textStyle;
    return asked == null ? look : look.merge(asked);
  }

  /// The same as [textStyleOf].
  @Deprecated('Use textStyleOf. This was deprecated in frosted_ui 4.1.0.')
  static TextStyle wordsOf(BuildContext context, TextStyle look) =>
      textStyleOf(context, look);

  @override
  bool updateShouldNotify(FrostedPartContentStyle oldWidget) =>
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

/// A part's `style:` and component theme where the part hands them to no
/// surface of its own: [layers] in order (the part's style, then its component
/// theme), read at [states], drawn round [child]. Its slots:
///
/// | slot | what it sets |
/// |---|---|
/// | `fill` | a plate under the whole part |
/// | `side`, `edge` | the plate's edge (`edge` a hairline) |
/// | `shape`, `borderRadius`, `corners` | the plate's outline (square unless given; `corners` in the theme's scale) |
/// | `shadows` | the plate's shadows |
/// | `padding` | space between the plate and the part |
/// | `minimumSize`, `maximumSize`, `fixedSize` | the space the whole part stands in |
/// | `foreground`, `textStyle`, `iconColor`, `iconSize` | the part's words and glyphs that take the ambient style, and an app's own widgets in its slots |
///
/// A part that draws a surface of its own builds [FrostedStyled.isSurface]: the
/// style's `fill`, `overlay`, `edge`, `side`, `shape`, `borderRadius`,
/// `corners`, `shadows` and `padding` go to its outermost surface (each
/// [FrostedGlass] with no surface of the part above it, surfaces side by side each
/// taking them) in place of the surface's own, as Flutter's style replaces a
/// button's; no plate is drawn.
///
/// Empty layers build [child] as it is, so an untouched part draws as it
/// did.
///
/// ```dart
/// FrostedStyled(layers: [FrostedStyle(backgroundColor: WidgetStatePropertyAll(Color(0x143A5BD9)))], child: Text('Draft'))
/// ```
class FrostedStyled extends StatelessWidget {
  /// [child] in [layers].
  const FrostedStyled({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  }) : isSurface = false;

  /// [child], a part that draws a surface of its own, in [layers]: the
  /// surface slots go to its outermost surface ([FrostedPartSurface]), the
  /// padding, text and icons as [FrostedStyled]'s.
  const FrostedStyled.surface({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  }) : isSurface = true;

  /// The same as [FrostedStyled.surface].
  @Deprecated(
    'Use FrostedStyled.surface. This was deprecated in frosted_ui 4.1.0.',
  )
  const FrostedStyled.face({
    super.key,
    required this.layers,
    required this.child,
    this.states = const <WidgetState>{},
  }) : isSurface = true;

  /// Whether the surface slots go to the part's own outermost surface rather than
  /// a plate round it.
  final bool isSurface;

  /// The same as [isSurface].
  @Deprecated('Use isSurface. This was deprecated in frosted_ui 4.1.0.')
  bool get face => isSurface;

  /// The part's style, then its component theme.
  final List<FrostedStyle?> layers;

  /// The states the slots are read at.
  final Set<WidgetState> states;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // A part inside one whose style goes to its faces keeps its own faces.
    final inner = FrostedPartSurface.offeredTo(context) != null;
    final built = _build(context);
    return inner ? FrostedPartSurface.taken(child: built) : built;
  }

  Widget _build(BuildContext context) {
    if (layers.every((l) => l == null || l.isEmpty)) {
      // A part inside a styled one sets its own words as it does unstyled.
      return FrostedPartContentStyle.maybeOf(context) == null
          ? child
          : FrostedPartContentStyle(child: child);
    }
    final t = context.frostedTheme;
    final look = FrostedStyleOf(layers, states);
    Widget out = child;
    final ink = look.foregroundColor;
    final words = look.textStyle;
    final glyph = look.iconColor ?? ink;
    final size = look.iconSize;
    final asked = ink == null && words == null
        ? null
        : (words ?? const TextStyle()).copyWith(color: ink);
    out = FrostedPartContentStyle(
      textStyle: asked,
      iconColor: glyph,
      iconSize: size,
      child: out,
    );
    if (asked != null) out = DefaultTextStyle.merge(style: asked, child: out);
    if (glyph != null || size != null) {
      out = IconTheme.merge(
        data: IconThemeData(color: glyph, size: size),
        child: out,
      );
    }
    final direction = Directionality.of(context);
    final padding = look.padding(direction);
    final depth = look.depth;
    if (isSurface) {
      final radius = look.borderRadius;
      out = FrostedPartSurface(
        fill: look.backgroundColor,
        overlay: FrostedStyle.first(layers, (s) => s.overlayColor, states),
        edge: look.sideColor,
        side: look.side,
        shape: look.shape,
        borderRadius: radius,
        corners: look.corners,
        shadows: look.shadows,
        depth: depth,
        padding: padding,
        child: out,
      );
    } else {
      // The part's own outermost faces take the relief the style asks.
      if (depth != null) out = FrostedPartSurface(depth: depth, child: out);
      if (padding != null) out = Padding(padding: padding, child: out);
    }
    final fill = isSurface ? null : look.backgroundColor;
    final edge = look.sideColor;
    final side = isSurface
        ? null
        : look.side ?? (edge == null ? null : BorderSide(color: edge));
    final corners = isSurface ? null : look.corners;
    final radius = isSurface ? null : look.borderRadius;
    final shape = isSurface
        ? null
        : look.shape ??
              (radius != null
                  ? RoundedRectangleBorder(borderRadius: radius)
                  : corners == null
                  ? null
                  : t.shapeScheme.corners.borderOf(corners));
    final shadows = isSurface ? null : look.shadows;
    if (fill != null || side != null || shape != null || shadows != null) {
      final outline = shape ?? const RoundedRectangleBorder();
      out = DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shadows: shadows,
          shape: side == null ? outline : outline.copyWith(side: side),
        ),
        child: out,
      );
    }
    final fixed = look.fixedSize;
    final least = look.minimumSize;
    final most = look.maximumSize;
    if (fixed != null || least != null || most != null) {
      out = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: fixed?.width ?? least?.width ?? 0,
          minHeight: fixed?.height ?? least?.height ?? 0,
          maxWidth: fixed?.width ?? most?.width ?? double.infinity,
          maxHeight: fixed?.height ?? most?.height ?? double.infinity,
        ),
        child: out,
      );
    }
    return out;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedStyle?>('layers', layers))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('isSurface', value: isSurface, ifTrue: 'surface'));
  }
}

/// [shadows] at [depth], Frosted's relief: 1 draws them as designed, 0
/// draws none (flat); between the two each fades toward nothing, and past 1
/// each falls further, its offset and blur scaled by [depth].
List<BoxShadow> frostedAtDepth(List<BoxShadow> shadows, double depth) {
  if (depth <= 0) return const <BoxShadow>[];
  if (depth == 1) return shadows;
  return [
    for (final s in shadows)
      depth < 1
          ? s.copyWith(color: s.color.withValues(alpha: s.color.a * depth))
          : s.copyWith(
              offset: s.offset * depth,
              blurRadius: s.blurRadius * depth,
            ),
  ];
}

/// A styled part's surface slots handed to its outermost surface
/// ([FrostedStyled.isSurface]): each [FrostedGlass] under it with no surface of the
/// part above it draws [fill], [overlay], the edge ([side], else [edge]),
/// the outline ([shape], else [borderRadius], else [corners] in the theme's
/// scale), [shadows] and [padding] in place of its own; a null one keeps the
/// surface's. The surfaces inside it draw as their own. Plumbing of the
/// components.
typedef FrostedPartSurface = FrostedPartFace;

/// The same as [FrostedPartSurface], under its old name.
@Deprecated('Use FrostedPartSurface. This was deprecated in frosted_ui 4.1.0.')
class FrostedPartFace extends InheritedWidget {
  /// Hands the surface slots to the outermost surfaces in [child].
  const FrostedPartFace({
    super.key,
    this.fill,
    this.overlay,
    this.edge,
    this.side,
    this.shape,
    this.borderRadius,
    this.corners,
    this.shadows,
    this.depth,
    this.padding,
    required super.child,
  }) : taken = false;

  /// Marks the surfaces in [child] as inside a surface that took the slots.
  const FrostedPartFace.taken({super.key, required super.child})
    : fill = null,
      overlay = null,
      edge = null,
      side = null,
      shape = null,
      borderRadius = null,
      corners = null,
      shadows = null,
      depth = null,
      padding = null,
      taken = true;

  /// The surface's fill.
  final Color? fill;

  /// An overlay on the surface.
  final Color? overlay;

  /// The edge's colour, at the surface's own width.
  final Color? edge;

  /// The whole edge.
  final BorderSide? side;

  /// The outline.
  final OutlinedBorder? shape;

  /// The outline's corner radii, when no [shape].
  final BorderRadiusGeometry? borderRadius;

  /// The outline's corners in the theme's scale, when no [shape] or
  /// [borderRadius].
  final RawCorners? corners;

  /// The shadows.
  final List<BoxShadow>? shadows;

  /// The surface's own shadows at this relief, when no [shadows]
  /// ([frostedAtDepth]).
  final double? depth;

  /// The space inside the surface.
  final EdgeInsets? padding;

  /// Whether a surface above has taken the slots.
  final bool taken;

  /// The slots for the surface at [context], or null where none are handed
  /// down or a surface of the part above took them.
  static FrostedPartSurface? offeredTo(BuildContext context) {
    final f = context.dependOnInheritedWidgetOfExactType<FrostedPartSurface>();
    return f == null || f.taken ? null : f;
  }

  /// The outline these slots give, in [t]'s scale; null keeps the surface's.
  OutlinedBorder? outlineIn(FrostedThemeData t) {
    if (shape case final s?) return s;
    if (borderRadius case final r?) {
      return RoundedRectangleBorder(borderRadius: r);
    }
    if (corners case final c?) return t.shapeScheme.corners.borderOf(c);
    return null;
  }

  @override
  bool updateShouldNotify(FrostedPartSurface oldWidget) =>
      taken != oldWidget.taken ||
      fill != oldWidget.fill ||
      overlay != oldWidget.overlay ||
      edge != oldWidget.edge ||
      side != oldWidget.side ||
      shape != oldWidget.shape ||
      borderRadius != oldWidget.borderRadius ||
      corners != oldWidget.corners ||
      !listEquals(shadows, oldWidget.shadows) ||
      depth != oldWidget.depth ||
      padding != oldWidget.padding;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('taken', value: taken, ifTrue: 'taken'))
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(ColorProperty('overlay', overlay, defaultValue: null))
      ..add(ColorProperty('edge', edge, defaultValue: null))
      ..add(DiagnosticsProperty<BorderSide>('side', side, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawCorners>('corners', corners, defaultValue: null),
      )
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsets>('padding', padding, defaultValue: null),
      );
  }
}

/// How far an app's [side] stands into the surface it edges, pushing the
/// surface's content in: its width, none for no side.
double frostedSideWidth(BorderSide? side) =>
    side == null || side.style == BorderStyle.none ? 0 : side.width;

/// The outline an app's style gives the fills inside a frame (a menu's or a
/// palette's rows, a strip's chosen plate), concentric with the frame's: its
/// outline less the space round them ([FrostedStyleLayers.within]). A frame
/// an app styled publishes it round its content; a fill reads it with [of]
/// and keeps its own outline where there is none. A shape set on the fill's
/// own style wins over it.
class FrostedNested extends InheritedWidget {
  /// [outline] for the fills in [child].
  const FrostedNested({super.key, required this.outline, required super.child});

  /// The fills' outline; null keeps their own.
  final OutlinedBorder? outline;

  /// The outline the nearest frame gives its fills, or null.
  static OutlinedBorder? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedNested>()?.outline;

  /// [child] with the nearest frame's outline [by] further in, for fills
  /// that stand that much inside the space the frame gives.
  static Widget inset(BuildContext context, double by, Widget child) {
    final o = of(context);
    if (o == null || by == 0) return child;
    return FrostedNested(
      outline: FrostedStyleLayers.around(o, -by),
      child: child,
    );
  }

  @override
  bool updateShouldNotify(FrostedNested oldWidget) =>
      oldWidget.outline != outline;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<OutlinedBorder>(
        'outline',
        outline,
        defaultValue: null,
      ),
    );
  }
}
