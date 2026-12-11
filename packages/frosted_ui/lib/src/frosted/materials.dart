import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'parts/face.dart';
import 'theme.dart';

/// What a Frosted surface is made of. Every surface but [paint] is glass: what
/// is behind it comes through blurred and saturated, under a tint whose alpha
/// is derived from the theme's text so the text on it always read
/// ([FrostedMaterials.derive]). The glasses differ in thickness: how far the
/// blur reaches, how much tint, how deep the shadow.
enum FrostedMaterial {
  /// No glass: the surface is its own colours (the primary action's text colour, a
  /// track, a mark, the toast's dark slab).
  paint,

  /// The thinnest glass, a card on the background: the backdrop shows through
  /// it, blurred.
  sheer,

  /// The everyday glass: a list's section, a secondary button, a chip.
  pane,

  /// Recessed glass, a step darker than what holds it, with a shade along
  /// its top inside edge: a field.
  well,

  /// The thick glass of what floats over a page: a sheet, a dialog, a menu,
  /// a popover, an action sheet, a picker's card, the command palette. What
  /// is below it dims and
  /// softens ([FrostedMaterials.scrim], [FrostedMaterials.soften]).
  slab,

  /// The glass of the bars the content passes under: the top bar, the
  /// navigation bar, the sidebar, a sticky header.
  bar;

  /// Whether the material is glass (everything but [paint]).
  bool get isGlass => this != paint;
}

/// How one glass is drawn: the backdrop blurred by [blur], saturated by
/// [saturation], its greys drawn between [floor] and [ceiling], the [tint]
/// over it, the [rim] just inside its edge, the [sheen] along its top, and
/// its [shadows] outside. Without transparency
/// ([FrostedThemeData.opaqueMaterials]) the [opaque] fill replaces the
/// backdrop and the tint.
@immutable
class FrostedMaterialRecipe {
  /// Creates a [FrostedMaterialRecipe].
  const FrostedMaterialRecipe({
    required this.blur,
    required this.saturation,
    required this.tint,
    required this.raised,
    required this.rim,
    required this.sheen,
    required this.opaque,
    this.floor = 0,
    this.ceiling = 1,
    this.shade,
    this.shadows = const <BoxShadow>[],
  });

  /// The blur's sigma over what is behind.
  final double blur;

  /// How much the blurred backdrop's colour is saturated (1 keeps it).
  final double saturation;

  /// Where black behind the glass comes out, 0 to 1: light glass lifts it,
  /// so its dark words read over anything, while the backdrop's hues keep
  /// their colour (only lightness is drawn into the glass's span).
  final double floor;

  /// Where white behind the glass comes out, 0 to 1: dark glass lowers it,
  /// so its light words read over anything; a hue's colour dims half as
  /// much.
  final double ceiling;

  /// Laid over the blurred backdrop: the glass's colour, thin enough that
  /// the backdrop shows through. With [floor] and [ceiling] it keeps the
  /// words on the glass clear of the shapes behind it
  /// ([FrostedMaterials.derive]).
  final Color tint;

  /// The fill when this glass stands on another glass: it is not blurred a
  /// second time, only raised (or, for a well, lowered) a step.
  final Color raised;

  /// The one-pixel rim just inside the edge, taking no space.
  final Color rim;

  /// The light along the top inside edge.
  final Color sheen;

  /// The shade along the top inside edge of a recessed glass; null for none.
  final Color? shade;

  /// The shadows outside the glass, the first on top.
  final List<BoxShadow> shadows;

  /// The fill of the glass's opaque form.
  final Color opaque;

  /// The filter over what is behind: blurred, then one colour matrix that
  /// saturates it and scales its lightness into the
  /// glass's span, `ceiling - floor`: a grey `g` comes out
  /// `g * (ceiling - floor)`, a hue as far from that grey as it was on light
  /// glass, and dimmed half as much as its lightness on dark glass.
  /// The matrix has no offset (an offset would also paint where nothing
  /// is, which a backdrop filter must not), so light glass adds its
  /// [floor] after it, a grey added over the filtered backdrop
  /// ([BlendMode.plus]) under the tint.
  ui.ImageFilter get filter => ui.ImageFilter.compose(
    outer: ui.ColorFilter.matrix(_matrix),
    inner: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
  );

