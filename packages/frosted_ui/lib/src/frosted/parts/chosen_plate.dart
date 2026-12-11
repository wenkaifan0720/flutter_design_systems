import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'css_shadow.dart';
import 'face.dart';

/// How Frosted says "chosen" in a bar (the chosen segment, tab, toggle,
/// navigation and sidebar item, a menu's checked row): the bar's own glass
/// lit under the choice, level with it. In light mode a near-white wash, in
/// dark mode the night glass lit a few steps. Not a second pane laid on the
/// bar: no rim, no light along its top edge, no shadow under it.
/// Plumbing of the components.
class FrostedChosenPlate extends StatelessWidget {
  /// Creates a [FrostedChosenPlate].
  const FrostedChosenPlate({
    required this.radius,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.child,
    @Deprecated(
      'The plate is always paint over the bar glass. This has no effect.',
    )
    this.painted = false,
    super.key,
  });

  /// Whether the plate was paint rather than glass. It is always paint over
  /// the bar's glass now, so this has no effect.
  @Deprecated(
    'The plate is always paint over the bar glass. This has no effect.',
  )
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

  /// The light along the plate's top edge: whiter than the plate in light mode,
  /// a third of white in dark mode.
  static Color lightOf(FrostedThemeData t) =>
      t.isDark ? const Color(0x52FFFFFF) : const Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    // Paint over the bar's glass, which already blurs what is behind it.
    return FrostedGlass(
      material: FrostedMaterial.paint,
      radius: radius,
      shape: shape,
      color: fillOf(t),
      padding: padding,
      child: child,
    );
  }

  /// What holds a chosen chip, a part of its own, off the glass under it:
  /// its own faint glass edge, the raised step's shadow and a soft lift,
  /// thicker glass standing a little further off. A bar's choice takes none.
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
      ..add(FlagProperty('painted', value: painted, ifTrue: 'painted'))
      ..add(DiagnosticsProperty<BorderRadius>('radius', radius))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding));
  }
}
