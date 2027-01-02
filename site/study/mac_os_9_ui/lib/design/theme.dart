import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (id, label, _) in macOs9Accents)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: siteSwatches(null, id, Brightness.light),
      darkSwatches: siteSwatches(null, id, Brightness.dark),
    ),
];

const siteStyles = <String, String>{'default': 'Default'};

MacOs9ThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final accent = macOs9Accents
      .firstWhere(
        (entry) => entry.$1 == palette,
        orElse: () => macOs9Accents.first,
      )
      .$3;
  return MacOs9ThemeData(
    colors: brightness == Brightness.dark
        ? MacOs9Colors.dark(accent: accent)
        : MacOs9Colors.light(accent: accent),
  );
}

/// [siteTheme] with what the page round it has changed ([siteSettings]).
MacOs9ThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteSettings.on(context, siteTheme(style, palette, brightness));

/// The colours a palette's chip draws.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.accent.base, colors.accent.deep, colors.face];
}
