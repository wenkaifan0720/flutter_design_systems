import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'windows.dart';

/// Marks the desktop content layer the shell stands its pages on: a layer
/// over the window's background, the background seen through a half-opaque
/// `neutralBackground1`, its top-start corner rounded where it meets the
/// nav pane. A page and a pushed route paint [backgroundOf] so they stand on
/// it there and on the background elsewhere. Plumbing of the shell and the
/// screen; pages never place one.
class Fluent2Layer extends InheritedWidget {
  /// Marks [child] as standing on the desktop content layer.
  const Fluent2Layer({required super.child, super.key});

  /// The layer's fill in [t]; on Windows, WinUI's content layer
  /// (`LayerFillColorDefaultBrush`) over the background, Mica's or the window's
  /// own.
  static Color fillOf(Fluent2ThemeData t) => Color.alphaBlend(
    fluent2OnWindows(t)
        ? Fluent2WinColors.of(t).layerFillColorDefault
        : t.colors.neutralBackground1.withValues(alpha: 0.5),
    t.background,
  );

  /// Whether [context] stands on the desktop content layer.
  static bool around(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2Layer>() != null;

  /// The background a page paints at [context]: the layer's fill on it, the
  /// background elsewhere.
  static Color backgroundOf(BuildContext context) {
    final t = context.fluent2Theme;
    return around(context) ? fillOf(t) : t.background;
  }

  /// The same as [backgroundOf].
  @Deprecated(
    'Use backgroundOf. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  static Color groundOf(BuildContext context) => backgroundOf(context);

  @override
  bool updateShouldNotify(Fluent2Layer oldWidget) => false;
}
