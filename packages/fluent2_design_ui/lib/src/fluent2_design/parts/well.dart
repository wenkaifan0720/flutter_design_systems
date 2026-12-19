import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart' show RawPalette;

import '../components/pressable/pressable.dart';
import '../theme.dart';

/// Whether [t]'s parts stand on a brand-tinted background
/// ([Fluent2ThemeData.tintedBackground], the web flavour's): there the helpers
/// below lay Fluent's greys as steps of text colour over whatever stands under them,
/// and the brand tint a step deeper, so they show on the page as on a card.
/// Elsewhere each returns Fluent's own token, as Fluent React draws it.
bool fluent2OnTintedBackground(Fluent2ThemeData t) =>
    t.tintedBackground && t.flavor == Fluent2Flavor.web;

/// The fill of a neutral well: a segmented control's track, a filled tag or
/// a filled circular tab at rest, a neutral tile, in its [press] step (out
/// of use, [fluent2WellDisabled]).
///
/// Fluent's `neutralBackground3` and its hover and pressed steps. On a
/// tinted background ([fluent2OnTintedBackground]), where #F5F5F5 all but
/// disappears, a well is laid over whatever stands under it, a step from its
/// background everywhere: in light mode a step darker, Fluent's `neutralBackground5`
/// step from white (8% text colour); in dark mode a step lighter, a raised grey strip as
/// Windows 11 fills its controls (`ControlFillColorDefault`, white over the
/// background), 10% white; under the pointer and pressed it takes
/// [fluent2WellOverlay] over it.
Color fluent2Well(
  Fluent2ThemeData t, [
  Fluent2Press press = Fluent2Press.rest,
]) {
  final c = t.colors;
  if (!fluent2OnTintedBackground(t)) {
    return press.pick(
      c.neutralBackground3,
      c.neutralBackground3Hover,
      c.neutralBackground3Pressed,
    );
  }
  final rest = t.brightness == Brightness.dark
      ? const Color(0x1AFFFFFF)
      : const Color(0x14000000);
  return Color.alphaBlend(fluent2WellOverlay(t, press), rest);
}

/// The outline a neutral well ([fluent2Well]) takes where its grey is the
/// page's own, in its [press] step: Fluent's `neutralStroke1`,
/// `neutralStroke1Hover` and `neutralStroke1Pressed`, the stroke of its
/// outline tag and default button. Fluent's `neutralBackground3` well on
/// its own light page (#F5F5F5 on #F5F5F5, the web's; #F5F5F5 on #F3F3F3,
/// Windows') would leave a segmented control's track, a filled tag or an
/// unchosen pill as loose words; with the stroke it reads as the part it is.
/// Null where the well stands clear of the page (dark mode, a tinted page).
Color? fluent2WellRim(
  Fluent2ThemeData t, [
  Fluent2Press press = Fluent2Press.rest,
]) {
  if (fluent2OnTintedBackground(t) ||
      RawPalette.contrastRatio(fluent2Well(t), t.background) >= 1.1) {
    return null;
  }
  final c = t.colors;
  return press.pick(
    c.neutralStroke1,
    c.neutralStroke1Hover,
    c.neutralStroke1Pressed,
    c.neutralStroke1,
  );
}

/// What a part laid in a well paints over it in its [press] step (an
/// unchosen segment on the segmented control's track): none at rest, then
/// Fluent's `neutralBackground3Hover` and `neutralBackground3Pressed`. On
/// a tinted background ([fluent2OnTintedBackground]) more text colour instead, so the well
/// steps darker under the pointer and darker again pressed: in light mode Fluent's
/// `neutralBackground1Pressed` and `neutralBackground3Pressed` steps from
/// white (12% and 16%); in dark mode the raised well lifts under the pointer
/// (more white, Windows 11's `ControlFillColorSecondary`) and sinks back
/// toward its background pressed (`ControlFillColorTertiary`).
Color fluent2WellOverlay(Fluent2ThemeData t, Fluent2Press press) {
  const none = Color(0x00000000);
  if (!fluent2OnTintedBackground(t)) {
    final c = t.colors;
    return press.pick(
      none,
      c.neutralBackground3Hover,
      c.neutralBackground3Pressed,
      none,
    );
  }
  return t.brightness == Brightness.dark
      ? press.pick(none, const Color(0x12FFFFFF), const Color(0x1F000000), none)
      : press.pick(
          none,
          const Color(0x0B000000),
          const Color(0x17000000),
          none,
        );
}

