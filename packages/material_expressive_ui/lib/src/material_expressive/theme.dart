/// The Expressive theme and its inherited theme widgets.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart'
    show
        ColorScheme,
        DynamicSchemeVariant,
        TextSelectionTheme,
        TextSelectionThemeData;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show Blend;

import 'color.dart';
import 'component_themes.dart';
import 'elevation.dart';
import 'glyphs.dart';
import 'parts/density.dart';
import 'parts/themes/baked_theme.dart';
import 'internal/themes/registry.g.dart';
import 'internal/tokens/behavior.g.dart';
import 'internal/tokens/state_tokens.g.dart';
import 'parts/word_scope.dart';
import 'motion.dart';
import 'shape.dart';
import 'states.dart';
import 'type.dart';

export 'parts/density.dart' show ExpressiveDensity;

/// No colour at all: Compose's `Color.Transparent`, the ground of a
/// container that draws nothing of its own (a state layer's resting
/// colour, a row with no fill).
const Color expressiveTransparent = Color(0x00000000);

/// The motion scheme a theme runs.
enum ExpressiveMotionScheme {
  /// Springs that overshoot: Material's default, and every hero moment's.
  expressive,

  /// Nearly critically damped spatial springs (ζ = 0.9), for utilitarian
  /// products (Utilities, Finance, Business). A standard app never bounces.
  standard,

  /// No transitions: every spring settles within a frame, so a part jumps
  /// to its new state (a press, a sheet, a dialog). Indicators that show
  /// work going on (a loading indicator, a skeleton) keep moving; the
  /// platform's Reduce Motion stills those.
  none,
}

/// How a seed's hue spreads over the colour roles in
/// [ExpressiveThemeData.from]: Material's dynamic-scheme variants
/// (`DynamicSchemeVariant`), by the same names.
enum ExpressiveSchemeVariant {
  /// Material's default: a calm primary from the seed, its neighbours muted.
  tonalSpot,

  /// Near-greys with a trace of the seed's hue.
  neutral,

  /// The seed's hue at full colour on the primary.
  vibrant,

  /// Hues turned away from the seed's for a playful scheme.
  expressive,

  /// The seed colour kept as it is on the primary container.
  fidelity,

  /// Like [fidelity], for colours taken from content (an image).
  content,

  /// A colourful primary over grey surfaces.
  rainbow,

  /// Hues turned well away from the seed's, for a lively scheme.
  fruitSalad,

  /// Greys only: the seed's hue is not used.
  monochrome,
}

/// Compose's `StateTokens` as a theme applies them:
/// `context.expressiveTheme.stateLayers`.
@immutable
class ExpressiveStateLayers with Diagnosticable {
  /// State layers of the given opacities.
  const ExpressiveStateLayers({
    required this.hoverOpacity,
    required this.focusOpacity,
    required this.pressedOpacity,
    required this.draggedOpacity,
  });

  /// The generated `StateTokens`.
  static const ExpressiveStateLayers tokens = ExpressiveStateLayers(
    hoverOpacity: StateTokens.hoverStateLayerOpacity,
    focusOpacity: StateTokens.focusStateLayerOpacity,
    pressedOpacity: StateTokens.pressedStateLayerOpacity,
    draggedOpacity: StateTokens.draggedStateLayerOpacity,
  );

  /// md.sys.state.hover.state-layer-opacity.
  final double hoverOpacity;

  /// md.sys.state.focus.state-layer-opacity.
  final double focusOpacity;

  /// md.sys.state.pressed.state-layer-opacity: the ripple's.
  final double pressedOpacity;

  /// md.sys.state.dragged.state-layer-opacity.
  final double draggedOpacity;

  /// The overlay opacity [states] show: none when disabled, else the
  /// strongest interaction (pressed, dragged, focused, hovered). Compose
  /// shows the most recent interaction; the strongest is the one a user
  /// just started in every case but a hover arriving over a focused
  /// control, where the two differ by 0.02.
  double opacityOf(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return 0;
    if (states.contains(WidgetState.pressed)) return pressedOpacity;
    if (states.contains(WidgetState.dragged)) return draggedOpacity;
    if (states.contains(WidgetState.focused)) return focusOpacity;
    if (states.contains(WidgetState.hovered)) return hoverOpacity;
    return 0;
  }

  /// This set with the given opacities replaced.
  ExpressiveStateLayers copyWith({
    double? hoverOpacity,
    double? focusOpacity,
    double? pressedOpacity,
    double? draggedOpacity,
  }) => ExpressiveStateLayers(
    hoverOpacity: hoverOpacity ?? this.hoverOpacity,
    focusOpacity: focusOpacity ?? this.focusOpacity,
    pressedOpacity: pressedOpacity ?? this.pressedOpacity,
    draggedOpacity: draggedOpacity ?? this.draggedOpacity,
  );

  /// [a] and [b] interpolated at [t], opacity by opacity.
  static ExpressiveStateLayers lerp(
    ExpressiveStateLayers a,
    ExpressiveStateLayers b,
    double t,
  ) => identical(a, b)
      ? a
      : ExpressiveStateLayers(
          hoverOpacity: lerpDouble(a.hoverOpacity, b.hoverOpacity, t)!,
          focusOpacity: lerpDouble(a.focusOpacity, b.focusOpacity, t)!,
          pressedOpacity: lerpDouble(a.pressedOpacity, b.pressedOpacity, t)!,
          draggedOpacity: lerpDouble(a.draggedOpacity, b.draggedOpacity, t)!,
        );

  /// [content] at the overlay opacity [states] show; null when none.
  Color? layerOf(Color content, Set<WidgetState> states) {
    final opacity = opacityOf(states);
    return opacity == 0 ? null : content.withValues(alpha: opacity);
  }

  /// [container] with [states]' overlay of [content] composited over it:
  /// what a state-layered container looks like as one colour.
  Color composite(Color container, Color content, Set<WidgetState> states) {
    final layer = layerOf(content, states);
    return layer == null ? container : Color.alphaBlend(layer, container);
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveStateLayers &&
      other.hoverOpacity == hoverOpacity &&
      other.focusOpacity == focusOpacity &&
      other.pressedOpacity == pressedOpacity &&
      other.draggedOpacity == draggedOpacity;

  @override
  int get hashCode =>
      Object.hash(hoverOpacity, focusOpacity, pressedOpacity, draggedOpacity);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('hoverOpacity', hoverOpacity))
      ..add(DoubleProperty('focusOpacity', focusOpacity))
      ..add(DoubleProperty('pressedOpacity', pressedOpacity))
      ..add(DoubleProperty('draggedOpacity', draggedOpacity));
  }
}

/// A chart's own colours: the band it marks a range with and its two
/// series, by themselves and over the band. A null colour takes the theme's
/// role: the band `primaryContainer`, the series `primary` and `tertiary`
/// (over the band too).
///
/// Baseline's themes carry the colours Expressive 1.0 drew there; a theme
/// from a seed carries none.
///
/// ```dart
/// ExpressiveThemeData.baseline().copyWith(chartColors: const ExpressiveChartColors(band: Color(0xFFE8DEF8)))
/// ```
@immutable
class ExpressiveChartColors with Diagnosticable {
  /// Chart colours; a null one is the theme's role.
  const ExpressiveChartColors({
    this.band,
    this.series,
    this.secondSeries,
    this.seriesOnBand,
    this.secondSeriesOnBand,
  });

  /// A band's fill, and its legend swatch, when the band gives none.
  final Color? band;

  /// The first series' line and points.
  final Color? series;

  /// The second series' line and points.
  final Color? secondSeries;

  /// The first series over a band; [series] when null.
  final Color? seriesOnBand;

  /// The second series over a band; [secondSeries] when null.
  final Color? secondSeriesOnBand;

  /// These colours with the given ones replaced.
  ExpressiveChartColors copyWith({
    Color? band,
    Color? series,
    Color? secondSeries,
    Color? seriesOnBand,
    Color? secondSeriesOnBand,
  }) => ExpressiveChartColors(
    band: band ?? this.band,
    series: series ?? this.series,
    secondSeries: secondSeries ?? this.secondSeries,
    seriesOnBand: seriesOnBand ?? this.seriesOnBand,
    secondSeriesOnBand: secondSeriesOnBand ?? this.secondSeriesOnBand,
  );

  /// [a] and [b] interpolated at [t], colour by colour.
  static ExpressiveChartColors lerp(
    ExpressiveChartColors a,
    ExpressiveChartColors b,
    double t,
  ) {
    // The ends as given: a colour one end leaves unset is unset there,
    // never the other end's faded out.
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ExpressiveChartColors(
      band: Color.lerp(a.band, b.band, t),
      series: Color.lerp(a.series, b.series, t),
      secondSeries: Color.lerp(a.secondSeries, b.secondSeries, t),
      seriesOnBand: Color.lerp(a.seriesOnBand, b.seriesOnBand, t),
      secondSeriesOnBand: Color.lerp(
        a.secondSeriesOnBand,
        b.secondSeriesOnBand,
        t,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpressiveChartColors &&
          other.band == band &&
          other.series == series &&
          other.secondSeries == secondSeries &&
          other.seriesOnBand == seriesOnBand &&
          other.secondSeriesOnBand == secondSeriesOnBand;

  @override
  int get hashCode =>
      Object.hash(band, series, secondSeries, seriesOnBand, secondSeriesOnBand);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('band', band, defaultValue: null))
      ..add(ColorProperty('series', series, defaultValue: null))
      ..add(ColorProperty('secondSeries', secondSeries, defaultValue: null))
      ..add(ColorProperty('seriesOnBand', seriesOnBand, defaultValue: null))
      ..add(
        ColorProperty(
          'secondSeriesOnBand',
          secondSeriesOnBand,
          defaultValue: null,
        ),
      );
  }
}

/// The chart colours Expressive 1.0 drew on Baseline, by brightness and
/// contrast level.
ExpressiveChartColors? _baselineChartColors(
  Brightness brightness,
  double contrastLevel,
) => switch ((brightness, contrastLevel)) {
  // Mixes of two roles, so not on the 8-bit grid: as drawn, to the bit.
  (Brightness.light, 0) => const ExpressiveChartColors(
    band: Color.from(
      alpha: 1,
      red: 0.5965686274509804,
      green: 0.5210784313725491,
      blue: 0.7769607843137255,
    ),
    seriesOnBand: Color.from(
      alpha: 1,
      red: 0.28602941176470587,
      green: 0.22928921568627453,
      blue: 0.432843137254902,
    ),
    secondSeriesOnBand: Color.from(
      alpha: 1,
      red: 0.3372549019607843,
      green: 0.23394607843137255,
      blue: 0.2745098039215686,
    ),
  ),
  (Brightness.dark, 0) => const ExpressiveChartColors(
    band: Color.from(
      alpha: 1,
      red: 0.4224417892156863,
      green: 0.33181678921568625,
      blue: 0.6463848039215686,
    ),
  ),
  (Brightness.light, 1) => const ExpressiveChartColors(
    seriesOnBand: Color.from(
      alpha: 1,
      red: 0.614031862745098,
      green: 0.5738204656862744,
      blue: 0.6923100490196078,
    ),
    secondSeriesOnBand: Color.from(
      alpha: 1,
      red: 0.6482843137254901,
      green: 0.568688725490196,
      blue: 0.6094056372549019,
    ),
  ),
  (Brightness.dark, 1) => const ExpressiveChartColors(
    seriesOnBand: Color.from(
      alpha: 1,
      red: 0.4231004901960784,
      green: 0.40606617647058824,
      blue: 0.4479779411764706,
    ),
    secondSeriesOnBand: Color.from(
      alpha: 1,
      red: 0.4420189950980392,
      green: 0.4063265931372549,
      blue: 0.42676164215686274,
    ),
  ),
  _ => null,
};

/// The expression budget: how many hero moments an app may spend
///, at most one per page.
enum ExpressiveExpression {
  /// No hero moments.
  calm,

