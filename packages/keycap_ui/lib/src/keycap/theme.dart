/// Keycap's theme: its colourway (the case, the wells, the alpha, modifier
/// and accent keys), its type, its measures, its motion, its density, and the
/// [KeycapTheme] every app installs once in its `builder:`.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'fonts.dart';
import 'page_transitions.dart';

/// How one part of Keycap looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// component theme on [KeycapThemeData], then from the look's own default.
///
/// ```dart
/// final wide = KeycapStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef KeycapStyle = RawStyle;

/// How tight Keycap's controls stand: ui_core's [RawDensity] under Keycap's
/// name, the same type, so either name works. [RawDensity.standard] (a 48 px
/// key), [RawDensity.comfortable] (44) or [RawDensity.compact] (40). A
/// control's tap target stays at the minimum for the input whatever the
/// density. [KeycapThemeData.density] defaults to
/// [RawDensity.adaptivePlatformDensity]: compact on a desktop, standard on
/// a phone.
typedef KeycapDensity = RawDensity;

/// One kind of keycap in a colourway: the plastic of its dished [top] surface,
/// its side walls ([wall]), its deepest wall, the front one ([front]), the
/// [back] wall, and the [legend] printed on it.
@immutable
class KeycapCapColors with Diagnosticable {
  /// A cap's colours.
  const KeycapCapColors({
    required this.top,
    required this.wall,
    required this.front,
    required this.legend,
    this._back,
  });

  /// A cap moulded in [top], its walls shaded down from it toward [shade]
  /// (the sides by [wallShade], the front by [frontShade]), printed in
  /// [legend].
  ///
  /// ```dart
  /// final teal = KeycapCapColors.moulded(const Color(0xFF1F8A8A), legend: const Color(0xFFFFFFFF), shade: const Color(0xFF000000));
  /// ```
  factory KeycapCapColors.moulded(
    Color top, {
    required Color legend,
    required Color shade,
    double wallShade = 0.12,
    double frontShade = 0.26,
  }) => KeycapCapColors(
    top: top,
    wall: Color.lerp(top, shade, wallShade)!,
    front: Color.lerp(top, shade, frontShade)!,
    legend: legend,
  );

  /// The dished top face.
  final Color top;

  /// The side walls.
  final Color wall;

  /// The front wall, the one that shows most.
  final Color front;

  /// The legend printed on the top face.
  final Color legend;

  final Color? _back;

  /// The back wall: as given (a key set in a metal ring gives the ring's), or
  /// the top's plastic catching the light.
  Color get back => _back ?? Color.lerp(top, wall, 0.35)!;

  /// A copy with the given colours replaced.
  KeycapCapColors copyWith({
    Color? top,
    Color? wall,
    Color? front,
    Color? legend,
    Color? back,
  }) => KeycapCapColors(
    top: top ?? this.top,
    wall: wall ?? this.wall,
    front: front ?? this.front,
    legend: legend ?? this.legend,
    back: back ?? _back,
  );

  /// Between [a] and [b] by [t].
  static KeycapCapColors lerp(KeycapCapColors a, KeycapCapColors b, double t) {
    if (identical(a, b)) return a;
    return KeycapCapColors(
      top: Color.lerp(a.top, b.top, t)!,
      wall: Color.lerp(a.wall, b.wall, t)!,
      front: Color.lerp(a.front, b.front, t)!,
      legend: Color.lerp(a.legend, b.legend, t)!,
      back: a._back == null && b._back == null
          ? null
          : Color.lerp(a.back, b.back, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapCapColors &&
      other.top == top &&
      other.wall == wall &&
      other.front == front &&
      other.legend == legend &&
      other._back == _back;

  @override
  int get hashCode => Object.hash(top, wall, front, legend, _back);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('top', top))
      ..add(ColorProperty('wall', wall))
      ..add(ColorProperty('front', front))
      ..add(ColorProperty('legend', legend))
      ..add(ColorProperty('back', _back, defaultValue: null));
  }
}

/// The back wall [cap] was given, or null where it takes the top's plastic:
/// for the cap painter. Not exported.
Color? keycapGivenBack(KeycapCapColors cap) => cap._back;

/// Keycap's colourway, by role. The keys: [alpha] (the light keys, a
/// screen's neutral controls), [modifier] (the darker keys: secondary
/// controls, and what is latched or current), [accent] (the one coloured
/// key: a screen's main action) and [danger] (a key that destroys). The
/// keyboard round them: the [background] (the case), the [well] (an opening cut
/// into it, where groups, lists and fields sit) and the [panel] (keycap
/// plastic laid over the keyboard: a dialog, a sheet, a menu). The roles
/// never swap: a key's colour says what kind of key it is.
///
/// [KeycapColors.light] is the classic colourway in daylight: light cool-grey
/// alphas, slate modifiers, a cobalt accent on a cool slate case.
/// [KeycapColors.dark] is the same keyboard in a dark colourway, the accent
/// faintly backlit. [KeycapColors.from] recolours the accent (and the alphas
/// and modifiers) for a brand, at the classic keyboard's tones.
@immutable
class KeycapColors with Diagnosticable {
  /// Every role given.
  const KeycapColors({
    required this.brightness,
    Color? background,
    @Deprecated('Use background. This was deprecated in keycap_ui 4.1.0.')
    Color? ground,
    required this.well,
    required this.wellPressed,
    required this.wellShade,
    required this.wellLip,
    required this.page,
    required this.pagePressed,
    required this.pageSelected,
    required this.panel,
    required this.alpha,
    required this.modifier,
    required this.accent,
    required this.danger,
    required this.latchedLegend,
    Color? text,
    @Deprecated('Use text. This was deprecated in keycap_ui 4.1.0.') Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in keycap_ui 4.1.0.')
    Color? inkMuted,
    Color? textDisabled,
    @Deprecated('Use textDisabled. This was deprecated in keycap_ui 4.1.0.')
    Color? inkDisabled,
    Color? accentText,
    @Deprecated('Use accentText. This was deprecated in keycap_ui 4.1.0.')
    Color? accentInk,
    Color? dangerText,
    @Deprecated('Use dangerText. This was deprecated in keycap_ui 4.1.0.')
    Color? dangerInk,
    required this.success,
    required this.hairline,
    required this.edge,
    required this.focus,
    required this.shadow,
    required this.backlight,
    required this.scrim,
    required this.toast,
    required this.onToast,
    this._info,
    this._dangerOnKey,
    Color? textOutsideMonth,
    @Deprecated('Use textOutsideMonth. This was deprecated in keycap_ui 4.1.0.')
    Color? inkOutside,
    this._hintOnKey,
    this._toastAction,
  }) : _textOutsideMonth = textOutsideMonth ?? inkOutside,
       assert(
         dangerText != null || dangerInk != null,
         'dangerText is required',
       ),
       dangerText = (dangerText ?? dangerInk) as Color,
       assert(
         accentText != null || accentInk != null,
         'accentText is required',
       ),
       accentText = (accentText ?? accentInk) as Color,
       assert(
         textDisabled != null || inkDisabled != null,
         'textDisabled is required',
       ),
       textDisabled = (textDisabled ?? inkDisabled) as Color,
       assert(textMuted != null || inkMuted != null, 'textMuted is required'),
       textMuted = (textMuted ?? inkMuted) as Color,
       assert(text != null || ink != null, 'text is required'),
       text = (text ?? ink) as Color,
       assert(background != null || ground != null, 'background is required'),
       background = (background ?? ground) as Color;

  /// The classic colourway in daylight: light cool-grey alphas, slate
  /// modifiers, a cobalt accent, on a cool slate case whose wells are cut a
  /// shade darker.
  static const KeycapColors light = KeycapColors(
    brightness: Brightness.light,
    background: Color(0xFFCDD2DA),
    well: Color(0xFFB5BCC6),
    wellPressed: Color(0xFFABB2BD),
    wellShade: Color(0x4D0E1420),
    wellLip: Color(0x99FFFFFF),
    page: Color(0xFFF7F8FA),
    pagePressed: Color(0xFFE4E7EC),
    pageSelected: Color(0xFFD3D7DE),
    panel: Color(0xFFF3F5F8),
    alpha: KeycapCapColors(
      top: Color(0xFFEEF1F5),
      wall: Color(0xFFC9CFD8),
      front: Color(0xFFA6AEBA),
      legend: Color(0xFF1B1F26),
    ),
    modifier: KeycapCapColors(
      top: Color(0xFFA3ABB7),
      wall: Color(0xFF8C95A2),
      front: Color(0xFF76808E),
      legend: Color(0xFF12151A),
    ),
    accent: KeycapCapColors(
      top: Color(0xFF2F59CF),
      wall: Color(0xFF2649B0),
      front: Color(0xFF1C3A90),
      legend: Color(0xFFFFFFFF),
    ),
    danger: KeycapCapColors(
      top: Color(0xFFC0392B),
      wall: Color(0xFFA43024),
      front: Color(0xFF85261C),
      legend: Color(0xFFFFFFFF),
    ),
    latchedLegend: Color(0xFF12151A),
    text: Color(0xFF1B1F26),
    textMuted: Color(0xFF3C434C),
    textDisabled: Color(0xFF7F8794),
    accentText: Color(0xFF1F3F96),
    dangerText: Color(0xFF84231A),
    success: Color(0xFF1A4D2D),
    // A note's ink: the ocean's teal, apart from the cobalt key's words.
    info: Color(0xFF00545C),
    hairline: Color(0x24141A24),
    edge: Color(0x47121822),
    focus: Color(0xFF1F3F96),
    shadow: Color(0xFF0E1420),
    backlight: Color(0x002F59CF),
    scrim: Color(0x660E1218),
    toast: Color(0xFF2A2E35),
    onToast: Color(0xFFF1F3F6),
    textOutsideMonth: Color(0xFF6E7683),
    toastAction: Color(0xFF6B8EFF),
  );