/// A filled-darker field's fill: Fluent's `neutralBackground3`. On a
/// tinted background ([fluent2OnTintedBackground]) in light mode the well a step lighter
/// (6% text colour, Fluent's `neutralBackground4` step from white), so the
/// placeholder and the text reads on it over every preset's tinted page and
/// it still stands clear of that page; in dark mode Fluent's
/// `neutralBackground3` step under a card (half text colour).
Color fluent2FieldWell(Fluent2ThemeData t) {
  if (!fluent2OnTintedBackground(t)) return t.colors.neutralBackground3;
  return t.brightness == Brightness.dark
      ? const Color(0x82000000)
      : const Color(0x0F000000);
}

/// A well out of use, and any disabled surface (a button's, a card's, a tab's):
/// Fluent's `neutralBackgroundDisabled`. On a tinted background
/// ([fluent2OnTintedBackground]) in light mode its step from white (6% text colour), in dark mode
/// its `neutralBackground3` step under a card (half text colour), where #141414 all
/// but vanishes on the tinted night page; the part's disabled stroke and text colour
/// say the rest.
Color fluent2WellDisabled(Fluent2ThemeData t) {
  if (!fluent2OnTintedBackground(t)) return t.colors.neutralBackgroundDisabled;
  return t.brightness == Brightness.dark
      ? const Color(0x82000000)
      : const Color(0x0F000000);
}

/// Fluent's grey [token] as the part draws it: the token itself. On a
/// tinted background ([fluent2OnTintedBackground]) in light mode Fluent's greys (a disabled
/// fill #F0F0F0, a disabled stroke or a divider #E0E0E0) are laid as the
/// same step of text colour over whatever stands under them (#E0E0E0 is 12%
/// black): Fluent's grey on a card and the same step darker on the page. In
/// dark mode, and for a colour that is not a grey, the token.
Color fluent2Step(Fluent2ThemeData t, Color token) {
  if (!fluent2OnTintedBackground(t)) return token;
  if (t.brightness == Brightness.dark || token.a < 1) return token;
  final r = (token.r * 255).round();
  final g = (token.g * 255).round();
  final b = (token.b * 255).round();
  if (r != g || g != b) return token;
  return Color.fromARGB(255 - r, 0, 0, 0);
}

/// The brand tint a part lays on the background (a chosen day and the range
/// round it, a brand tile, a date block, a brand-chosen table row, the
/// empty state's disc, a banner), in its [press] step: Fluent's
/// `brandBackground2`, `brandBackground2Hover` under the pointer and
/// `brandBackground2Pressed` pressed. On a tinted background
/// ([fluent2OnTintedBackground]), where #EBF3FC all but vanishes, it rests one
/// step deeper, on `brandBackground2Hover`, and is
/// `brandBackground2Pressed` under the pointer and pressed.
Color fluent2BrandWell(
  Fluent2ThemeData t, [
  Fluent2Press press = Fluent2Press.rest,
]) {
  final c = t.colors;
  if (!fluent2OnTintedBackground(t)) {
    return press.pick(
      c.brandBackground2,
      c.brandBackground2Hover,
      c.brandBackground2Pressed,
      c.brandBackground2,
    );
  }
  return press.pick(
    c.brandBackground2Hover,
    c.brandBackground2Pressed,
    c.brandBackground2Pressed,
    c.brandBackground2Hover,
  );
}

/// The rail a measure runs in (a progress bar's track, a step bar's steps
/// to come, a rating's unfilled stars): Fluent's `neutralBackground6`. On a
/// tinted background ([fluent2OnTintedBackground]) in light mode it is laid over its background
/// as Fluent's step from white (#E6E6E6 on a card, 10% text colour), so the background
/// never swallows it; in dark mode the token, lighter than every background.
Color fluent2Rail(Fluent2ThemeData t) =>
    fluent2OnTintedBackground(t) && t.brightness == Brightness.light
    ? const Color(0x1A000000)
    : t.colors.neutralBackground6;