  /// One hero moment per app: the default.
  balanced,

  /// Two hero moments per app.
  bold,
}

/// A theme’s seed, scheme variant, contrast, motion and colour roles.
///
/// Use [ExpressiveThemeData.fromBaked] to build a theme from this record. [ExpressiveThemeData.forApp] looks it up by [id].
@immutable
class ExpressiveThemeSpec {
  /// A theme spec of the given record.
  const ExpressiveThemeSpec({
    required this.id,
    required this.seed,
    required this.variant,
    required this.contrast,
    required this.motion,
    required this.expression,
    required this.light,
    required this.dark,
    this.statusLight = const <String, int>{},
    this.statusDark = const <String, int>{},
  });

  /// The theme's id: its `themes/<id>/` directory, a lower-case slug.
  final String id;

  /// The seed colour, ARGB.
  final int seed;

  /// The tonal-scheme variant the colours were baked from.
  final ExpressiveSchemeVariant variant;

  /// The contrast level the colours were baked at, Material's -1 to 1.
  final double contrast;

  /// The motion scheme.
  final ExpressiveMotionScheme motion;

  /// The expression budget.
  final ExpressiveExpression expression;

  /// Every colour role in light, by [ExpressiveColorRole] name, as ARGB.
  final Map<String, int> light;

  /// Every colour role in dark. Baked, never an inversion of [light].
  final Map<String, int> dark;

  /// The status tones in light, by name (`success`, `onSuccess`,
  /// `successContainer`, `onSuccessContainer`, and the same for
  /// `warning`), as ARGB: [ExpressiveThemeData.status]. Empty for a spec
  /// baked without them, which then wears the default preset's.
  final Map<String, int> statusLight;

  /// The status tones in dark. Baked, never an inversion of [statusLight].
  final Map<String, int> statusDark;
}

/// A custom colour and its container, with their contrasting foreground colours.
@immutable
class ExpressiveCustomColor {
  /// A custom colour with its on-colour, container and on-container.
  const ExpressiveCustomColor({
    required this._color,
    required this._onColor,
    required this._container,
    required this._onContainer,
    this.label,
  });

  final int _color;
  final int _onColor;
  final int _container;
  final int _onContainer;

  /// The colour itself: a mark, such as a status dot.
  Color get color => Color(_color);

  /// Content on [color].
  Color get onColor => Color(_onColor);

  /// The colour's container: a status's fill.
  Color get container => Color(_container);

  /// Content on [container]: a status's label.
  Color get onContainer => Color(_onContainer);

  /// Optional display name for the colour in a swatch or accessible label.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveCustomColor &&
      other._color == _color &&
      other._onColor == _onColor &&
      other._container == _container &&
      other._onContainer == _onContainer &&
      other.label == label;

  @override
  int get hashCode =>
      Object.hash(_color, _onColor, _container, _onContainer, label);
}

/// One theme's custom colours, light and dark, by name.
@immutable
class ExpressiveCustomColorSet {
  /// A set of custom colours for [light] and [dark].
  const ExpressiveCustomColorSet({required this.light, required this.dark});

  /// Every custom colour in light.
  final Map<String, ExpressiveCustomColor> light;

  /// Every custom colour in dark. Baked, never an inversion of [light].
  final Map<String, ExpressiveCustomColor> dark;

  /// The colours in [brightness].
  Map<String, ExpressiveCustomColor> of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// Named custom colour groups for each of an app's themes.
@immutable
class ExpressiveCustomColors {
  /// Custom colours with the given [names] and [themes].
  const ExpressiveCustomColors({required this.names, required this.themes});

  /// Every colour's name, in the order the app declares them.
  final List<String> names;

  /// Each of the app's own themes' colours, by theme id, the default first.
  final Map<String, ExpressiveCustomColorSet> themes;

  /// Returns the named colour at [theme]'s brightness. System presets use
  /// the default app theme's colours. Throws [ArgumentError] for an unknown name.
  ExpressiveCustomColor of(String name, ExpressiveThemeData theme) {
    if (!names.contains(name)) {
      throw ArgumentError.value(
        name,
        'name',
        'No custom colour; the app has '
            '${names.isEmpty ? 'none' : names.join(', ')}',
      );
    }
    final set = themes[theme.id] ?? themes.values.first;
    return set.of(theme.brightness)[name]!;
  }
}

ExpressiveStatusColors? _resolveStatus(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) => ExpressiveStatusColors.fromMap(
  brightness == Brightness.dark
      ? baked.colors.statusDark
      : baked.colors.statusLight,
);

/// Success and warning colours harmonized to the theme's seed.
@immutable
class ExpressiveStatusColors {
  /// Status tones of the given groups.
  const ExpressiveStatusColors({required this.success, required this.warning});

  /// `light` or `dark` (`BakedColors.statusLight`), by name; null when the
  /// map holds none.
  static ExpressiveStatusColors? fromMap(Map<String, int> tones) {
    if (tones.isEmpty) return null;
    ExpressiveCustomColor group(String name) {
      final cap = '${name[0].toUpperCase()}${name.substring(1)}';
      int of(String key) =>
          tones[key] ?? (throw StateError('The status tones carry no "$key".'));
      return ExpressiveCustomColor(
        color: of(name),
        onColor: of('on$cap'),
        container: of('${name}Container'),
        onContainer: of('on${cap}Container'),
      );
    }

    return ExpressiveStatusColors(
      success: group('success'),
      warning: group('warning'),
    );
  }

  /// What went well: a saved change, a passed check.
  final ExpressiveCustomColor success;

  /// What needs a look before it fails: a low balance, an expiring card.
  final ExpressiveCustomColor warning;

  /// These tones with each hue turned toward [seed]'s, as Material's colour
  /// harmonisation does (`Blend.harmonize`: at most 15 degrees, half the
  /// way); chroma and tone stay, so the four tones of a group keep their
  /// steps.
  ExpressiveStatusColors harmonizedTo(Color seed) {
    final source = seed.toARGB32();
    int turn(Color c) => Blend.harmonize(c.toARGB32(), source);
    ExpressiveCustomColor group(ExpressiveCustomColor g) =>
        ExpressiveCustomColor(
          color: turn(g.color),
          onColor: turn(g.onColor),
          container: turn(g.container),
          onContainer: turn(g.onContainer),
        );
    return ExpressiveStatusColors(
      success: group(success),
      warning: group(warning),
    );
  }

  /// A copy with the given groups in place of these.
  ExpressiveStatusColors copyWith({
    ExpressiveCustomColor? success,
    ExpressiveCustomColor? warning,
  }) => ExpressiveStatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
  );