  /// The same keyboard in a dark colourway: graphite alphas, deeper
  /// modifiers, the cobalt accent with its backlight showing faintly round
  /// its foot.
  static const KeycapColors dark = KeycapColors(
    brightness: Brightness.dark,
    background: Color(0xFF1C1F24),
    well: Color(0xFF14161A),
    wellPressed: Color(0xFF22252B),
    wellShade: Color(0x80000000),
    wellLip: Color(0x0FFFFFFF),
    // By night a page stays sunk, a shade under the case (a lighter page
    // reads as a raised card in the dark), and lighter than a small well.
    page: Color(0xFF181A1F),
    pagePressed: Color(0xFF23262C),
    pageSelected: Color(0xFF2E3138),
    panel: Color(0xFF272A31),
    alpha: KeycapCapColors(
      top: Color(0xFF454A53),
      wall: Color(0xFF33373E),
      front: Color(0xFF24272C),
      legend: Color(0xFFEEF0F4),
    ),
    modifier: KeycapCapColors(
      top: Color(0xFF2E3137),
      wall: Color(0xFF23262B),
      front: Color(0xFF17191D),
      legend: Color(0xFFDADDE3),
    ),
    accent: KeycapCapColors(
      top: Color(0xFF3D63D6),
      wall: Color(0xFF3155BC),
      front: Color(0xFF25449A),
      legend: Color(0xFFFFFFFF),
    ),
    danger: KeycapCapColors(
      top: Color(0xFFC9473A),
      wall: Color(0xFFB03E32),
      front: Color(0xFF8E3128),
      legend: Color(0xFFFFFFFF),
    ),
    latchedLegend: Color(0xFF9DB4F5),
    text: Color(0xFFECEEF2),
    textMuted: Color(0xFFA3A9B3),
    textDisabled: Color(0xFF6B717B),
    accentText: Color(0xFF8DA7F2),
    dangerText: Color(0xFFF08A7E),
    success: Color(0xFF6CC48A),
    // A note's ink: the ocean's teal, apart from the cobalt key's words.
    info: Color(0xFF4AA5AF),
    hairline: Color(0x14FFFFFF),
    edge: Color(0x24FFFFFF),
    focus: Color(0xFF8DA7F2),
    shadow: Color(0xFF000000),
    backlight: Color(0x592F59CF),
    scrim: Color(0x99000000),
    toast: Color(0xFF3A3E46),
    onToast: Color(0xFFF1F3F6),
    dangerOnKey: Color(0xFFFF9F93),
    textOutsideMonth: Color(0xFF6D737D),
    hintOnKey: Color(0xFFB3B9C3),
    toastAction: Color(0xFF8AA4FF),
  );

  /// Keycap by [brightness], its accent key moulded in [accent] as given (its
  /// walls shaded from it, its legend white or text colour, whichever stands further
  /// from it; its text and focus its hue at a set tone, 35 in light mode and 75 in
  /// dark mode) and its alphas tinted toward [alpha] when given (their tones
  /// kept; in dark mode the tint holds little chroma, so a cream's alphas are a
  /// warm graphite, never brown) and its modifiers toward [modifier] alike,
  /// on a case of [background] as given when given (its wells, pages and panels
  /// in the case's hue at the classic's steps from it, its text and lines
  /// in that hue at their own tones). [copyWith] sets any role afterwards.
  ///
  /// ```dart
  /// final teal = KeycapColors.from(brightness: Brightness.light, accent: const Color(0xFF16807A));
  /// ```
  factory KeycapColors.from({
    required Brightness brightness,
    Color? accent,
    Color? alpha,
    Color? modifier,
    Color? background,
    @Deprecated('Use background. This was deprecated in keycap_ui 4.1.0.')
    Color? ground,
  }) {
    background ??= ground;
    final night = brightness == Brightness.dark;
    final base = night ? dark : light;
    var colors = base;
    if (alpha != null) {
      final tint = RawHct.fromColor(alpha);
      final tones = RawNeutralTones.of(
        tint.withChroma(math.min(tint.chroma, _alphaTint)).toColor(),
      );
      colors = colors.copyWith(alpha: _tinted(base.alpha, tones));
    }
    if (modifier != null) {
      final tint = RawHct.fromColor(modifier);
      final tones = RawNeutralTones.of(
        tint.withChroma(math.min(tint.chroma, _modifierTint)).toColor(),
      );
      colors = colors.copyWith(modifier: _tinted(base.modifier, tones));
    }
    if (background != null) colors = _cased(colors, background);
    return accent == null ? colors : _keyed(colors, accent);
  }

  /// Light or dark.
  final Brightness brightness;

  /// The case: the app's background, under everything.
  final Color background;

  /// The case: the app's ground, under everything.
  @Deprecated('Use background. This was deprecated in keycap_ui 4.1.0.')
  Color get ground => background;

  /// A well's background: an opening cut into the case, where a group of rows, a
  /// card or a field's text sits.
  final Color well;

  /// A row's background while it is pressed.
  final Color wellPressed;

  /// The plate's thickness along a well's top inside edge, a hard band.
  final Color wellShade;

  /// The light along a well's bottom inside edge.
  final Color wellLip;

  /// A page's background: a large well that is read or written in (a group of
  /// rows, a card, a table, a note's text). In light mode the lightest surface on
  /// the case, its cut shown by its crisp edge and the plate's band, not by
  /// a darker background; in dark mode a shade under the case. Small wells (a field,
  /// a search, a track) keep [well].
  final Color page;

  /// A row's background on a page while it is pressed.
  final Color pagePressed;

  /// A row's background on a page while it is the chosen one: a plate of
  /// modifier plastic.
  final Color pageSelected;

  /// Keycap plastic laid over the keyboard: a dialog, a sheet, a menu.
  final Color panel;

  /// The light keys: a screen's neutral controls.
  final KeycapCapColors alpha;

  /// The darker keys: secondary controls, and what is latched or current.
  final KeycapCapColors modifier;

  /// The one coloured key: a screen's main action.
  final KeycapCapColors accent;

  /// A key that destroys something.
  final KeycapCapColors danger;

  /// The legend of a latched key: the modifier's in light mode; in dark mode lit by
  /// the backlight, so what is chosen shows in a dark room.
  final Color latchedLegend;

  /// The colour of text on the case, in a well or on a panel.
  final Color text;

  /// Words on the case, in a well or on a panel.
  @Deprecated('Use text. This was deprecated in keycap_ui 4.1.0.')
  Color get ink => text;

  /// The colour of supporting text.
  final Color textMuted;

  /// Supporting words.
  @Deprecated('Use textMuted. This was deprecated in keycap_ui 4.1.0.')
  Color get inkMuted => textMuted;

  /// The colour of a disabled part's text.
  final Color textDisabled;

  /// The words of a part that is off.
  @Deprecated('Use textDisabled. This was deprecated in keycap_ui 4.1.0.')
  Color get inkDisabled => textDisabled;

  /// The accent as a text colour (a link, a text action).
  final Color accentText;

  /// The accent as words (a link, a text action).
  @Deprecated('Use accentText. This was deprecated in keycap_ui 4.1.0.')
  Color get accentInk => accentText;

  /// The colour of text that says what is wrong.
  final Color dangerText;

  /// What is wrong, as words.
  @Deprecated('Use dangerText. This was deprecated in keycap_ui 4.1.0.')
  Color get dangerInk => dangerText;

  /// What went right, as text or a mark.
  final Color success;

  /// A note's colour (`KeycapTone.info`), apart from the accent's text, so a
  /// note never reads as a link or a choice: the classic's cobalt, or the
  /// ocean's teal where the key itself is cobalt or near it (classic's,
  /// lilac's), whichever stands farther from [accentText], [success], [text]
  /// and [dangerText]. Unset, [accentText].
  Color get info => _info ?? accentText;
  final Color? _info;

  /// Danger's text on an alpha key: a destructive action that is not the
  /// danger key. Unset, [dangerText].
  Color get dangerOnKey => _dangerOnKey ?? dangerText;
  final Color? _dangerOnKey;

  /// A neighbouring month's day in a calendar: quieter than the month's own
  /// days, still a day to tap. Unset, [textDisabled].
  Color get textOutsideMonth => _textOutsideMonth ?? textDisabled;
  final Color? _textOutsideMonth;

  /// A neighbouring month's day in a calendar: quieter than the month's own
  /// days, still a day to tap. Unset, [textDisabled].
  @Deprecated('Use textOutsideMonth. This was deprecated in keycap_ui 4.1.0.')
  Color get inkOutside => textOutsideMonth;

  /// A picker key's hint, with nothing chosen (a date, a time). Unset,
  /// [textMuted].
  Color get hintOnKey => _hintOnKey ?? textMuted;
  final Color? _hintOnKey;

  /// A toast's action. Unset, the accent key's top.
  Color get toastAction => _toastAction ?? accent.top;
  final Color? _toastAction;

  /// A rule between rows.
  final Color hairline;

  /// The fine edge round a well or a panel, so it reads on any background.
  final Color edge;

  /// Keyboard focus: the backlight showing round a focused key's foot.
  final Color focus;

  /// The colour shadows are cast in.
  final Color shadow;

  /// The accent key's backlight round its foot (clear in light mode).
  final Color backlight;

  /// The dim over the page behind a dialog or a sheet.
  final Color scrim;

  /// A toast's panel.
  final Color toast;

  /// A toast's text.
  final Color onToast;

  /// A copy with the given roles replaced.
  KeycapColors copyWith({
    Brightness? brightness,
    Color? background,
    @Deprecated('Use background. This was deprecated in keycap_ui 4.1.0.')
    Color? ground,
    Color? well,
    Color? wellPressed,
    Color? wellShade,
    Color? wellLip,
    Color? page,
    Color? pagePressed,
    Color? pageSelected,
    Color? panel,
    KeycapCapColors? alpha,
    KeycapCapColors? modifier,
    KeycapCapColors? accent,
    KeycapCapColors? danger,
    Color? latchedLegend,
    Color? text,
    @Deprecated('Use text. This was deprecated in keycap_ui 4.1.0.') Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in keycap_ui 4.1.0.')
    Color? inkMuted,
    Color? textDisabled,
    @Deprecated('Use textDisabled. This was deprecated in keycap_ui 4.1.0.')
    Color? inkDisabled,
    Color? accentText,
    @Deprecated('Use accentText. This was deprecated in keycap_ui 4.1.0.')
    Color? accentInk,
    Color? dangerText,
    @Deprecated('Use dangerText. This was deprecated in keycap_ui 4.1.0.')
    Color? dangerInk,
    Color? success,
    Color? info,
    Color? dangerOnKey,
    Color? textOutsideMonth,
    @Deprecated('Use textOutsideMonth. This was deprecated in keycap_ui 4.1.0.')
    Color? inkOutside,
    Color? hintOnKey,
    Color? toastAction,
    Color? hairline,
    Color? edge,
    Color? focus,
    Color? shadow,
    Color? backlight,
    Color? scrim,
    Color? toast,
    Color? onToast,
  }) => KeycapColors(
    brightness: brightness ?? this.brightness,
    background: background ?? ground ?? this.background,
    well: well ?? this.well,
    wellPressed: wellPressed ?? this.wellPressed,
    wellShade: wellShade ?? this.wellShade,
    wellLip: wellLip ?? this.wellLip,
    page: page ?? this.page,
    pagePressed: pagePressed ?? this.pagePressed,
    pageSelected: pageSelected ?? this.pageSelected,
    panel: panel ?? this.panel,
    alpha: alpha ?? this.alpha,
    modifier: modifier ?? this.modifier,
    accent: accent ?? this.accent,
    danger: danger ?? this.danger,
    latchedLegend: latchedLegend ?? this.latchedLegend,
    text: text ?? ink ?? this.text,
    textMuted: textMuted ?? inkMuted ?? this.textMuted,
    textDisabled: textDisabled ?? inkDisabled ?? this.textDisabled,
    accentText: accentText ?? accentInk ?? this.accentText,
    dangerText: dangerText ?? dangerInk ?? this.dangerText,
    success: success ?? this.success,
    info: info ?? _info,
    dangerOnKey: dangerOnKey ?? _dangerOnKey,
    textOutsideMonth: textOutsideMonth ?? inkOutside ?? _textOutsideMonth,
    hintOnKey: hintOnKey ?? _hintOnKey,
    toastAction: toastAction ?? _toastAction,
    hairline: hairline ?? this.hairline,
    edge: edge ?? this.edge,
    focus: focus ?? this.focus,
    shadow: shadow ?? this.shadow,
    backlight: backlight ?? this.backlight,
    scrim: scrim ?? this.scrim,
    toast: toast ?? this.toast,
    onToast: onToast ?? this.onToast,
  );

