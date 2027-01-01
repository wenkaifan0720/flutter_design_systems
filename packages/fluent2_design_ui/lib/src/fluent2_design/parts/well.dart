import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart' show RawPalette;

import '../components/pressable/pressable.dart';
import '../theme.dart';

/// Whether the page is tinted with the brand colour ([Fluent2ThemeData.tintedBackground]). The functions below then
/// return colours that also show on such a page.
bool fluent2OnTintedBackground(Fluent2ThemeData t) =>
    t.tintedBackground && t.flavor == Fluent2Flavor.web;

/// The background of a recessed area, such as a segmented control or a filled tag, in [press].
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

/// The border a recessed area needs where its grey is the page's own; null where it shows by itself.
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

/// The colour laid over a component inside a recessed area, such as a segment, in [press].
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

/// The background of a filled, darker field.
Color fluent2FieldWell(Fluent2ThemeData t) {
  if (!fluent2OnTintedBackground(t)) return t.colors.neutralBackground3;
  return t.brightness == Brightness.dark
      ? const Color(0x82000000)
      : const Color(0x0F000000);
}

/// The background of a disabled component.
Color fluent2WellDisabled(Fluent2ThemeData t) {
  if (!fluent2OnTintedBackground(t)) return t.colors.neutralBackgroundDisabled;
  return t.brightness == Brightness.dark
      ? const Color(0x82000000)
      : const Color(0x0F000000);
}

/// The grey [token], as a transparent black on a tinted page in light mode.
Color fluent2Step(Fluent2ThemeData t, Color token) {
  if (!fluent2OnTintedBackground(t)) return token;
  if (t.brightness == Brightness.dark || token.a < 1) return token;
  final r = (token.r * 255).round();
  final g = (token.g * 255).round();
  final b = (token.b * 255).round();
  if (r != g || g != b) return token;
  return Color.fromARGB(255 - r, 0, 0, 0);
}

/// The pale brand background, as behind a selected day, in [press].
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

/// The track of a progress bar.
Color fluent2Rail(Fluent2ThemeData t) =>
    fluent2OnTintedBackground(t) && t.brightness == Brightness.light
    ? const Color(0x1A000000)
    : t.colors.neutralBackground6;