  /// [a] and [b] interpolated at [t], colour by colour.
  static ExpressiveStatusColors lerp(
    ExpressiveStatusColors a,
    ExpressiveStatusColors b,
    double t,
  ) {
    if (identical(a, b)) return a;
    ExpressiveCustomColor group(
      ExpressiveCustomColor x,
      ExpressiveCustomColor y,
    ) {
      int mix(Color p, Color q) => Color.lerp(p, q, t)!.toARGB32();
      return ExpressiveCustomColor(
        color: mix(x.color, y.color),
        onColor: mix(x.onColor, y.onColor),
        container: mix(x.container, y.container),
        onContainer: mix(x.onContainer, y.onContainer),
      );
    }

    return ExpressiveStatusColors(
      success: group(a.success, b.success),
      warning: group(a.warning, b.warning),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveStatusColors &&
      other.success == success &&
      other.warning == warning;

  @override
  int get hashCode => Object.hash(success, warning);
}

/// One Expressive theme in one brightness: what every component reads
/// through `context.expressiveTheme`, as Material's components read
/// `ThemeData`.
///
/// Build Expressive's own with [ExpressiveThemeData.baseline], an app's
/// palette with [ExpressiveThemeData.from] its seed, or an app's baked
/// themes with [forApp]; [ExpressiveApp] mounts it (or [ExpressiveTheme],
/// the one root widget, in any app's `builder:`):
///
/// ```dart
/// WidgetsApp(
///   color: const Color(0xFF6750A4),
///   builder: (context, child) => ExpressiveTheme(
///     data: ExpressiveThemeData.baseline(
///       MediaQuery.platformBrightnessOf(context),
///     ),
///     child: child!,
///   ),
/// )
/// ```
@immutable
class ExpressiveThemeData with Diagnosticable {
  /// A theme from its parts. Prefer [ExpressiveThemeData.baseline],
  /// [ExpressiveThemeData.from] or [forApp]: a theme's colours are baked
  /// from its record or derived from a seed, never typed.
  ExpressiveThemeData({
    required this.id,
    required this.brightness,
    required this.expression,
    required this.colors,
    required this.type,
    RawShapeScheme? shapeScheme,
    required this.motion,
    this.stateLayers = ExpressiveStateLayers.tokens,
    this.glyphs = ExpressiveGlyphs.symbols,
    this.extensions = RawThemeExtensions.empty,
    this.chartColors = const ExpressiveChartColors(),
    this.buttonTheme = const ExpressiveComponentThemeData(),
    this.filledButtonTheme = const ExpressiveComponentThemeData(),
    this.tonalButtonTheme = const ExpressiveComponentThemeData(),
    this.outlinedButtonTheme = const ExpressiveComponentThemeData(),
    this.elevatedButtonTheme = const ExpressiveComponentThemeData(),
    this.textButtonTheme = const ExpressiveComponentThemeData(),
    this.iconButtonTheme = const ExpressiveComponentThemeData(),
    this.segmentedButtonTheme = const ExpressiveComponentThemeData(),
    this.chipTheme = const ExpressiveComponentThemeData(),
    this.listTileTheme = const ExpressiveComponentThemeData(),
    this.appBarTheme = const ExpressiveComponentThemeData(),
    this.menuTheme = const ExpressiveComponentThemeData(),
    this.snackBarTheme = const ExpressiveComponentThemeData(),
    this.dialogTheme = const ExpressiveComponentThemeData(),
    this.textFieldTheme = const ExpressiveComponentThemeData(),
    this.cardTheme = const ExpressiveComponentThemeData(),
    this.floatingActionButtonTheme = const ExpressiveComponentThemeData(),
    this.splitButtonTheme = const ExpressiveComponentThemeData(),
    this.checkboxTheme = const ExpressiveComponentThemeData(),
    this.radioTheme = const ExpressiveComponentThemeData(),
    this.switchTheme = const ExpressiveComponentThemeData(),
    this.sliderTheme = const ExpressiveComponentThemeData(),
    this.numberFieldTheme = const ExpressiveComponentThemeData(),
    this.inputOtpTheme = const ExpressiveComponentThemeData(),
    this.selectTheme = const ExpressiveComponentThemeData(),
    this.searchTheme = const ExpressiveComponentThemeData(),
    this.tooltipTheme = const ExpressiveComponentThemeData(),
    this.popoverTheme = const ExpressiveComponentThemeData(),
    this.bottomSheetTheme = const ExpressiveComponentThemeData(),
    this.datePickerTheme = const ExpressiveComponentThemeData(),
    this.timePickerTheme = const ExpressiveComponentThemeData(),
    this.badgeTheme = const ExpressiveComponentThemeData(),
    this.avatarTheme = const ExpressiveComponentThemeData(),
    this.optionTheme = const ExpressiveComponentThemeData(),
    this.messageBubbleTheme = const ExpressiveComponentThemeData(),
    this.bannerTheme = const ExpressiveComponentThemeData(),
    this.toolbarTheme = const ExpressiveComponentThemeData(),
    this.tabTheme = const ExpressiveComponentThemeData(),
    this.tabBarTheme = const ExpressiveComponentThemeData(),
    this.navigationItemTheme = const ExpressiveComponentThemeData(),
    this.navigationRailTheme = const ExpressiveComponentThemeData(),
    this.navigationBarTheme = const ExpressiveComponentThemeData(),
    this.ratingTheme = const ExpressiveComponentThemeData(),
    this.tableTheme = const ExpressiveComponentThemeData(),
    this.chartTheme = const ExpressiveComponentThemeData(),
    this.pageDotsTheme = const ExpressiveComponentThemeData(),
    this.carouselTheme = const ExpressiveComponentThemeData(),
    this.stepProgressTheme = const ExpressiveComponentThemeData(),
    this.meterTheme = const ExpressiveComponentThemeData(),
    this.progressIndicatorTheme = const ExpressiveComponentThemeData(),
    this.imageTheme = const ExpressiveComponentThemeData(),
    this.skeletonTheme = const ExpressiveComponentThemeData(),
    this.statusViewTheme = const ExpressiveComponentThemeData(),
    this.loadingIndicatorTheme = const ExpressiveComponentThemeData(),
    this.sectionHeaderTheme = const ExpressiveComponentThemeData(),
    this.dividerTheme = const ExpressiveComponentThemeData(),
    this.listSectionTheme = const ExpressiveComponentThemeData(),
    this.statTheme = const ExpressiveComponentThemeData(),
    this.timelineTheme = const ExpressiveComponentThemeData(),
    this.descriptionListTheme = const ExpressiveComponentThemeData(),
    this.buttonGroupTheme = const ExpressiveComponentThemeData(),
    this.toggleGroupTheme = const ExpressiveComponentThemeData(),
    this.breadcrumbTheme = const ExpressiveComponentThemeData(),
    this.paginationTheme = const ExpressiveComponentThemeData(),
    this.scrollAreaTheme = const ExpressiveComponentThemeData(),
    this.sheetTheme = const ExpressiveComponentThemeData(),
    this.dataTableTheme = const ExpressiveComponentThemeData(),
    this.fileUploadTheme = const ExpressiveComponentThemeData(),
    this.colorPickerTheme = const ExpressiveComponentThemeData(),
    this.menuBarTheme = const ExpressiveComponentThemeData(),
    this.multiSelectTheme = const ExpressiveComponentThemeData(),
    this.calendarTheme = const ExpressiveComponentThemeData(),
    this._density,
    this._status,
  }) : shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Derives a palette from an app's seed using Material's tonal colour
  /// algorithm (`ColorScheme.fromSeed`): [variant] picks how the seed's
  /// hue spreads over the roles (Material's `DynamicSchemeVariant`; tonal
  /// spot by default, as `fromSeed`'s), and [contrastLevel] is Material's
  /// own, from -1 (reduced) through 0 (standard, the default) to 1 (high).
  /// `ExpressiveHost` wears the high-contrast theme an app hands it when
  /// the platform asks for high contrast (`MediaQuery.highContrastOf`).
  ///
  /// [harmonizeStatus] pulls the success and warning tones' hues toward the
  /// seed, as Material's colour harmonisation does, so a status tag reads as
  /// part of the palette; left false, the status tones are Baseline's.
  ///
  /// [ExpressiveThemeData.baseline] keeps Compose's pinned palette; this
  /// factory makes an app's own.
  ///
  /// ```dart
  /// final theme = ExpressiveThemeData.from(seed: Color(0xff00695c));
  /// final high = ExpressiveThemeData.from(
  ///   seed: Color(0xff00695c),
  ///   contrastLevel: 1,
  /// );
  /// ```
  factory ExpressiveThemeData.from({
    required Color seed,
    Brightness brightness = Brightness.light,
    ExpressiveSchemeVariant variant = ExpressiveSchemeVariant.tonalSpot,
    double contrastLevel = 0,
    bool harmonizeStatus = false,
  }) {
    final base = _baked(expressiveDefaultThemeId, brightness, 0);
    return base.copyWith(
      colors: _seedColors(seed, brightness, contrastLevel, variant),
      status: harmonizeStatus ? base.status.harmonizedTo(seed) : null,
      // The seed's own colours draw the chart: Baseline's chart colours
      // are Baseline's.
      chartColors: const ExpressiveChartColors(),
    );
  }

  /// [seed]'s tonal scheme of [variant] in [brightness] at [contrastLevel],
  /// as Expressive's roles.
  static ExpressiveColorScheme _seedColors(
    Color seed,
    Brightness brightness,
    double contrastLevel, [
    ExpressiveSchemeVariant variant = ExpressiveSchemeVariant.tonalSpot,
  ]) {
    final palette = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.values.byName(variant.name),
      contrastLevel: contrastLevel,
    );
    return ExpressiveColorScheme.fromRoles(
      (role) => switch (role) {
        ExpressiveColorRole.background => palette.surface,
        ExpressiveColorRole.error => palette.error,
        ExpressiveColorRole.errorContainer => palette.errorContainer,
        ExpressiveColorRole.inverseOnSurface => palette.onInverseSurface,
        ExpressiveColorRole.inversePrimary => palette.inversePrimary,
        ExpressiveColorRole.inverseSurface => palette.inverseSurface,
        ExpressiveColorRole.onBackground => palette.onSurface,
        ExpressiveColorRole.onError => palette.onError,
        ExpressiveColorRole.onErrorContainer => palette.onErrorContainer,
        ExpressiveColorRole.onPrimary => palette.onPrimary,
        ExpressiveColorRole.onPrimaryContainer => palette.onPrimaryContainer,
        ExpressiveColorRole.onPrimaryFixed => palette.onPrimaryFixed,
        ExpressiveColorRole.onPrimaryFixedVariant =>
          palette.onPrimaryFixedVariant,
        ExpressiveColorRole.onSecondary => palette.onSecondary,
        ExpressiveColorRole.onSecondaryContainer =>
          palette.onSecondaryContainer,
        ExpressiveColorRole.onSecondaryFixed => palette.onSecondaryFixed,
        ExpressiveColorRole.onSecondaryFixedVariant =>
          palette.onSecondaryFixedVariant,
        ExpressiveColorRole.onSurface => palette.onSurface,
        ExpressiveColorRole.onSurfaceVariant => palette.onSurfaceVariant,
        ExpressiveColorRole.onTertiary => palette.onTertiary,
        ExpressiveColorRole.onTertiaryContainer => palette.onTertiaryContainer,
        ExpressiveColorRole.onTertiaryFixed => palette.onTertiaryFixed,
        ExpressiveColorRole.onTertiaryFixedVariant =>
          palette.onTertiaryFixedVariant,
        ExpressiveColorRole.outline => palette.outline,
        ExpressiveColorRole.outlineVariant => palette.outlineVariant,
        ExpressiveColorRole.primary => palette.primary,
        ExpressiveColorRole.primaryContainer => palette.primaryContainer,
        ExpressiveColorRole.primaryFixed => palette.primaryFixed,
        ExpressiveColorRole.primaryFixedDim => palette.primaryFixedDim,
        ExpressiveColorRole.scrim => palette.scrim,
        ExpressiveColorRole.secondary => palette.secondary,
        ExpressiveColorRole.secondaryContainer => palette.secondaryContainer,
        ExpressiveColorRole.secondaryFixed => palette.secondaryFixed,
        ExpressiveColorRole.secondaryFixedDim => palette.secondaryFixedDim,
        ExpressiveColorRole.surface => palette.surface,
        ExpressiveColorRole.surfaceBright => palette.surfaceBright,
        ExpressiveColorRole.surfaceContainer => palette.surfaceContainer,
        ExpressiveColorRole.surfaceContainerHigh =>
          palette.surfaceContainerHigh,
        ExpressiveColorRole.surfaceContainerHighest =>
          palette.surfaceContainerHighest,
        ExpressiveColorRole.surfaceContainerLow => palette.surfaceContainerLow,
        ExpressiveColorRole.surfaceContainerLowest =>
          palette.surfaceContainerLowest,
        ExpressiveColorRole.surfaceDim => palette.surfaceDim,
        ExpressiveColorRole.surfaceTint => palette.surfaceTint,
        ExpressiveColorRole.surfaceVariant => palette.surfaceContainerHighest,
        ExpressiveColorRole.tertiary => palette.tertiary,
        ExpressiveColorRole.tertiaryContainer => palette.tertiaryContainer,
        ExpressiveColorRole.tertiaryFixed => palette.tertiaryFixed,
        ExpressiveColorRole.tertiaryFixedDim => palette.tertiaryFixedDim,
      },
      shadow: palette.shadow,
    );
  }

  /// [spec], an app's baked theme, in [brightness]. Throws an
  /// [ArgumentError] for a record `theme.json` would refuse, and a
  /// [StateError] unless its colours carry exactly the
  /// [ExpressiveColorRole]s.
  factory ExpressiveThemeData.fromBaked(
    ExpressiveThemeSpec spec,
    Brightness brightness,
  ) => _fromBaked(_bake(spec), brightness);

  /// The theme [id] in [brightness] for an app whose own baked themes are
  /// [appThemes]: the app theme of that id, else the system preset. Throws
  /// an [ArgumentError] for an id neither has, and when two app themes
  /// share an id.
  static ExpressiveThemeData forApp(
    String id,
    List<ExpressiveThemeSpec> appThemes,
    Brightness brightness,
  ) {
    final ids = <String>{};
    for (final spec in appThemes) {
      if (!ids.add(spec.id)) {
        throw ArgumentError.value(
          spec.id,
          'appThemes',
          'Two app themes are named "${spec.id}"',
        );
      }
    }
    for (final spec in appThemes) {
      if (spec.id == id) return ExpressiveThemeData.fromBaked(spec, brightness);
    }
    final baked = expressiveBakedThemes[id];
    if (baked == null) {
      throw ArgumentError.value(
        id,
        'id',
        'Neither the app nor Expressive has a theme "$id"; the app has '
            '${ids.isEmpty ? 'none' : ids.join(', ')} and Expressive has '
            '${expressiveBakedThemes.keys.join(', ')}',
      );
    }
    return _baked(id, brightness, baked.contrast);
  }

  /// Expressive's own theme: Compose's default scheme, what
  /// `MaterialExpressiveTheme` paints unthemed (seed #6750A4, tonal spot,
  /// Expressive motion, balanced), in [brightness] at [contrastLevel]:
  /// Material's -1 (reduced) to 1 (high), 0 standard by default. Any level
  /// but the standard one is taken from the seed as
  /// [ExpressiveThemeData.from] does.
  ///
  /// ```dart
  /// final day = ExpressiveThemeData.baseline();
  /// final highNight = ExpressiveThemeData.baseline(Brightness.dark, 1);
  /// ```
  factory ExpressiveThemeData.baseline([
    Brightness brightness = Brightness.light,
    double contrastLevel = 0,
  ]) => _baked(expressiveDefaultThemeId, brightness, contrastLevel);

  /// The theme in force at [context]: the nearest [ExpressiveTheme]'s, else
  /// the default preset in the platform's brightness. The same as
  /// `context.expressiveTheme` and [ExpressiveTheme.of].
  static ExpressiveThemeData of(BuildContext context) =>
      ExpressiveTheme.of(context);

  /// The baked theme [id] in [brightness] at [contrastLevel].
  static ExpressiveThemeData _baked(
    String id,
    Brightness brightness,
    double contrastLevel,
  ) {
    final baked = expressiveBakedThemes[id];
    if (baked == null) {
      throw ArgumentError.value(
        id,
        'id',
        'Expressive has no theme "$id"; it has '
            '${expressiveBakedThemes.keys.join(', ')}',
      );
    }
    final level = contrastLevel;
    var theme = _fromBaked(baked, brightness);
    if (id == expressiveDefaultThemeId) {
      final chart = _baselineChartColors(brightness, level);
      if (chart != null) theme = theme.copyWith(chartColors: chart);
    }
    if (level != baked.contrast) {
      final colors = expressiveBakedAtContrast(baked, level)
          ? expressiveResolveColors(baked, brightness, contrast: level)
          : _seedColors(
              Color(baked.seed),
              brightness,
              level,
              ExpressiveSchemeVariant.values.byName(baked.variant),
            );
      theme = theme.copyWith(colors: colors);
    }
    return theme;
  }

  static final RegExp _themeId = RegExp(r'^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$');

  /// [spec] as the internal baked theme the foundations resolve: its
  /// record and colours, the one type scale and Compose's corner scale.
  static ExpressiveBakedTheme _bake(ExpressiveThemeSpec spec) {
    if (!_themeId.hasMatch(spec.id)) {
      throw ArgumentError.value(spec.id, 'spec.id', 'Not a lower-case slug');
    }
    return ExpressiveBakedTheme(
      id: spec.id,
      seed: spec.seed,
      variant: spec.variant.name,
      contrast: spec.contrast,
      expression: spec.expression.name,
      source: null,
      colors: ExpressiveBakedColors(
        light: spec.light,
        dark: spec.dark,
        statusLight: spec.statusLight,
        statusDark: spec.statusDark,
      ),
      type: const ExpressiveBakedTextTheme(),
      shapes: expressiveComposeDefaultShapes,
      motion: ExpressiveBakedMotion(scheme: spec.motion.name),
    );
  }

  static ExpressiveThemeData _fromBaked(
    ExpressiveBakedTheme baked,
    Brightness brightness,
  ) => ExpressiveThemeData(
    id: baked.id,
    brightness: brightness,
    expression: ExpressiveExpression.values.byName(baked.expression),
    colors: expressiveResolveColors(baked, brightness),
    type: expressiveResolveTextTheme(baked, brightness),
    shapeScheme: expressiveResolveShapeScheme(baked),
    motion: expressiveResolveMotion(baked, brightness),
    status: _resolveStatus(baked, brightness),
  );

  /// The theme's id: its `themes/<id>/` directory and preset name.
  final String id;

  /// Light or dark. Dark is generated, never an inversion of light.
  final Brightness brightness;

  /// The theme's expression budget.
  final ExpressiveExpression expression;

  /// The colour roles (`color.dart`).
  final ExpressiveColorScheme colors;

  /// The type scale (`type.dart`).
  final ExpressiveTextTheme type;

  /// The shapes an app can change, drawn as given: M3's five corner steps
  /// by default ([defaultShapeScheme]). A chip, a menu and a snackbar take extra small or small; a card
  /// and the square button shapes medium; a sheet and a navigation drawer
  /// large; a dialog and a large FAB extra large. Large increased (large
  /// plus 4), extra large increased (extra large plus 4) and extra extra
  /// large (extra large times 12/7) follow their step, as M3 Expressive
  /// derives them. Full stays round: buttons, FABs and chips morph between
  /// full and their size's square step as they are pressed and toggled.
  /// The scheme's corner style, [RawCornerScale.fullMaxRadius],
  /// stroke and depth reach every part. Its steps keep a part's body: an
  /// inward cut (notch, step, concave) leaves pills and circles round and
  /// cuts at most a third of the shorter side
  /// ([ExpressiveCornerBorder.keepsBody]). A shape or cut an app passes to a
  /// part theme or a widget's style draws as given, past a third of the side
  /// too, even where it splits a switch's thumb.
  ///
  /// [shapeRanges] holds the ranges Expressive's own presets keep to, for an
  /// editor's sliders and an app's docs; nothing applies them.
  ///
  /// | Shape | Expressive's | Range | Why |
  /// |---|---|---|---|
  /// | extra small | 4 | 0–8 | past 8 it meets small |
  /// | small | 8 | 4–12 | between its neighbours, so the scale keeps its order |
  /// | medium | 12 | 8–16 | cards and the square button shapes read from it |
  /// | large | 16 | 12–24 | sheets and navigation drawers |
  /// | extra large | 28 | 20–36 | well above large: M3 Expressive's roundness contrast |
  /// | full | round | fixed | the round end of the press morph |
  ///
  /// [shapes] is this scheme as the ten steps the parts read. A part's own
  /// corners go on its style as `corners`, each corner a step of this scale.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(shapeScheme: ExpressiveThemeData.defaultShapeScheme.copyWith(corners: ExpressiveThemeData.defaultShapeScheme.corners.copyWith(medium: 16)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Expressive's own corner steps (M3's): 4, 8, 12, 16 and 28.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 4,
      small: 8,
      medium: 12,
      large: 16,
      extraLarge: 28,
    ),
  );