  /// Between [a] and [b] by [t].
  static KeycapColors lerp(KeycapColors a, KeycapColors b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return KeycapColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: c(a.background, b.background),
      well: c(a.well, b.well),
      wellPressed: c(a.wellPressed, b.wellPressed),
      wellShade: c(a.wellShade, b.wellShade),
      wellLip: c(a.wellLip, b.wellLip),
      page: c(a.page, b.page),
      pagePressed: c(a.pagePressed, b.pagePressed),
      pageSelected: c(a.pageSelected, b.pageSelected),
      panel: c(a.panel, b.panel),
      alpha: KeycapCapColors.lerp(a.alpha, b.alpha, t),
      modifier: KeycapCapColors.lerp(a.modifier, b.modifier, t),
      accent: KeycapCapColors.lerp(a.accent, b.accent, t),
      danger: KeycapCapColors.lerp(a.danger, b.danger, t),
      latchedLegend: c(a.latchedLegend, b.latchedLegend),
      text: c(a.text, b.text),
      textMuted: c(a.textMuted, b.textMuted),
      textDisabled: c(a.textDisabled, b.textDisabled),
      accentText: c(a.accentText, b.accentText),
      dangerText: c(a.dangerText, b.dangerText),
      success: c(a.success, b.success),
      info: c(a.info, b.info),
      dangerOnKey: c(a.dangerOnKey, b.dangerOnKey),
      textOutsideMonth: c(a.textOutsideMonth, b.textOutsideMonth),
      hintOnKey: c(a.hintOnKey, b.hintOnKey),
      toastAction: c(a.toastAction, b.toastAction),
      hairline: c(a.hairline, b.hairline),
      edge: c(a.edge, b.edge),
      focus: c(a.focus, b.focus),
      shadow: c(a.shadow, b.shadow),
      backlight: c(a.backlight, b.backlight),
      scrim: c(a.scrim, b.scrim),
      toast: c(a.toast, b.toast),
      onToast: c(a.onToast, b.onToast),
    );
  }

  List<Object> get _values => [
    brightness,
    background,
    well,
    wellPressed,
    wellShade,
    wellLip,
    page,
    pagePressed,
    pageSelected,
    panel,
    alpha,
    modifier,
    accent,
    danger,
    latchedLegend,
    text,
    textMuted,
    textDisabled,
    accentText,
    dangerText,
    success,
    info,
    dangerOnKey,
    textOutsideMonth,
    hintOnKey,
    toastAction,
    hairline,
    edge,
    focus,
    shadow,
    backlight,
    scrim,
    toast,
    onToast,
  ];

  @override
  bool operator ==(Object other) =>
      other is KeycapColors && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('well', well))
      ..add(DiagnosticsProperty<KeycapCapColors>('alpha', alpha))
      ..add(DiagnosticsProperty<KeycapCapColors>('modifier', modifier))
      ..add(DiagnosticsProperty<KeycapCapColors>('accent', accent))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('focus', focus));
  }
}

// The most chroma an alpha tint ([KeycapColors.from]'s `alpha`) gives the
// alphas: a pale tint, so a strong colour tints them and never paints them.
const double _alphaTint = 12;

// The most chroma a modifier tint keeps: a little more than the alphas', so
// grey modifiers can lean warm or cool and still read as modifiers.
const double _modifierTint = 16;

// [caps]' plastics in [tones]' hue at their own tones, so the legend on them
// reads as it does on the classic's.
KeycapCapColors _tinted(KeycapCapColors caps, RawNeutralTones tones) {
  Color at(Color c) =>
      tones.tone(RawHct.fromColor(c).tone).withValues(alpha: c.a);
  return caps.copyWith(
    top: at(caps.top),
    wall: at(caps.wall),
    front: at(caps.front),
  );
}

// [colors] on a case of [ground] as given: its wells, pages and panels in
// the case's hue at the steps they stand from the classic's case, a chosen
// row's plate in its own hue at its step, its words and lines in the case's
// hue at their own tones.
KeycapColors _cased(KeycapColors colors, Color ground) {
  final tones = RawNeutralTones.of(ground);
  final shift =
      RawHct.fromColor(ground).tone - RawHct.fromColor(colors.background).tone;
  // A tone is 0 to 100: a step past white or black stops there.
  Color step(Color c) => tones
      .tone((RawHct.fromColor(c).tone + shift).clamp(0.0, 100.0))
      .withValues(alpha: c.a);
  Color tint(Color c) =>
      tones.tone(RawHct.fromColor(c).tone).withValues(alpha: c.a);
  return colors.copyWith(
    background: ground,
    well: step(colors.well),
    wellPressed: step(colors.wellPressed),
    wellShade: tint(colors.wellShade),
    wellLip: tint(colors.wellLip),
    page: step(colors.page),
    pagePressed: step(colors.pagePressed),
    pageSelected: RawHct.fromColor(colors.pageSelected)
        .withTone(
          (RawHct.fromColor(colors.pageSelected).tone + shift).clamp(
            0.0,
            100.0,
          ),
        )
        .toColor()
        .withValues(alpha: colors.pageSelected.a),
    panel: step(colors.panel),
    text: tint(colors.text),
    textMuted: tint(colors.textMuted),
    textDisabled: tint(colors.textDisabled),
    hairline: tint(colors.hairline),
    edge: tint(colors.edge),
  );
}

// The tone an accent's words and focus take: dark on the light case by day,
// light on the dark case by night.
double _inkTone(Brightness brightness) =>
    brightness == Brightness.dark ? 75 : 35;

// [base] with its accent key moulded in [accent] as given, its legend white
// or the classic ink, whichever stands further from it; its words, its focus
// and, by night, a latched key's legend in its hue at a set tone.
KeycapColors _keyed(KeycapColors base, Color accent) {
  final night = base.brightness == Brightness.dark;
  final hue = RawHct.fromColor(accent);
  const white = Color(0xFFFFFFFF);
  final dark = KeycapColors.light.text;
  final legend =
      RawPalette.contrastRatio(white, accent) >=
          RawPalette.contrastRatio(dark, accent)
      ? white
      : dark;
  final accentInk = hue.withTone(_inkTone(base.brightness)).toColor();
  return base.copyWith(
    accent: KeycapCapColors.moulded(
      accent,
      legend: legend,
      shade: const Color(0xFF000000),
      wallShade: 0.12,
      frontShade: 0.32,
    ),
    accentText: accentInk,
    // A note's ink stays apart from the key's own words and from the other
    // tones (sage's green key, classic's cobalt, lilac's violet).
    info: _noteInk(accentInk, base),
    latchedLegend: night ? hue.withTone(80).toColor() : null,
    focus: accentInk,
    backlight: accent.withValues(alpha: night ? 0.35 : 0),
    toastAction: hue.withTone(night ? 68 : 60).toColor(),
  );
}

// Two inks' distance in HCT: their tones and their chromas along their hues,
// as one straight line (ui_core_test's DesignToneCheck reads the same).
double _apart(Color a, Color b) {
  final x = RawHct.fromColor(a);
  final y = RawHct.fromColor(b);
  double along(RawHct h, double Function(double) f) =>
      h.chroma * f(h.hue * math.pi / 180);
  final dt = x.tone - y.tone;
  final da = along(x, math.cos) - along(y, math.cos);
  final db = along(x, math.sin) - along(y, math.sin);
  return math.sqrt(dt * dt + da * da + db * db);
}

// A note's ink (`KeycapTone.info`): the classic's cobalt or the ocean's teal,
// each at the text's tone, whichever stands farther from [accentText] and from
// [base]'s success, warning (the words' ink) and danger.
Color _noteInk(Color accentInk, KeycapColors base) {
  final night = base.brightness == Brightness.dark;
  Color? best;
  var room = -1.0;
  for (final key in [
    (night ? KeycapColors.dark : KeycapColors.light).accentText,
    const Color(0xFF0E7C86),
  ]) {
    final ink = RawHct.fromColor(key)
        .withTone(_inkTone(base.brightness))
        .toColor();
    final least = [
      accentInk,
      base.success,
      base.text,
      base.dangerText,
    ].map((other) => _apart(ink, other)).reduce(math.min);
    if (least > room) {
      room = least;
      best = ink;
    }
  }
  return best!;
}

