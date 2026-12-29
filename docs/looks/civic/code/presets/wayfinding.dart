// Wayfinding: Civic as the signs of an airport. A yellow band with black words over every page, the main button black
// with yellow words in light mode and yellow with black words in dark mode, square plates without an edge under them,
// solid status tags, a heavy bar beside a notice, and Overpass, drawn after the letters of road signs.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'preset.dart';

/// Wayfinding.
const CivicPreset wayfinding = CivicPreset(
  name: 'Wayfinding',
  description: 'Airport signs: a yellow band with black words, square plates in black and yellow, solid tags, and the letters of road signs.',
  palette: RawNamedPalette(
    id: 'wayfinding',
    label: 'Wayfinding',
    swatches: [_black],
    darkSwatches: [_yellow],
  ),
  style: _style,
);

/// Overpass, after Highway Gothic, the letters of America's road signs.
const RawTypeface _overpass = RawTypeface(family: 'Overpass', capHeight: 0.7);

CivicTextTheme _signs(bool night, Color secondary, {bool wide = false}) {
  final signs = CivicTextTheme.standard(
    color: night ? const Color(0xFFF7F4EA) : _black,
    secondary: secondary,
    wide: wide,
    typeface: _overpass,
  );
  return signs.withHeadings(
    _overpass,
    weight: FontWeight.w800,
    letterSpacing: -0.4,
    height: 1.1,
  );
}

const _yellow = Color(0xFFFFD100), _black = Color(0xFF111111);

CivicThemeData _style(CivicThemeData base) {
  final night = base.isDark;
  // Its own signs are yellow with black words, and black with yellow ones. In
  // another palette they are painted in its colour in light mode and lit in it in
  // dark mode.
  final own = base.action == (night ? _yellow : _black);
  final sign = own ? _yellow : base.action;
  final onSign = own || night ? _black : base.onAction;
  final onAction = night
      ? _black
      : own
      ? _yellow
      : base.onAction;
  final secondary = Color(night ? 0xFFC2BEB0 : 0xFF4B4942);
  // The second button: the main one's plate turned round, or a quiet one.
  final second = night
      ? const Color(0xFF33312A)
      : own
      ? _yellow
      : base.secondaryFill;
  return base.copyWith(
    // The walls and the floor round the signs: greys without blue.
    scaffoldBackground: Color(night ? 0xFF0B0B0B : 0xFFE9E8E2),
    background: Color(night ? 0xFF1A1A19 : 0xFFFFFFFF),
    surface: Color(night ? 0xFF25241F : 0xFFDEDCD3),
    textPrimary: night ? const Color(0xFFF7F4EA) : _black,
    textSecondary: secondary,
    rule: Color(night ? 0xFF46443B : 0xFFBDBAAE),
    floatingEdge: Color(night ? 0xFF6B685B : 0xFFBDBAAE),
    border: night ? const Color(0xFFF7F4EA) : _black,
    disabledFill: Color(night ? 0xFF25241F : 0xFFE0DED6),
    onAction: onAction,
    onButtonFill: onAction,
    secondaryFill: second,
    onSecondary: !night && own ? _black : base.action,
    // Flat plates, with no edge at their foot.
    edge: const CivicEdge(depth: 0),
    actionEdge: base.action,
    buttonEdge: base.buttonFill,
    secondaryEdge: second,
    // A black line under the yellow band in light mode. Elsewhere the line would have
    // the band's own colour, and the page's name would stand high in it: none.
    topBarStyle: CivicStyle.from(
      backgroundColor: sign,
      foregroundColor: onSign,
      side: own && !night ? null : BorderSide.none,
    ),
    // The keyboard's place is blue where yellow is on every wall.
    focus: own ? Color(night ? 0xFF7DB4FF : 0xFF0B57C4) : null,
    onFocus: own ? (night ? _black : const Color(0xFFFFFFFF)) : null,
    tones: {
      ...base.tones,
      // A warning is the black sign: yellow alone says nothing here.
      CivicTone.warning: night ? (_black, _yellow) : (_yellow, _black),
    },
    text: _signs(night, secondary, wide: true),
    compactText: _signs(night, secondary),
    typeface: _overpass,
    shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 0,
        small: 2,
        medium: 2,
        large: 2,
        extraLarge: 2,
      ),
    ),
    tabForm: CivicTabForm.boxed,
    tagForm: CivicTagForm.solid,
    noticeRule: 8,
  );
}