  /// The ranges Expressive's own shapes keep to (the table on
  /// [shapeScheme]), for an editor's sliders and an app's docs. Nothing
  /// applies them: a scheme outside them is drawn as given.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(4, 12),
    medium: RawBand(8, 16),
    large: RawBand(12, 24),
    extraLarge: RawBand(20, 36),
  );

  /// The shape scale every part reads (M3's `extraSmall` to
  /// `extraExtraLarge` and `full`): [shapeScheme]'s steps and the steps
  /// derived from them. A component theme's `shape` or `corners` sets one
  /// part's.
  late final ExpressiveShapes shapes = ExpressiveShapes.fromScheme(shapeScheme);

  final ExpressiveDensity? _density;

  /// Density, in Flutter's steps ([ExpressiveDensity.standard],
  /// `comfortable`, `compact`): unset, it adapts to the platform
  /// ([ExpressiveDensity.adaptivePlatformDensity]), compact where a pointer
  /// is the norm (macOS, Windows, Linux) and standard on touch. Touch
  /// targets keep their accessible minimum at every density.
  ExpressiveDensity get density =>
      _density ?? ExpressiveDensity.adaptivePlatformDensity;

  /// The motion scheme and its springs (`motion.dart`). A component reads
  /// its springs where it runs, with `ExpressiveMotion.of(context)`, which
  /// adds a Standard-pinned subtree and Reduce Motion to this scheme.
  final ExpressiveMotion motion;

  final ExpressiveStatusColors? _status;

  /// The status tones ([ExpressiveStatusColors]): the baked theme's, or the
  /// default preset's in this brightness for a theme built without them.
  ExpressiveStatusColors get status =>
      _status ?? (_defaultStatus[brightness] ??= _bakedStatus(brightness));

  static final Map<Brightness, ExpressiveStatusColors> _defaultStatus =
      <Brightness, ExpressiveStatusColors>{};

  static ExpressiveStatusColors _bakedStatus(Brightness brightness) =>
      _resolveStatus(
        expressiveBakedThemes[expressiveDefaultThemeId]!,
        brightness,
      )!;

  /// Every common button's, under the kind's own ([filledButtonTheme],
  /// [tonalButtonTheme], [outlinedButtonTheme], [elevatedButtonTheme],
  /// [textButtonTheme]).
  final ExpressiveComponentThemeData buttonTheme;

  /// The filled button's, over [buttonTheme].
  final ExpressiveComponentThemeData filledButtonTheme;

  /// The tonal button's (`ExpressiveFilledButton.tonal`), over [buttonTheme].
  final ExpressiveComponentThemeData tonalButtonTheme;

  /// The outlined button's, over [buttonTheme].
  final ExpressiveComponentThemeData outlinedButtonTheme;

  /// The elevated button's, over [buttonTheme].
  final ExpressiveComponentThemeData elevatedButtonTheme;

  /// The text button's, over [buttonTheme].
  final ExpressiveComponentThemeData textButtonTheme;

  /// The icon button's.
  final ExpressiveComponentThemeData iconButtonTheme;

  /// A segment's.
  final ExpressiveComponentThemeData segmentedButtonTheme;

  /// A chip's.
  final ExpressiveComponentThemeData chipTheme;

  /// A list row's.
  final ExpressiveComponentThemeData listTileTheme;

  /// The app bar's.
  final ExpressiveComponentThemeData appBarTheme;

  /// A menu's.
  final ExpressiveComponentThemeData menuTheme;

  /// The snackbar's.
  final ExpressiveComponentThemeData snackBarTheme;

  /// The alert dialog's.
  final ExpressiveComponentThemeData dialogTheme;

  /// A text field's.
  final ExpressiveComponentThemeData textFieldTheme;

  /// Visual slots for the card component.
  final ExpressiveComponentThemeData cardTheme;

  /// Visual slots for the fab component.
  final ExpressiveComponentThemeData floatingActionButtonTheme;

  /// Visual slots for the splitButton component.
  final ExpressiveComponentThemeData splitButtonTheme;

  /// Visual slots for the checkbox component.
  final ExpressiveComponentThemeData checkboxTheme;

  /// Visual slots for the radio component.
  final ExpressiveComponentThemeData radioTheme;

  /// Visual slots for the switchControl component.
  final ExpressiveComponentThemeData switchTheme;

  /// Visual slots for the slider component.
  final ExpressiveComponentThemeData sliderTheme;

  /// Visual slots for the quantityStepper component.
  final ExpressiveComponentThemeData numberFieldTheme;

  /// Visual slots for the codeField component.
  final ExpressiveComponentThemeData inputOtpTheme;

  /// Visual slots for the select component.
  final ExpressiveComponentThemeData selectTheme;

  /// Visual slots for the search component.
  final ExpressiveComponentThemeData searchTheme;

  /// Visual slots for the tooltip component.
  final ExpressiveComponentThemeData tooltipTheme;

  /// Visual slots for the popover component.
  final ExpressiveComponentThemeData popoverTheme;

  /// Visual slots for the bottomSheet component.
  final ExpressiveComponentThemeData bottomSheetTheme;

  /// Visual slots for the datePicker component.
  final ExpressiveComponentThemeData datePickerTheme;

  /// Visual slots for the timePicker component.
  final ExpressiveComponentThemeData timePickerTheme;

  /// Visual slots for the badge component.
  final ExpressiveComponentThemeData badgeTheme;

  /// Visual slots for the avatar component.
  final ExpressiveComponentThemeData avatarTheme;

  /// Visual slots for the option component.
  final ExpressiveComponentThemeData optionTheme;

  /// Visual slots for the messageBubble component.
  final ExpressiveComponentThemeData messageBubbleTheme;

  /// Visual slots for the banner component.
  final ExpressiveComponentThemeData bannerTheme;

  /// Visual slots for the toolbar component.
  final ExpressiveComponentThemeData toolbarTheme;

  /// Visual slots for the tab component.
  final ExpressiveComponentThemeData tabTheme;

  /// Visual slots for the tabBar component.
  final ExpressiveComponentThemeData tabBarTheme;

  /// Visual slots for the navigationItem component.
  final ExpressiveComponentThemeData navigationItemTheme;

  /// Visual slots for the navigationRail component.
  final ExpressiveComponentThemeData navigationRailTheme;

  /// Visual slots for the navigationBar component.
  final ExpressiveComponentThemeData navigationBarTheme;

  /// Visual slots for the rating component.
  final ExpressiveComponentThemeData ratingTheme;

  /// Visual slots for the table component.
  final ExpressiveComponentThemeData tableTheme;

  /// Visual slots for chart frames and content.
  final ExpressiveComponentThemeData chartTheme;

  /// Visual slots for the pageDots family.
  final ExpressiveComponentThemeData pageDotsTheme;

  /// Visual slots for the carousel family.
  final ExpressiveComponentThemeData carouselTheme;

  /// Visual slots for the stepProgress family.
  final ExpressiveComponentThemeData stepProgressTheme;

  /// Visual slots for the meter family.
  final ExpressiveComponentThemeData meterTheme;

  /// Visual slots for the progressIndicator family.
  final ExpressiveComponentThemeData progressIndicatorTheme;

  /// Visual slots for the image family.
  final ExpressiveComponentThemeData imageTheme;

  /// Visual slots for the skeleton family.
  final ExpressiveComponentThemeData skeletonTheme;

  /// Visual slots for the screenState family.
  final ExpressiveComponentThemeData statusViewTheme;

  /// Visual slots for the loadingIndicator family.
  final ExpressiveComponentThemeData loadingIndicatorTheme;

  /// The section header's: its words (textStyle, foregroundColor), padding and ground.
  final ExpressiveComponentThemeData sectionHeaderTheme;

  /// The divider's: its line (foregroundColor, side's width) and padding (its insets).
  final ExpressiveComponentThemeData dividerTheme;

  /// The list section's: its segments' ground (backgroundColor) and footer words (textStyle, foregroundColor).
  final ExpressiveComponentThemeData listSectionTheme;

  /// The stat's: its number (textStyle, foregroundColor), padding and ground.
  final ExpressiveComponentThemeData statTheme;

  /// The timeline's: titles (textStyle, foregroundColor), line and resting marks (outline), the current mark (backgroundColor).
  final ExpressiveComponentThemeData timelineTheme;

  /// The description list's: values (textStyle, foregroundColor) and each row's padding.
  final ExpressiveComponentThemeData descriptionListTheme;

  /// The button group's: a style its buttons take, under each button's own.
  final ExpressiveComponentThemeData buttonGroupTheme;

  /// The toggle group's segments: ground, ink, edge, outline and words, state by state.
  final ExpressiveComponentThemeData toggleGroupTheme;

  /// The breadcrumb's: its ancestors take it as their buttons' style; the current step its words in the selected state; the chevrons its outline.
  final ExpressiveComponentThemeData breadcrumbTheme;

  /// The pagination's: its page and arrow buttons take it as their style, the current page in the selected state; the page count its words.
  final ExpressiveComponentThemeData paginationTheme;

  /// The scroll area's: the thumb (foregroundColor and shape, state by state: hovered, pressed), the track (backgroundColor) and its edge (side).
  final ExpressiveComponentThemeData scrollAreaTheme;

  /// The side sheet's: its ground and ink (backgroundColor, foregroundColor), outline, title words (textStyle) and body padding.
  final ExpressiveComponentThemeData sheetTheme;

  /// The data table's: header words (textStyle, foregroundColor; a sorted column in the selected state) and rows (backgroundColor, foregroundColor, shape, state by state; a chosen row selected).
  final ExpressiveComponentThemeData dataTableTheme;

  /// The file upload's area: ground, ink, edge (side), outline and padding, state by state (dragged while a file is over it, error).
  final ExpressiveComponentThemeData fileUploadTheme;

  /// The color picker's: the area's outline (shape) and the swatch's edge (side).
  final ExpressiveComponentThemeData colorPickerTheme;

  /// The menu bar's: the bar's ground (backgroundColor at rest), outline and padding; its titles' words and ink (textStyle, foregroundColor) and an open title's ground (backgroundColor in the selected state).
  final ExpressiveComponentThemeData menuBarTheme;

  /// The multi-select's field: its edge (side), ground, ink and outline, state by state (focused, hovered, error, disabled).
  final ExpressiveComponentThemeData multiSelectTheme;

  /// The calendar's days: ground, ink, outline and words, state by state (a chosen day selected, an unavailable one disabled), today's ring (side) and the range band (outline).
  final ExpressiveComponentThemeData calendarTheme;

  /// Every component theme, in the constructor's order.
  List<ExpressiveComponentThemeData> get _componentThemes =>
      <ExpressiveComponentThemeData>[
        buttonTheme,
        filledButtonTheme,
        tonalButtonTheme,
        outlinedButtonTheme,
        elevatedButtonTheme,
        textButtonTheme,
        iconButtonTheme,
        segmentedButtonTheme,
        chipTheme,
        listTileTheme,
        appBarTheme,
        menuTheme,
        snackBarTheme,
        dialogTheme,
        textFieldTheme,
        cardTheme,
        floatingActionButtonTheme,
        splitButtonTheme,
        checkboxTheme,
        radioTheme,
        switchTheme,
        sliderTheme,
        numberFieldTheme,
        inputOtpTheme,
        selectTheme,
        searchTheme,
        tooltipTheme,
        popoverTheme,
        bottomSheetTheme,
        datePickerTheme,
        timePickerTheme,
        badgeTheme,
        avatarTheme,
        optionTheme,
        messageBubbleTheme,
        bannerTheme,
        toolbarTheme,
        tabTheme,
        tabBarTheme,
        navigationItemTheme,
        navigationRailTheme,
        navigationBarTheme,
        ratingTheme,
        tableTheme,
        chartTheme,
        pageDotsTheme,
        carouselTheme,
        stepProgressTheme,
        meterTheme,
        progressIndicatorTheme,
        imageTheme,
        skeletonTheme,
        statusViewTheme,
        loadingIndicatorTheme,
        sectionHeaderTheme,
        dividerTheme,
        listSectionTheme,
        statTheme,
        timelineTheme,
        descriptionListTheme,
        buttonGroupTheme,
        toggleGroupTheme,
        breadcrumbTheme,
        paginationTheme,
        scrollAreaTheme,
        sheetTheme,
        dataTableTheme,
        fileUploadTheme,
        colorPickerTheme,
        menuBarTheme,
        multiSelectTheme,
        calendarTheme,
      ];

  List<(String, ExpressiveComponentThemeData)> get _componentThemeEntries =>
      <(String, ExpressiveComponentThemeData)>[
        ('buttonTheme', buttonTheme),
        ('filledButtonTheme', filledButtonTheme),
        ('tonalButtonTheme', tonalButtonTheme),
        ('outlinedButtonTheme', outlinedButtonTheme),
        ('elevatedButtonTheme', elevatedButtonTheme),
        ('textButtonTheme', textButtonTheme),
        ('iconButtonTheme', iconButtonTheme),
        ('segmentedButtonTheme', segmentedButtonTheme),
        ('chipTheme', chipTheme),
        ('listTileTheme', listTileTheme),
        ('appBarTheme', appBarTheme),
        ('menuTheme', menuTheme),
        ('snackBarTheme', snackBarTheme),
        ('dialogTheme', dialogTheme),
        ('textFieldTheme', textFieldTheme),
        ('cardTheme', cardTheme),
        ('floatingActionButtonTheme', floatingActionButtonTheme),
        ('splitButtonTheme', splitButtonTheme),
        ('checkboxTheme', checkboxTheme),
        ('radioTheme', radioTheme),
        ('switchTheme', switchTheme),
        ('sliderTheme', sliderTheme),
        ('numberFieldTheme', numberFieldTheme),
        ('inputOtpTheme', inputOtpTheme),
        ('selectTheme', selectTheme),
        ('searchTheme', searchTheme),
        ('tooltipTheme', tooltipTheme),
        ('popoverTheme', popoverTheme),
        ('bottomSheetTheme', bottomSheetTheme),
        ('datePickerTheme', datePickerTheme),
        ('timePickerTheme', timePickerTheme),
        ('badgeTheme', badgeTheme),
        ('avatarTheme', avatarTheme),
        ('optionTheme', optionTheme),
        ('messageBubbleTheme', messageBubbleTheme),
        ('bannerTheme', bannerTheme),
        ('toolbarTheme', toolbarTheme),
        ('tabTheme', tabTheme),
        ('tabBarTheme', tabBarTheme),
        ('navigationItemTheme', navigationItemTheme),
        ('navigationRailTheme', navigationRailTheme),
        ('navigationBarTheme', navigationBarTheme),
        ('ratingTheme', ratingTheme),
        ('tableTheme', tableTheme),
        ('chartTheme', chartTheme),
        ('pageDotsTheme', pageDotsTheme),
        ('carouselTheme', carouselTheme),
        ('stepProgressTheme', stepProgressTheme),
        ('meterTheme', meterTheme),
        ('progressIndicatorTheme', progressIndicatorTheme),
        ('imageTheme', imageTheme),
        ('skeletonTheme', skeletonTheme),
        ('statusViewTheme', statusViewTheme),
        ('loadingIndicatorTheme', loadingIndicatorTheme),
        ('sectionHeaderTheme', sectionHeaderTheme),
        ('dividerTheme', dividerTheme),
        ('listSectionTheme', listSectionTheme),
        ('statTheme', statTheme),
        ('timelineTheme', timelineTheme),
        ('descriptionListTheme', descriptionListTheme),
        ('buttonGroupTheme', buttonGroupTheme),
        ('toggleGroupTheme', toggleGroupTheme),
        ('breadcrumbTheme', breadcrumbTheme),
        ('paginationTheme', paginationTheme),
        ('scrollAreaTheme', scrollAreaTheme),
        ('sheetTheme', sheetTheme),
        ('dataTableTheme', dataTableTheme),
        ('fileUploadTheme', fileUploadTheme),
        ('colorPickerTheme', colorPickerTheme),
        ('menuBarTheme', menuBarTheme),
        ('multiSelectTheme', multiSelectTheme),
        ('calendarTheme', calendarTheme),
      ];

  /// The state-layer opacities every part shows over its container when
  /// hovered, focused, pressed or dragged (`states.dart`): Compose's
  /// `StateTokens` by default.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(stateLayers: ExpressiveStateLayers.tokens.copyWith(hoverOpacity: .04))
  /// ```
  final ExpressiveStateLayers stateLayers;

  /// The glyphs a part draws by role (ui_core's `RawGlyph`): a dialog's and
  /// a chip's close, a menu's and a list's check, the chevrons, a field's
  /// reveal and conceal, a table's sort marks, a snackbar's and a banner's
  /// status. Material Symbols Rounded by default
  /// ([ExpressiveGlyphs.symbols]); `merge` an app's own roles over them.
  /// A glyph an app hands a part's slot is drawn as given.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(glyphs: ExpressiveGlyphs.symbols.merge(const RawGlyphs.icons({RawGlyph.close: ExpressiveSymbols.cancel})))
  /// ```
  final RawGlyphs glyphs;

  /// An app's own tokens on the theme, each a [RawThemeExtension] (here
  /// `brandTokens`), found by type ([extension]), merged and lerped as
  /// Flutter's `ThemeData.extensions` are.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(extensions: RawThemeExtensions([brandTokens]))
  /// ```
  final RawThemeExtensions extensions;

  /// The extension of type [T] on [extensions], or null: an app reads its own
  /// with `context.expressiveTheme.extension<BrandTokens>()`.
  T? extension<T>() => extensions.get<T>();

  /// The colours a chart draws its band and series in where the chart
  /// gives none ([ExpressiveChartColors]).
  final ExpressiveChartColors chartColors;

  /// Tonal and shadow elevation in this theme's colours (`elevation.dart`).
  ExpressiveElevation get elevation =>
      ExpressiveElevation(colors, depth: shapeScheme.depth ?? 1);

  /// A line [width] of the look's design (Material's 1 dp outlines, its
  /// 2 dp focused field outline) in this theme's `shapeScheme.stroke`: as
  /// designed when the scheme opens none, else scaled by it, so a stroke of
  /// 2 draws every outline twice as heavy. A hairline stays a hairline.
  double lineWidth(double width) {
    final stroke = shapeScheme.stroke;
    return stroke == null ? width : width * stroke;
  }

  /// This theme with the parts given replaced: an app's own override of
  /// one foundation, or a subtree's (mount it on an [ExpressiveTheme]). A
  /// named component theme (`chipTheme:`) replaces that one.
  ExpressiveThemeData copyWith({
    ExpressiveExpression? expression,
    ExpressiveColorScheme? colors,
    ExpressiveTextTheme? type,
    RawShapeScheme? shapeScheme,
    ExpressiveDensity? density,
    ExpressiveMotion? motion,
    ExpressiveStatusColors? status,
    ExpressiveStateLayers? stateLayers,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    ExpressiveChartColors? chartColors,
    ExpressiveComponentThemeData? buttonTheme,
    ExpressiveComponentThemeData? filledButtonTheme,
    ExpressiveComponentThemeData? tonalButtonTheme,
    ExpressiveComponentThemeData? outlinedButtonTheme,
    ExpressiveComponentThemeData? elevatedButtonTheme,
    ExpressiveComponentThemeData? textButtonTheme,
    ExpressiveComponentThemeData? iconButtonTheme,
    ExpressiveComponentThemeData? segmentedButtonTheme,
    ExpressiveComponentThemeData? chipTheme,
    ExpressiveComponentThemeData? listTileTheme,
    ExpressiveComponentThemeData? appBarTheme,
    ExpressiveComponentThemeData? menuTheme,
    ExpressiveComponentThemeData? snackBarTheme,
    ExpressiveComponentThemeData? dialogTheme,
    ExpressiveComponentThemeData? textFieldTheme,
    ExpressiveComponentThemeData? cardTheme,
    ExpressiveComponentThemeData? floatingActionButtonTheme,
    ExpressiveComponentThemeData? splitButtonTheme,
    ExpressiveComponentThemeData? checkboxTheme,
    ExpressiveComponentThemeData? radioTheme,
    ExpressiveComponentThemeData? switchTheme,
    ExpressiveComponentThemeData? sliderTheme,
    ExpressiveComponentThemeData? numberFieldTheme,
    ExpressiveComponentThemeData? inputOtpTheme,
    ExpressiveComponentThemeData? selectTheme,
    ExpressiveComponentThemeData? searchTheme,
    ExpressiveComponentThemeData? tooltipTheme,
    ExpressiveComponentThemeData? popoverTheme,
    ExpressiveComponentThemeData? bottomSheetTheme,
    ExpressiveComponentThemeData? datePickerTheme,
    ExpressiveComponentThemeData? timePickerTheme,
    ExpressiveComponentThemeData? badgeTheme,
    ExpressiveComponentThemeData? avatarTheme,
    ExpressiveComponentThemeData? optionTheme,
    ExpressiveComponentThemeData? messageBubbleTheme,
    ExpressiveComponentThemeData? bannerTheme,
    ExpressiveComponentThemeData? toolbarTheme,
    ExpressiveComponentThemeData? tabTheme,
    ExpressiveComponentThemeData? tabBarTheme,
    ExpressiveComponentThemeData? navigationItemTheme,
    ExpressiveComponentThemeData? navigationRailTheme,
    ExpressiveComponentThemeData? navigationBarTheme,
    ExpressiveComponentThemeData? ratingTheme,
    ExpressiveComponentThemeData? loadingIndicatorTheme,
    ExpressiveComponentThemeData? sectionHeaderTheme,
    ExpressiveComponentThemeData? dividerTheme,
    ExpressiveComponentThemeData? listSectionTheme,
    ExpressiveComponentThemeData? statTheme,
    ExpressiveComponentThemeData? timelineTheme,
    ExpressiveComponentThemeData? descriptionListTheme,
    ExpressiveComponentThemeData? buttonGroupTheme,
    ExpressiveComponentThemeData? toggleGroupTheme,
    ExpressiveComponentThemeData? breadcrumbTheme,
    ExpressiveComponentThemeData? paginationTheme,
    ExpressiveComponentThemeData? scrollAreaTheme,
    ExpressiveComponentThemeData? sheetTheme,
    ExpressiveComponentThemeData? dataTableTheme,
    ExpressiveComponentThemeData? fileUploadTheme,
    ExpressiveComponentThemeData? colorPickerTheme,
    ExpressiveComponentThemeData? menuBarTheme,
    ExpressiveComponentThemeData? multiSelectTheme,
    ExpressiveComponentThemeData? calendarTheme,
    ExpressiveComponentThemeData? statusViewTheme,
    ExpressiveComponentThemeData? skeletonTheme,
    ExpressiveComponentThemeData? imageTheme,
    ExpressiveComponentThemeData? progressIndicatorTheme,
    ExpressiveComponentThemeData? meterTheme,
    ExpressiveComponentThemeData? stepProgressTheme,
    ExpressiveComponentThemeData? chartTheme,
    ExpressiveComponentThemeData? pageDotsTheme,
    ExpressiveComponentThemeData? carouselTheme,
    ExpressiveComponentThemeData? tableTheme,
  }) => ExpressiveThemeData(
    id: id,
    brightness: brightness,
    expression: expression ?? this.expression,
    colors: colors ?? this.colors,
    type: type ?? this.type,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    density: density ?? _density,
    motion: motion ?? this.motion,
    status: status ?? _status,
    stateLayers: stateLayers ?? this.stateLayers,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
    chartColors: chartColors ?? this.chartColors,
    buttonTheme: buttonTheme ?? this.buttonTheme,
    filledButtonTheme: filledButtonTheme ?? this.filledButtonTheme,
    tonalButtonTheme: tonalButtonTheme ?? this.tonalButtonTheme,
    outlinedButtonTheme: outlinedButtonTheme ?? this.outlinedButtonTheme,
    elevatedButtonTheme: elevatedButtonTheme ?? this.elevatedButtonTheme,
    textButtonTheme: textButtonTheme ?? this.textButtonTheme,
    iconButtonTheme: iconButtonTheme ?? this.iconButtonTheme,
    segmentedButtonTheme: segmentedButtonTheme ?? this.segmentedButtonTheme,
    chipTheme: chipTheme ?? this.chipTheme,
    listTileTheme: listTileTheme ?? this.listTileTheme,
    appBarTheme: appBarTheme ?? this.appBarTheme,
    menuTheme: menuTheme ?? this.menuTheme,
    snackBarTheme: snackBarTheme ?? this.snackBarTheme,
    dialogTheme: dialogTheme ?? this.dialogTheme,
    textFieldTheme: textFieldTheme ?? this.textFieldTheme,
    cardTheme: cardTheme ?? this.cardTheme,
    floatingActionButtonTheme:
        floatingActionButtonTheme ?? this.floatingActionButtonTheme,
    splitButtonTheme: splitButtonTheme ?? this.splitButtonTheme,
    checkboxTheme: checkboxTheme ?? this.checkboxTheme,
    radioTheme: radioTheme ?? this.radioTheme,
    switchTheme: switchTheme ?? this.switchTheme,
    sliderTheme: sliderTheme ?? this.sliderTheme,
    numberFieldTheme: numberFieldTheme ?? this.numberFieldTheme,
    inputOtpTheme: inputOtpTheme ?? this.inputOtpTheme,
    selectTheme: selectTheme ?? this.selectTheme,
    searchTheme: searchTheme ?? this.searchTheme,
    tooltipTheme: tooltipTheme ?? this.tooltipTheme,
    popoverTheme: popoverTheme ?? this.popoverTheme,
    bottomSheetTheme: bottomSheetTheme ?? this.bottomSheetTheme,
    datePickerTheme: datePickerTheme ?? this.datePickerTheme,
    timePickerTheme: timePickerTheme ?? this.timePickerTheme,
    badgeTheme: badgeTheme ?? this.badgeTheme,
    avatarTheme: avatarTheme ?? this.avatarTheme,
    optionTheme: optionTheme ?? this.optionTheme,
    messageBubbleTheme: messageBubbleTheme ?? this.messageBubbleTheme,
    bannerTheme: bannerTheme ?? this.bannerTheme,
    toolbarTheme: toolbarTheme ?? this.toolbarTheme,
    tabTheme: tabTheme ?? this.tabTheme,
    tabBarTheme: tabBarTheme ?? this.tabBarTheme,
    navigationItemTheme: navigationItemTheme ?? this.navigationItemTheme,
    navigationRailTheme: navigationRailTheme ?? this.navigationRailTheme,
    navigationBarTheme: navigationBarTheme ?? this.navigationBarTheme,
    ratingTheme: ratingTheme ?? this.ratingTheme,
    tableTheme: tableTheme ?? this.tableTheme,
    chartTheme: chartTheme ?? this.chartTheme,
    pageDotsTheme: pageDotsTheme ?? this.pageDotsTheme,
    carouselTheme: carouselTheme ?? this.carouselTheme,
    stepProgressTheme: stepProgressTheme ?? this.stepProgressTheme,
    meterTheme: meterTheme ?? this.meterTheme,
    progressIndicatorTheme:
        progressIndicatorTheme ?? this.progressIndicatorTheme,
    imageTheme: imageTheme ?? this.imageTheme,
    skeletonTheme: skeletonTheme ?? this.skeletonTheme,
    statusViewTheme: statusViewTheme ?? this.statusViewTheme,
    loadingIndicatorTheme: loadingIndicatorTheme ?? this.loadingIndicatorTheme,
    sectionHeaderTheme: sectionHeaderTheme ?? this.sectionHeaderTheme,
    dividerTheme: dividerTheme ?? this.dividerTheme,
    listSectionTheme: listSectionTheme ?? this.listSectionTheme,
    statTheme: statTheme ?? this.statTheme,
    timelineTheme: timelineTheme ?? this.timelineTheme,
    descriptionListTheme: descriptionListTheme ?? this.descriptionListTheme,
    buttonGroupTheme: buttonGroupTheme ?? this.buttonGroupTheme,
    toggleGroupTheme: toggleGroupTheme ?? this.toggleGroupTheme,
    breadcrumbTheme: breadcrumbTheme ?? this.breadcrumbTheme,
    paginationTheme: paginationTheme ?? this.paginationTheme,
    scrollAreaTheme: scrollAreaTheme ?? this.scrollAreaTheme,
    sheetTheme: sheetTheme ?? this.sheetTheme,
    dataTableTheme: dataTableTheme ?? this.dataTableTheme,
    fileUploadTheme: fileUploadTheme ?? this.fileUploadTheme,
    colorPickerTheme: colorPickerTheme ?? this.colorPickerTheme,
    menuBarTheme: menuBarTheme ?? this.menuBarTheme,
    multiSelectTheme: multiSelectTheme ?? this.multiSelectTheme,
    calendarTheme: calendarTheme ?? this.calendarTheme,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveThemeData &&
      other.id == id &&
      other.brightness == brightness &&
      other.expression == expression &&
      other.colors == colors &&
      other.type == type &&
      other.shapeScheme == shapeScheme &&
      other._density == _density &&
      other.motion == motion &&
      other.status == status &&
      other.stateLayers == stateLayers &&
      other.glyphs == glyphs &&
      other.extensions == extensions &&
      other.chartColors == chartColors &&
      listEquals(other._componentThemes, _componentThemes);

  @override
  int get hashCode => Object.hash(
    id,
    brightness,
    expression,
    colors,
    type,
    shapeScheme,
    _density,
    motion,
    status,
    stateLayers,
    glyphs,
    extensions,
    chartColors,
    Object.hashAll(_componentThemes),
  );

  /// [a] and [b] interpolated at [t] (0 is [a], 1 is [b]), as
  /// `ThemeData.lerp` is: every colour role through
  /// [ExpressiveColorScheme.lerp], the status tones colour by colour, the
  /// component themes slot by slot
  /// ([ExpressiveComponentThemeData.lerp]), and the parts that do not interpolate
  /// (the id, the brightness, the expression budget and the motion scheme)
  /// taken from [a] below one half and from [b] from it. The type scale
  /// and the shape scheme ([RawShapeScheme.lerp]) interpolate. [t] may overshoot, as a spring does.
  static ExpressiveThemeData lerp(
    ExpressiveThemeData a,
    ExpressiveThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    return ExpressiveThemeData(
      id: near.id,
      brightness: near.brightness,
      expression: near.expression,
      colors: ExpressiveColorScheme.lerp(a.colors, b.colors, t),
      type: ExpressiveTextTheme.lerp(a.type, b.type, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      density: a._density == null && b._density == null
          ? null
          : ExpressiveDensity.lerp(a.density, b.density, t),
      motion: near.motion,
      status: ExpressiveStatusColors.lerp(a.status, b.status, t),
      stateLayers: ExpressiveStateLayers.lerp(a.stateLayers, b.stateLayers, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      chartColors: ExpressiveChartColors.lerp(a.chartColors, b.chartColors, t),
      buttonTheme: ExpressiveComponentThemeData.lerp(
        a.buttonTheme,
        b.buttonTheme,
        t,
      ),
      filledButtonTheme: ExpressiveComponentThemeData.lerp(
        a.filledButtonTheme,
        b.filledButtonTheme,
        t,
      ),
      tonalButtonTheme: ExpressiveComponentThemeData.lerp(
        a.tonalButtonTheme,
        b.tonalButtonTheme,
        t,
      ),
      outlinedButtonTheme: ExpressiveComponentThemeData.lerp(
        a.outlinedButtonTheme,
        b.outlinedButtonTheme,
        t,
      ),
      elevatedButtonTheme: ExpressiveComponentThemeData.lerp(
        a.elevatedButtonTheme,
        b.elevatedButtonTheme,
        t,
      ),
      textButtonTheme: ExpressiveComponentThemeData.lerp(
        a.textButtonTheme,
        b.textButtonTheme,
        t,
      ),
      iconButtonTheme: ExpressiveComponentThemeData.lerp(
        a.iconButtonTheme,
        b.iconButtonTheme,
        t,
      ),
      segmentedButtonTheme: ExpressiveComponentThemeData.lerp(
        a.segmentedButtonTheme,
        b.segmentedButtonTheme,
        t,
      ),
      chipTheme: ExpressiveComponentThemeData.lerp(a.chipTheme, b.chipTheme, t),
      listTileTheme: ExpressiveComponentThemeData.lerp(
        a.listTileTheme,
        b.listTileTheme,
        t,
      ),
      appBarTheme: ExpressiveComponentThemeData.lerp(
        a.appBarTheme,
        b.appBarTheme,
        t,
      ),
      menuTheme: ExpressiveComponentThemeData.lerp(a.menuTheme, b.menuTheme, t),
      snackBarTheme: ExpressiveComponentThemeData.lerp(
        a.snackBarTheme,
        b.snackBarTheme,
        t,
      ),
      dialogTheme: ExpressiveComponentThemeData.lerp(
        a.dialogTheme,
        b.dialogTheme,
        t,
      ),
      textFieldTheme: ExpressiveComponentThemeData.lerp(
        a.textFieldTheme,
        b.textFieldTheme,
        t,
      ),
      cardTheme: ExpressiveComponentThemeData.lerp(a.cardTheme, b.cardTheme, t),
      floatingActionButtonTheme: ExpressiveComponentThemeData.lerp(
        a.floatingActionButtonTheme,
        b.floatingActionButtonTheme,
        t,
      ),
      splitButtonTheme: ExpressiveComponentThemeData.lerp(
        a.splitButtonTheme,
        b.splitButtonTheme,
        t,
      ),
      checkboxTheme: ExpressiveComponentThemeData.lerp(
        a.checkboxTheme,
        b.checkboxTheme,
        t,
      ),
      radioTheme: ExpressiveComponentThemeData.lerp(
        a.radioTheme,
        b.radioTheme,
        t,
      ),
      switchTheme: ExpressiveComponentThemeData.lerp(
        a.switchTheme,
        b.switchTheme,
        t,
      ),
      sliderTheme: ExpressiveComponentThemeData.lerp(
        a.sliderTheme,
        b.sliderTheme,
        t,
      ),
      numberFieldTheme: ExpressiveComponentThemeData.lerp(
        a.numberFieldTheme,
        b.numberFieldTheme,
        t,
      ),
      inputOtpTheme: ExpressiveComponentThemeData.lerp(
        a.inputOtpTheme,
        b.inputOtpTheme,
        t,
      ),
      selectTheme: ExpressiveComponentThemeData.lerp(
        a.selectTheme,
        b.selectTheme,
        t,
      ),
      searchTheme: ExpressiveComponentThemeData.lerp(
        a.searchTheme,
        b.searchTheme,
        t,
      ),
      tooltipTheme: ExpressiveComponentThemeData.lerp(
        a.tooltipTheme,
        b.tooltipTheme,
        t,
      ),
      popoverTheme: ExpressiveComponentThemeData.lerp(
        a.popoverTheme,
        b.popoverTheme,
        t,
      ),
      bottomSheetTheme: ExpressiveComponentThemeData.lerp(
        a.bottomSheetTheme,
        b.bottomSheetTheme,
        t,
      ),
      datePickerTheme: ExpressiveComponentThemeData.lerp(
        a.datePickerTheme,
        b.datePickerTheme,
        t,
      ),
      timePickerTheme: ExpressiveComponentThemeData.lerp(
        a.timePickerTheme,
        b.timePickerTheme,
        t,
      ),
      badgeTheme: ExpressiveComponentThemeData.lerp(
        a.badgeTheme,
        b.badgeTheme,
        t,
      ),
      avatarTheme: ExpressiveComponentThemeData.lerp(
        a.avatarTheme,
        b.avatarTheme,
        t,
      ),
      optionTheme: ExpressiveComponentThemeData.lerp(
        a.optionTheme,
        b.optionTheme,
        t,
      ),
      messageBubbleTheme: ExpressiveComponentThemeData.lerp(
        a.messageBubbleTheme,
        b.messageBubbleTheme,
        t,
      ),
      bannerTheme: ExpressiveComponentThemeData.lerp(
        a.bannerTheme,
        b.bannerTheme,
        t,
      ),
      toolbarTheme: ExpressiveComponentThemeData.lerp(
        a.toolbarTheme,
        b.toolbarTheme,
        t,
      ),
      tabTheme: ExpressiveComponentThemeData.lerp(a.tabTheme, b.tabTheme, t),
      tabBarTheme: ExpressiveComponentThemeData.lerp(
        a.tabBarTheme,
        b.tabBarTheme,
        t,
      ),
      navigationItemTheme: ExpressiveComponentThemeData.lerp(
        a.navigationItemTheme,
        b.navigationItemTheme,
        t,
      ),
      navigationRailTheme: ExpressiveComponentThemeData.lerp(
        a.navigationRailTheme,
        b.navigationRailTheme,
        t,
      ),
      navigationBarTheme: ExpressiveComponentThemeData.lerp(
        a.navigationBarTheme,
        b.navigationBarTheme,
        t,
      ),
      ratingTheme: ExpressiveComponentThemeData.lerp(
        a.ratingTheme,
        b.ratingTheme,
        t,
      ),
      tableTheme: ExpressiveComponentThemeData.lerp(
        a.tableTheme,
        b.tableTheme,
        t,
      ),
      chartTheme: ExpressiveComponentThemeData.lerp(
        a.chartTheme,
        b.chartTheme,
        t,
      ),
      pageDotsTheme: ExpressiveComponentThemeData.lerp(
        a.pageDotsTheme,
        b.pageDotsTheme,
        t,
      ),
      carouselTheme: ExpressiveComponentThemeData.lerp(
        a.carouselTheme,
        b.carouselTheme,
        t,
      ),
      stepProgressTheme: ExpressiveComponentThemeData.lerp(
        a.stepProgressTheme,
        b.stepProgressTheme,
        t,
      ),
      meterTheme: ExpressiveComponentThemeData.lerp(
        a.meterTheme,
        b.meterTheme,
        t,
      ),
      progressIndicatorTheme: ExpressiveComponentThemeData.lerp(
        a.progressIndicatorTheme,
        b.progressIndicatorTheme,
        t,
      ),
      imageTheme: ExpressiveComponentThemeData.lerp(
        a.imageTheme,
        b.imageTheme,
        t,
      ),
      skeletonTheme: ExpressiveComponentThemeData.lerp(
        a.skeletonTheme,
        b.skeletonTheme,
        t,
      ),
      statusViewTheme: ExpressiveComponentThemeData.lerp(
        a.statusViewTheme,
        b.statusViewTheme,
        t,
      ),
      loadingIndicatorTheme: ExpressiveComponentThemeData.lerp(
        a.loadingIndicatorTheme,
        b.loadingIndicatorTheme,
        t,
      ),
      sectionHeaderTheme: ExpressiveComponentThemeData.lerp(
        a.sectionHeaderTheme,
        b.sectionHeaderTheme,
        t,
      ),
      dividerTheme: ExpressiveComponentThemeData.lerp(
        a.dividerTheme,
        b.dividerTheme,
        t,
      ),
      listSectionTheme: ExpressiveComponentThemeData.lerp(
        a.listSectionTheme,
        b.listSectionTheme,
        t,
      ),
      statTheme: ExpressiveComponentThemeData.lerp(a.statTheme, b.statTheme, t),
      timelineTheme: ExpressiveComponentThemeData.lerp(
        a.timelineTheme,
        b.timelineTheme,
        t,
      ),
      descriptionListTheme: ExpressiveComponentThemeData.lerp(
        a.descriptionListTheme,
        b.descriptionListTheme,
        t,
      ),
      buttonGroupTheme: ExpressiveComponentThemeData.lerp(
        a.buttonGroupTheme,
        b.buttonGroupTheme,
        t,
      ),
      toggleGroupTheme: ExpressiveComponentThemeData.lerp(
        a.toggleGroupTheme,
        b.toggleGroupTheme,
        t,
      ),
      breadcrumbTheme: ExpressiveComponentThemeData.lerp(
        a.breadcrumbTheme,
        b.breadcrumbTheme,
        t,
      ),
      paginationTheme: ExpressiveComponentThemeData.lerp(
        a.paginationTheme,
        b.paginationTheme,
        t,
      ),
      scrollAreaTheme: ExpressiveComponentThemeData.lerp(
        a.scrollAreaTheme,
        b.scrollAreaTheme,
        t,
      ),
      sheetTheme: ExpressiveComponentThemeData.lerp(
        a.sheetTheme,
        b.sheetTheme,
        t,
      ),
      dataTableTheme: ExpressiveComponentThemeData.lerp(
        a.dataTableTheme,
        b.dataTableTheme,
        t,
      ),
      fileUploadTheme: ExpressiveComponentThemeData.lerp(
        a.fileUploadTheme,
        b.fileUploadTheme,
        t,
      ),
      colorPickerTheme: ExpressiveComponentThemeData.lerp(
        a.colorPickerTheme,
        b.colorPickerTheme,
        t,
      ),
      menuBarTheme: ExpressiveComponentThemeData.lerp(
        a.menuBarTheme,
        b.menuBarTheme,
        t,
      ),
      multiSelectTheme: ExpressiveComponentThemeData.lerp(
        a.multiSelectTheme,
        b.multiSelectTheme,
        t,
      ),
      calendarTheme: ExpressiveComponentThemeData.lerp(
        a.calendarTheme,
        b.calendarTheme,
        t,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('id', id))
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(EnumProperty<ExpressiveExpression>('expression', expression))
      ..add(DiagnosticsProperty<ExpressiveColorScheme>('colors', colors))
      ..add(DiagnosticsProperty<ExpressiveTextTheme>('type', type))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<ExpressiveDensity>('density', density))
      ..add(DiagnosticsProperty<ExpressiveMotion>('motion', motion))
      ..add(DiagnosticsProperty<ExpressiveStatusColors>('status', status))
      ..add(
        DiagnosticsProperty<ExpressiveStateLayers>(
          'stateLayers',
          stateLayers,
          defaultValue: ExpressiveStateLayers.tokens,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: ExpressiveGlyphs.symbols,
        ),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveChartColors>(
          'chartColors',
          chartColors,
          defaultValue: const ExpressiveChartColors(),
        ),
      );
    for (final (name, theme) in _componentThemeEntries) {
      properties.add(
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          name,
          theme,
          defaultValue: const ExpressiveComponentThemeData(),
        ),
      );
    }
  }
}

/// Mounts an [ExpressiveThemeData] for everything below it, as Material's
/// `Theme` does: the one root widget an app needs, in its `builder:`, under
/// `MaterialApp`, `CupertinoApp` or `WidgetsApp` alike (the last two with
/// Material's localizations: a field is Flutter's Material `TextField`
/// underneath). A nested one
/// restyles a subtree. It follows the app into overlays and routes that
/// capture themes (its mount is an [InheritedTheme]).
///
/// A scope also sets the ink below it: the ambient [DefaultTextStyle] and
/// [IconTheme] colour become its scheme's `onSurface`, as a surface's
/// `contentColor` does. Uncoloured text and glyphs under a retinted page
/// (an artwork scheme, a re-scoped footer) therefore take the page's own
/// ink rather than the ink of the theme around it. A surface or component
/// inside the scope that sets its own content colour still wins.
///
/// It also sets the text-selection colours below it, as Compose's
/// `MaterialTheme` provides `LocalTextSelectionColors`: handles and caret in
/// `primary`, the selection's background `primary` at
/// `HostBehavior.textSelectionBackgroundOpacity`. A field's selection is
/// Expressive's whatever Material theme the app wears.
///
/// ```dart
/// ExpressiveTheme(
///   data: ExpressiveThemeData.baseline(Brightness.dark),
///   child: const ExpressiveFilledButton(child: Text('Save')),
/// )
/// ```
class ExpressiveTheme extends StatelessWidget {
  /// Mounts [data] for [child].
  const ExpressiveTheme({required this.data, required this.child, super.key});

  /// The theme mounted here.
  final ExpressiveThemeData data;

  /// What the theme is mounted for.
  final Widget child;

  /// The nearest mounted theme, or null outside any.
  static ExpressiveThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExpressiveThemeMount>()?.data;

  /// The nearest mounted theme, else the default preset in the platform's
  /// brightness, at high contrast where the platform asks for it: a
  /// component outside any [ExpressiveTheme] still draws.
  static ExpressiveThemeData of(BuildContext context) =>
      maybeOf(context) ??
      ExpressiveThemeData.baseline(
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light,
        (MediaQuery.maybeHighContrastOf(context) ?? false) ? 1 : 0,
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ExpressiveThemeData>('data', data));
  }

  @override
  Widget build(BuildContext context) {
    final ink = data.colors.onSurface;
    // Under a bare WidgetsApp nothing above sets a text style, and a
    // MaterialApp sets Flutter's error style; either way the red, double
    // yellow underlined fallback would reach every route and overlay. A scope
    // over either supplies the body style, as ExpressiveHost does; a scope
    // under a real style only retints its ink.
    final inherited = DefaultTextStyle.of(context).style;
    final unstyled =
        inherited.fontSize == null ||
        (inherited.decorationStyle == TextDecorationStyle.double &&
            inherited.decorationColor == const Color(0xFFFFFF00));
    final textStyle = unstyled
        ? data.type.bodyLarge.copyWith(color: ink)
        : null;
    Widget withText(Widget child) => textStyle == null
        ? DefaultTextStyle.merge(
            style: TextStyle(color: ink),
            child: child,
          )
        : DefaultTextStyle(style: textStyle, child: child);
    final themed = _ExpressiveThemeMount(
      data: data,
      child: AnnotatedRegion<ExpressiveSystemBarColor>(
        value: ExpressiveSystemBarColor(ink),
        child: withText(
          IconTheme.merge(
            data: IconThemeData(color: ink),
            child: TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: data.colors.primary,
                selectionColor: data.colors.primary.withValues(
                  alpha: HostBehavior.textSelectionBackgroundOpacity,
                ),
                selectionHandleColor: data.colors.primary,
              ),
              // The floors every control's target stands at, and the tap
              // checks hold a screen to.
              child: RawTapTargetScope(
                targets: ExpressiveMinimumInteractiveSize.targets,
                // The theme's faces, so every label centres by its own
                // capitals, over any an app lists above.
                child: RawTypefaceScope.merge(
                  typefaces: data.type.typefaces,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The words the primitives read, when the app supplies none.
    return withPlatformWords(context, themed);
  }
}

/// [ExpressiveTheme], springing to each new [data] on the theme's default
/// effects spring (Compose animates a colour change on its effects
/// springs; Material's `AnimatedTheme` on a fixed duration): every colour
/// role cross-fades, and the rest changes at the halfway point
/// ([ExpressiveThemeData.lerp]). The first build shows [data] at once.
///
/// ```dart
/// AnimatedExpressiveTheme(
///   data: ExpressiveThemeData.from(seed: seed),
///   child: const ExpressiveFilledButton(child: Text('Save')),
/// )
/// ```
class AnimatedExpressiveTheme extends StatelessWidget {
  /// Springs to [data] for [child].
  const AnimatedExpressiveTheme({
    required this.data,
    required this.child,
    super.key,
  });

  /// The theme to spring to.
  final ExpressiveThemeData data;

  /// What the theme is mounted for.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ExpressiveSpringTween<ExpressiveThemeData>(
        value: data,
        motion: ExpressiveMotionKey.defaultEffects,
        lerp: ExpressiveThemeData.lerp,
        builder: (context, theme, child) =>
            ExpressiveTheme(data: theme, child: child!),
        child: child,
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ExpressiveThemeData>('data', data));
  }
}

/// The ink an [ExpressiveTheme] sets, annotated over the scope's
/// bounds: what an [ExpressivePreview]'s system bars wear over a scope
/// whose page asks for no overlay style, as the real bars adapt to what is
/// under them — a page in a show's scheme gets the scheme's ink, not the
/// app theme's.
@immutable
class ExpressiveSystemBarColor {
  /// An ink of [color].
  const ExpressiveSystemBarColor(this.color);

  /// The scope's `onSurface`.
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveSystemBarColor && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// [ExpressiveTheme]'s inherited half: what `maybeOf` finds, and what
/// a route or overlay that captures themes carries over. [wrap] mounts the
/// theme and the words the primitives read, and no render object of its
/// own: the scope's ink, selection colours and tap targets are themes
/// captured on their own.
class _ExpressiveThemeMount extends InheritedTheme {
  const _ExpressiveThemeMount({required this.data, required super.child});

  final ExpressiveThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) => _ExpressiveThemeMount(
    data: data,
    child: RawTypefaceScope.merge(
      typefaces: data.type.typefaces,
      child: withPlatformWords(context, child, overlay: true),
    ),
  );

  @override
  bool updateShouldNotify(_ExpressiveThemeMount oldWidget) =>
      data != oldWidget.data;
}

/// `context.expressiveTheme`: the theme every Expressive component reads.
extension ExpressiveThemeContext on BuildContext {
  /// The theme in force here: the nearest [ExpressiveTheme]'s, else the
  /// default preset in the platform's brightness ([ExpressiveTheme.of]).
  ExpressiveThemeData get expressiveTheme => ExpressiveTheme.of(this);
}