/// Keycap's text styles: four a screen reads in (a [title], the [body], a
/// [secondary] line and a key's [label]), the [legend] printed in capitals
/// over a group, a [display] for the one name or figure a screen leads with,
/// a [heading] for a top bar or a panel, and [figure] for counts that line
/// up.
@immutable
class KeycapTextTheme with Diagnosticable {
  /// Every style given.
  const KeycapTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.secondary,
    required this.label,
    required this.legend,
    required this.figure,
    this.typeface = rubik,
  });

  /// Keycap's typeface: Rubik, bundled, its capitals 0.7 of its size (its OS/2
  /// cap height, 700, over its 1000 units per em).
  static const RawTypeface rubik = RawTypeface(
    family: keycapFontFamily,
    package: keycapFontPackage,
    capHeight: keycapCapHeightFactor,
  );

  /// Keycap's styles in [colors], set in [typeface] (Rubik when null).
  ///
  /// An app's typeface goes by its `fontFamily` (its family from its package),
  /// with its `fallback` for the scripts it lacks (an app's Arabic or CJK
  /// surface); its `capHeight` (its OS/2 cap height over its units per em)
  /// centres legends on their capitals, and [KeycapTheme] puts it in a
  /// `RawTypefaceScope`.
  ///
  /// ```dart
  /// KeycapTextTheme.from(KeycapColors.light, typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  factory KeycapTextTheme.from(KeycapColors colors, {RawTypeface? typeface}) {
    final type = typeface ?? rubik;
    final family = type.family ?? keycapFontFamily;
    final package = type.family == null ? keycapFontPackage : type.package;
    final fallback = type.fallback;
    TextStyle style(
      double size,
      double height,
      FontWeight weight,
      Color color, {
      double tracking = 0,
    }) => TextStyle(
      inherit: false,
      fontFamily: family,
      package: package,
      fontFamilyFallback: fallback.isEmpty ? null : fallback,
      fontSize: size,
      height: height / size,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color,
      textBaseline: TextBaseline.alphabetic,
      decoration: TextDecoration.none,
    );
    return KeycapTextTheme(
      display: style(28, 34, FontWeight.w600, colors.text, tracking: -0.3),
      title: style(22, 28, FontWeight.w600, colors.text, tracking: -0.1),
      heading: style(17, 22, FontWeight.w500, colors.text),
      body: style(16, 24, FontWeight.w400, colors.text),
      secondary: style(14, 20, FontWeight.w400, colors.textMuted),
      label: style(15, 20, FontWeight.w500, colors.text),
      legend: style(12, 16, FontWeight.w500, colors.textMuted, tracking: 1),
      figure: style(
        14,
        20,
        FontWeight.w400,
        colors.textMuted,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      typeface: type,
    );
  }

  /// The typeface every style is set in, and its capitals' height, which
  /// [KeycapTheme] gives the parts through a `RawTypefaceScope`.
  final RawTypeface typeface;

  /// The one name or figure a screen leads with: 28 px.
  final TextStyle display;

  /// A page's title: 22 px.
  final TextStyle title;

  /// A top bar's title, a panel's heading, a row's strongest text: 17 px.
  final TextStyle heading;

  /// What people read: 16 px on 24.
  final TextStyle body;

  /// A supporting line: 14 px, muted.
  final TextStyle secondary;

  /// A key's legend: 15 px medium.
  final TextStyle label;

  /// The capitals printed over a group, tracked: 12 px.
  final TextStyle legend;

  /// Counts, times and dates that line up: 14 px tabular figures.
  final TextStyle figure;

  /// A copy with the given styles replaced.
  KeycapTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? legend,
    TextStyle? figure,
    RawTypeface? typeface,
  }) => KeycapTextTheme(
    display: display ?? this.display,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    legend: legend ?? this.legend,
    figure: figure ?? this.figure,
    typeface: typeface ?? this.typeface,
  );

  /// Between [a] and [b] by [t].
  static KeycapTextTheme lerp(KeycapTextTheme a, KeycapTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return KeycapTextTheme(
      display: s(a.display, b.display),
      title: s(a.title, b.title),
      heading: s(a.heading, b.heading),
      body: s(a.body, b.body),
      secondary: s(a.secondary, b.secondary),
      label: s(a.label, b.label),
      legend: s(a.legend, b.legend),
      figure: s(a.figure, b.figure),
      typeface: t < 0.5 ? a.typeface : b.typeface,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapTextTheme &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.secondary == secondary &&
      other.label == label &&
      other.legend == legend &&
      other.figure == figure &&
      other.typeface == typeface;

  @override
  int get hashCode => Object.hash(
    display,
    title,
    heading,
    body,
    secondary,
    label,
    legend,
    figure,
    typeface,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label))
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: rubik,
        ),
      );
  }
}

/// The look's measures. A cap's walls, its corners and the keyboard's
/// gaps are not settings: they are what Keycap is.
abstract final class KeycapMetrics {
  /// A key's corner.
  static const double keyRadius = 8;

  /// A small key's corner (a checkbox).
  static const double smallKeyRadius = 6;

  /// A field's well: a key's corner, so a field and a key beside it match.
  static const double fieldRadius = 8;

  /// A group's well: an opening cut into the case.
  static const double wellRadius = 12;

  /// A panel of keycap plastic over the keyboard (a dialog, a sheet, a menu).
  static const double panelRadius = 16;

  /// A key's height at [RawDensity.standard], before density.
  static const double controlHeight = 48;

  /// The gap between keys in a row: a keyboard's pitch.
  static const double keyGap = 4;

  /// How thick the plate shows along the top inside edge of a well cut
  /// into it.
  static const double plateDepth = 2;

  /// The width of the backlight round a focused key's foot.
  static const double focusWidth = 2;

  /// The space between a key's foot and its focus backlight.
  static const double focusGap = 1;

  /// The widest a form, a dialog or a reading column stands.
  static const double readingWidth = 640;

  /// A cap [height] tall in Keycap's own profile ([KeycapProfile.classic]):
  /// how much of each wall shows round its top face at rest. The sides show
  /// a sliver, the back a little less (it leans away), the front most (the
  /// eye looks down at it). A part reads its theme's profile
  /// ([KeycapThemeData.profile]).
  ///
  /// ```dart
  /// final walls = KeycapMetrics.walls(48); // (side: 5, back: 3, front: 9)
  /// ```
  static KeycapWalls walls(double height) =>
      KeycapProfile.classic.walls(height);

  /// A part [height] tall at 1x holding a line of text in [style]: taller
  /// by as much as that line grows once text grows, never shorter than
  /// [height], in whole pixels. A part keeps the space round its text it has at 1x, so large
  /// text never clips.
  ///
  /// ```dart
  /// SizedBox(height: KeycapMetrics.grown(context, 32, theme.textTheme.secondary))
  /// ```
  ///
  /// [scaler], when given, is the one the text is printed with (text
  /// capped at a size of their own), in place of the window's.
  static double grown(
    BuildContext context,
    double height,
    TextStyle style, {
    TextScaler? scaler,
  }) {
    final size = style.fontSize ?? 14;
    final line = style.height ?? 1.2;
    final scaled = (scaler ?? MediaQuery.textScalerOf(context)).scale(size);
    return math.max(height, (height + (scaled - size) * line).ceilToDouble());
  }
}

/// Keycap's spacing, on a 4 px grid ([RawSpacingScope] declares it).
abstract final class KeycapSpacing {
  /// The grid every gap, inset and offset stands on.
  static const double grid = 4;

  /// Half a step: a track's inset round its fill, a ring's off its part.
  static const double hairline = 2;

  /// Inside a control: a glyph and its text; keys in a row.
  static const double tight = 4;

  /// Between a label and its field, between lines of one item.
  static const double small = 8;

  /// Between keys in an action row.
  static const double medium = 12;

  /// A well's inset, and the page margin on a phone.
  static const double regular = 16;

  /// Between groups, and the page margin on a tablet.
  static const double large = 24;

  /// Between sections, and the page margin on a desktop.
  static const double extraLarge = 32;

  /// Above a page's first heading on a wide screen.
  static const double huge = 48;

  /// The page margin for a window [width] wide: 16 on a phone, 24 on a
  /// tablet, 32 on a desktop.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// Keycap's motion, as ui_core's motion tokens ([KeycapThemeData.motion]):
/// springs, short and calm. A key goes down onto its switch crisply and
/// comes back up without a bounce; a latch settles a little lower and stays;
/// a panel is laid over the keyboard and lifted off. Each runs under the
/// motion mode in force (`RawMotionScope`, the reader's Reduce Motion, which
/// critically damps every spring), and a part's own style `motion` wins over
/// its token here.
///
/// A token may be any [RawMotion]. ui_core's overlays (a menu, a dialog, a
/// sheet) run on springs: a timed token runs there as a critically damped
/// spring that settles in its time, and [RawMotion.none] lands at once
/// ([springOf]).
///
/// ```dart
/// KeycapThemeData.dark().copyWith(motion: KeycapMotion.off)
/// ```
@immutable
class KeycapMotion with Diagnosticable {
  /// Keycap's tokens, each replaceable.
  const KeycapMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 3000),
    this.release = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.latch = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.colour = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 800),
    this.sheet = const RawMotion.spring(dampingRatio: 1, stiffness: 560),
    this.theme = const RawMotion.spring(dampingRatio: 1, stiffness: 550),
  });

  /// Keycap's own motion.
  static const KeycapMotion standard = KeycapMotion();

  /// No motion: every part lands where it goes at once.
  static const KeycapMotion off = KeycapMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    latch: RawMotion.none,
    colour: RawMotion.none,
    panel: RawMotion.none,
    sheet: RawMotion.none,
    theme: RawMotion.none,
  );

  /// A key going down onto its switch: by default within 1% of where it goes
  /// by 121 ms.
  final RawMotion press;

  /// A key coming back up: by default within 1% of where it goes by 142 ms.
  final RawMotion release;

  /// A key latching down, or letting go of a latch; a switch's cap sliding:
  /// by default within 1% of where it goes by 142 ms.
  final RawMotion latch;

  /// A colour changing: a legend, a well's background, the backlight: by default
  /// within 1% of where it goes by 142 ms.
  final RawMotion colour;

  /// A panel laid over the keyboard (a dialog, a menu, a select's list).
  final RawMotion panel;

  /// A sheet sliding up from the keyboard's front edge.
  final RawMotion sheet;

  /// The theme changing (a colourway, light to dark).
  final RawMotion theme;

  /// [motion] as a spring, for ui_core's parts that run on one (a popover, a
  /// dialog, a sheet): a spring as it is, a timed token as a critically
  /// damped spring that settles (to 1%) in its time, [RawMotion.none] as one
  /// stiff enough to land within a frame.
  ///
  /// ```dart
  /// final s = KeycapMotion.springOf(KeycapTheme.of(context).motion.panel);
  /// ```
  static ({double dampingRatio, double stiffness}) springOf(RawMotion motion) =>
      switch (motion) {
        RawSpringMotion(:final dampingRatio, :final stiffness) => (
          dampingRatio: dampingRatio,
          stiffness: stiffness,
        ),
        RawTimedMotion(:final duration) => (
          dampingRatio: 1,
          stiffness: duration <= Duration.zero
              ? 1e6
              : math.pow(6.64 / (duration.inMicroseconds / 1e6), 2).toDouble(),
        ),
        _ => (dampingRatio: 1, stiffness: 1e6),
      };

  /// [panel] as a spring ([springOf]), for ui_core's overlays.
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [sheet] as a spring ([springOf]), for ui_core's sheets.
  ({double dampingRatio, double stiffness}) get sheetSpring => springOf(sheet);

  /// [latch] as a spring ([springOf]), for ui_core's parts that slide on one.
  ({double dampingRatio, double stiffness}) get latchSpring => springOf(latch);

  /// A copy with the given tokens replaced.
  KeycapMotion copyWith({
    RawMotion? press,
    RawMotion? release,
    RawMotion? latch,
    RawMotion? colour,
    RawMotion? panel,
    RawMotion? sheet,
    RawMotion? theme,
  }) => KeycapMotion(
    press: press ?? this.press,
    release: release ?? this.release,
    latch: latch ?? this.latch,
    colour: colour ?? this.colour,
    panel: panel ?? this.panel,
    sheet: sheet ?? this.sheet,
    theme: theme ?? this.theme,
  );

  /// Between [a] and [b] at [t]: like tokens blend, unlike ones step at half
  /// way.
  static KeycapMotion lerp(KeycapMotion a, KeycapMotion b, double t) {
    if (identical(a, b)) return a;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return KeycapMotion(
      press: l(a.press, b.press),
      release: l(a.release, b.release),
      latch: l(a.latch, b.latch),
      colour: l(a.colour, b.colour),
      panel: l(a.panel, b.panel),
      sheet: l(a.sheet, b.sheet),
      theme: l(a.theme, b.theme),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapMotion &&
      other.press == press &&
      other.release == release &&
      other.latch == latch &&
      other.colour == colour &&
      other.panel == panel &&
      other.sheet == sheet &&
      other.theme == theme;

  @override
  int get hashCode =>
      Object.hash(press, release, latch, colour, panel, sheet, theme);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('release', release))
      ..add(DiagnosticsProperty<RawMotion>('latch', latch))
      ..add(DiagnosticsProperty<RawMotion>('colour', colour))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel))
      ..add(DiagnosticsProperty<RawMotion>('sheet', sheet))
      ..add(DiagnosticsProperty<RawMotion>('theme', theme));
  }
}