  /// [filter] with its frost cleared to [level] (0 to 1,
  /// [FrostedClearing]): the blur falls to 30% of its sigma, the colour
  /// matrix and the range that keep the text stays.
  ///
  /// [presence] is how far the frost has formed (0 to 1, `FrostedPresence`):
  /// as a panel opens its blur grows from none to its sigma and its colour
  /// matrix from none to its own, and melts back as it closes.
  ui.ImageFilter clearedFilter(double level, {double presence = 1}) {
    if (level <= 0 && presence >= 1) return filter;
    final formed = presence.clamp(0.0, 1.0);
    final sigma = blur * (1 - .7 * level.clamp(0.0, 1.0)) * formed;
    final matrix = _matrix;
    if (formed < 1) {
      for (var i = 0; i < matrix.length; i++) {
        final identity = i % 6 == 0 && i < 20 ? 1.0 : 0.0;
        matrix[i] = identity + (matrix[i] - identity) * formed;
      }
    }
    return ui.ImageFilter.compose(
      outer: ui.ColorFilter.matrix(matrix),
      inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    );
  }

  // The luma weights CSS's saturate() keeps.
  static const List<double> _luma = [0.213, 0.715, 0.072];

  // Lightness scales by the span; colour (each channel's distance from the
  // grey of its lightness) by [_colour].
  List<double> get _matrix {
    final m = frostedSaturate(saturation);
    final light = ceiling - floor;
    final colour = _colour;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        final i = row * 5 + col;
        m[i] = colour * m[i] + (light - colour) * _luma[col];
      }
    }
    return m;
  }

  // How much of a hue's colour comes through: all of it on light glass (its
  // floor lifts it clear of dark words), and on dark glass half the way
  // from the lightness it keeps to all of it, so a saturated red or magenta
  // dims too under light words.
  double get _colour => ceiling >= 1 ? 1 : (1 + ceiling) / 2;

  /// The colour this glass shows over a flat [behind]: through its matrix,
  /// lifted by its [floor], under its tint: the background its text stands on.
  Color backgroundOver(Color behind) {
    final m = _matrix;
    double seen(int row) {
      final c =
          m[row * 5] * behind.r +
          m[row * 5 + 1] * behind.g +
          m[row * 5 + 2] * behind.b;
      return (c.clamp(0.0, 1.0) + floor).clamp(0.0, 1.0);
    }

    return Color.alphaBlend(
      tint,
      Color.from(alpha: 1, red: seen(0), green: seen(1), blue: seen(2)),
    );
  }

  /// This recipe with the named values changed.
  FrostedMaterialRecipe copyWith({
    double? blur,
    double? saturation,
    Color? tint,
    Color? raised,
    Color? rim,
    Color? sheen,
    Color? opaque,
    double? floor,
    double? ceiling,
    Color? shade,
    List<BoxShadow>? shadows,
  }) => FrostedMaterialRecipe(
    blur: blur ?? this.blur,
    saturation: saturation ?? this.saturation,
    tint: tint ?? this.tint,
    raised: raised ?? this.raised,
    rim: rim ?? this.rim,
    sheen: sheen ?? this.sheen,
    opaque: opaque ?? this.opaque,
    floor: floor ?? this.floor,
    ceiling: ceiling ?? this.ceiling,
    shade: shade ?? this.shade,
    shadows: shadows ?? this.shadows,
  );

  /// Between [a] and [b]: every value eases.
  static FrostedMaterialRecipe lerp(
    FrostedMaterialRecipe a,
    FrostedMaterialRecipe b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedMaterialRecipe(
      blur: ui.lerpDouble(a.blur, b.blur, t)!,
      saturation: ui.lerpDouble(a.saturation, b.saturation, t)!,
      tint: Color.lerp(a.tint, b.tint, t)!,
      raised: Color.lerp(a.raised, b.raised, t)!,
      rim: Color.lerp(a.rim, b.rim, t)!,
      sheen: Color.lerp(a.sheen, b.sheen, t)!,
      opaque: Color.lerp(a.opaque, b.opaque, t)!,
      floor: ui.lerpDouble(a.floor, b.floor, t)!,
      ceiling: ui.lerpDouble(a.ceiling, b.ceiling, t)!,
      shade: Color.lerp(a.shade, b.shade, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t) ?? const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrostedMaterialRecipe &&
      other.blur == blur &&
      other.saturation == saturation &&
      other.floor == floor &&
      other.ceiling == ceiling &&
      other.tint == tint &&
      other.raised == raised &&
      other.rim == rim &&
      other.sheen == sheen &&
      other.shade == shade &&
      other.opaque == opaque &&
      _sameShadows(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    blur,
    saturation,
    floor,
    ceiling,
    tint,
    raised,
    rim,
    sheen,
    shade,
    opaque,
    Object.hashAll(shadows),
  );

  static bool _sameShadows(List<BoxShadow> a, List<BoxShadow> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The theme's glass, one [FrostedMaterialRecipe] per [FrostedMaterial], and
/// what a [FrostedMaterial.slab] does to the page below it.
@immutable
class FrostedMaterials {
  /// Creates a [FrostedMaterials].
  const FrostedMaterials({
    required this.sheer,
    required this.pane,
    required this.well,
    required this.slab,
    required this.bar,
    required this.scrim,
    required this.soften,
  });

  /// A card on the background.
  final FrostedMaterialRecipe sheer;

  /// A section, a secondary control.
  final FrostedMaterialRecipe pane;

  /// A field.
  final FrostedMaterialRecipe well;

  /// What floats: sheets, dialogs, menus.
  final FrostedMaterialRecipe slab;

  /// The bars.
  final FrostedMaterialRecipe bar;

  /// The colour the page below a slab dims under.
  final Color scrim;

  /// The blur the page below a slab softens by.
  final double soften;

  /// These materials with the named ones changed.
  FrostedMaterials copyWith({
    FrostedMaterialRecipe? sheer,
    FrostedMaterialRecipe? pane,
    FrostedMaterialRecipe? well,
    FrostedMaterialRecipe? slab,
    FrostedMaterialRecipe? bar,
    Color? scrim,
    double? soften,
  }) => FrostedMaterials(
    sheer: sheer ?? this.sheer,
    pane: pane ?? this.pane,
    well: well ?? this.well,
    slab: slab ?? this.slab,
    bar: bar ?? this.bar,
    scrim: scrim ?? this.scrim,
    soften: soften ?? this.soften,
  );

  /// Every recipe changed by [change]: `materials.map((r) => r.copyWith(blur: r.blur * 2))`.
  FrostedMaterials map(
    FrostedMaterialRecipe Function(FrostedMaterialRecipe recipe) change,
  ) => copyWith(
    sheer: change(sheer),
    pane: change(pane),
    well: change(well),
    slab: change(slab),
    bar: change(bar),
  );

  /// Between [a] and [b]: every recipe eases.
  static FrostedMaterials lerp(
    FrostedMaterials a,
    FrostedMaterials b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedMaterials(
      sheer: FrostedMaterialRecipe.lerp(a.sheer, b.sheer, t),
      pane: FrostedMaterialRecipe.lerp(a.pane, b.pane, t),
      well: FrostedMaterialRecipe.lerp(a.well, b.well, t),
      slab: FrostedMaterialRecipe.lerp(a.slab, b.slab, t),
      bar: FrostedMaterialRecipe.lerp(a.bar, b.bar, t),
      scrim: Color.lerp(a.scrim, b.scrim, t)!,
      soften: ui.lerpDouble(a.soften, b.soften, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrostedMaterials &&
      other.sheer == sheer &&
      other.pane == pane &&
      other.well == well &&
      other.slab == slab &&
      other.bar == bar &&
      other.scrim == scrim &&
      other.soften == soften;

  @override
  int get hashCode => Object.hash(sheer, pane, well, slab, bar, scrim, soften);

  /// The recipe of [material]; null for [FrostedMaterial.paint].
  FrostedMaterialRecipe? of(FrostedMaterial material) => switch (material) {
    FrostedMaterial.paint => null,
    FrostedMaterial.sheer => sheer,
    FrostedMaterial.pane => pane,
    FrostedMaterial.well => well,
    FrostedMaterial.slab => slab,
    FrostedMaterial.bar => bar,
  };

  /// Every colour the glass can show under what stands on it: each glass
  /// over black, white and the saturated hues, flat and raised a step on
  /// another, and each glass's opaque colour: what a part's words and its
  /// boundary stand on.
  List<Color> grounds() => [
    for (final glass in [sheer, pane, well, slab, bar]) ...[
      for (final behind in _behind) ...[
        glass.backgroundOver(behind),
        Color.alphaBlend(glass.raised, glass.backgroundOver(behind)),
      ],
      glass.opaque,
    ],
  ];

  /// [theme]'s glass. Each glass has a tint of the preset's glass colour,
  /// thin enough that the backdrop shows through (thicker glass, more
  /// tint), and the range what is behind it is drawn into: how far light
  /// glass lifts black, or dark glass dims white, each glass its own.
  static FrostedMaterials derive(FrostedThemeData theme) =>
      _derived[theme] ??= _derive(
        dark: theme.isDark,
        background: theme.colorScheme.background,
        textPrimary: theme.colorScheme.textPrimary,
        textSecondary: theme.colorScheme.textSecondary,
        textTertiary: theme.colorScheme.textTertiary,
        glassFill: theme.glass.fill,
      );

  static final Expando<FrostedMaterials> _derived = Expando<FrostedMaterials>(
    'frosted materials',
  );

  /// What a page can put behind glass: the extremes and the saturated hues.
  static const List<Color> _behind = [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFFF0000),
    Color(0xFF00FF00),
    Color(0xFF0000FF),
    Color(0xFFFFFF00),
    Color(0xFFFF00FF),
    Color(0xFF00FFFF),
  ];

  static FrostedMaterials _derive({
    required bool dark,
    required Color background,
    required Color textPrimary,
    required Color textSecondary,
    required Color textTertiary,
    required Color glassFill,
  }) {
    final tintColour = glassFill.withValues(alpha: 1);
    final wellColour = dark
        ? Color.lerp(tintColour, const Color(0xFF000000), .35)!
        : Color.lerp(tintColour, background, .55)!;
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final ink = textPrimary;
    final rim = dark
        ? white.withValues(alpha: .10)
        : ink.withValues(alpha: .07);
    final sheen = dark
        ? white.withValues(alpha: .16)
        : white.withValues(alpha: .95);
    final shadowInk = dark ? black : ink;
    BoxShadow drop(double y, double blur, double alpha) => BoxShadow(
      color: shadowInk.withValues(alpha: alpha),
      offset: Offset(0, y),
      blurRadius: blur,
    );

    // One glass: its look, and the range what is behind it is drawn into:
    // light glass lifts black to its [floor], dark glass lowers white to its
    // [ceiling]. Colour still comes through; the shape of a dark or a bright
    // thing behind does not.
    FrostedMaterialRecipe glass({
      required double blur,
      required double saturation,
      required Color tint,
      required Color raised,
      required double floor,
      required double ceiling,
      Color? rimColour,
      Color? sheenColour,
      Color? shade,
      List<BoxShadow> shadows = const <BoxShadow>[],
    }) {
      FrostedMaterialRecipe at(Color opaque) => FrostedMaterialRecipe(
        blur: blur,
        saturation: saturation,
        floor: dark ? 0 : floor,
        ceiling: dark ? ceiling : 1,
        tint: tint,
        raised: raised,
        rim: rimColour ?? rim,
        sheen: sheenColour ?? sheen,
        shade: shade,
        shadows: shadows,
        opaque: opaque,
      );
      return at(at(black).backgroundOver(background));
    }

    Color tint(Color c, double a) => c.withValues(alpha: a);
    return FrostedMaterials(
      sheer: glass(
        blur: 18,
        floor: 0.6172429919242859,
        ceiling: 0.09831732511520386,
        saturation: dark ? 1.5 : 1.8,
        tint: tint(tintColour, dark ? .34 : .28),
        raised: dark
            ? white.withValues(alpha: .06)
            : white.withValues(alpha: .55),
        shadows: [drop(1, 2, dark ? .30 : .04), drop(8, 24, dark ? .30 : .06)],
      ),
      pane: glass(
        blur: 22,
        floor: 0.5693983435630798,
        ceiling: 0.09935194253921509,
        saturation: dark ? 1.5 : 1.8,
        tint: tint(tintColour, dark ? .40 : .36),
        raised: dark
            ? white.withValues(alpha: .08)
            : white.withValues(alpha: .7),
        shadows: [drop(1, 2, dark ? .28 : .05)],
      ),
      well: glass(
        blur: 10,
        floor: 0.6358489990234375,
        ceiling: 0.3973199129104614,
        saturation: dark ? 1.3 : 1.4,
        tint: tint(wellColour, dark ? .46 : .34),
        raised: dark
            ? black.withValues(alpha: .22)
            : ink.withValues(alpha: .04),
        // By day a well's rim is the lit hairline, a field's: glass has no
        // dark edge.
        rimColour: dark
            ? white.withValues(alpha: .08)
            : white.withValues(alpha: .85),
        sheenColour: dark
            ? white.withValues(alpha: .04)
            : white.withValues(alpha: .0),
        shade: dark ? black.withValues(alpha: .35) : ink.withValues(alpha: .07),
      ),
      // The thickest glass, what floats over the page: a dark or a bright
      // control below moves a row's ground by a few percent at most
      // (glass_test.dart), while the colour behind still glows through.
      slab: glass(
        blur: 40,
        floor: 0.78,
        ceiling: 0.22,
        saturation: dark ? 1.4 : 1.7,
        tint: tint(tintColour, dark ? .62 : .6),
        raised: dark
            ? white.withValues(alpha: .07)
            : white.withValues(alpha: .65),
        rimColour: dark
            ? white.withValues(alpha: .14)
            : ink.withValues(alpha: .08),
        shadows: [drop(2, 6, dark ? .35 : .06), drop(24, 64, dark ? .50 : .16)],
      ),
      bar: glass(
        blur: 26,
        floor: 0.5078838467597961,
        ceiling: 0.1682637333869934,
        saturation: dark ? 1.5 : 1.8,
        tint: tint(tintColour, dark ? .48 : .44),
        raised: dark
            ? white.withValues(alpha: .08)
            : white.withValues(alpha: .7),
      ),
      scrim: dark
          ? black.withValues(alpha: .42)
          : textPrimary.withValues(alpha: .18),
      soften: 6,
    );
  }
}

/// [FrostedMaterials.derive] from the colours it reads: whether the theme is
/// [dark], its page's [background], its text colours [textPrimary], [textSecondary]
/// and [textTertiary], and its glass colour [glassFill].
/// [FrostedThemeData.materials] keeps it per theme, so a copy of the theme
/// draws its glass with no theme of the package's. Plumbing of the theme.
FrostedMaterials frostedMaterialsOf({
  required bool dark,
  required Color background,
  required Color textPrimary,
  required Color textSecondary,
  required Color textTertiary,
  required Color glassFill,
}) => FrostedMaterials._derive(
  dark: dark,
  background: background,
  textPrimary: textPrimary,
  textSecondary: textSecondary,
  textTertiary: textTertiary,
  glassFill: glassFill,
);

/// What stands behind every page, for the glass to show: the preset's
/// light at [dawn], a [night] sky, an [image], or a [plain] colour. A theme carries
/// one ([FrostedThemeData.backdrop]); `FrostedScaffold` paints it, still,
/// behind the page as the page scrolls over it.
@immutable
class FrostedBackdrop {
  const FrostedBackdrop._(
    this.kind, {
    this.color,
    this.image,
    this.decoration,
    this.brightness,
  });

  /// The preset's dawn: its three glows over the page's background, the whole
  /// screen through.
  const FrostedBackdrop.dawn() : this._(FrostedBackdropKind.dawn);

  /// A night sky: deep blue into violet, two glows of light low over it and
  /// a scatter of stars. A dark background: the text that stand straight on it
  /// (a tab bar's other tabs, a field's label, a heading) take the night's
  /// light text colour in light mode too, and words on glass keep the glass's
  /// ([FrostedPageForeground]). Glass blurs its stars, and a chosen plate on it
  /// softens them, so no star reads as a mark beside a word.
  const FrostedBackdrop.night() : this._(FrostedBackdropKind.night);

  /// A photograph or painting, covering the screen. The text straight on
  /// it take the text colour that reads on it: [brightness] when given, else the
  /// picture is measured once decoded ([FrostedPageForeground]).
  const FrostedBackdrop.image(ImageProvider image, {Brightness? brightness})
    : this._(FrostedBackdropKind.image, image: image, brightness: brightness);

  /// One colour; null takes the theme's background.
  const FrostedBackdrop.plain([Color? color])
    : this._(FrostedBackdropKind.plain, color: color);

  /// Any [Decoration], covering the screen: a gradient, an image with its
  /// own fit and alignment, a pattern. The text straight on it take the text colour
  /// that reads on it: [brightness] when given, else its picture or its
  /// colours are measured ([FrostedPageForeground]).
  ///
  /// ```dart
  /// FrostedBackdrop.decoration(BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF8EC5FC), Color(0xFFE0C3FC)])))
  /// ```
  const FrostedBackdrop.decoration(
    Decoration decoration, {
    Brightness? brightness,
  }) : this._(
         FrostedBackdropKind.decoration,
         decoration: decoration,
         brightness: brightness,
       );

  /// Which backdrop it is.
  final FrostedBackdropKind kind;

  /// A plain backdrop's colour.
  final Color? color;

  /// An image backdrop's picture.
  final ImageProvider? image;

  /// A decoration backdrop's decoration.
  final Decoration? decoration;

  /// How light an image's or a decoration's backdrop is where words stand
  /// straight on it, as an app knows it: a dark one takes the night's light
  /// text colour in light mode, a light one the day's dark text colour in dark mode. Null measures it;
  /// the night sky is dark, a plain colour is as light as it is, and the
  /// dawn is the theme's own.
  final Brightness? brightness;

  /// Whether the backdrop is dark enough that light glass over it reads as
  /// a highlighted pane rather than a page (the night sky).
  bool get isDark => kind == FrostedBackdropKind.night;

  @override
  bool operator ==(Object other) =>
      other is FrostedBackdrop &&
      other.kind == kind &&
      other.color == color &&
      other.image == image &&
      other.decoration == decoration &&
      other.brightness == brightness;

  @override
  int get hashCode => Object.hash(kind, color, image, decoration, brightness);

  @override
  String toString() => 'FrostedBackdrop.${kind.name}';
}

/// The kinds of [FrostedBackdrop].
enum FrostedBackdropKind {
  /// The preset's dawn: three glows of its light over its background.
  dawn,

  /// The night sky.
  night,

  /// An image.
  image,

  /// One colour.
  plain,

  /// A decoration.
  decoration,
}

/// How thick every glass is, as Apple names its materials: the blur and the
/// tint move together, from [ultraThin] (a breath of frost, the backdrop
/// nearly clear) to [ultraThick] (milk glass). [regular] is Frosted's own.
/// `FrostedThemeData.thickness` scales every derived recipe; a recipe an
/// app gives (`FrostedThemeData.materials`) is drawn as given.
///
/// ```dart
/// FrostedThemeData.opal().copyWith(thickness: FrostedGlassThickness.thick)
/// ```
enum FrostedGlassThickness {
  /// Half the blur, about half the tint.
  ultraThin(blur: .5, tint: .55),

  /// Three quarters of the blur and of the tint.
  thin(blur: .75, tint: .8),

  /// Frosted's own glass.
  regular(blur: 1, tint: 1),

  /// A third more blur, a quarter more tint.
  thick(blur: 1.35, tint: 1.25),

  /// Two thirds more blur, half again the tint.
  ultraThick(blur: 1.7, tint: 1.5);

  const FrostedGlassThickness({required this.blur, required this.tint});

  /// What the blur is multiplied by.
  final double blur;

  /// What the tint's alpha is multiplied by (to its full at most).
  final double tint;

  /// [materials] at this thickness: each recipe's blur and tint scaled.
  FrostedMaterials apply(FrostedMaterials materials) => this == regular
      ? materials
      : materials.map(
          (r) => r.copyWith(
            blur: r.blur * blur,
            tint: r.tint.withValues(alpha: math.min(1, r.tint.a * tint)),
          ),
        );
}

/// The grain over every glass: frost's fine speckle, painted over the blur
/// as one repeating tile per pane. [amount] is how strong it is (0 none),
/// [scale] how large its grains are (1 a pixel each).
///
/// ```dart
/// FrostedThemeData.opal().copyWith(grain: FrostedGrain.fine)
/// ```
@immutable
class FrostedGrain with Diagnosticable {
  /// A grain of [amount] at [scale].
  const FrostedGrain({this.amount = 0, this.scale = 1});

  /// No grain: Frosted's own glass.
  static const FrostedGrain none = FrostedGrain();

  /// A fine frost.
  static const FrostedGrain fine = FrostedGrain(amount: .06);

  /// A coarse, sandblasted frost.
  static const FrostedGrain coarse = FrostedGrain(amount: .09, scale: 2.5);

  /// How strong the grain is, 0 to 1.
  final double amount;

  /// How large each grain is.
  final double scale;

  /// Whether it paints anything.
  bool get isNone => amount <= 0;

  /// This grain with the named values changed.
  FrostedGrain copyWith({double? amount, double? scale}) =>
      FrostedGrain(amount: amount ?? this.amount, scale: scale ?? this.scale);

  /// Between [a] and [b].
  static FrostedGrain lerp(FrostedGrain a, FrostedGrain b, double t) =>
      identical(a, b)
      ? a
      : FrostedGrain(
          amount: ui.lerpDouble(a.amount, b.amount, t)!,
          scale: ui.lerpDouble(a.scale, b.scale, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedGrain && other.amount == amount && other.scale == scale;

  @override
  int get hashCode => Object.hash(amount, scale);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('amount', amount))
      ..add(DoubleProperty('scale', scale));
  }
}

/// The rim of light along a glass's edge and the sheen along its lit side:
/// [width] how wide the rim and the sheen are, [strength] how bright (0 none,
/// 1 Frosted's own, more for a stronger catch of light), and [angle] where
/// the light comes from, in degrees clockwise from straight above.
///
/// ```dart
/// FrostedThemeData.opal().copyWith(rim: const FrostedRim(strength: 1.6))
/// ```
@immutable
class FrostedRim with Diagnosticable {
  /// A rim [width] wide at [strength], lit from [angle].
  const FrostedRim({this.width = 1, this.strength = 1, this.angle = 0});

  /// Frosted's own: a one-pixel rim lit from above.
  static const FrostedRim look = FrostedRim();

  /// No rim and no sheen.
  static const FrostedRim none = FrostedRim(strength: 0);

  /// How wide the rim and the sheen are, in logical pixels.
  final double width;

  /// How bright they are: their alpha multiplied by it.
  final double strength;

  /// Where the light comes from, in degrees clockwise from above.
  final double angle;

  /// [color] at this rim's [strength].
  Color lit(Color color) => strength == 1
      ? color
      : color.withValues(alpha: math.min(1, color.a * strength));

  /// This rim with the named values changed.
  FrostedRim copyWith({double? width, double? strength, double? angle}) =>
      FrostedRim(
        width: width ?? this.width,
        strength: strength ?? this.strength,
        angle: angle ?? this.angle,
      );

  /// Between [a] and [b].
  static FrostedRim lerp(FrostedRim a, FrostedRim b, double t) =>
      identical(a, b)
      ? a
      : FrostedRim(
          width: ui.lerpDouble(a.width, b.width, t)!,
          strength: ui.lerpDouble(a.strength, b.strength, t)!,
          angle: ui.lerpDouble(a.angle, b.angle, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedRim &&
      other.width == width &&
      other.strength == strength &&
      other.angle == angle;

  @override
  int get hashCode => Object.hash(width, strength, angle);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('strength', strength))
      ..add(DoubleProperty('angle', angle));
  }
}
