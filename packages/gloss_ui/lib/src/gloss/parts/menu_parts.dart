/// What menus and lists of options share: the panel and the rows.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawMenuEntry, RawPalette, RawPopoverSide;

import '../surface.dart';
import '../theme.dart';
import 'own_tones.dart';

/// A menu row's [own] icon, or an empty space as wide where only others in
/// [icons] have one, so that the labels line up.
Widget? glossIconColumn(Widget? own, Iterable<Widget?> icons) =>
    own ?? (icons.any((icon) => icon != null) ? const Icon(null) : null);

/// The entries of the menu that contains [entry]: [menu] or a submenu.
List<RawMenuEntry> glossMenuOf(RawMenuEntry entry, List<RawMenuEntry> menu) {
  if (menu.contains(entry)) return menu;
  for (final other in menu) {
    final found = glossMenuOf(entry, other.children ?? const []);
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// The gap between a menu's panel and its rows.
const double glossPanelInset = 4;

/// The panel of a menu, with corners of [radius]; Gloss's own, 16, when null.
GlossSurfaceDecoration glossPanelDecoration(
  GlossColors c, {
  double radius = 16,
}) {
  final light = c.brightness == Brightness.light;
  return GlossSurfaceDecoration.porcelain(c, radius: radius).copyWith(
    lift: 1,
    top: glossInFinish(
      c,
      light ? const Color(0xFFFFFFFF) : const Color(0xFF343A41),
    ),
    middle: glossInFinish(
      c,
      light ? const Color(0xFFF8F9FA) : const Color(0xFF2C3137),
    ),
    bottom: glossInFinish(
      c,
      light ? const Color(0xFFF3F5F7) : const Color(0xFF282C32),
    ),
  );
}

/// The background of a menu row: none, light when [highlighted], recessed when
/// pressed. Its [radius] is the panel's less [glossPanelInset]; 12 when null.
GlossSurfaceDecoration glossRowPlate(
  GlossColors c, {
  required bool highlighted,
  required bool pressed,
  double? radius = 16 - glossPanelInset,
}) {
  final light = c.brightness == Brightness.light;
  if (pressed) {
    return GlossSurfaceDecoration.well(c, radius: radius).copyWith(lift: -0.8);
  }
  if (highlighted) {
    return GlossSurfaceDecoration(
      top: glossInFinish(
        c,
        light ? const Color(0xFFDFE5EA) : const Color(0xFF4E545C),
      ),
      middle: glossInFinish(
        c,
        light ? const Color(0xFFDBE2E8) : const Color(0xFF4A5058),
      ),
      bottom: glossInFinish(
        c,
        light ? const Color(0xFFD7DEE4) : const Color(0xFF464C54),
      ),
      foreground: c.text,
      radius: radius,
    );
  }
  final clear = c.well.withValues(alpha: 0);
  return GlossSurfaceDecoration(
    top: clear,
    middle: clear,
    bottom: clear,
    foreground: c.text,
    radius: radius,
  );
}

/// The accent colour for the text of a chosen row, adjusted so that it can be
/// read on its [plate].
Color glossJadeOn(GlossColors c, GlossSurfaceDecoration plate) =>
    RawPalette.readableTone(
      c.jadeText,
      on: [
        for (final light in [plate.top, plate.middle, plate.bottom])
          if (light.a == 1) light,
      ],
      ratio: 4.5,
    );

/// The background of a list row as the pointer comes over it ([highlight], 0 to
/// 1), with light from below as the keyboard reaches it ([keyed], 0 to 1).
/// [radius] or [corners] follow what holds the row.
GlossSurfaceDecoration glossRowGlaze(
  GlossColors c, {
  required double highlight,
  double keyed = 0,
  double? radius,
  BorderRadius? corners,
}) {
  final day = c.brightness == Brightness.light;
  final rim = keyed.clamp(0.0, 1.0);
  final shown = math.max(highlight.clamp(0.0, 1.0), rim);
  Color glazed(Color color) => glossInFinish(c, color).withValues(alpha: shown);
  final glow = glossKeyedGlow(c);
  return GlossSurfaceDecoration(
    top: glazed(day ? const Color(0xFFF8FAFB) : const Color(0xFF383E45)),
    middle: glazed(day ? const Color(0xFFF2F5F7) : const Color(0xFF32373E)),
    bottom: glazed(day ? const Color(0xFFEDF0F3) : const Color(0xFF2D3238)),
    glow: glow.withValues(alpha: glow.a * rim),
    foreground: c.text,
    radius: radius,
    corners: corners,
  );
}

/// The light at the bottom of the row the keyboard is on, stronger than a
/// field's ([glossFocusGlow]).
Color glossKeyedGlow(GlossColors c) =>
    c.focus.withValues(alpha: c.brightness == Brightness.light ? 0.6 : 0.65);

/// The background of the selected row of a list or a sidebar: the panel in the
/// accent colour, level with it. When the keyboard is on it, it has light from
/// below ([glossKeyedGlow]).
GlossSurfaceDecoration glossLitFloor(
  GlossColors c, {
  double? radius,
  BorderRadius? corners,
}) {
  final day = c.brightness == Brightness.light;
  return GlossSurfaceDecoration(
    top: glossInGel(c, day ? const Color(0xFFE5F5EE) : const Color(0xFF244639)),
    middle: glossInGel(
      c,
      day ? const Color(0xFFDDF2EA) : const Color(0xFF1F3F35),
    ),
    bottom: glossInGel(
      c,
      day ? const Color(0xFFD4EDE2) : const Color(0xFF1A392F),
    ),
    foreground: c.text,
    radius: radius,
    corners: corners,
  );
}

/// The arrival of a panel, by [animation], from [side] of its button or field.
Widget glossArrival(
  Animation<double> animation,
  RawPopoverSide side,
  Widget child,
) {
  final shown = animation.drive(
    Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
  );
  final toward = switch (side) {
    RawPopoverSide.below => const Offset(0, -6),
    RawPopoverSide.above => const Offset(0, 6),
    RawPopoverSide.start => const Offset(6, 0),
    RawPopoverSide.end => const Offset(-6, 0),
  };
  return FadeTransition(
    opacity: shown,
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.translate(
        offset: toward * (1 - animation.value),
        child: child,
      ),
      child: child,
    ),
  );
}
