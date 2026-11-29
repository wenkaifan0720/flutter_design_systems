/// [SketchHost]: Sketch installed in one widget, by day or by night.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:ui_core/host.dart';

import 'effects.dart';
import 'overlays.dart';
import 'theme.dart';

/// Sketch for [child] by the light it is read in: [theme] by day, [darkTheme] by night
/// (the platform's, a preview frame's, or [brightness] when given), each
/// left out [palette]'s colourway, moving between them on a calm spring,
/// with a [SketchToaster] over it; [effects], when given, over either
/// theme's. Put it in an app's `builder:`.
///
/// ```dart
/// MaterialApp(builder: (context, child) => SketchHost(palette: SketchThemeData.palettes[2], child: child!))
/// ```
class SketchHost extends StatelessWidget {
  /// Sketch for [child].
  const SketchHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The colourway both brightnesses are built from, one of
  /// [SketchThemeData.palettes]; null: the first, blue.
  final RawNamedPalette? palette;

  /// The theme by day; [palette]'s colourway by day when null.
  final SketchThemeData? theme;

  /// The theme by night; [palette]'s colourway by night when null.
  final SketchThemeData? darkTheme;

  /// Day or night, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// The look's effects ([SketchEffects.quiet], [SketchEffects.plain], a
  /// mix) over the theme's; the theme's own ([SketchEffects.full]) when
  /// null.
  final SketchEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        SketchThemeData.preset(
          palette?.id ?? SketchThemeData.presets.first,
          wanted,
        );
    final fx = effects;
    return AnimatedSketchTheme(
      data: fx == null ? data : data.copyWith(effects: fx),
      child: SketchToaster(child: child),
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
        DiagnosticsProperty<SketchEffects>(
          'effects',
          effects,
          defaultValue: null,
        ),
      );
  }
}