/// Keycap's own glyph roles, beside ui_core's shared ones ([RawGlyph]):
/// each drawn by [KeycapThemeData.glyphs] like the rest.
///
/// ```dart
/// KeycapThemeData.light().copyWith(glyphs: KeycapThemeData.lucide.merge(RawGlyphs({KeycapGlyph.empty: (context) => const Text('∅')})))
/// ```
abstract final class KeycapGlyph {
  /// An empty state's mark: Lucide's inbox.
  static const RawGlyph empty = RawGlyph('keycap.empty');

  /// A status view's mark when a load failed: Lucide's cloud, struck out.
  static const RawGlyph offline = RawGlyph('keycap.offline');

  /// A date range field's mark: Lucide's calendar range.
  static const RawGlyph dateRange = RawGlyph('keycap.dateRange');

  /// A rating's mark, empty and filled: Lucide's star.
  static const RawGlyph rating = RawGlyph('keycap.rating');

  /// A pull to refresh's and a picker's reset: Lucide's turning arrow.
  static const RawGlyph retry = RawGlyph('keycap.retry');
}

/// [glyph] as the theme's [KeycapThemeData.glyphs] draw it, at [size] in
/// [color] when given, else in the `IconTheme` around it.
///
/// ```dart
/// keycapGlyph(context, RawGlyph.close, size: 18)
/// ```
Widget keycapGlyph(
  BuildContext context,
  RawGlyph glyph, {
  double? size,
  Color? color,
}) {
  final drawn = Builder(
    builder: (context) => KeycapTheme.of(context).glyphs.build(context, glyph),
  );
  return size == null && color == null
      ? drawn
      : IconTheme.merge(
          data: IconThemeData(size: size, color: color),
          child: drawn,
        );
}

/// How much of a cap's walls shows round its top face: the sides, the back
/// (a sliver, it leans away) and the front (the most: the eye looks down at
/// it). [KeycapMetrics.walls] gives them for a key's height.
typedef KeycapWalls = ({double side, double back, double front});

/// Keycap's corners: 6 for a small key (a checkbox, a chip), 8 for a key or
/// a field, 12 for a well, 16 for a panel, all round, as 1.0 draws them.
/// Give [KeycapThemeData.shapeScheme] another scale (any [RawCornerStyle],
/// any radii) and every key, well and panel follows.
const RawShapeScheme keycapShapeScheme = RawShapeScheme(
  corners: RawCornerScale(
    style: RawCornerStyle.round,
    extraSmall: KeycapMetrics.smallKeyRadius,
    small: KeycapMetrics.keyRadius,
    medium: KeycapMetrics.wellRadius,
    large: KeycapMetrics.panelRadius,
    extraLarge: KeycapMetrics.panelRadius,
  ),
);

/// How a cap's top face is dished ([KeycapProfile.dish]).
enum KeycapDish {
  /// Scooped across, as a row of a sculpted keyboard: shaded under the back
  /// border, lighter toward the front. Keycap's own.
  cylindrical,

  /// Scooped like a bowl: deepest at its middle, lit round its edge.
  spherical,

  /// Level: no scoop, no shading, as a laptop's keys.
  flat,
}

/// A keycap's profile: how much of its walls shows round its top face, as
/// shares of the cap's height, and how its top is dished. [classic] is
/// Keycap's own; the others are the common keyboard profiles, from tall
/// sculpted caps ([sa]) to the flat keys of a laptop ([chiclet]).
///
/// ```dart
/// KeycapThemeData(colors: KeycapColors.light, profile: KeycapProfile.sa)
/// ```
@immutable
class KeycapProfile with Diagnosticable {
  /// A profile whose walls show [side], [back] and [front] of a cap's
  /// height, its top dished as [dish]. [least] and [most], when given, hold
  /// each wall between them.
  const KeycapProfile({
    required this.side,
    required this.back,
    required this.front,
    this.least,
    this.most,
    this.dish = KeycapDish.cylindrical,
  });

  /// Keycap's own: a sliver of side wall, less of the back, the most of the
  /// front, held between 2.5 and 5, 1.5 and 3, and 4 and 9 px, the top
  /// scooped across.
  static const KeycapProfile classic = KeycapProfile(
    side: 0.1,
    back: 0.06,
    front: 0.19,
    least: (side: 2.5, back: 1.5, front: 4),
    most: (side: 5, back: 3, front: 9),
  );

  /// Low caps scooped across: less front wall than [classic], at most 4,
  /// 2.5 and 6 px.
  static const KeycapProfile lowSculpted = KeycapProfile(
    side: 0.08,
    back: 0.05,
    front: 0.13,
    most: (side: 4, back: 2.5, front: 6),
  );

  /// Taller caps scooped across: more front wall than [classic], at most
  /// 5, 3.5 and 11 px.
  static const KeycapProfile oem = KeycapProfile(
    side: 0.1,
    back: 0.07,
    front: 0.23,
    most: (side: 5, back: 3.5, front: 11),
  );

  /// Tall, round-topped caps: the deepest walls, at most 6.5, 4.5 and 13 px,
  /// the top a bowl.
  static const KeycapProfile sa = KeycapProfile(
    side: 0.13,
    back: 0.09,
    front: 0.28,
    most: (side: 6.5, back: 4.5, front: 13),
    dish: KeycapDish.spherical,
  );

  /// Low caps alike on every side, at most 4, 4 and 4.5 px, the top a bowl.
  static const KeycapProfile dsa = KeycapProfile(
    side: 0.08,
    back: 0.08,
    front: 0.09,
    most: (side: 4, back: 4, front: 4.5),
    dish: KeycapDish.spherical,
  );

  /// Wide, low caps with a shallow bowl: the most top face, its walls at
  /// most 2.5, 2.5 and 3 px.
  static const KeycapProfile xda = KeycapProfile(
    side: 0.05,
    back: 0.05,
    front: 0.06,
    most: (side: 2.5, back: 2.5, front: 3),
    dish: KeycapDish.spherical,
  );

  /// A laptop's keys: hardly any wall (at most 1, 1 and 2 px), a level top.
  static const KeycapProfile chiclet = KeycapProfile(
    side: 0.02,
    back: 0.02,
    front: 0.04,
    most: (side: 1, back: 1, front: 2),
    dish: KeycapDish.flat,
  );

  /// The side walls' share of a cap's height.
  final double side;

  /// The back wall's share.
  final double back;

  /// The front wall's share.
  final double front;

  /// The least each wall shows, or null.
  final KeycapWalls? least;

  /// The most each wall shows, or null.
  final KeycapWalls? most;

  /// How the top face is dished.
  final KeycapDish dish;

  /// A cap [height] tall: how much of each wall shows round its top face at
  /// rest, each on a half pixel so the walls' edges stay crisp.
  ///
  /// ```dart
  /// final walls = KeycapProfile.classic.walls(48); // (side: 5, back: 3, front: 9)
  /// ```
  KeycapWalls walls(double height) {
    double half(double v) => (v * 2).roundToDouble() / 2;
    double held(double v, double? lo, double? hi) {
      var out = v;
      if (hi != null && out > hi) out = hi;
      if (lo != null && out < lo) out = lo;
      return out;
    }

    return (
      side: half(held(height * side, least?.side, most?.side)),
      back: half(held(height * back, least?.back, most?.back)),
      front: half(held(height * front, least?.front, most?.front)),
    );
  }

  /// A copy with the given qualities replaced.
  KeycapProfile copyWith({
    double? side,
    double? back,
    double? front,
    KeycapWalls? least,
    KeycapWalls? most,
    KeycapDish? dish,
  }) => KeycapProfile(
    side: side ?? this.side,
    back: back ?? this.back,
    front: front ?? this.front,
    least: least ?? this.least,
    most: most ?? this.most,
    dish: dish ?? this.dish,
  );

  /// Between [a] and [b] by [t]; the dish and the bounds switch at the
  /// middle.
  static KeycapProfile lerp(KeycapProfile a, KeycapProfile b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    return KeycapProfile(
      side: lerpDouble(a.side, b.side, t)!,
      back: lerpDouble(a.back, b.back, t)!,
      front: lerpDouble(a.front, b.front, t)!,
      least: near.least,
      most: near.most,
      dish: near.dish,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapProfile &&
      other.side == side &&
      other.back == back &&
      other.front == front &&
      other.least == least &&
      other.most == most &&
      other.dish == dish;

  @override
  int get hashCode => Object.hash(side, back, front, least, most, dish);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('side', side))
      ..add(DoubleProperty('back', back))
      ..add(DoubleProperty('front', front))
      ..add(EnumProperty<KeycapDish>('dish', dish));
  }
}

/// Where a key button's text is printed on its cap
/// ([KeycapThemeData.legend]).
enum KeycapLegendPlacement {
  /// In the middle of the top face. Keycap's own.
  centred,

  /// In the top face's corner at the reading start, as a keyboard's letters
  /// are.
  topStart,

  /// In the top face's lower corner at the reading start, as a keyboard's
  /// modifiers (shift, return) are.
  bottomStart,
}

/// The plastic's finish on every cap's top face ([KeycapThemeData.finish]):
/// a gloss [sheen] and a matte [grain], each 0 to 1.
///
/// ```dart
/// KeycapThemeData(colors: KeycapColors.dark, finish: KeycapFinish.abs)
/// ```
@immutable
class KeycapFinish with Diagnosticable {
  /// A finish of [sheen] and [grain].
  const KeycapFinish({this.sheen = 0, this.grain = 0});

  /// Keycap's own: smooth, neither glossy nor grained.
  static const KeycapFinish smooth = KeycapFinish();

  /// Textured PBT: a fine matte grain.
  static const KeycapFinish pbt = KeycapFinish(grain: 0.6);

