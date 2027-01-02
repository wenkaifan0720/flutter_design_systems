import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (id, label, _, _, _) in win95Palettes)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: siteSwatches(null, id, Brightness.light),
      darkSwatches: siteSwatches(null, id, Brightness.dark),
    ),
];

const siteStyles = <String, String>{'default': 'Default', 'y1995': '1995'};

Win95ThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final isDark = brightness == Brightness.dark;
  final own = isDark ? const Win95Colors.dark() : const Win95Colors.light();
  final (id, _, accent, desktop, darkDesktop) = win95Palettes.firstWhere(
    (entry) => entry.$1 == palette,
    orElse: () => win95Palettes.first,
  );
  return Win95ThemeData(
    year: style == 'y1995' ? Win95Year.y1995 : Win95Year.y1998,
    colors: id == win95Palettes.first.$1
        ? own
        : own
              .withAccent(accent)
              .copyWith(desktop: isDark ? darkDesktop : desktop),
  );
}

/// [siteTheme] with what the page round it has changed ([siteSettings]).
Win95ThemeData siteThemeOn(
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
  return [colors.title, colors.desktop, colors.face];
}
