import 'package:minimal_ui/minimal_ui.dart';

import 'palettes.dart' as colors;
import 'presets/minimal_presets.dart' as recipes;
import 'settings.dart';

final _styles = {for (final p in recipes.minimalPresets) p.id: p};

/// The look's palettes, for every style that has none drawn for it.
final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.minimalPalettes) entry,
];

/// The palettes drawn for one style, by the style's id: they stand in place
/// of [sitePalettes] there. The style's own colours come before them.
final siteStylePalettes = <String, List<RawNamedPalette>>{
  for (final MapEntry(key: id, value: style) in _styles.entries)
    if (style.palettes.isNotEmpty)
      id: [
        for (final palette in style.palettes.skip(1))
          RawNamedPalette(
            id: palette.id,
            label: palette.name,
            swatches: _drawn(style.style(palette.theme(Brightness.light))),
            darkSwatches: _drawn(style.style(palette.theme(Brightness.dark))),
          ),
      ],
};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

MinimalThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final base = _base(style, palette, brightness);
  return _styles[style]?.style(base) ?? base;
}

/// The colours [style] is drawn over: the [palette]'s, else its own.
MinimalThemeData _base(String? style, String? palette, Brightness brightness) {
  final offered = siteStylePalettes[style] ?? sitePalettes;
  if (!offered.any((entry) => entry.id == palette)) {
    return _styles[style]?.colors(brightness) ??
        MinimalThemeData.standard(brightness);
  }
  return siteStylePalettes.containsKey(style)
      ? recipes.minimalPresetPalette(palette!, brightness)
      : colors.minimalPaletteTheme(palette!, brightness);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
MinimalThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(
    context,
    style == 'swiss_poster'
        ? recipes.swissPosterStyle(
            _base(style, palette, brightness),
            width: MediaQuery.sizeOf(context).width,
          )
        : siteTheme(style, palette, brightness),
  );
  return theme.copyWith(device: MinimalDevice.adaptive(context));
}

/// The theme of the app's sidebar and tab bar beside a page in [page].
MinimalThemeData siteSideTheme(
  BuildContext context,
  String? style,
  String? palette,
  MinimalThemeData page,
) {
  final side = _styles[style]?.side;
  if (side == null) return page;
  return siteSettings
      .on(context, side(_base(style, palette, page.brightness)))
      .copyWith(density: page.density);
}

/// Whether [style] stands every group in a box with its heading in a row of its
/// own at the top, its counts on pills, and has a main button on every page.
bool siteHeadRows(String? style) => style == 'merge';

/// The theme of the bar across the top of the window over a page in [page], for
/// a style that has one; on a phone, of the page's own bar.
MinimalThemeData? siteBarTheme(
  BuildContext context,
  String? style,
  String? palette,
  MinimalThemeData page,
) {
  final bar = _styles[style]?.bar;
  if (bar == null) return null;
  return siteSettings
      .on(context, bar(_base(style, palette, page.brightness)))
      .copyWith(density: page.density);
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) => _drawn(siteTheme(style, palette, brightness));

/// The accent and the ground [theme] draws.
List<Color> _drawn(MinimalThemeData theme) {
  // A preset may give its main button a colour of its own, as Merge does.
  final button = theme.components.primaryButton?.backgroundColor;
  return [
    button?.resolve(const {}) ?? theme.colors.primary,
    theme.colors.background,
  ];
}
