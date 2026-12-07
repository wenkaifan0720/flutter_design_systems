import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'css_shadow.dart';
import 'face.dart';

/// How Frosted says "chosen" (the chosen chip, segment, tab, sidebar link):
/// the glass under the choice is thicker and brighter than the glass it
/// stands on, raised off it. In light mode it is a near-white platter, in dark mode
/// the night glass lit a few steps; its light runs along its top edge, its
/// own glass edge holds it (the highlighted hairline in light mode, the night glass's rim
/// in dark mode), and a soft lift stands under it. In light mode it draws no dark
/// outline: the look raises the glass instead of drawing round it.
/// Plumbing of the components.
class FrostedChosenPlate extends StatelessWidget {
  /// Creates a [FrostedChosenPlate].
  const FrostedChosenPlate({
    required this.radius,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.child,
    this.painted = false,
    super.key,
  });

  /// Paint the plate, blurring nothing: on a solid band (the tab bar on
  /// the media background), where no glass passes under it.
  final bool painted;

  /// The plate's corners.
  final BorderRadius radius;

  /// The plate's outline when a style cuts it to one.
  final OutlinedBorder? shape;

  /// The space inside the plate round its child.
  final EdgeInsets padding;

  /// What stands on the plate (the chosen link's glyph and word); null for
  /// a plate that slides under its cells.
  final Widget? child;

  /// The plate's fill: in light mode white at nearly its whole strength, in dark mode
  /// white at a sixth, over the strip's own glass.
  static Color fillOf(FrostedThemeData t) =>
      t.isDark ? const Color(0x29FFFFFF) : t.glass.plane.withValues(alpha: .94);

  /// The text on the plate: the theme's [FrostedThemeData.onChosen].
  static Color foregroundOf(FrostedThemeData t) => t.onChosen;

  /// The same as [foregroundOf].
  @Deprecated('Use foregroundOf. This was deprecated in frosted_ui 4.1.0.')
  static Color inkOf(FrostedThemeData t) => foregroundOf(t);

  /// The light along the plate's top edge: whiter than the plate in light mode,
  /// a third of white in dark mode.
  static Color lightOf(FrostedThemeData t) =>
      t.isDark ? const Color(0x52FFFFFF) : const Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return FrostedGlass(
      material: painted ? FrostedMaterial.paint : FrostedMaterial.pane,
      radius: radius,
      shape: shape,
      color: fillOf(t),
      sheen: lightOf(t),
      // By night the plate keeps the night glass's rim.
      ring: t.isDark ? t.controlEdge : null,
      padding: padding,
      shadows: shadowsOf(t),
      child: child,
    );
  }

  /// What holds the plate off the glass under it: its own faint glass edge,
  /// the raised step's shadow and a soft lift, thicker glass standing a
  /// little further off.
  /// In light mode the lift is broad and faint, so the plate's foot never reads as
  /// a dark line on the glass it stands in.
  static List<BoxShadow> shadowsOf(FrostedThemeData t) => [
    frostedShadow(color: t.glass.edge, spread: FrostedStrokes.regular),
    if (t.isDark) ...t.shadows.raised,
    BoxShadow(
      color: t.isDark ? const Color(0x47000000) : const Color(0x0E2A2464),
      offset: const Offset(0, 4),
      blurRadius: t.isDark ? 12 : 16,
      spreadRadius: -4,
    ),
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('painted', painted))
      ..add(DiagnosticsProperty<BorderRadius>('radius', radius))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding));
  }
}
