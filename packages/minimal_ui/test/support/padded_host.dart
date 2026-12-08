import 'package:minimal_ui/minimal_ui.dart';

import 'palettes.dart';
import 'plain_page.dart';

/// [child] centred on a page with 24 px round it, under a MinimalHost at
/// [density] that stands above the Navigator, as an app mounts it.
Widget paddedHost(Widget child, {MinimalDensity? density}) => MinimalApp(
  light: minimalPaletteTheme(
    'standard',
    Brightness.light,
  ).copyWith(density: density),
  dark: minimalPaletteTheme(
    'standard',
    Brightness.dark,
  ).copyWith(density: density),
  brightness: Brightness.light,
  home: plainPage(
    Center(
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  ),
);
