import 'package:flutter/widgets.dart';

import '../components/pressable/pressable.dart';
import '../theme.dart';

/// Whether [t]'s parts stand on a brand-tinted ground
/// ([Fluent2ThemeData.tintedGround], the web flavour's): there the helpers
/// below lay Fluent's greys as steps of ink over whatever stands under them,
/// and the brand tint a step deeper, so they show on the page as on a card.
/// Elsewhere each returns Fluent's own token, as Fluent React draws it.
bool fluent2OnTintedGround(Fluent2ThemeData t) =>
    t.tintedGround && t.flavor == Fluent2Flavor.web;

/// The fill of a neutral well: a segmented control's track, a filled tag or
/// a filled circular tab at rest, a neutral tile, in its [press] step (out
/// of use, [fluent2WellDisabled]).
///
/// Fluent's `neutralBackground3` and its hover and pressed steps. On a
/// tinted ground ([fluent2OnTintedGround]), where #F5F5F5 all but
/// disappears, a well is laid over whatever stands under it, a step from its
/// ground everywhere: by day a step darker, Fluent's `neutralBackground5`
/// step from white (8% ink); by night a step lighter, a raised grey strip as
/// Windows 11 fills its controls (`ControlFillColorDefault`, white over the
/// ground), 10% white; under the pointer and pressed it takes
/// [fluent2WellWash] over it.
Color fluent2Well(
  Fluent2ThemeData t, [
  Fluent2Press press = Fluent2Press.rest,
]) {
  final c = t.colors;
  if (!fluent2OnTintedGround(t)) {
    return press.pick(
      c.neutralBackground3,
      c.neutralBackground3Hover,
      c.neutralBackground3Pressed,
    );
  }
  final rest = t.brightness == Brightness.dark
      ? const Color(0x1AFFFFFF)
      : const Color(0x14000000);
  return Color.alphaBlend(fluent2WellWash(t, press), rest);
}

/// What a part laid in a well paints over it in its [press] step (an
/// unchosen segment on the segmented control's track): none at rest, then
/// Fluent's `neutralBackground3Hover` and `neutralBackground3Pressed`. On
/// a tinted ground ([fluent2OnTintedGround]) more ink instead, so the well
/// steps darker under the pointer and darker again pressed: by day Fluent's
/// `neutralBackground1Pressed` and `neutralBackground3Pressed` steps from
/// white (12% and 16%); by night the raised well lifts under the pointer
/// (more white, Windows 11's `ControlFillColorSecondary`) and sinks back
/// toward its ground pressed (`ControlFillColorTertiary`).
Color fluent2WellWash(Fluent2ThemeData t, Fluent2Press press) {
  const none = Color(0x00000000);
  if (!fluent2OnTintedGround(t)) {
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
/// tinted ground ([fluent2OnTintedGround]) by day the well a step lighter
/// (6% ink, Fluent's `neutralBackground4` step from white), so the
/// placeholder and the words read on it over every preset's tinted page and
/// it still stands clear of that page; by night Fluent's
/// `neutralBackground3` step under a card (half ink).
Color fluent2FieldWell(Fluent2ThemeData t) {
  if (!fluent2OnTintedGround(t)) return t.colors.neutralBackground3;
  return t.brightness == Brightness.dark
      ? const Color(0x82000000)
      : const Color(0x0F000000);
}

/// A well out of use, and any disabled face (a button's, a card's, a tab's):
/// Fluent's `neutralBackgroundDisabled`. On a tinted ground
/// ([fluent2OnTintedGround]) by day its step from white (6% ink), by night
/// its `neutralBackground3` step under a card (half ink), where #141414 all
/// but vanishes on the tinted night page; the part's disabled stroke and ink
/// say the rest.
Color fluent2WellDisabled(Fluent2ThemeData t) {
  if (!fluent2OnTintedGround(t)) return t.colors.neutralBackgroundDisabled;
  return t.brightness == Brightness.dark
      ? const Color(0x82000000)
      : const Color(0x0F000000);
}

/// Fluent's grey [token] as the part draws it: the token itself. On a
/// tinted ground ([fluent2OnTintedGround]) by day Fluent's greys (a disabled
/// fill #F0F0F0, a disabled stroke or a divider #E0E0E0, a selected row
/// #EBEBEB) are laid as the same step of ink over whatever stands under them
/// (#E0E0E0 is 12% black): Fluent's grey on a card and the same step darker
/// on the page. By night, and for a colour that is not a grey, the token.
Color fluent2Step(Fluent2ThemeData t, Color token) {
  if (!fluent2OnTintedGround(t)) return token;
  if (t.brightness == Brightness.dark || token.a < 1) return token;
  final r = (token.r * 255).round();
  final g = (token.g * 255).round();
  final b = (token.b * 255).round();
  if (r != g || g != b) return token;
  return Color.fromARGB(255 - r, 0, 0, 0);
}

/// The brand tint a part lays on the ground (a chosen day and the range
/// round it, a brand tile, a date block, a brand-chosen table row, the
/// empty state's disc, a banner), in its [press] step: Fluent's
/// `brandBackground2`, `brandBackground2Hover` under the pointer and
/// `brandBackground2Pressed` pressed. On a tinted ground
/// ([fluent2OnTintedGround]), where #EBF3FC all but vanishes, it rests one
/// step deeper, on `brandBackground2Hover`, and is
/// `brandBackground2Pressed` under the pointer and pressed.
Color fluent2BrandWell(
  Fluent2ThemeData t, [
  Fluent2Press press = Fluent2Press.rest,
]) {
  final c = t.colors;
  if (!fluent2OnTintedGround(t)) {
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
/// tinted ground ([fluent2OnTintedGround]) by day it is laid over its ground
/// as Fluent's step from white (#E6E6E6 on a card, 10% ink), so the ground
/// never swallows it; by night the token, lighter than every ground.
Color fluent2Rail(Fluent2ThemeData t) =>
    fluent2OnTintedGround(t) && t.brightness == Brightness.light
    ? const Color(0x1A000000)
    : t.colors.neutralBackground6;
