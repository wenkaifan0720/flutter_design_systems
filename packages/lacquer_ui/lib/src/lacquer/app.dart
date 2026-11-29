/// [LacquerHost]: Lacquer installed in one widget, by day or by night.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:ui_core/host.dart';

import 'overlays.dart';
import 'theme.dart';

/// Lacquer for [child] in the room's light: [theme] by day, [darkTheme] by night
/// (the platform's, a preview frame's, or [brightness] when given), each
/// left out [palette]'s colourway, moving between them on a calm spring,
/// with a [LacquerToaster] over it. Put it in an app's `builder:`.
/// [ornament] is how much of the look's ornament the built themes wear
/// ([LacquerOrnament.full] by default); a [theme] or [darkTheme] given keeps
/// its own.
///
/// ```dart
/// MaterialApp(builder: (context, child) => LacquerHost(palette: LacquerThemeData.palettes[2], child: child!))
/// ```
///
/// ```dart
/// MaterialApp(builder: (context, child) => LacquerHost(ornament: LacquerOrnament.quiet, child: child!))
/// ```
class LacquerHost extends StatelessWidget {
  /// Lacquer for [child].
  const LacquerHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.ornament = LacquerOrnament.full,
  });

  /// The app.
  final Widget child;

  /// The colourway both brightnesses are built from, one of
  /// [LacquerThemeData.palettes]; null: the first, classic.
  final RawNamedPalette? palette;

  /// The theme by day; [palette]'s colourway by day when null.
  final LacquerThemeData? theme;

  /// The theme by night; [palette]'s colourway by night when null.
  final LacquerThemeData? darkTheme;

  /// Day or night, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// How much ornament the themes built from [palette] wear.
  final LacquerOrnament ornament;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        LacquerThemeData.preset(
          palette?.id ?? LacquerThemeData.presets.first,
          wanted,
          ornament: ornament,
        );
    return AnimatedLacquerTheme(
      data: data,
      child: LacquerToaster(child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerOrnament>(
          'ornament',
          ornament,
          defaultValue: LacquerOrnament.full,
        ),
      );
  }
}
