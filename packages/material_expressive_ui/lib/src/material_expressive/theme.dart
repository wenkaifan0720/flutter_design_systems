/// The theme, and the widgets that set it.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show
        Blend,
        DynamicColor,
        DynamicScheme,
        Hct,
        MaterialDynamicColors,
        SchemeContent,
        SchemeExpressive,
        SchemeFidelity,
        SchemeFruitSalad,
        SchemeMonochrome,
        SchemeNeutral,
        SchemeRainbow,
        SchemeTonalSpot,
        SchemeVibrant;

import 'color.dart';
import 'component_themes.dart';
import 'elevation.dart';
import 'glyphs.dart';
import 'parts/density.dart';
import 'parts/themes/baked_theme.dart';
import 'internal/themes/registry.g.dart';
import 'internal/tokens/behavior.g.dart';
import 'internal/tokens/state_tokens.g.dart';
import 'motion.dart';
import 'shape.dart';
import 'states.dart';
import 'type.dart';

export 'parts/density.dart' show ExpressiveDensity;

/// No colour.
const Color expressiveTransparent = Color(0x00000000);

/// How the components of a theme move.
enum ExpressiveMotionScheme {
  /// Springs that swing past their end: Material's default.
  expressive,

  /// Calmer springs, for an app such as a bank's.
  standard,

  /// No motion: a component is in its new state at once.
  ///
  /// A loading indicator and a skeleton still move, unless Reduce Motion is on.
  none,
}

/// How [ExpressiveThemeData.from] makes the colours from your own one. They are
/// Material's variants, with the same names.
enum ExpressiveSchemeVariant {
  /// Calm colours close to your own: the default.
  tonalSpot,

  /// Greys with a little of your colour.
  neutral,

  /// Your colour at its strongest.
  vibrant,

  /// Playful: the main colour is another one than yours.
  expressive,

  /// Your colour as it is, on the main container.
  fidelity,

  /// As [fidelity], for a colour taken from a picture.
  content,

  /// A colourful main colour with grey surfaces.
  rainbow,

  /// Playful: colours far from your own.
  fruitSalad,

  /// Greys only.
  monochrome,
}

/// How strongly a component changes its colour while it is hovered, focused,
/// pressed or dragged.
@immutable
class ExpressiveStateLayers with Diagnosticable {
  /// Opacities for each state.
  const ExpressiveStateLayers({
    required this.hoverOpacity,
    required this.focusOpacity,
    required this.pressedOpacity,
    required this.draggedOpacity,
  });

  /// Material's own opacities.
  static const ExpressiveStateLayers tokens = ExpressiveStateLayers(
    hoverOpacity: ExpressiveStateTokens.hoverStateLayerOpacity,
    focusOpacity: ExpressiveStateTokens.focusStateLayerOpacity,
    pressedOpacity: ExpressiveStateTokens.pressedStateLayerOpacity,
    draggedOpacity: ExpressiveStateTokens.draggedStateLayerOpacity,
  );

  /// The opacity while the pointer is over it.
  final double hoverOpacity;

  /// The opacity while it has the keyboard's focus.
  final double focusOpacity;

  /// The opacity while it is pressed.
  final double pressedOpacity;

  /// The opacity while it is dragged.
  final double draggedOpacity;

  /// The opacity for [states]; 0 when disabled. The strongest state counts:
  /// pressed, dragged, focused, then hovered.
  double opacityOf(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return 0;
    if (states.contains(WidgetState.pressed)) return pressedOpacity;
    if (states.contains(WidgetState.dragged)) return draggedOpacity;
    if (states.contains(WidgetState.focused)) return focusOpacity;
    if (states.contains(WidgetState.hovered)) return hoverOpacity;
    return 0;
  }

  /// A copy with some of the opacities replaced.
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

  /// The opacities between [a] and [b], where 0 is [a] and 1 is [b].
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

  /// [content] with the opacity for [states]; null when that is 0.
  Color? layerOf(Color content, Set<WidgetState> states) {
    final opacity = opacityOf(states);
    return opacity == 0 ? null : content.withValues(alpha: opacity);
  }

  /// The colour of [container] in these [states], with [content] as the colour
  /// of its text.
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

/// The colours of a chart. One that is null comes from the theme:
/// [ExpressiveColorScheme.primaryContainer] for the band, `primary` and
/// `tertiary` for the two series.
///
/// ```dart
/// ExpressiveThemeData.baseline().copyWith(chartColors: const ExpressiveChartColors(band: Color(0xFFE8DEF8)))
/// ```
@immutable
class ExpressiveChartColors with Diagnosticable {
  /// Colours for charts; those left out come from the theme.
  const ExpressiveChartColors({
    this.band,
    this.series,
    this.secondSeries,
    this.seriesOnBand,
    this.secondSeriesOnBand,
  });