  /// Glossy ABS: a shine across the top of each cap.
  static const KeycapFinish abs = KeycapFinish(sheen: 0.7);

  /// How much light the top face throws back, 0 (none) to 1.
  final double sheen;

  /// How much grain the top face shows, 0 (none) to 1.
  final double grain;

  /// Between [a] and [b] by [t].
  static KeycapFinish lerp(KeycapFinish a, KeycapFinish b, double t) =>
      identical(a, b)
      ? a
      : KeycapFinish(
          sheen: lerpDouble(a.sheen, b.sheen, t)!,
          grain: lerpDouble(a.grain, b.grain, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is KeycapFinish && other.sheen == sheen && other.grain == grain;

  @override
  int get hashCode => Object.hash(sheen, grain);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('sheen', sheen, defaultValue: 0))
      ..add(DoubleProperty('grain', grain, defaultValue: 0));
  }
}

/// Which keys a backlight shines from ([KeycapBacklight.mode]).
enum KeycapBacklightMode {
  /// None.
  off,

  /// Round the accent key's foot alone. Keycap's own.
  accent,

  /// Round every key's foot.
  under,

  /// Through every key's legend: wherever the light shows, the text glows
  /// in its hue near white.
  legends,

  /// Under every key and through every legend, as a gaming board's: the
  /// accent key at the light's full strength, the rest at
  /// [KeycapBacklight.strength].
  full,
}

/// How a backlight shows round a key's foot ([KeycapBacklight.glow]).
enum KeycapGlow {
  /// A soft spill on the case round the foot, under the cap's shadow.
  /// Keycap's own.
  halo,

  /// A thin line of light in the seam round the foot, brightest along the
  /// front, over the cap's shadow: the light that leaks from under a cap on
  /// a lit board.
  seam,
}

/// The keyboard's backlight ([KeycapThemeData.backlight]): which keys it
/// shines from, its [color] (the colourway's [KeycapColors.backlight],
/// which shows in dark mode only, when null) and its [strength].
///
/// ```dart
/// KeycapThemeData(colors: KeycapColors.dark, backlight: const KeycapBacklight(mode: KeycapBacklightMode.under, color: Color(0xFFFF4FD8)))
/// ```
@immutable
class KeycapBacklight with Diagnosticable {
  /// A backlight of [mode].
  const KeycapBacklight({
    this.mode = KeycapBacklightMode.accent,
    this.color,
    this.strength = 1,
    this.glow = KeycapGlow.halo,
  });

  /// No backlight.
  static const KeycapBacklight off = KeycapBacklight(
    mode: KeycapBacklightMode.off,
  );

  /// Keycap's own: the accent key's backlight round its foot in dark mode.
  static const KeycapBacklight accent = KeycapBacklight();

  /// Every key lit from under its foot.
  static const KeycapBacklight under = KeycapBacklight(
    mode: KeycapBacklightMode.under,
  );

  /// Every legend lit through.
  static const KeycapBacklight legends = KeycapBacklight(
    mode: KeycapBacklightMode.legends,
  );

  /// Which keys it shines from.
  final KeycapBacklightMode mode;

  /// Its colour; the colourway's backlight when null.
  final Color? color;

  /// How bright it is: its colour's opacity times this.
  final double strength;

  /// How it shows round a key's foot: a soft halo, Keycap's own, or a thin
  /// line in the seam.
  final KeycapGlow glow;

  /// The light it sheds in [colors].
  Color lightIn(KeycapColors colors) {
    final c = color ?? colors.backlight;
    return c.withValues(alpha: (c.a * strength).clamp(0.0, 1.0));
  }

  /// A copy with the given qualities replaced.
  KeycapBacklight copyWith({
    KeycapBacklightMode? mode,
    Color? color,
    double? strength,
    KeycapGlow? glow,
  }) => KeycapBacklight(
    mode: mode ?? this.mode,
    color: color ?? this.color,
    strength: strength ?? this.strength,
    glow: glow ?? this.glow,
  );

  /// Between [a] and [b] by [t]; the mode switches at the middle.
  static KeycapBacklight lerp(KeycapBacklight a, KeycapBacklight b, double t) {
    if (identical(a, b)) return a;
    return KeycapBacklight(
      mode: t < 0.5 ? a.mode : b.mode,
      color: Color.lerp(a.color, b.color, t),
      strength: lerpDouble(a.strength, b.strength, t)!,
      glow: t < 0.5 ? a.glow : b.glow,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapBacklight &&
      other.mode == mode &&
      other.color == color &&
      other.strength == strength &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(mode, color, strength, glow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KeycapBacklightMode>('mode', mode))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('strength', strength, defaultValue: 1))
      ..add(
        EnumProperty<KeycapGlow>('glow', glow, defaultValue: KeycapGlow.halo),
      );
  }
}

/// Keycap's whole theme: the colourway, the type, the density, the accent's
/// backlight in dark mode, and a style for each part.
///
/// [KeycapThemeData.light] and [KeycapThemeData.dark] are the look's one
/// preset, classic; [KeycapThemeData.from] recolours its accent (and its
/// alphas) for a brand.
///
/// ```dart
/// KeycapTheme(data: KeycapThemeData.light(), child: child)
/// ```
@immutable
class KeycapThemeData with Diagnosticable {
  /// Every setting given.
  KeycapThemeData({
    required this.colors,
    KeycapTextTheme? textTheme,
    RawDensity? density,
    this.shapeScheme = keycapShapeScheme,
    this.profile = KeycapProfile.classic,
    this.legend = KeycapLegendPlacement.centred,
    this.finish = KeycapFinish.smooth,
    this.backlight = KeycapBacklight.accent,
    this.tapTargets = RawTapTargets.fallback,
    this.glyphs = lucide,
    this.motion = KeycapMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.buttonStyle,
    this.modifierButtonStyle,
    this.accentButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.menuStyle,
    this.toggleStyle,
    this.keyRowStyle,
    this.wellStyle,
    this.listTileStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.linkStyle,
    this.tagStyle,
    this.sliderStyle,
    this.progressStyle,
    this.tooltipStyle,
    this.bannerStyle,
    this.tableStyle,
    this.calendarStyle,
    this.chartStyle,
    this.avatarStyle,
    this.spinnerStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.emptyStateStyle,
    this.dividerStyle,
    this.contextMenuStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.toolbarStyle,
    this.kbdStyle,
    this.disclosureStyle,
    this.timelineStyle,
    this.treeStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.carouselStyle,
    this.refreshStyle,
    this.navigationRailStyle,
    this.sideNavigationStyle,
    this.screenStyle,
    this.pageTitleStyle,
    this.switchListTileStyle,
    this.mediaStyle,
    this.paletteSwatchStyle,
    this.dropZoneStyle,
    this.colorPickerStyle,
    this.wheelPickerStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
  }) : textTheme = textTheme ?? KeycapTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity;

  /// The classic colourway in daylight.
  factory KeycapThemeData.light({RawDensity? density}) =>
      KeycapThemeData(colors: KeycapColors.light, density: density);

  /// The classic colourway in dark mode.
  factory KeycapThemeData.dark({RawDensity? density}) =>
      KeycapThemeData(colors: KeycapColors.dark, density: density);

  /// [brightness]'s theme: [KeycapThemeData.light] or [KeycapThemeData.dark].
  factory KeycapThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.light
      ? KeycapThemeData.light(density: density)
      : KeycapThemeData.dark(density: density);

  /// A brand's Keycap: its accent key in [accent], its alphas tinted toward
  /// [alpha] and its modifiers toward [modifier], on a case of [background]
  /// ([KeycapColors.from]), set
  /// in [typeface] when given (`RawTypeface(family: ..., fallback: [...])`
  /// for the scripts it lacks, an app's Arabic or CJK surface). The caps'
  /// shapes, profile, finish and backlight are Keycap's own; [copyWith] sets
  /// them.
  ///
  /// ```dart
  /// KeycapThemeData.from(brightness: Brightness.light, accent: const Color(0xFF16807A))
  /// ```
  factory KeycapThemeData.from({
    required Brightness brightness,
    Color? accent,
    Color? alpha,
    Color? modifier,
    Color? background,
    @Deprecated('Use background. This was deprecated in keycap_ui 4.1.0.')
    Color? ground,
    RawTypeface? typeface,
    RawDensity? density,
  }) {
    background ??= ground;
    final colors = KeycapColors.from(
      brightness: brightness,
      accent: accent,
      alpha: alpha,
      modifier: modifier,
      background: background,
    );
    return KeycapThemeData(
      colors: colors,
      textTheme: typeface == null
          ? null
          : KeycapTextTheme.from(colors, typeface: typeface),
      density: density,
    );
  }

  /// The colourway.
  final KeycapColors colors;

  /// The text styles.
  final KeycapTextTheme textTheme;

  /// How tight the controls stand.
  final RawDensity density;

  /// Every part's corners: a [RawCornerScale] of steps (a small key's, a
  /// key's or a field's, a well's, a panel's) and their style.
  /// [keycapShapeScheme] by default. A part's `style.shape` wins over it.
  final RawShapeScheme shapeScheme;

  /// Every cap's profile: how much of its walls shows and how its top is
  /// dished. [KeycapProfile.classic] by default.
  final KeycapProfile profile;

  /// Where a [KeycapButton]'s text is printed on its cap. Centred by
  /// default.
  final KeycapLegendPlacement legend;

  /// The plastic's finish on every cap's top. Smooth by default.
  final KeycapFinish finish;

  /// The keyboard's backlight: the accent key's, in dark mode, by default. Off
  /// under the platform's high contrast whatever this says.
  final KeycapBacklight backlight;

  /// The least a finger's and a pointer's target is: 40 by 40 and 24 by 24
  /// by default, ui_core's.
  final RawTapTargets tapTargets;

  /// The glyphs the parts draw by role (a close, the chevrons, a check, a
  /// search, a calendar, a field's reveal, the tones' marks): Lucide's by
  /// default ([lucide]). `glyphs.merge` swaps a few; any widget can draw a
  /// role.
  final RawGlyphs glyphs;

  /// The motion tokens: a press, a release, a latch, a colour, a panel, a
  /// sheet and the theme's change ([KeycapMotion.standard];
  /// [KeycapMotion.off] for none).
  final KeycapMotion motion;

  /// An app's own tokens on Keycap's theme, found by type ([extension]),
  /// lerped with the theme.
  final RawThemeExtensions extensions;

  /// The app's extension of type [T] on this theme, or null: for an app's
  /// `class Brand extends RawThemeExtension<Brand>` given in [extensions],
  /// `KeycapTheme.of(context).extension<Brand>()` finds it.
  T? extension<T>() => extensions.get<T>();

