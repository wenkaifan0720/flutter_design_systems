/// What Gloss's floating lists share: the porcelain panel a menu, a select's
/// list, a combobox's list or the palette stands on, and the plate a row
/// stands on when it is highlighted, pressed or chosen.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// The inset between a floating list's panel and its rows, all round.
const double glossPanelInset = 4;

/// The raised porcelain a floating list stands on, in [c], its corner
/// [radius]: a floating list's is the theme's medium step
/// (`glossCorner(theme, RawCorner.medium)`); left out, Gloss's own, 16.
GlossSurfaceDecoration glossPanelDecoration(
  GlossColors c, {
  double radius = 16,
}) {
  final light = c.brightness == Brightness.light;
  return GlossSurfaceDecoration.porcelain(c, radius: radius).copyWith(
    lift: 1,
    top: light ? const Color(0xFFFFFFFF) : const Color(0xFF343A41),
    middle: light ? const Color(0xFFF8F9FA) : const Color(0xFF2C3137),
    bottom: light ? const Color(0xFFF3F5F7) : const Color(0xFF282C32),
  );
}

/// A row's plate in a floating list, in [c]: clear at rest, a pale glaze
/// when [highlighted] (the pointer's or the keys' row), in light mode as in dark mode, deep
/// enough to tell from the rows beside it at a glance; pressed into a well
/// under a press. Concentric with the panel: its corner [radius] is the
/// panel's less [glossPanelInset]; left out, Gloss's own panel's, 12.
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
      top: light ? const Color(0xFFDFE5EA) : const Color(0xFF4E545C),
      middle: light ? const Color(0xFFDBE2E8) : const Color(0xFF4A5058),
      bottom: light ? const Color(0xFFD7DEE4) : const Color(0xFF464C54),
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

/// A row's plate on the page or in a well (a list's row, a table's, a
/// tree's, a disclosure's head), in [c], as [highlight] eases from rest (0) to
/// under the pointer (1): an even pale glaze across the whole row, lit from
/// above and lighter than the background round it, in light and dark mode,
/// never a streak of light across part of it. As [keyed] eases to 1 (the
/// keys' row) the row takes the same glaze and the gel's jade light glows up
/// from inside its foot, as a recessed field's does; its edge never lights.
/// Concentric with what holds it: its corner [radius], or its [corners].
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
  Color glazed(Color color) => color.withValues(alpha: shown);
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

/// The jade light that glows up from inside the foot of the row the keys
/// are on: stronger than a focused well's ([glossFocusGlow]), as a row has no
/// rim of its own to catch it.
Color glossKeyedGlow(GlossColors c) =>
    c.focus.withValues(alpha: c.brightness == Brightness.light ? 0.6 : 0.65);

/// The floor of a well lit under the row chosen in it (a list's selected
/// row, a table's, a sidebar's current place): a jade gel under the glaze,
/// level with the well. It is the well's own floor, not a plate laid on it:
/// no lift, no edge, no shadow. With the keys on it, its light glows up from
/// its foot ([glossKeyedGlow]).
GlossSurfaceDecoration glossLitFloor(
  GlossColors c, {
  double? radius,
  BorderRadius? corners,
}) {
  final day = c.brightness == Brightness.light;
  return GlossSurfaceDecoration(
    top: day ? const Color(0xFFE5F5EE) : const Color(0xFF244639),
    middle: day ? const Color(0xFFDDF2EA) : const Color(0xFF1F3F35),
    bottom: day ? const Color(0xFFD4EDE2) : const Color(0xFF1A392F),
    foreground: c.text,
    radius: radius,
    corners: corners,
  );
}