  /// The band, unless it has a colour of its own.
  final Color? band;

  /// The line and the points of the first series.
  final Color? series;

  /// The line and the points of the second series.
  final Color? secondSeries;

  /// The first series over a band; [series] when null.
  final Color? seriesOnBand;

  /// The second series over a band; [secondSeries] when null.
  final Color? secondSeriesOnBand;

  /// A copy with some of the colours replaced.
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

  /// The colours between [a] and [b], where 0 is [a] and 1 is [b].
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

/// The colours of charts in Material's baseline theme.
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

/// A colour of your own with its container, and the colours for text on both.
@immutable
class ExpressiveCustomColor {
  /// A colour with its container, and the colours for text on both.
  const ExpressiveCustomColor({
    required this.color,
    required this.onColor,
    required this.container,
    required this.onContainer,
    this.label,
  });

  /// The colour, such as that of a dot for a status.
  final Color color;

  /// Text and icons on [color].
  final Color onColor;

  /// The container, such as the background of a status.
  final Color container;

  /// Text and icons on [container].
  final Color onContainer;

  /// The name of the colour.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveCustomColor &&
      other.color == color &&
      other.onColor == onColor &&
      other.container == container &&
      other.onContainer == onContainer &&
      other.label == label;

  @override
  int get hashCode =>
      Object.hash(color, onColor, container, onContainer, label);
}

/// The colours for success and warning of [baked]; null when it has none.
ExpressiveStatusColors? _resolveStatus(
  ExpressiveBakedTheme baked,
  Brightness brightness,
) {
  final tones = brightness == Brightness.dark
      ? baked.colors.statusDark
      : baked.colors.statusLight;
  if (tones.isEmpty) return null;
  ExpressiveCustomColor group(String name) {
    final cap = '${name[0].toUpperCase()}${name.substring(1)}';
    Color of(String key) => Color(
      tones[key] ?? (throw StateError('The status tones carry no "$key".')),
    );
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

/// The colours for success and for warnings.
@immutable
class ExpressiveStatusColors {
  /// Colours for success and for warnings.
  const ExpressiveStatusColors({required this.success, required this.warning});

  /// For what went well, such as a saved change.
  final ExpressiveCustomColor success;

  /// For what needs attention, such as a card that expires soon.
  final ExpressiveCustomColor warning;

  /// These colours moved a little toward [seed], so that they go better with
  /// it.
  ExpressiveStatusColors harmonizedTo(Color seed) {
    final source = seed.toARGB32();
    Color turn(Color c) => Color(Blend.harmonize(c.toARGB32(), source));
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

  /// A copy with some of the colours replaced.
  ExpressiveStatusColors copyWith({
    ExpressiveCustomColor? success,
    ExpressiveCustomColor? warning,
  }) => ExpressiveStatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
  );

  /// The colours between [a] and [b], where 0 is [a] and 1 is [b].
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
      Color mix(Color p, Color q) => Color.lerp(p, q, t)!;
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

/// The theme: colours, text styles, shapes, motion, and a style for each kind
/// of component.
///
/// Make one from your own colour with [ExpressiveThemeData.from], or take
/// [ExpressiveThemeData.baseline]. Give it to [ExpressiveApp], and read it with
/// `context.expressiveTheme`.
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
  /// A theme with every value given. [ExpressiveThemeData.from] and
  /// [ExpressiveThemeData.baseline] are easier.
  ExpressiveThemeData({
    required this.id,
    required this.brightness,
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
    this.radioRowTheme = const ExpressiveComponentThemeData(),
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
    this.swapTheme = const ExpressiveComponentThemeData(),
    this.animatedRowsTheme = const ExpressiveComponentThemeData(),
    this.arrivingTextTheme = const ExpressiveComponentThemeData(),
    this.followEndTheme = const ExpressiveComponentThemeData(),
    this.workMarkTheme = const ExpressiveComponentThemeData(),
    this.codeBlockTheme = const ExpressiveComponentThemeData(),
    this.soundBarsTheme = const ExpressiveComponentThemeData(),
    this.confirmTheme = const ExpressiveComponentThemeData(),
    this.mentionsTheme = const ExpressiveComponentThemeData(),
    this.boardTheme = const ExpressiveComponentThemeData(),
    this.imageViewerTheme = const ExpressiveComponentThemeData(),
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

  /// A theme from your own colour, as Material's `ColorScheme.fromSeed`.
  ///
  /// [variant] is how the colours are made from it. [contrastLevel] is from -1
  /// for less contrast to 1 for more. With [harmonizeStatus], the colours for
  /// success and warnings move toward yours too.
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

  /// The colours made from [seed].
  static ExpressiveColorScheme _seedColors(
    Color seed,
    Brightness brightness,
    double contrastLevel, [
    ExpressiveSchemeVariant variant = ExpressiveSchemeVariant.tonalSpot,
  ]) {
    final scheme = _dynamicScheme(seed, brightness, contrastLevel, variant);
    Color c(DynamicColor role) => Color(role.getArgb(scheme));
    return ExpressiveColorScheme.fromRoles(
      (role) => switch (role) {
        ExpressiveColorRole.background => c(MaterialDynamicColors.surface),
        ExpressiveColorRole.error => c(MaterialDynamicColors.error),
        ExpressiveColorRole.errorContainer => c(
          MaterialDynamicColors.errorContainer,
        ),
        ExpressiveColorRole.inverseOnSurface => c(
          MaterialDynamicColors.inverseOnSurface,
        ),
        ExpressiveColorRole.inversePrimary => c(
          MaterialDynamicColors.inversePrimary,
        ),
        ExpressiveColorRole.inverseSurface => c(
          MaterialDynamicColors.inverseSurface,
        ),
        ExpressiveColorRole.onBackground => c(MaterialDynamicColors.onSurface),
        ExpressiveColorRole.onError => c(MaterialDynamicColors.onError),
        ExpressiveColorRole.onErrorContainer => c(
          MaterialDynamicColors.onErrorContainer,
        ),
        ExpressiveColorRole.onPrimary => c(MaterialDynamicColors.onPrimary),
        ExpressiveColorRole.onPrimaryContainer => c(
          MaterialDynamicColors.onPrimaryContainer,
        ),
        ExpressiveColorRole.onPrimaryFixed => c(
          MaterialDynamicColors.onPrimaryFixed,
        ),
        ExpressiveColorRole.onPrimaryFixedVariant => c(
          MaterialDynamicColors.onPrimaryFixedVariant,
        ),
        ExpressiveColorRole.onSecondary => c(MaterialDynamicColors.onSecondary),
        ExpressiveColorRole.onSecondaryContainer => c(
          MaterialDynamicColors.onSecondaryContainer,
        ),
        ExpressiveColorRole.onSecondaryFixed => c(
          MaterialDynamicColors.onSecondaryFixed,
        ),
        ExpressiveColorRole.onSecondaryFixedVariant => c(
          MaterialDynamicColors.onSecondaryFixedVariant,
        ),
        ExpressiveColorRole.onSurface => c(MaterialDynamicColors.onSurface),
        ExpressiveColorRole.onSurfaceVariant => c(
          MaterialDynamicColors.onSurfaceVariant,
        ),
        ExpressiveColorRole.onTertiary => c(MaterialDynamicColors.onTertiary),
        ExpressiveColorRole.onTertiaryContainer => c(
          MaterialDynamicColors.onTertiaryContainer,
        ),
        ExpressiveColorRole.onTertiaryFixed => c(
          MaterialDynamicColors.onTertiaryFixed,
        ),
        ExpressiveColorRole.onTertiaryFixedVariant => c(
          MaterialDynamicColors.onTertiaryFixedVariant,
        ),
        ExpressiveColorRole.outline => c(MaterialDynamicColors.outline),
        ExpressiveColorRole.outlineVariant => c(
          MaterialDynamicColors.outlineVariant,
        ),
        ExpressiveColorRole.primary => c(MaterialDynamicColors.primary),
        ExpressiveColorRole.primaryContainer => c(
          MaterialDynamicColors.primaryContainer,
        ),
        ExpressiveColorRole.primaryFixed => c(
          MaterialDynamicColors.primaryFixed,
        ),
        ExpressiveColorRole.primaryFixedDim => c(
          MaterialDynamicColors.primaryFixedDim,
        ),
        ExpressiveColorRole.scrim => c(MaterialDynamicColors.scrim),
        ExpressiveColorRole.secondary => c(MaterialDynamicColors.secondary),
        ExpressiveColorRole.secondaryContainer => c(
          MaterialDynamicColors.secondaryContainer,
        ),
        ExpressiveColorRole.secondaryFixed => c(
          MaterialDynamicColors.secondaryFixed,
        ),
        ExpressiveColorRole.secondaryFixedDim => c(
          MaterialDynamicColors.secondaryFixedDim,
        ),
        ExpressiveColorRole.surface => c(MaterialDynamicColors.surface),
        ExpressiveColorRole.surfaceBright => c(
          MaterialDynamicColors.surfaceBright,
        ),
        ExpressiveColorRole.surfaceContainer => c(
          MaterialDynamicColors.surfaceContainer,
        ),
        ExpressiveColorRole.surfaceContainerHigh => c(
          MaterialDynamicColors.surfaceContainerHigh,
        ),
        ExpressiveColorRole.surfaceContainerHighest => c(
          MaterialDynamicColors.surfaceContainerHighest,
        ),
        ExpressiveColorRole.surfaceContainerLow => c(
          MaterialDynamicColors.surfaceContainerLow,
        ),
        ExpressiveColorRole.surfaceContainerLowest => c(
          MaterialDynamicColors.surfaceContainerLowest,
        ),
        ExpressiveColorRole.surfaceDim => c(MaterialDynamicColors.surfaceDim),
        ExpressiveColorRole.surfaceTint => c(MaterialDynamicColors.primary),
        ExpressiveColorRole.surfaceVariant => c(
          MaterialDynamicColors.surfaceContainerHighest,
        ),
        ExpressiveColorRole.tertiary => c(MaterialDynamicColors.tertiary),
        ExpressiveColorRole.tertiaryContainer => c(
          MaterialDynamicColors.tertiaryContainer,
        ),
        ExpressiveColorRole.tertiaryFixed => c(
          MaterialDynamicColors.tertiaryFixed,
        ),
        ExpressiveColorRole.tertiaryFixedDim => c(
          MaterialDynamicColors.tertiaryFixedDim,
        ),
      },
      shadow: c(MaterialDynamicColors.shadow),
    );
  }

  /// The scheme that Material makes from [seed].
  static DynamicScheme _dynamicScheme(
    Color seed,
    Brightness brightness,
    double contrastLevel,
    ExpressiveSchemeVariant variant,
  ) {
    assert(
      contrastLevel + precisionErrorTolerance >= -1.0 &&
          contrastLevel - precisionErrorTolerance <= 1.0,
      'contrastLevel must be between -1.0 and 1.0 inclusive.',
    );
    final isDark = brightness == Brightness.dark;
    final source = Hct.fromInt(seed.toARGB32());
    return switch (variant) {
      ExpressiveSchemeVariant.tonalSpot => SchemeTonalSpot(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.neutral => SchemeNeutral(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.vibrant => SchemeVibrant(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.expressive => SchemeExpressive(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.fidelity => SchemeFidelity(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.content => SchemeContent(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.rainbow => SchemeRainbow(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.fruitSalad => SchemeFruitSalad(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
      ExpressiveSchemeVariant.monochrome => SchemeMonochrome(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrastLevel,
      ),
    };
  }

  /// Material's baseline theme, in purple.
  ///
  /// [contrastLevel] is from -1 for less contrast to 1 for more.
  ///
  /// ```dart
  /// final day = ExpressiveThemeData.baseline();
  /// final highDark = ExpressiveThemeData.baseline(Brightness.dark, 1);
  /// ```
  factory ExpressiveThemeData.baseline([
    Brightness brightness = Brightness.light,
    double contrastLevel = 0,
  ]) => _baked(expressiveDefaultThemeId, brightness, contrastLevel);

  /// The theme at [context], the same as `context.expressiveTheme`. Without a
  /// theme it is the baseline one.
  static ExpressiveThemeData of(BuildContext context) =>
      ExpressiveTheme.of(context);

  /// The theme [id] that comes with the package.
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

  static ExpressiveThemeData _fromBaked(
    ExpressiveBakedTheme baked,
    Brightness brightness,
  ) => ExpressiveThemeData(
    id: baked.id,
    brightness: brightness,
    colors: expressiveResolveColors(baked, brightness),
    type: expressiveResolveTextTheme(baked, brightness),
    shapeScheme: expressiveResolveShapeScheme(baked),
    motion: expressiveResolveMotion(baked, brightness),
    status: _resolveStatus(baked, brightness),
  );

  /// The theme's name: `baseline`, unless you give another one.
  final String id;

  /// Whether it is for light or dark mode.
  final Brightness brightness;

  /// The colours.
  final ExpressiveColorScheme colors;

  /// The text styles.
  final ExpressiveTextTheme type;

  /// The corners, in steps: each component uses the one for its size.
  ///
  /// Chips, menus and snack bars use extra small or small, cards medium, sheets
  /// large, and dialogs extra large. Buttons use full, which is round. The
  /// style of a component can set its own `corners`.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(shapeScheme: ExpressiveThemeData.defaultShapeScheme.copyWith(corners: ExpressiveThemeData.defaultShapeScheme.corners.copyWith(medium: 16)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Material's own corners: 4, 8, 12, 16 and 28.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 4,
      small: 8,
      medium: 12,
      large: 16,
      extraLarge: 28,
    ),
  );

  /// The range that each step was drawn for, such as for a slider in an editor.
  /// You can go past it.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(4, 12),
    medium: RawBand(8, 16),
    large: RawBand(12, 24),
    extraLarge: RawBand(20, 36),
  );

  /// The corners that the components use: the steps of [shapeScheme], and those
  /// between them.
  late final ExpressiveShapes shapes = ExpressiveShapes.fromScheme(shapeScheme);

  final ExpressiveDensity? _density;

  /// How much space the controls take. When it isn't set, it is compact on a
  /// desktop and standard elsewhere. Tap targets keep their size.
  ExpressiveDensity get density =>
      _density ?? ExpressiveDensity.adaptivePlatformDensity;

  /// The motion. In a widget, read it with `ExpressiveMotion.of(context)`,
  /// which also follows Reduce Motion.
  final ExpressiveMotion motion;

  final ExpressiveStatusColors? _status;

  /// The colours for success and for warnings.
  ExpressiveStatusColors get status =>
      _status ?? (_defaultStatus[brightness] ??= _bakedStatus(brightness));

  static final Map<Brightness, ExpressiveStatusColors> _defaultStatus =
      <Brightness, ExpressiveStatusColors>{};

  static ExpressiveStatusColors _bakedStatus(Brightness brightness) =>
      _resolveStatus(
        expressiveBakedThemes[expressiveDefaultThemeId]!,
        brightness,
      )!;

  /// The style of all buttons, below that of each kind.
  final ExpressiveComponentThemeData buttonTheme;

  /// The style of a filled button, over [buttonTheme].
  final ExpressiveComponentThemeData filledButtonTheme;

  /// The style of a tonal button (`ExpressiveFilledButton.tonal`), over
  /// [buttonTheme].
  final ExpressiveComponentThemeData tonalButtonTheme;

  /// The style of an outlined button, over [buttonTheme].
  final ExpressiveComponentThemeData outlinedButtonTheme;

  /// The style of an elevated button, over [buttonTheme].
  final ExpressiveComponentThemeData elevatedButtonTheme;

  /// The style of a text button, over [buttonTheme].
  final ExpressiveComponentThemeData textButtonTheme;

  /// The style of an icon button.
  final ExpressiveComponentThemeData iconButtonTheme;

  /// The style of a segmented button.
  final ExpressiveComponentThemeData segmentedButtonTheme;

  /// The style of a chip.
  final ExpressiveComponentThemeData chipTheme;

  /// The style of a list row.
  final ExpressiveComponentThemeData listTileTheme;

  /// The style of the app bar.
  final ExpressiveComponentThemeData appBarTheme;

  /// The style of every menu.
  final ExpressiveComponentThemeData menuTheme;

  /// The style of a snack bar.
  final ExpressiveComponentThemeData snackBarTheme;

  /// The style of a dialog.
  final ExpressiveComponentThemeData dialogTheme;

  /// The style of a text field.
  final ExpressiveComponentThemeData textFieldTheme;

  /// The style of a card.
  final ExpressiveComponentThemeData cardTheme;

  /// The style of a floating action button.
  final ExpressiveComponentThemeData floatingActionButtonTheme;

  /// The style of a split button.
  final ExpressiveComponentThemeData splitButtonTheme;

  /// The style of a checkbox.
  final ExpressiveComponentThemeData checkboxTheme;

  /// The style of a radio button.
  final ExpressiveComponentThemeData radioTheme;

  /// The style of the radio button in an [ExpressiveRadioRow], over
  /// [radioTheme].
  final ExpressiveComponentThemeData radioRowTheme;

  /// The style of a switch.
  final ExpressiveComponentThemeData switchTheme;

  /// The style of a slider.
  final ExpressiveComponentThemeData sliderTheme;

  /// The style of a number field.
  final ExpressiveComponentThemeData numberFieldTheme;

  /// The style of a field for a one-time code.
  final ExpressiveComponentThemeData inputOtpTheme;

  /// The style of a select.
  final ExpressiveComponentThemeData selectTheme;

  /// The style of a search field.
  final ExpressiveComponentThemeData searchTheme;

  /// The style of a tooltip.
  final ExpressiveComponentThemeData tooltipTheme;

  /// The style of a popover.
  final ExpressiveComponentThemeData popoverTheme;

  /// The style of a bottom sheet.
  final ExpressiveComponentThemeData bottomSheetTheme;

  /// The style of a date picker.
  final ExpressiveComponentThemeData datePickerTheme;

  /// The style of a time picker.
  final ExpressiveComponentThemeData timePickerTheme;

  /// The style of a badge.
  final ExpressiveComponentThemeData badgeTheme;

  /// The style of an avatar.
  final ExpressiveComponentThemeData avatarTheme;

  /// The style of an option of a choice.
  final ExpressiveComponentThemeData optionTheme;

  /// The style of a message in a chat.
  final ExpressiveComponentThemeData messageBubbleTheme;

  /// The style of a banner.
  final ExpressiveComponentThemeData bannerTheme;

  /// The style of a toolbar.
  final ExpressiveComponentThemeData toolbarTheme;

  /// The style of a tab.
  final ExpressiveComponentThemeData tabTheme;

  /// The style of a bar of tabs.
  final ExpressiveComponentThemeData tabBarTheme;

  /// The style of a destination of the navigation.
  final ExpressiveComponentThemeData navigationItemTheme;

  /// The style of a navigation rail.
  final ExpressiveComponentThemeData navigationRailTheme;

  /// The style of a navigation bar.
  final ExpressiveComponentThemeData navigationBarTheme;

  /// The style of a rating.
  final ExpressiveComponentThemeData ratingTheme;

  /// The style of a table.
  final ExpressiveComponentThemeData tableTheme;

  /// The style of a chart.
  final ExpressiveComponentThemeData chartTheme;

  /// The style of the dots of pages.
  final ExpressiveComponentThemeData pageDotsTheme;

  /// The style of a carousel.
  final ExpressiveComponentThemeData carouselTheme;

  /// The style of the progress through steps.
  final ExpressiveComponentThemeData stepProgressTheme;

  /// The style of a meter.
  final ExpressiveComponentThemeData meterTheme;

  /// The style of a progress indicator.
  final ExpressiveComponentThemeData progressIndicatorTheme;

  /// The style of a picture.
  final ExpressiveComponentThemeData imageTheme;

  /// The style of a skeleton.
  final ExpressiveComponentThemeData skeletonTheme;

  /// The style of a page or a panel without content.
  final ExpressiveComponentThemeData statusViewTheme;

  /// The style of a loading indicator.
  final ExpressiveComponentThemeData loadingIndicatorTheme;

  /// The style of a section header: its text, padding and background.
  final ExpressiveComponentThemeData sectionHeaderTheme;

  /// The style of a divider.
  ///
  /// `foregroundColor` is its colour, and `side` its width.
  final ExpressiveComponentThemeData dividerTheme;

  /// The style of a list section: the background of its groups, and the text
  /// below.
  final ExpressiveComponentThemeData listSectionTheme;

  /// The style of a stat: its number, padding and background.
  final ExpressiveComponentThemeData statTheme;

  /// The style of a swap; only its `motion` is used.
  final ExpressiveComponentThemeData swapTheme;

  /// The style of animated rows; only its `motion` is used.
  final ExpressiveComponentThemeData animatedRowsTheme;

  /// The style of arriving text; only its `motion` is used.
  final ExpressiveComponentThemeData arrivingTextTheme;

  /// The style of a list that follows its end; only its `motion` is used.
  final ExpressiveComponentThemeData followEndTheme;

  /// The style of a work mark: its `foregroundColor` and `motion`.
  final ExpressiveComponentThemeData workMarkTheme;

  /// The style of a code block.
  final ExpressiveComponentThemeData codeBlockTheme;

  /// The style of sound bars.
  ///
  /// `backgroundColor` is for what was played, and `outline` for the rest.
  final ExpressiveComponentThemeData soundBarsTheme;

  /// The style of a slide or a hold to confirm.
  final ExpressiveComponentThemeData confirmTheme;

  /// The style of the list for mentions, over [menuTheme].
  final ExpressiveComponentThemeData mentionsTheme;

  /// The style of a card on a board.
  final ExpressiveComponentThemeData boardTheme;

  /// The style of the app bar in the image viewer.
  final ExpressiveComponentThemeData imageViewerTheme;

  /// The style of a timeline.
  ///
  /// `outline` is for the line, and `backgroundColor` for the mark of the
  /// current event.
  final ExpressiveComponentThemeData timelineTheme;

  /// The style of a description list: its values, and the padding of a row.
  final ExpressiveComponentThemeData descriptionListTheme;

  /// The style of the buttons in a button group, below each button's own.
  final ExpressiveComponentThemeData buttonGroupTheme;

  /// The style of a toggle group.
  final ExpressiveComponentThemeData toggleGroupTheme;

  /// The style of a breadcrumb.
  ///
  /// The current page is `WidgetState.selected`, and `outline` is for the
  /// arrows between the pages.
  final ExpressiveComponentThemeData breadcrumbTheme;

  /// The style of the buttons in a pagination. The current page is
  /// `WidgetState.selected`.
  final ExpressiveComponentThemeData paginationTheme;

  /// The style of a scroll area.
  ///
  /// `foregroundColor` is for the bar that is dragged, and `backgroundColor`
  /// for the track.
  final ExpressiveComponentThemeData scrollAreaTheme;

  /// The style of a side sheet.
  final ExpressiveComponentThemeData sheetTheme;

  /// The style of a data table and a data grid: the rows, and the text of the
  /// headings. A selected row and a sorted column are `WidgetState.selected`.
  final ExpressiveComponentThemeData dataTableTheme;

  /// The style of a file upload, which is `WidgetState.dragged` while a file is
  /// over it.
  final ExpressiveComponentThemeData fileUploadTheme;

  /// The style of a colour picker: the `shape` of its area, and the `side` of
  /// its swatch.
  final ExpressiveComponentThemeData colorPickerTheme;

  /// The style of a menu bar and of its titles. The title of an open menu is
  /// `WidgetState.selected`.
  final ExpressiveComponentThemeData menuBarTheme;

  /// The style of the field of a multi-select.
  final ExpressiveComponentThemeData multiSelectTheme;

  /// The style of a day in a calendar.
  ///
  /// A chosen day is `WidgetState.selected`. `side` is for today's ring, and
  /// `outline` for the band of a range.
  final ExpressiveComponentThemeData calendarTheme;

  /// The styles of all components, in the order of the constructor.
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
        radioRowTheme,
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
        swapTheme,
        animatedRowsTheme,
        arrivingTextTheme,
        followEndTheme,
        workMarkTheme,
        codeBlockTheme,
        soundBarsTheme,
        confirmTheme,
        mentionsTheme,
        boardTheme,
        imageViewerTheme,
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
        ('radioRowTheme', radioRowTheme),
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
        ('swapTheme', swapTheme),
        ('animatedRowsTheme', animatedRowsTheme),
        ('arrivingTextTheme', arrivingTextTheme),
        ('followEndTheme', followEndTheme),
        ('workMarkTheme', workMarkTheme),
        ('codeBlockTheme', codeBlockTheme),
        ('soundBarsTheme', soundBarsTheme),
        ('confirmTheme', confirmTheme),
        ('mentionsTheme', mentionsTheme),
        ('boardTheme', boardTheme),
        ('imageViewerTheme', imageViewerTheme),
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

  /// How strongly a component changes its colour while it is hovered, focused,
  /// pressed or dragged.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(stateLayers: ExpressiveStateLayers.tokens.copyWith(hoverOpacity: .04))
  /// ```
  final ExpressiveStateLayers stateLayers;

  /// The icons of the components, such as the one to close.
  ///
  /// Put your own in with `merge`. An icon that you give a component is drawn
  /// as it is.
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(glyphs: ExpressiveGlyphs.symbols.merge(const RawGlyphs.icons({RawGlyph.close: ExpressiveSymbols.cancel})))
  /// ```
  final RawGlyphs glyphs;

  /// Your own values in the theme, found by their type with [extension].
  ///
  /// ```dart
  /// ExpressiveThemeData.baseline().copyWith(extensions: RawThemeExtensions([brandTokens]))
  /// ```
  final RawThemeExtensions extensions;

  /// Your own value of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// The colours of charts.
  final ExpressiveChartColors chartColors;

  /// The shadows.
  ExpressiveElevation get elevation =>
      ExpressiveElevation(colors, depth: shapeScheme.depth ?? 1);

  /// The width of a line that is [width] wide in Material, with the `stroke` of
  /// the [shapeScheme].
  double lineWidth(double width) {
    final stroke = shapeScheme.stroke;
    return stroke == null ? width : width * stroke;
  }

  /// A copy with some of the values replaced.
  ExpressiveThemeData copyWith({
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
    ExpressiveComponentThemeData? radioRowTheme,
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
    ExpressiveComponentThemeData? swapTheme,
    ExpressiveComponentThemeData? animatedRowsTheme,
    ExpressiveComponentThemeData? arrivingTextTheme,
    ExpressiveComponentThemeData? followEndTheme,
    ExpressiveComponentThemeData? workMarkTheme,
    ExpressiveComponentThemeData? codeBlockTheme,
    ExpressiveComponentThemeData? soundBarsTheme,
    ExpressiveComponentThemeData? confirmTheme,
    ExpressiveComponentThemeData? mentionsTheme,
    ExpressiveComponentThemeData? boardTheme,
    ExpressiveComponentThemeData? imageViewerTheme,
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
    radioRowTheme: radioRowTheme ?? this.radioRowTheme,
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
    swapTheme: swapTheme ?? this.swapTheme,
    animatedRowsTheme: animatedRowsTheme ?? this.animatedRowsTheme,
    arrivingTextTheme: arrivingTextTheme ?? this.arrivingTextTheme,
    followEndTheme: followEndTheme ?? this.followEndTheme,
    workMarkTheme: workMarkTheme ?? this.workMarkTheme,
    codeBlockTheme: codeBlockTheme ?? this.codeBlockTheme,
    soundBarsTheme: soundBarsTheme ?? this.soundBarsTheme,
    confirmTheme: confirmTheme ?? this.confirmTheme,
    mentionsTheme: mentionsTheme ?? this.mentionsTheme,
    boardTheme: boardTheme ?? this.boardTheme,
    imageViewerTheme: imageViewerTheme ?? this.imageViewerTheme,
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

  /// The theme between [a] and [b], where 0 is [a] and 1 is [b].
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
      radioRowTheme: ExpressiveComponentThemeData.lerp(
        a.radioRowTheme,
        b.radioRowTheme,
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
      swapTheme: ExpressiveComponentThemeData.lerp(a.swapTheme, b.swapTheme, t),
      animatedRowsTheme: ExpressiveComponentThemeData.lerp(
        a.animatedRowsTheme,
        b.animatedRowsTheme,
        t,
      ),
      arrivingTextTheme: ExpressiveComponentThemeData.lerp(
        a.arrivingTextTheme,
        b.arrivingTextTheme,
        t,
      ),
      followEndTheme: ExpressiveComponentThemeData.lerp(
        a.followEndTheme,
        b.followEndTheme,
        t,
      ),
      workMarkTheme: ExpressiveComponentThemeData.lerp(
        a.workMarkTheme,
        b.workMarkTheme,
        t,
      ),
      codeBlockTheme: ExpressiveComponentThemeData.lerp(
        a.codeBlockTheme,
        b.codeBlockTheme,
        t,
      ),
      soundBarsTheme: ExpressiveComponentThemeData.lerp(
        a.soundBarsTheme,
        b.soundBarsTheme,
        t,
      ),
      confirmTheme: ExpressiveComponentThemeData.lerp(
        a.confirmTheme,
        b.confirmTheme,
        t,
      ),
      mentionsTheme: ExpressiveComponentThemeData.lerp(
        a.mentionsTheme,
        b.mentionsTheme,
        t,
      ),
      boardTheme: ExpressiveComponentThemeData.lerp(
        a.boardTheme,
        b.boardTheme,
        t,
      ),
      imageViewerTheme: ExpressiveComponentThemeData.lerp(
        a.imageViewerTheme,
        b.imageViewerTheme,
        t,
      ),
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

/// Gives a theme to [child], with its text, icons and selection colours.
///
/// [ExpressiveApp] has one already. Put one around some widgets to give them
/// another theme, or in the `builder:` of another app widget.
///
/// ```dart
/// ExpressiveTheme(
///   data: ExpressiveThemeData.baseline(Brightness.dark),
///   child: const ExpressiveFilledButton(child: Text('Save')),
/// )
/// ```
class ExpressiveTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const ExpressiveTheme({required this.data, required this.child, super.key});

  /// The theme.
  final ExpressiveThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  /// The theme above [context], or null.
  static ExpressiveThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExpressiveThemeMount>()?.data;

  /// The theme above [context]. Without one, it is Material's baseline theme,
  /// in light or dark mode as on the device.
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
    // under a real style only retints its text and icons.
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
            child: DefaultSelectionStyle(
              cursorColor: data.colors.primary,
              selectionColor: data.colors.primary.withValues(
                alpha: ExpressiveHostBehavior.textSelectionBackgroundOpacity,
              ),
              // The minimum sizes every control's target stands at, and the tap
              // checks hold a screen to.
              child: RawTapTargetScope(
                targets: ExpressiveMinimumInteractiveSize.targets,
                // The theme's typefaces, so every label centres by its own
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
    return themed;
  }
}

/// An [ExpressiveTheme] that changes to a new [data] with an animation.
///
/// ```dart
/// AnimatedExpressiveTheme(
///   data: ExpressiveThemeData.from(seed: seed),
///   child: const ExpressiveFilledButton(child: Text('Save')),
/// )
/// ```
class AnimatedExpressiveTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const AnimatedExpressiveTheme({
    required this.data,
    required this.child,
    super.key,
  });

  /// The theme.
  final ExpressiveThemeData data;

  /// The widgets that use the theme.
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

/// The colour for the text and icons of the system bars, when they are drawn in
/// a preview.
@immutable
class ExpressiveSystemBarColor {
  /// A colour for the system bars.
  const ExpressiveSystemBarColor(this.color);

  /// The colour.
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveSystemBarColor && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// The inherited widget of an [ExpressiveTheme]. What opens over the page gets
/// it too.
class _ExpressiveThemeMount extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _ExpressiveThemeMount({required this.data, required super.child});

  final ExpressiveThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) => _ExpressiveThemeMount(
    data: data,
    child: RawTypefaceScope.merge(typefaces: data.type.typefaces, child: child),
  );

  @override
  bool updateShouldNotify(_ExpressiveThemeMount oldWidget) =>
      data != oldWidget.data;
}

/// Reads the theme as `context.expressiveTheme`.
extension ExpressiveThemeContext on BuildContext {
  /// The nearest theme, as [ExpressiveTheme.of].
  ExpressiveThemeData get expressiveTheme => ExpressiveTheme.of(this);
}
