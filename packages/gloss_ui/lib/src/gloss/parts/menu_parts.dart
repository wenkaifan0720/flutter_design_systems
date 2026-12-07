/// What Gloss's floating lists share: the porcelain panel a menu, a select's
/// list, a combobox's list or the palette stands on, and the plate a row
/// stands on when it is highlighted, pressed or chosen.
library;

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
  bool? highlighted,
  @Deprecated('Use highlighted. This was deprecated in gloss_ui 4.1.0.')
  bool? lit,
  required bool pressed,
  double? radius = 16 - glossPanelInset,
}) {
  assert(highlighted != null || lit != null);
  highlighted ??= lit!;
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
/// under the pointer or the keys (1): an even pale glaze across the whole
/// row, lit from above and lighter than the background round it, in light and
/// dark mode, never a streak of light across part of it. As [keyed] eases to 1
/// (the keys' row) its border lights in the gel's colour with the gel's glow at
/// its foot, as a recessed field's does. Concentric with what holds it: its
/// corner [radius], or its [corners].
GlossSurfaceDecoration glossRowGlaze(
  GlossColors c, {
  double? highlight,
  @Deprecated('Use highlight. This was deprecated in gloss_ui 4.1.0.')
  double? lit,
  double keyed = 0,
  double? radius,
  BorderRadius? corners,
}) {
  assert(highlight != null || lit != null);
  highlight ??= lit!;
  final day = c.brightness == Brightness.light;
  final shown = highlight.clamp(0.0, 1.0);
  final rim = keyed.clamp(0.0, 1.0);
  Color glazed(Color color) => color.withValues(alpha: shown);
  final glow = glossFocusGlow(c);
  return GlossSurfaceDecoration(
    top: glazed(day ? const Color(0xFFF8FAFB) : const Color(0xFF383E45)),
    middle: glazed(day ? const Color(0xFFF2F5F7) : const Color(0xFF32373E)),
    bottom: glazed(day ? const Color(0xFFEDF0F3) : const Color(0xFF2D3238)),
    edge: c.focus.withValues(alpha: c.focus.a * rim),
    glow: glow.withValues(alpha: glow.a * rim),
    foreground: c.text,
    radius: radius,
    corners: corners,
  );
}
