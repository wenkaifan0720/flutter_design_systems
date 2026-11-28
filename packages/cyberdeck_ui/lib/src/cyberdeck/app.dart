/// [CyberdeckHost]: Cyberdeck installed in one widget, by day or by night.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:ui_core/host.dart';

import 'overlays.dart';
import 'theme.dart';

/// Cyberdeck for [child] in the room's light: [theme] by day, [darkTheme]
/// by night (the platform's, a preview frame's, or [brightness] when
/// given), each [palette]'s when not given, moving between them in a short
/// linear blend, with a [CyberdeckToaster] over it. Put it in an app's
/// `builder:`.
///
/// ```dart
/// MaterialApp(builder: (context, child) => CyberdeckHost(palette: CyberdeckThemeData.palettes[1], child: child!))
/// ```
class CyberdeckHost extends StatelessWidget {
  /// Cyberdeck for [child].
  const CyberdeckHost({
    super.key,
    required this.child,
    this.palette,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects = CyberdeckEffects.full,
  });

  /// The app.
  final Widget child;

  /// The palette both brightnesses are built from, one of
  /// [CyberdeckThemeData.palettes]; null: the first, acid.
  final RawNamedPalette? palette;

  /// The theme by day; [palette]'s by day when null.
  final CyberdeckThemeData? theme;

  /// The theme by night; [palette]'s by night when null.
  final CyberdeckThemeData? darkTheme;

  /// Day or night, whatever the platform says; by the platform when null.
  final Brightness? brightness;

  /// Which decorative HUD layers are painted when [theme] / [darkTheme] are
  /// built from [palette]; defaults to [CyberdeckEffects.full].
  final CyberdeckEffects effects;

  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        CyberdeckThemeData.preset(
          palette?.id ?? CyberdeckThemeData.presets.first,
          wanted,
          effects: effects,
        );
    return AnimatedCyberdeckTheme(
      data: data,
      child: CyberdeckToaster(child: child),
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
        DiagnosticsProperty<CyberdeckEffects>(
          'effects',
          effects,
          defaultValue: CyberdeckEffects.full,
        ),
      );
  }
}