  /// Keycap's glyphs: Lucide's, by role.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.arrowLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.chevronUp,
    RawGlyph.sortDescending: LucideIcons.chevronDown,
    RawGlyph.sortable: LucideIcons.chevronsUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    KeycapGlyph.empty: LucideIcons.inbox,
    KeycapGlyph.offline: LucideIcons.cloudOff,
    KeycapGlyph.dateRange: LucideIcons.calendarRange,
    KeycapGlyph.rating: LucideIcons.star,
    KeycapGlyph.retry: LucideIcons.rotateCw,
  });

  /// A corner step's radius in [shapeScheme].
  double radius(RawCorner step) => shapeScheme.corners.radius(step);

  /// [radius] cut in [shapeScheme]'s corner style when its corners are not
  /// round (a part with corners of its own: a field's, a ring's), or null
  /// for a round one.
  OutlinedBorder? shapeFor(BorderRadiusGeometry radius) =>
      shapeScheme.corners.style == RawCornerStyle.round
      ? null
      : RawCornerBorder(style: shapeScheme.corners.style, borderRadius: radius);

  /// A corner step's shape in [shapeScheme] when its corners are not round
  /// (a bevel, a notch), or null for a round one, which parts draw as a
  /// rounded rectangle of [radius].
  OutlinedBorder? shapeOf(RawCorner step) =>
      shapeScheme.corners.style == RawCornerStyle.round
      ? null
      : shapeScheme.corners.border(step);

  /// [KeycapButton]: an alpha key.
  final KeycapStyle? buttonStyle;

  /// [KeycapButton.modifier]: a modifier key.
  final KeycapStyle? modifierButtonStyle;

  /// [KeycapButton.accent]: the accent key.
  final KeycapStyle? accentButtonStyle;

  /// [KeycapButton.text]: a legend printed on the case, with no cap.
  final KeycapStyle? textButtonStyle;

  /// [KeycapIconButton].
  final KeycapStyle? iconButtonStyle;

  /// [KeycapTextField]'s well.
  final KeycapStyle? textFieldStyle;

  /// [KeycapSelect]'s key.
  final KeycapStyle? selectStyle;

  /// Every open list: a select's, a menu's.
  final KeycapStyle? menuStyle;

  /// [KeycapCheckbox], [KeycapRadio] and [KeycapSwitch], under each one's
  /// own ([checkboxStyle], [radioStyle], [switchStyle]).
  final KeycapStyle? toggleStyle;

  /// [KeycapSegmentedButton] and [KeycapTabBar]: a row of keys.
  final KeycapStyle? keyRowStyle;

  /// [KeycapWell], [KeycapListGroup] and [KeycapCard].
  final KeycapStyle? wellStyle;

  /// [KeycapListTile].
  final KeycapStyle? listTileStyle;

  /// [KeycapAppBar].
  final KeycapStyle? appBarStyle;

  /// The navigation: [KeycapNavigationBar], [KeycapNavigationRail],
  /// [KeycapSideNavigation].
  final KeycapStyle? navigationStyle;

  /// [KeycapDialog] and [KeycapSheet]: a panel over the keyboard.
  final KeycapStyle? dialogStyle;

  /// A toast's panel.
  final KeycapStyle? toastStyle;

  /// `KeycapLink`: text that goes somewhere.
  final KeycapStyle? linkStyle;

  /// `KeycapChip`, `KeycapTag`, `KeycapBadge` and `KeycapKbd`: small caps
  /// and printed labels.
  final KeycapStyle? tagStyle;

  /// `KeycapSlider`, `KeycapRangeSlider` and `KeycapRating`.
  final KeycapStyle? sliderStyle;

  /// `KeycapProgressBar`, `KeycapSpinner`, `KeycapMeter` and
  /// `KeycapSkeleton`.
  final KeycapStyle? progressStyle;

  /// `KeycapTooltip`, `KeycapPopover` and `KeycapHoverCard`: small panels
  /// over the keyboard.
  final KeycapStyle? tooltipStyle;

  /// `KeycapBanner` and `KeycapStatusView`.
  final KeycapStyle? bannerStyle;

  /// `KeycapTable`, `KeycapDataTable` and `KeycapDescriptionList`.
  final KeycapStyle? tableStyle;

  /// `KeycapCalendar` and the date and time pickers.
  final KeycapStyle? calendarStyle;

  /// The charts: `KeycapLineChart` and the rest.
  final KeycapStyle? chartStyle;

  /// `KeycapAvatar` and `KeycapAvatarGroup`.
  final KeycapStyle? avatarStyle;

  /// `KeycapSpinner`, over [progressStyle].
  final KeycapStyle? spinnerStyle;

  /// `KeycapSkeleton`.
  final KeycapStyle? skeletonStyle;

  /// `KeycapStatusView`, and `KeycapEmptyState` under [emptyStateStyle].
  final KeycapStyle? statusViewStyle;

  /// `KeycapEmptyState`.
  final KeycapStyle? emptyStateStyle;

  /// `KeycapDivider`.
  final KeycapStyle? dividerStyle;

  /// `KeycapContextMenu`'s panel and rows, over [menuStyle].
  final KeycapStyle? contextMenuStyle;

  /// `KeycapMenuBar`'s keys.
  final KeycapStyle? menuBarStyle;

  /// `KeycapCommandPalette`'s rows, over [menuStyle].
  final KeycapStyle? commandPaletteStyle;

  /// `KeycapBreadcrumb`.
  final KeycapStyle? breadcrumbStyle;

  /// `KeycapPagination`'s page keys.
  final KeycapStyle? paginationStyle;

  /// `KeycapStepProgress`.
  final KeycapStyle? stepProgressStyle;

  /// `KeycapPageDots`.
  final KeycapStyle? pageDotsStyle;

  /// `KeycapToolbar`.
  final KeycapStyle? toolbarStyle;

  /// `KeycapShortcut` and `KeycapKbd`.
  final KeycapStyle? kbdStyle;

  /// `KeycapDisclosure`.
  final KeycapStyle? disclosureStyle;

  /// `KeycapTimeline`.
  final KeycapStyle? timelineStyle;

  /// `KeycapTree`.
  final KeycapStyle? treeStyle;

  /// `KeycapReorderableList`.
  final KeycapStyle? reorderableListStyle;

  /// `KeycapSwipeActions`' action keys.
  final KeycapStyle? swipeActionsStyle;

  /// `KeycapScrollArea`'s bar.
  final KeycapStyle? scrollAreaStyle;

  /// `KeycapSplitView`'s divider.
  final KeycapStyle? splitViewStyle;

  /// `KeycapCarousel`.
  final KeycapStyle? carouselStyle;

  /// `KeycapRefresh`'s key.
  final KeycapStyle? refreshStyle;

  /// `KeycapNavigationRail`, over [navigationStyle].
  final KeycapStyle? navigationRailStyle;

  /// `KeycapSideNavigation`, over [navigationStyle].
  final KeycapStyle? sideNavigationStyle;

  /// `KeycapScreen`.
  final KeycapStyle? screenStyle;

  /// `KeycapPageTitle`.
  final KeycapStyle? pageTitleStyle;

  /// `KeycapSwitchListTile`'s row, over [listTileStyle].
  final KeycapStyle? switchListTileStyle;

  /// `KeycapMedia`.
  final KeycapStyle? mediaStyle;

  /// `KeycapPaletteSwatch`.
  final KeycapStyle? paletteSwatchStyle;

  /// `KeycapDropZone`.
  final KeycapStyle? dropZoneStyle;

  /// `KeycapColorPicker`'s thumbs.
  final KeycapStyle? colorPickerStyle;

  /// `KeycapWheelPicker`.
  final KeycapStyle? wheelPickerStyle;

  /// [KeycapCheckbox] alone, over [toggleStyle]: its own size and shape.
  final KeycapStyle? checkboxStyle;

  /// [KeycapRadio] and [KeycapRadioGroup]'s keys alone, over [toggleStyle].
  final KeycapStyle? radioStyle;

  /// [KeycapSwitch] alone, over [toggleStyle]: its track's own size and
  /// shape.
  final KeycapStyle? switchStyle;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// A key's height at this density.
  double get controlHeight => KeycapMetrics.controlHeight + density.heightDelta;

  /// A copy with the given settings replaced.
  KeycapThemeData copyWith({
    KeycapColors? colors,
    KeycapTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    KeycapProfile? profile,
    KeycapLegendPlacement? legend,
    KeycapFinish? finish,
    KeycapBacklight? backlight,
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    KeycapMotion? motion,
    RawThemeExtensions? extensions,
    KeycapStyle? buttonStyle,
    KeycapStyle? modifierButtonStyle,
    KeycapStyle? accentButtonStyle,
    KeycapStyle? textButtonStyle,
    KeycapStyle? iconButtonStyle,
    KeycapStyle? textFieldStyle,
    KeycapStyle? selectStyle,
    KeycapStyle? menuStyle,
    KeycapStyle? toggleStyle,
    KeycapStyle? keyRowStyle,
    KeycapStyle? wellStyle,
    KeycapStyle? listTileStyle,
    KeycapStyle? appBarStyle,
    KeycapStyle? navigationStyle,
    KeycapStyle? dialogStyle,
    KeycapStyle? toastStyle,
    KeycapStyle? linkStyle,
    KeycapStyle? tagStyle,
    KeycapStyle? sliderStyle,
    KeycapStyle? progressStyle,
    KeycapStyle? tooltipStyle,
    KeycapStyle? bannerStyle,
    KeycapStyle? tableStyle,
    KeycapStyle? calendarStyle,
    KeycapStyle? chartStyle,
    KeycapStyle? avatarStyle,
    KeycapStyle? spinnerStyle,
    KeycapStyle? skeletonStyle,
    KeycapStyle? statusViewStyle,
    KeycapStyle? emptyStateStyle,
    KeycapStyle? dividerStyle,
    KeycapStyle? contextMenuStyle,
    KeycapStyle? menuBarStyle,
    KeycapStyle? commandPaletteStyle,
    KeycapStyle? breadcrumbStyle,
    KeycapStyle? paginationStyle,
    KeycapStyle? stepProgressStyle,
    KeycapStyle? pageDotsStyle,
    KeycapStyle? toolbarStyle,
    KeycapStyle? kbdStyle,
    KeycapStyle? disclosureStyle,
    KeycapStyle? timelineStyle,
    KeycapStyle? treeStyle,
    KeycapStyle? reorderableListStyle,
    KeycapStyle? swipeActionsStyle,
    KeycapStyle? scrollAreaStyle,
    KeycapStyle? splitViewStyle,
    KeycapStyle? carouselStyle,
    KeycapStyle? refreshStyle,
    KeycapStyle? navigationRailStyle,
    KeycapStyle? sideNavigationStyle,
    KeycapStyle? screenStyle,
    KeycapStyle? pageTitleStyle,
    KeycapStyle? switchListTileStyle,
    KeycapStyle? mediaStyle,
    KeycapStyle? paletteSwatchStyle,
    KeycapStyle? dropZoneStyle,
    KeycapStyle? colorPickerStyle,
    KeycapStyle? wheelPickerStyle,
    KeycapStyle? checkboxStyle,
    KeycapStyle? radioStyle,
    KeycapStyle? switchStyle,
  }) => KeycapThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : KeycapTextTheme.from(colors, typeface: this.textTheme.typeface)),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    profile: profile ?? this.profile,
    legend: legend ?? this.legend,
    finish: finish ?? this.finish,
    backlight: backlight ?? this.backlight,
    tapTargets: tapTargets ?? this.tapTargets,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    extensions: extensions ?? this.extensions,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    modifierButtonStyle: modifierButtonStyle ?? this.modifierButtonStyle,
    accentButtonStyle: accentButtonStyle ?? this.accentButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    keyRowStyle: keyRowStyle ?? this.keyRowStyle,
    wellStyle: wellStyle ?? this.wellStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    emptyStateStyle: emptyStateStyle ?? this.emptyStateStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    contextMenuStyle: contextMenuStyle ?? this.contextMenuStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    refreshStyle: refreshStyle ?? this.refreshStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    sideNavigationStyle: sideNavigationStyle ?? this.sideNavigationStyle,
    screenStyle: screenStyle ?? this.screenStyle,
    pageTitleStyle: pageTitleStyle ?? this.pageTitleStyle,
    switchListTileStyle: switchListTileStyle ?? this.switchListTileStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    paletteSwatchStyle: paletteSwatchStyle ?? this.paletteSwatchStyle,
    dropZoneStyle: dropZoneStyle ?? this.dropZoneStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
  );

  List<KeycapStyle?> get _styles => [
    buttonStyle,
    modifierButtonStyle,
    accentButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    menuStyle,
    toggleStyle,
    keyRowStyle,
    wellStyle,
    listTileStyle,
    appBarStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    linkStyle,
    tagStyle,
    sliderStyle,
    progressStyle,
    tooltipStyle,
    bannerStyle,
    tableStyle,
    calendarStyle,
    chartStyle,
    avatarStyle,
    spinnerStyle,
    skeletonStyle,
    statusViewStyle,
    emptyStateStyle,
    dividerStyle,
    contextMenuStyle,
    menuBarStyle,
    commandPaletteStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    toolbarStyle,
    kbdStyle,
    disclosureStyle,
    timelineStyle,
    treeStyle,
    reorderableListStyle,
    swipeActionsStyle,
    scrollAreaStyle,
    splitViewStyle,
    carouselStyle,
    refreshStyle,
    navigationRailStyle,
    sideNavigationStyle,
    screenStyle,
    pageTitleStyle,
    switchListTileStyle,
    mediaStyle,
    paletteSwatchStyle,
    dropZoneStyle,
    colorPickerStyle,
    wheelPickerStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
  ];

  /// Between [a] and [b] by [t], as `ThemeData.lerp`.
  static KeycapThemeData lerp(KeycapThemeData a, KeycapThemeData b, double t) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    KeycapStyle? at(int i) => RawStyle.lerp(x[i], y[i], t);
    return KeycapThemeData(
      colors: KeycapColors.lerp(a.colors, b.colors, t),
      textTheme: KeycapTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: RawDensity.lerp(a.density, b.density, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      profile: KeycapProfile.lerp(a.profile, b.profile, t),
      legend: t < 0.5 ? a.legend : b.legend,
      finish: KeycapFinish.lerp(a.finish, b.finish, t),
      backlight: KeycapBacklight.lerp(a.backlight, b.backlight, t),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: KeycapMotion.lerp(a.motion, b.motion, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      buttonStyle: at(0),
      modifierButtonStyle: at(1),
      accentButtonStyle: at(2),
      textButtonStyle: at(3),
      iconButtonStyle: at(4),
      textFieldStyle: at(5),
      selectStyle: at(6),
      menuStyle: at(7),
      toggleStyle: at(8),
      keyRowStyle: at(9),
      wellStyle: at(10),
      listTileStyle: at(11),
      appBarStyle: at(12),
      navigationStyle: at(13),
      dialogStyle: at(14),
      toastStyle: at(15),
      linkStyle: at(16),
      tagStyle: at(17),
      sliderStyle: at(18),
      progressStyle: at(19),
      tooltipStyle: at(20),
      bannerStyle: at(21),
      tableStyle: at(22),
      calendarStyle: at(23),
      chartStyle: at(24),
      avatarStyle: at(25),
      spinnerStyle: at(26),
      skeletonStyle: at(27),
      statusViewStyle: at(28),
      emptyStateStyle: at(29),
      dividerStyle: at(30),
      contextMenuStyle: at(31),
      menuBarStyle: at(32),
      commandPaletteStyle: at(33),
      breadcrumbStyle: at(34),
      paginationStyle: at(35),
      stepProgressStyle: at(36),
      pageDotsStyle: at(37),
      toolbarStyle: at(38),
      kbdStyle: at(39),
      disclosureStyle: at(40),
      timelineStyle: at(41),
      treeStyle: at(42),
      reorderableListStyle: at(43),
      swipeActionsStyle: at(44),
      scrollAreaStyle: at(45),
      splitViewStyle: at(46),
      carouselStyle: at(47),
      refreshStyle: at(48),
      navigationRailStyle: at(49),
      sideNavigationStyle: at(50),
      screenStyle: at(51),
      pageTitleStyle: at(52),
      switchListTileStyle: at(53),
      mediaStyle: at(54),
      paletteSwatchStyle: at(55),
      dropZoneStyle: at(56),
      colorPickerStyle: at(57),
      wheelPickerStyle: at(58),
      checkboxStyle: at(59),
      radioStyle: at(60),
      switchStyle: at(61),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.shapeScheme == shapeScheme &&
      other.profile == profile &&
      other.legend == legend &&
      other.finish == finish &&
      other.backlight == backlight &&
      other.tapTargets == tapTargets &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.extensions == extensions &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    profile,
    legend,
    finish,
    backlight,
    tapTargets,
    glyphs,
    motion,
    extensions,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<KeycapColors>('colors', colors))
      ..add(DiagnosticsProperty<KeycapTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<KeycapProfile>('profile', profile))
      ..add(EnumProperty<KeycapLegendPlacement>('legend', legend))
      ..add(DiagnosticsProperty<KeycapFinish>('finish', finish))
      ..add(DiagnosticsProperty<KeycapBacklight>('backlight', backlight))
      ..add(DiagnosticsProperty<RawTapTargets>('tapTargets', tapTargets))
      ..add(
        DiagnosticsProperty<RawGlyphs>('glyphs', glyphs, defaultValue: lucide),
      )
      ..add(
        DiagnosticsProperty<KeycapMotion>(
          'motion',
          motion,
          defaultValue: KeycapMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      );
  }
}

/// Keycap for [child]: the one widget an app installs, in its `builder:`
/// (`MaterialApp(builder: (context, child) => KeycapTheme(data: ..., child: child!))`).
///
/// It sets the text, the glyphs and the text selection in the look's colour,
/// declares the look's 4 px grid ([RawSpacingScope]) and its minimum tap targets
/// ([KeycapThemeData.tapTargets]), and lays a Material theme under the look (its density
/// pinned, its text colour off, its page change Keycap's) so the Material parts it
/// draws with never show.
///
/// ```dart
/// KeycapTheme(data: KeycapThemeData.dark(), child: const NotesHome())
/// ```
class KeycapTheme extends StatelessWidget {
  /// Keycap in [data] for [child].
  const KeycapTheme({super.key, required this.data, required this.child});

  /// The theme.
  final KeycapThemeData data;

  /// What wears it.
  final Widget child;

  static final KeycapThemeData _fallback = KeycapThemeData.light();

  /// The theme above [context], or the look in light mode when there is none, as
  /// `Theme.of` falls back to its default.
  static KeycapThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static KeycapThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedKeycapTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(data);
    // Over the app's navigator, the routes change pages by this theme:
    // Keycap's, unless the app's own theme chose another.
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedKeycapTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: data.tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.accent.top,
              selectionColor: colors.accent.top.withValues(alpha: 0.28),
              child: IconTheme(
                data: IconThemeData(color: colors.text, size: 20),
                child: DefaultTextStyle(
                  style: data.textTheme.body,
                  child: RawTypefaceScope.merge(
                    typefaces: [data.textTheme.typeface],
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The text field's menu asks for the words of the Material library the
    // look is built on, and on iOS for Cupertino's: an app with none gets
    // English, never a throw; an app that has them keeps its own.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              const _MaterialWords(),
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              const _CupertinoWords(),
          ];
    if (missing.isNotEmpty) {
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: missing,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    return under;
  }

  static final Expando<ThemeData> _bridges = Expando('KeycapTheme bridges');

  static ThemeData _materialUnder(KeycapThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: keycapPageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.panel,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent.top,
        brightness: colors.brightness,
        primary: colors.accent.top,
        onPrimary: colors.accent.legend,
        surface: colors.panel,
        onSurface: colors.text,
        error: colors.dangerText,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent.top,
        selectionColor: colors.accent.top.withValues(alpha: 0.28),
        selectionHandleColor: colors.accent.top,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<KeycapThemeData>('data', data));
  }
}

class _InheritedKeycapTheme extends InheritedTheme {
  const _InheritedKeycapTheme({required this.theme, required super.child});

  final KeycapTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      KeycapTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedKeycapTheme old) =>
      theme.data != old.theme.data;
}

/// [KeycapTheme] that moves to a new [data] as the room's light changes (day
/// to night) on a calm spring; at once under Reduce Motion.
///
/// ```dart
/// AnimatedKeycapTheme(data: night ? KeycapThemeData.dark() : KeycapThemeData.light(), child: page)
/// ```
class AnimatedKeycapTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedKeycapTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final KeycapThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedKeycapTheme> createState() => _AnimatedKeycapThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<KeycapThemeData>('data', data));
  }
}

class _AnimatedKeycapThemeState extends State<AnimatedKeycapTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late KeycapThemeData _from = widget.data;
  late KeycapThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedKeycapTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = KeycapThemeData.lerp(_from, _to, _t.value);
    _to = widget.data;
    if (rawReduceMotionOf(context)) {
      _t.value = 1;
      return;
    }
    _t.value = 0;
    widget.data.motion.theme.drive(_t, 1);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => KeycapTheme(
      data: _t.value >= 1 ? _to : KeycapThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads Keycap's theme from a [BuildContext].
extension KeycapThemeContext on BuildContext {
  /// [KeycapTheme.of] this context.
  KeycapThemeData get keycapTheme => KeycapTheme.of(this);
}

// The words of the Material and Cupertino libraries Keycap is built on,
// which KeycapTheme gives its parts when the app gives none: English.
class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}
