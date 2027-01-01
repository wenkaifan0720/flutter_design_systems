/// Keycap's theme: its colours, text styles, sizes and motion, and
/// [KeycapTheme], which gives them to the app.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'device.dart';
import 'fonts.dart';

/// The style of a component, as `ButtonStyle` is in Material. For each
/// property, a component's own `style` comes first, then its style in
/// `KeycapThemeData`, then Keycap's default.
///
/// A component uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
/// `overlayColor`, `shape`, `borderRadius`, `corners`, `padding`,
/// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth` and
/// `shadows`. Where one uses others or fewer, its `style` says so.
///
/// ```dart
/// final wide = KeycapStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef KeycapStyle = RawStyle;

/// How much space the controls take, as `VisualDensity` is in Material. A
/// button is 48 high with [RawDensity.standard], 44 with
/// [RawDensity.comfortable] and 40 with [RawDensity.compact]. By default it is
/// compact on a desktop and standard on a phone.
typedef KeycapDensity = RawDensity;

/// The colours of one kind of button: its [top] with the [legend], its sides
/// ([wall]), its [front] and its [back].
@immutable
class KeycapCapColors with Diagnosticable {
  /// Colours for one kind of button.
  const KeycapCapColors({
    required this.top,
    required this.wall,
    required this.front,
    required this.legend,
    this._back,
  });

  /// Colours made from [top]. The sides are darker by [wallShade] and the front
  /// by [frontShade], both towards [shade]. [legend] is for the label.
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

  /// The surface with the label.
  final Color top;

  /// The sides.
  final Color wall;

  /// The front, which shows the most.
  final Color front;

  /// The label and the icon.
  final Color legend;

  final Color? _back;

  /// The back; if you don't set it, a colour between [top] and [wall].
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

  /// The colours at [t] between [a] and [b].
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

/// The [KeycapCapColors.back] that [cap] was given, or null. Not exported.
Color? keycapGivenBack(KeycapCapColors cap) => cap._back;

/// Keycap's colours. Buttons have one of four: [alpha] is for most of them,
/// [modifier] for less important ones and for what is selected, [accent] for
/// the main one, and [danger] for one that destroys something. [background] is
/// the page, [well] is for recessed surfaces such as fields, [page] for light
/// cards, and [panel] for dialogs and menus.
///
/// [KeycapColors.from] makes them from your own colours, and [copyWith] changes
/// single ones.
@immutable
class KeycapColors with Diagnosticable {
  /// Colours with every value given.
  const KeycapColors({
    required this.brightness,
    required this.background,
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
    required this.text,
    required this.textMuted,
    required this.textDisabled,
    required this.accentText,
    required this.dangerText,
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
    this._textOutsideMonth,
    this._hintOnKey,
    this._toastAction,
  });

  /// The colours for light mode.
  static const KeycapColors light = KeycapColors(
    brightness: Brightness.light,
    background: Color(0xFFCDD2DA),
    well: Color(0xFFB5BCC6),
    wellPressed: Color(0xFFABB2BD),
    wellShade: Color(0x4D0E1420),
    wellLip: Color(0x99FFFFFF),
    page: Color(0xFFF7F8FA),
    pagePressed: Color(0xFFDADEE5),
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

  /// The colours for dark mode.
  static const KeycapColors dark = KeycapColors(
    brightness: Brightness.dark,
    background: Color(0xFF1C1F24),
    well: Color(0xFF14161A),
    wellPressed: Color(0xFF22252B),
    wellShade: Color(0x80000000),
    wellLip: Color(0x0FFFFFFF),
    // In dark mode a page stays sunk, a shade under the case (a lighter page
    // reads as a raised card in the dark), and lighter than a small well.
    page: Color(0xFF181A1F),
    pagePressed: Color(0xFF292C33),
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
    // A third of white: the edge of a key, a well or a panel stands 3:1 from
    // the case, so a checkbox, a switch's slot and a field read in dark mode as
    // they do in light mode.
    edge: Color(0x5CFFFFFF),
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

  /// Keycap's colours for [brightness], made from yours. [accent] is the exact
  /// colour of the main button; its label is white or dark, whichever is easier
  /// to read. [background] is the exact colour of the page, and the surfaces on
  /// it follow. [alpha] and [modifier] only tint the other buttons, which stay
  /// as light or as dark as they are.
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
  }) {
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

  /// The background of a page.
  final Color background;

  /// The background of small recessed surfaces, such as fields and tracks.
  final Color well;

  /// A row in a recessed area while it is pressed.
  final Color wellPressed;

  /// The shadow along the top of a recessed surface.
  final Color wellShade;

  /// The light along the bottom of a recessed surface.
  final Color wellLip;

  /// The background of light cards, such as a card, a table or a group of rows.
  final Color page;

  /// A row on a light card while it is pressed.
  final Color pagePressed;

  /// A row on a light card while it is selected.
  final Color pageSelected;

  /// The background of a dialog, a sheet or a menu.
  final Color panel;

  /// Most buttons.
  final KeycapCapColors alpha;

  /// Less important buttons, and what is selected or switched on.
  final KeycapCapColors modifier;

  /// The main button.
  final KeycapCapColors accent;

  /// A button that destroys something.
  final KeycapCapColors danger;

  /// The label of a button that is switched on.
  final Color latchedLegend;

  /// Text and icons.
  final Color text;

  /// The colour of secondary text, such as the second line of a row.
  final Color textMuted;

  /// Text and icons of a disabled component.
  final Color textDisabled;

  /// Text in the accent colour, such as a link.
  final Color accentText;

  /// Text about an error, or for an action that destroys something.
  final Color dangerText;

  /// Text and icons for something that is done or going well.
  final Color success;

  /// Text and icons for information; [accentText] if you don't set it.
  Color get info => _info ?? accentText;
  final Color? _info;

  /// The label of an [alpha] button that destroys something; [dangerText] if
  /// you don't set it.
  Color get dangerOnKey => _dangerOnKey ?? dangerText;
  final Color? _dangerOnKey;

  /// The days of other months in a calendar; [textDisabled] if you don't set
  /// it.
  Color get textOutsideMonth => _textOutsideMonth ?? textDisabled;
  final Color? _textOutsideMonth;

  /// The hint on a button for a date or a time while nothing is chosen;
  /// [textMuted] if you don't set it.
  Color get hintOnKey => _hintOnKey ?? textMuted;
  final Color? _hintOnKey;

  /// The button in a toast; the [accent] if you don't set it.
  Color get toastAction => _toastAction ?? accent.top;
  final Color? _toastAction;

  /// The lines between rows.
  final Color hairline;

  /// The outline of recessed surfaces and of panels.
  final Color edge;

  /// The light round a component with the keyboard focus.
  final Color focus;

  /// The shadow of what stands over the page, such as a menu.
  final Color shadow;

  /// The light round the main button; transparent in light mode.
  final Color backlight;

  /// The colour over a page behind a dialog or a sheet.
  final Color scrim;

  /// The background of a toast.
  final Color toast;

  /// The text of a toast.
  final Color onToast;

  /// A copy with the given colours replaced.
  KeycapColors copyWith({
    Brightness? brightness,
    Color? background,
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
    Color? textMuted,
    Color? textDisabled,
    Color? accentText,
    Color? dangerText,
    Color? success,
    Color? info,
    Color? dangerOnKey,
    Color? textOutsideMonth,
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
    background: background ?? this.background,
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
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    accentText: accentText ?? this.accentText,
    dangerText: dangerText ?? this.dangerText,
    success: success ?? this.success,
    info: info ?? _info,
    dangerOnKey: dangerOnKey ?? _dangerOnKey,
    textOutsideMonth: textOutsideMonth ?? _textOutsideMonth,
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

  /// The colours at [t] between [a] and [b].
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

// The tone an accent's words and focus take: dark on the light case in light
// mode, light on the dark case in dark mode.
double _inkTone(Brightness brightness) =>
    brightness == Brightness.dark ? 75 : 35;

// [base] with its accent key moulded in [accent] as given, its legend white
// or the classic ink, whichever stands further from it; its words, its focus
// and, in dark mode, a latched key's legend in its hue at a set tone.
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

/// Keycap's text styles, all in one font, Rubik. [KeycapTextTheme.from] makes
/// them in your own font or colours.
@immutable
class KeycapTextTheme with Diagnosticable {
  /// Text styles with each one given; [KeycapTextTheme.from] makes them all.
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

  /// Keycap's font, Rubik, which comes with the package.
  static const RawTypeface rubik = RawTypeface(
    family: keycapFontFamily,
    package: keycapFontPackage,
    capHeight: keycapCapHeightFactor,
  );

  /// Keycap's text styles in [colors] and [typeface]; null uses Rubik. For
  /// languages that your font doesn't have, set the `fallback` of the
  /// [typeface].
  ///
  /// ```dart
  /// KeycapTextTheme.from(KeycapColors.light, typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  factory KeycapTextTheme.from(KeycapColors colors, {RawTypeface? typeface}) {
    final type = typeface ?? rubik;
    // The family and its fallbacks as Flutter registers them, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    final names = TextStyle(
      fontFamily: type.family ?? keycapFontFamily,
      package: type.family == null ? keycapFontPackage : type.package,
      fontFamilyFallback: type.fallback.isEmpty ? null : type.fallback,
    );
    TextStyle style(
      double size,
      double height,
      FontWeight weight,
      Color color, {
      double tracking = 0,
    }) => TextStyle(
      inherit: false,
      fontFamily: names.fontFamily,
      fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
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

  /// The font of all the styles.
  final RawTypeface typeface;

  /// The largest text of a page, such as a name or a number: 28.
  final TextStyle display;

  /// The title of a page: 22.
  final TextStyle title;

  /// The title in an app bar or on a panel: 17.
  final TextStyle heading;

  /// Text to read: 16.
  final TextStyle body;

  /// Less important text, such as a subtitle or a help text: 14.
  final TextStyle secondary;

  /// The label of a button: 15.
  final TextStyle label;

  /// The heading of a section: 12. Write it in capitals.
  final TextStyle legend;

  /// Numbers, times and dates in a column: 14. All digits have the same width.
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

  /// The text styles at [t] between [a] and [b].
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

  /// These styles with the text colours of [to] in place of those of [from].
  /// Other colours, the sizes and the fonts stay.
  KeycapTextTheme _recoloured(KeycapColors from, KeycapColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.text && !(quiet && c == from.textMuted) =>
            style.copyWith(color: to.text),
          final c when c == from.textMuted => style.copyWith(
            color: to.textMuted,
          ),
          _ => style,
        };
    return KeycapTextTheme(
      display: on(display),
      title: on(title),
      heading: on(heading),
      body: on(body),
      secondary: on(secondary, quiet: true),
      label: on(label),
      legend: on(legend, quiet: true),
      figure: on(figure, quiet: true),
      typeface: typeface,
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

/// The sizes of Keycap's components, unless the theme has others.
abstract final class KeycapMetrics {
  /// The corner radius of a button.
  static const double keyRadius = 8;

  /// The corner radius of a small control, such as a checkbox.
  static const double smallKeyRadius = 6;

  /// The corner radius of a field.
  @Deprecated(
    'A field has the small corner of the theme. '
    'This was deprecated in keycap_ui 5.11.0 and goes in 6.0.',
  )
  static const double fieldRadius = 8;

  /// The corner radius of a card, a group of rows, a dialog, a sheet or a menu.
  static const double wellRadius = 12;

  /// The two largest corner radii of [keycapShapeScheme]. No component uses
  /// them; a dialog, a sheet and a menu have [wellRadius].
  @Deprecated(
    'Dialogs, sheets and menus have the medium corner of the theme. '
    'This was deprecated in keycap_ui 5.11.0 and goes in 6.0.',
  )
  static const double panelRadius = 16;

  /// The height of a button with [RawDensity.standard].
  static const double controlHeight = 48;

  /// The space between buttons in a row.
  static const double keyGap = 4;

  /// The depth of a recessed surface by default; see
  /// [KeycapThemeData.wellDepth].
  static const double plateDepth = 2;

  /// No component uses it: the light for the keyboard focus has no fixed width.
  @Deprecated(
    'Keyboard focus is the backlight, with no band: use KeycapLit or '
    'keycapFocusLight. Will be removed in 6.0.0.',
  )
  static const double focusWidth = 2;

  /// No component uses it: the light for the keyboard focus begins at the
  /// component.
  @Deprecated(
    'Keyboard focus is the backlight, with no band: use KeycapLit or '
    'keycapFocusLight. Will be removed in 6.0.0.',
  )
  static const double focusGap = 1;

  /// The largest width of a text to read or of a form. Set it as the
  /// `KeycapScreen.maxWidth` of such a page.
  static const double readingWidth = 640;

  /// How much of each side shows round the top of a button that is [height]
  /// high, with [KeycapProfile.classic]. For the buttons of your theme, ask its
  /// [KeycapThemeData.profile].
  ///
  /// ```dart
  /// final walls = KeycapMetrics.walls(48); // (side: 5, back: 3, front: 9)
  /// ```
  static KeycapWalls walls(double height) =>
      KeycapProfile.classic.walls(height);

  /// The height of a component that is [height] high in the normal text size
  /// and shows a line of text in [style]. It grows with the user's text size,
  /// so that the text fits. Give a [scaler] only if the text doesn't follow the
  /// window's.
  ///
  /// ```dart
  /// SizedBox(height: KeycapMetrics.grown(context, 32, theme.textTheme.secondary))
  /// ```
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

/// Keycap's distances, in steps of 4. [pageMargin] is the margin of a page.
abstract final class KeycapSpacing {
  /// The step that the distances are made of.
  static const double grid = 4;

  /// 2: only for a small correction, and not between two components.
  static const double hairline = 2;

  /// 4.
  static const double tight = 4;

  /// 8.
  static const double small = 8;

  /// 12.
  static const double medium = 12;

  /// 16.
  static const double regular = 16;

  /// 24.
  static const double large = 24;

  /// 32.
  static const double extraLarge = 32;

  /// 48.
  static const double huge = 48;

  /// The margin of a page in a window of [width]: 16 below 600, 24 below 1024,
  /// otherwise 32.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// How Keycap's components move, for [KeycapThemeData.motion]. Each value is a
/// spring, or a duration with a curve. A component's own `style.motion` comes
/// first. If the user asks for less motion, the springs don't bounce.
///
/// ```dart
/// KeycapThemeData.dark().copyWith(motion: KeycapMotion.off)
/// ```
@immutable
class KeycapMotion with Diagnosticable {
  /// Keycap's motion, unless you give another.
  const KeycapMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 3000),
    this.release = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.latch = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.colour = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 800),
    this.sheet = const RawMotion.spring(dampingRatio: 1, stiffness: 560),
    this.theme = const RawMotion.spring(dampingRatio: 1, stiffness: 550),
  });

  /// Keycap's motion, unless you give another.
  static const KeycapMotion standard = KeycapMotion();

  /// No motion: every change happens at once.
  static const KeycapMotion off = KeycapMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    latch: RawMotion.none,
    colour: RawMotion.none,
    panel: RawMotion.none,
    sheet: RawMotion.none,
    theme: RawMotion.none,
  );

  /// A button that goes down.
  final RawMotion press;

  /// A button that comes up again.
  final RawMotion release;

  /// A button that is switched on or off, and the knob of a switch.
  final RawMotion latch;

  /// A change of colour.
  final RawMotion colour;

  /// A dialog or a menu that opens.
  final RawMotion panel;

  /// A sheet that opens or closes.
  final RawMotion sheet;

  /// A change of the theme, such as from light to dark.
  final RawMotion theme;

  /// [motion] as a spring that takes about as long, for components that need
  /// one.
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

  /// [panel] as a spring.
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [sheet] as a spring.
  ({double dampingRatio, double stiffness}) get sheetSpring => springOf(sheet);

  /// [latch] as a spring.
  ({double dampingRatio, double stiffness}) get latchSpring => springOf(latch);

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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

/// The icons in Keycap's components, besides those of ui_core's [RawGlyph]. To
/// replace one, set it in [KeycapThemeData.glyphs].
///
/// ```dart
/// KeycapThemeData.light().copyWith(glyphs: KeycapThemeData.lucide.merge(RawGlyphs({KeycapGlyph.empty: (context) => const Text('∅')})))
/// ```
abstract final class KeycapGlyph {
  /// The icon of an empty state: Lucide's inbox.
  static const RawGlyph empty = RawGlyph('keycap.empty');

  /// The icon for a load that failed: Lucide's crossed-out cloud.
  static const RawGlyph offline = RawGlyph('keycap.offline');

  /// The icon of a field for a range of dates: Lucide's calendar range.
  static const RawGlyph dateRange = RawGlyph('keycap.dateRange');

  /// The star of a rating: Lucide's star.
  static const RawGlyph rating = RawGlyph('keycap.rating');

  /// The icon to load again, and to reset a picker: Lucide's turning arrow.
  static const RawGlyph retry = RawGlyph('keycap.retry');
}

/// The theme's icon for [glyph], in [size] and [color], or in those of the
/// [IconTheme].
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

/// How much of the sides, of the back and of the front of a button shows round
/// its top. [KeycapMetrics.walls] gives them for a height.
typedef KeycapWalls = ({double side, double back, double front});

/// Keycap's corner radii: 6 for a small control, 8 for a button or a field, and
/// 12 for a card, a dialog, a sheet or a menu. For others, set
/// [KeycapThemeData.shapeScheme].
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

/// How the top of a button is curved, for [KeycapProfile.dish].
enum KeycapDish {
  /// Curved in one direction, like a channel. The default.
  cylindrical,

  /// Curved like a bowl.
  spherical,

  /// Flat, as on a laptop.
  flat,
}

/// The shape of the buttons: how much of their sides shows, and how their top
/// is curved. [classic] is Keycap's own. The others are like the common shapes
/// of keyboard keys, from the high [sa] to the flat [chiclet].
///
/// ```dart
/// KeycapThemeData(colors: KeycapColors.light, profile: KeycapProfile.sa)
/// ```
@immutable
class KeycapProfile with Diagnosticable {
  /// A shape whose [side], [back] and [front] show as shares of the height.
  /// [least] and [most] limit them in pixels.
  const KeycapProfile({
    required this.side,
    required this.back,
    required this.front,
    this.least,
    this.most,
    this.dish = KeycapDish.cylindrical,
  });

  /// Keycap's own shape: the front shows the most and the back the least.
  static const KeycapProfile classic = KeycapProfile(
    side: 0.1,
    back: 0.06,
    front: 0.19,
    least: (side: 2.5, back: 1.5, front: 4),
    most: (side: 5, back: 3, front: 9),
  );

  /// Lower than [classic].
  static const KeycapProfile lowSculpted = KeycapProfile(
    side: 0.08,
    back: 0.05,
    front: 0.13,
    most: (side: 4, back: 2.5, front: 6),
  );

  /// Higher than [classic].
  static const KeycapProfile oem = KeycapProfile(
    side: 0.1,
    back: 0.07,
    front: 0.23,
    most: (side: 5, back: 3.5, front: 11),
  );

  /// The highest, with a top like a bowl.
  static const KeycapProfile sa = KeycapProfile(
    side: 0.13,
    back: 0.09,
    front: 0.28,
    most: (side: 6.5, back: 4.5, front: 13),
    dish: KeycapDish.spherical,
  );

  /// Low and about the same on every side, with a top like a bowl.
  static const KeycapProfile dsa = KeycapProfile(
    side: 0.08,
    back: 0.08,
    front: 0.09,
    most: (side: 4, back: 4, front: 4.5),
    dish: KeycapDish.spherical,
  );

  /// Low, with a large top like a shallow bowl.
  static const KeycapProfile xda = KeycapProfile(
    side: 0.05,
    back: 0.05,
    front: 0.06,
    most: (side: 2.5, back: 2.5, front: 3),
    dish: KeycapDish.spherical,
  );

  /// Nearly flat, as the keys of a laptop.
  static const KeycapProfile chiclet = KeycapProfile(
    side: 0.02,
    back: 0.02,
    front: 0.04,
    most: (side: 1, back: 1, front: 2),
    dish: KeycapDish.flat,
  );

  /// How much of each side shows, as a share of the height.
  final double side;

  /// How much of the back shows, as a share of the height.
  final double back;

  /// How much of the front shows, as a share of the height.
  final double front;

  /// The least that shows of each, in pixels; null has no limit.
  final KeycapWalls? least;

  /// The most that shows of each, in pixels; null has no limit.
  final KeycapWalls? most;

  /// How the top is curved.
  final KeycapDish dish;

  /// How much of each side shows round the top of a button that is [height]
  /// high.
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

  /// A copy with the given values replaced.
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

  /// The shape at [t] between [a] and [b]. The [dish] and the limits change in
  /// the middle.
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

/// How strong the relief of a component is; [full] by default. Set it for all
/// components in [KeycapThemeData.strength], for one kind in its style in the
/// theme, and for a single one in its own style, with
/// `KeycapButton.styleFrom(strength:)` or [keycapStrength].
///
/// ```dart
/// // Quiet keys, and one that leads.
/// KeycapThemeData.light().copyWith(
///   strength: KeycapStrength.half,
///   accentButtonStyle: KeycapButton.styleFrom(strength: KeycapStrength.full),
/// )
/// ```
enum KeycapStrength {
  /// The full height.
  full,

  /// Lower, and in the colour of the surface below it.
  /// [KeycapThemeData.halfDepth] says how low. The button is at most 44 high.
  half,

  /// The lowest, with a flat top and a small shadow, such as for many buttons
  /// in rows.
  low,
}

/// The [KeycapStrength] in a component's style.
///
/// ```dart
/// KeycapStyle(slots: {keycapStrength: WidgetStatePropertyAll(KeycapStrength.low)})
/// ```
const RawStyleSlot<KeycapStrength> keycapStrength = RawStyleSlot(
  'keycap.strength',
);

/// Where the label of a [KeycapButton] is, for [KeycapThemeData.legend].
enum KeycapLegendPlacement {
  /// In the middle. The default.
  centred,

  /// At the top and at the start, like a letter on a keyboard.
  topStart,

  /// At the bottom and at the start, like the word Shift on a keyboard.
  bottomStart,
}

/// How shiny and how rough the buttons are, for [KeycapThemeData.finish].
///
/// ```dart
/// KeycapThemeData(colors: KeycapColors.dark, finish: KeycapFinish.abs)
/// ```
@immutable
class KeycapFinish with Diagnosticable {
  /// A finish with [sheen] and [grain].
  const KeycapFinish({this.sheen = 0, this.grain = 0});

  /// Smooth: not shiny and not rough. The default.
  static const KeycapFinish smooth = KeycapFinish();

  /// A little rough, like PBT plastic.
  static const KeycapFinish pbt = KeycapFinish(grain: 0.6);

  /// Shiny, like ABS plastic.
  static const KeycapFinish abs = KeycapFinish(sheen: 0.7);

  /// How shiny it is, from 0 to 1.
  final double sheen;

  /// How rough it is, from 0 to 1.
  final double grain;

  /// The finish at [t] between [a] and [b].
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

/// Which buttons shine, for [KeycapBacklight.mode]. With
/// [KeycapBacklight.mainOnly] only the main button and what is selected do.
enum KeycapBacklightMode {
  /// No button.
  off,

  /// The main button, round its lower edge. The default.
  accent,

  /// Every button, round its lower edge.
  under,

  /// Every label.
  legends,

  /// Every button and every label. The main button is the brightest; the others
  /// follow [KeycapBacklight.strength].
  full,
}

/// How the light round a button looks, for [KeycapBacklight.glow].
enum KeycapGlow {
  /// A soft light. The default.
  halo,

  /// A thin line of light.
  seam,
}

/// The light of the buttons, as on a keyboard with lights, for
/// [KeycapThemeData.backlight]. By default only the main button shines, and
/// only in dark mode. For light mode too, set a [color].
///
/// ```dart
/// KeycapThemeData(colors: KeycapColors.dark, backlight: const KeycapBacklight(mode: KeycapBacklightMode.under, color: Color(0xFFFF4FD8)))
/// ```
@immutable
class KeycapBacklight with Diagnosticable {
  /// A light for the buttons that [mode] names.
  const KeycapBacklight({
    this.mode = KeycapBacklightMode.accent,
    this.color,
    this.strength = 1,
    this.glow = KeycapGlow.halo,
    this.mainOnly = false,
  });

  /// No light.
  static const KeycapBacklight off = KeycapBacklight(
    mode: KeycapBacklightMode.off,
  );

  /// Light round the main button in dark mode. The default.
  static const KeycapBacklight accent = KeycapBacklight();

  /// Light round every button.
  static const KeycapBacklight under = KeycapBacklight(
    mode: KeycapBacklightMode.under,
  );

  /// Light in every label.
  static const KeycapBacklight legends = KeycapBacklight(
    mode: KeycapBacklightMode.legends,
  );

  /// Which buttons shine.
  final KeycapBacklightMode mode;

  /// The colour of the light; null uses [KeycapColors.backlight], which shows
  /// only in dark mode.
  final Color? color;

  /// How strong the light is: the opacity of its colour is multiplied by this.
  final double strength;

  /// How the light round a button looks.
  final KeycapGlow glow;

  /// Whether only the main button and what is selected shine, such as on a page
  /// with many buttons.
  final bool mainOnly;

  /// The colour of the light in a theme with [colors].
  Color lightIn(KeycapColors colors) {
    final c = color ?? colors.backlight;
    return c.withValues(alpha: (c.a * strength).clamp(0.0, 1.0));
  }

  /// A copy with the given values replaced.
  KeycapBacklight copyWith({
    KeycapBacklightMode? mode,
    Color? color,
    double? strength,
    KeycapGlow? glow,
    bool? mainOnly,
  }) => KeycapBacklight(
    mode: mode ?? this.mode,
    color: color ?? this.color,
    strength: strength ?? this.strength,
    glow: glow ?? this.glow,
    mainOnly: mainOnly ?? this.mainOnly,
  );

  /// The light at [t] between [a] and [b]. The [mode] changes in the middle.
  static KeycapBacklight lerp(KeycapBacklight a, KeycapBacklight b, double t) {
    if (identical(a, b)) return a;
    return KeycapBacklight(
      mode: t < 0.5 ? a.mode : b.mode,
      color: Color.lerp(a.color, b.color, t),
      strength: lerpDouble(a.strength, b.strength, t)!,
      glow: t < 0.5 ? a.glow : b.glow,
      mainOnly: t < 0.5 ? a.mainOnly : b.mainOnly,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapBacklight &&
      other.mode == mode &&
      other.color == color &&
      other.strength == strength &&
      other.glow == glow &&
      other.mainOnly == mainOnly;

  @override
  int get hashCode => Object.hash(mode, color, strength, glow, mainOnly);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KeycapBacklightMode>('mode', mode))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('strength', strength, defaultValue: 1))
      ..add(
        EnumProperty<KeycapGlow>('glow', glow, defaultValue: KeycapGlow.halo),
      )
      ..add(FlagProperty('mainOnly', value: mainOnly, ifTrue: 'main only'));
  }
}

/// Keycap's theme: the colours, the text styles, the corners, the shape and the
/// light of the buttons, the density, and a style for each component.
/// [KeycapThemeData.light] and [KeycapThemeData.dark] are Keycap's own.
/// [KeycapThemeData.from] uses your own colours.
///
/// ```dart
/// KeycapTheme(data: KeycapThemeData.light(), child: child)
/// ```
@immutable
class KeycapThemeData with Diagnosticable {
  /// A theme with [colors]. What isn't given is Keycap's own.
  KeycapThemeData({
    required this.colors,
    KeycapTextTheme? textTheme,
    this._density,
    this.device,
    this.shapeScheme = keycapShapeScheme,
    this.profile = KeycapProfile.classic,
    this.legend = KeycapLegendPlacement.centred,
    this.finish = KeycapFinish.smooth,
    this.wellDepth = KeycapMetrics.plateDepth,
    this.strength = KeycapStrength.full,
    this.halfDepth = 0.45,
    this.sockets = true,
    this.tabTray = false,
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
    this.animatedRowsStyle,
    this.arrivingTextStyle,
    this.codeBlockStyle,
    this.counterStyle,
    this.followEndStyle,
    this.soundBarsStyle,
    this.swapStyle,
    this.workMarkStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.imageViewerStyle,
    this.boardStyle,
  }) : textTheme = textTheme ?? KeycapTextTheme.from(colors);

  /// Keycap's theme for light mode.
  factory KeycapThemeData.light({RawDensity? density, KeycapDevice? device}) =>
      KeycapThemeData(
        colors: KeycapColors.light,
        density: density,
        device: device,
      );

  /// Keycap's theme for dark mode.
  factory KeycapThemeData.dark({RawDensity? density, KeycapDevice? device}) =>
      KeycapThemeData(
        colors: KeycapColors.dark,
        density: density,
        device: device,
      );

  /// Keycap's theme for [brightness].
  factory KeycapThemeData.of(
    Brightness brightness, {
    RawDensity? density,
    KeycapDevice? device,
  }) => brightness == Brightness.light
      ? KeycapThemeData.light(density: density, device: device)
      : KeycapThemeData.dark(density: density, device: device);

  /// Keycap in your own colours: [accent] for the main button, [background] for
  /// the page, and [alpha] and [modifier] to tint the other buttons; see
  /// [KeycapColors.from]. A [typeface] is your own font. Set its `fallback` for
  /// languages that the font doesn't have. For another shape of the buttons,
  /// use [copyWith].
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
    RawTypeface? typeface,
    RawDensity? density,
    KeycapDevice? device,
  }) {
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
      device: device,
    );
  }

  /// The colours.
  final KeycapColors colors;

  /// The text styles.
  final KeycapTextTheme textTheme;

  /// How much space the controls take. By default they are smaller on a desktop
  /// than on a phone.
  RawDensity get density =>
      _density ?? device?.density ?? RawDensity.adaptivePlatformDensity;
  final RawDensity? _density;

  /// The device that the components are made for: [KeycapDevice.desktop] or
  /// [KeycapDevice.mobile]. When null, it is the one that the app runs on.
  final KeycapDevice? device;

  /// The corner radii of all components; [keycapShapeScheme] by default.
  /// `extraSmall` is for small controls, `small` for buttons and fields, and
  /// `medium` for cards, dialogs, sheets and menus. No component uses `large`
  /// and `extraLarge`. A component's own `style.shape` comes first.
  final RawShapeScheme shapeScheme;

  /// The shape of the buttons; [KeycapProfile.classic] by default.
  final KeycapProfile profile;

  /// Where the label of a [KeycapButton] is; in the middle by default.
  final KeycapLegendPlacement legend;

  /// How shiny and how rough the buttons are; smooth by default.
  final KeycapFinish finish;

  /// How deep recessed surfaces are, in logical pixels; 2 by default. With 0
  /// only their colour and their outline are left.
  final double wellDepth;

  /// How strong the relief is of a component whose own style doesn't say it;
  /// [KeycapStrength.full] by default.
  final KeycapStrength strength;

  /// How high a [KeycapStrength.half] button is, compared with a full one; 0.45
  /// by default. With 0 it is flat.
  final double halfDepth;

  /// Whether a button on a card or a sheet is in a small recess of its own, as
  /// by default. Without it a card with many buttons is calmer.
  final bool sockets;

  /// Whether tabs and segmented buttons are together in one recessed area,
  /// where only the selected one looks like a button. By default each one does.
  /// For a single row, use [KeycapSegmentedButton.tray] or [KeycapTabBar.tray].
  final bool tabTray;

  /// The light of the buttons; by default only the main button shines, in dark
  /// mode. With the platform's high contrast there is none.
  final KeycapBacklight backlight;

  /// The smallest size of the area that can be pressed: 40 by 40 for a finger
  /// and 24 by 24 for a mouse by default.
  final RawTapTargets tapTargets;

  /// The icons in the components, such as the close button or a check; [lucide]
  /// by default. Use `glyphs.merge` to replace some of them.
  final RawGlyphs glyphs;

  /// How the components move; [KeycapMotion.standard] by default.
  /// [KeycapMotion.off] is without motion.
  final KeycapMotion motion;

  /// Values of your own in the theme; read them with [extension].
  final RawThemeExtensions extensions;

  /// The extension of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// Keycap's default icons, from Lucide.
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

  /// The radius of [step] in the [shapeScheme].
  double radius(RawCorner step) => shapeScheme.corners.radius(step);

  /// The shape with [radius] in the corner style of the [shapeScheme]; null if
  /// its corners are round.
  OutlinedBorder? shapeFor(BorderRadiusGeometry radius) =>
      shapeScheme.corners.style == RawCornerStyle.round
      ? null
      : RawCornerBorder(style: shapeScheme.corners.style, borderRadius: radius);

  /// The shape of [step] in the corner style of the [shapeScheme]; null if its
  /// corners are round.
  OutlinedBorder? shapeOf(RawCorner step) =>
      shapeScheme.corners.style == RawCornerStyle.round
      ? null
      : shapeScheme.corners.border(step);

  /// The style of every [KeycapButton].
  final KeycapStyle? buttonStyle;

  /// The style of every [KeycapButton.modifier].
  final KeycapStyle? modifierButtonStyle;

  /// The style of every [KeycapButton.accent].
  final KeycapStyle? accentButtonStyle;

  /// The style of every [KeycapButton.text].
  final KeycapStyle? textButtonStyle;

  /// The style of every [KeycapIconButton].
  final KeycapStyle? iconButtonStyle;

  /// The style of every [KeycapTextField], and of the other components with a
  /// field, such as `KeycapCombobox` or `KeycapStepper`. A [KeycapSelect] in a
  /// form ([KeycapSelect.well]) uses it too, after [selectStyle].
  final KeycapStyle? textFieldStyle;

  /// The style of every [KeycapSelect], of the buttons for a date or a time,
  /// and of the button with the value in a [KeycapListTile]. The list has
  /// [menuStyle].
  final KeycapStyle? selectStyle;

  /// The style of every open list, such as that of a [KeycapSelect] or a
  /// `KeycapMenu`.
  final KeycapStyle? menuStyle;

  /// The style of every [KeycapCheckbox], [KeycapRadio] and [KeycapSwitch], and
  /// of every `KeycapToggleGroup`. [checkboxStyle], [radioStyle] and
  /// [switchStyle] come first.
  final KeycapStyle? toggleStyle;

  /// The style of every [KeycapSegmentedButton] and [KeycapTabBar].
  final KeycapStyle? keyRowStyle;

  /// The style of every [KeycapWell], [KeycapListGroup] and [KeycapCard].
  final KeycapStyle? wellStyle;

  /// The style of every [KeycapListTile] and `KeycapSwitchListTile`.
  final KeycapStyle? listTileStyle;

  /// The style of every [KeycapAppBar].
  final KeycapStyle? appBarStyle;

  /// The style of every [KeycapNavigationBar], [KeycapNavigationRail] and
  /// [KeycapSideNavigation], also in a `KeycapScaffold`.
  final KeycapStyle? navigationStyle;

  /// The style of every dialog and sheet, such as [KeycapDialog] or
  /// [KeycapSheet].
  final KeycapStyle? dialogStyle;

  /// The style of every toast.
  final KeycapStyle? toastStyle;

  /// The style of every `KeycapLink`.
  final KeycapStyle? linkStyle;

  /// The style of every `KeycapChip`, `KeycapTag` and `KeycapBadge`.
  final KeycapStyle? tagStyle;

  /// The style of every `KeycapSlider`, `KeycapRangeSlider` and `KeycapRating`.
  final KeycapStyle? sliderStyle;

  /// The style of every `KeycapProgressBar`, `KeycapSpinner` and `KeycapMeter`.
  final KeycapStyle? progressStyle;

  /// The style of every `KeycapTooltip`, `KeycapPopover` and `KeycapHoverCard`.
  final KeycapStyle? tooltipStyle;

  /// The style of every `KeycapBanner`.
  final KeycapStyle? bannerStyle;

  /// The style of every `KeycapTable`, `KeycapDataTable` and
  /// `KeycapDescriptionList`.
  final KeycapStyle? tableStyle;

  /// The style of the days in every `KeycapCalendar`, also in the date pickers.
  final KeycapStyle? calendarStyle;

  /// The style of every chart, such as `KeycapLineChart`.
  final KeycapStyle? chartStyle;

  /// The style of every `KeycapAvatar` and `KeycapAvatarGroup`.
  final KeycapStyle? avatarStyle;

  /// The style of every `KeycapSpinner`; it overrides [progressStyle].
  final KeycapStyle? spinnerStyle;

  /// The style of every `KeycapSkeleton`.
  final KeycapStyle? skeletonStyle;

  /// The style of every `KeycapStatusView`. A `KeycapEmptyState` uses it too,
  /// after [emptyStateStyle].
  final KeycapStyle? statusViewStyle;

  /// The style of every `KeycapEmptyState`; it overrides [statusViewStyle].
  final KeycapStyle? emptyStateStyle;

  /// The style of every `KeycapDivider`.
  final KeycapStyle? dividerStyle;

  /// The style of every `KeycapContextMenu`; it overrides [menuStyle].
  final KeycapStyle? contextMenuStyle;

  /// The style of the buttons in every `KeycapMenuBar`.
  final KeycapStyle? menuBarStyle;

  /// The style of the rows in every `KeycapCommandPalette`; it overrides
  /// [menuStyle].
  final KeycapStyle? commandPaletteStyle;

  /// The style of every `KeycapBreadcrumb`.
  final KeycapStyle? breadcrumbStyle;

  /// The style of the buttons in every `KeycapPagination`.
  final KeycapStyle? paginationStyle;

  /// The style of every `KeycapStepProgress`.
  final KeycapStyle? stepProgressStyle;

  /// The style of every `KeycapPageDots`.
  final KeycapStyle? pageDotsStyle;

  /// The style of every `KeycapToolbar`.
  final KeycapStyle? toolbarStyle;

  /// The style of every `KeycapShortcut` and `KeycapKbd`.
  final KeycapStyle? kbdStyle;

  /// The style of every `KeycapDisclosure`.
  final KeycapStyle? disclosureStyle;

  /// The style of every `KeycapTimeline`.
  final KeycapStyle? timelineStyle;

  /// The style of every `KeycapTree`.
  final KeycapStyle? treeStyle;

  /// The style of every `KeycapReorderableList`.
  final KeycapStyle? reorderableListStyle;

  /// The style of the buttons in every `KeycapSwipeActions`.
  final KeycapStyle? swipeActionsStyle;

  /// The style of the bar in every `KeycapScrollArea`.
  final KeycapStyle? scrollAreaStyle;

  /// The style of the line in every `KeycapSplitView`.
  final KeycapStyle? splitViewStyle;

  /// The style of every `KeycapCarousel`.
  final KeycapStyle? carouselStyle;

  /// The style of every `KeycapRefresh`.
  final KeycapStyle? refreshStyle;

  /// The style of every `KeycapNavigationRail`; it overrides [navigationStyle].
  final KeycapStyle? navigationRailStyle;

  /// The style of every `KeycapSideNavigation`; it overrides [navigationStyle].
  final KeycapStyle? sideNavigationStyle;

  /// The style of every `KeycapScreen`.
  final KeycapStyle? screenStyle;

  /// The style of every `KeycapPageTitle`.
  final KeycapStyle? pageTitleStyle;

  /// The style of every `KeycapSwitchListTile`; it overrides [listTileStyle].
  final KeycapStyle? switchListTileStyle;

  /// The style of every `KeycapMedia`, and of the small pictures that open an
  /// image viewer.
  final KeycapStyle? mediaStyle;

  /// The style of every `KeycapPaletteSwatch`.
  final KeycapStyle? paletteSwatchStyle;

  /// The style of every `KeycapDropZone`.
  final KeycapStyle? dropZoneStyle;

  /// The style of the knobs in every `KeycapColorPicker`.
  final KeycapStyle? colorPickerStyle;

  /// The style of every `KeycapWheelPicker`.
  final KeycapStyle? wheelPickerStyle;

  /// The style of every [KeycapCheckbox]; it overrides [toggleStyle].
  final KeycapStyle? checkboxStyle;

  /// The style of every [KeycapRadio] and of the radio buttons in a
  /// [KeycapRadioGroup]; it overrides [toggleStyle].
  final KeycapStyle? radioStyle;

  /// The style of every [KeycapSwitch]; it overrides [toggleStyle].
  final KeycapStyle? switchStyle;

  /// The style of every `KeycapAnimatedRows`.
  final KeycapStyle? animatedRowsStyle;

  /// The style of every `KeycapArrivingText`.
  final KeycapStyle? arrivingTextStyle;

  /// The style of every `KeycapCodeBlock`.
  final KeycapStyle? codeBlockStyle;

  /// The style of every `KeycapCounter`.
  final KeycapStyle? counterStyle;

  /// The style of every `KeycapFollowEnd`.
  final KeycapStyle? followEndStyle;

  /// The style of every `KeycapSoundBars`.
  final KeycapStyle? soundBarsStyle;

  /// The style of every `KeycapSwap`.
  final KeycapStyle? swapStyle;

  /// The style of every `KeycapWorkMark`.
  final KeycapStyle? workMarkStyle;

  /// The style of every `KeycapSlideToConfirm` and `KeycapHoldToConfirm`.
  final KeycapStyle? confirmStyle;

  /// The style of the list in every `KeycapMentions`; it overrides [menuStyle].
  final KeycapStyle? mentionsStyle;

  /// The style of the image viewer. `backgroundColor` is behind the picture,
  /// and `foregroundColor` and `textStyle` are for the title.
  final KeycapStyle? imageViewerStyle;

  /// The style of the cards in every `KeycapBoard`.
  final KeycapStyle? boardStyle;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// The height of a button at this [density].
  double get controlHeight => KeycapMetrics.controlHeight + density.heightDelta;

  /// A copy with the given values replaced. New [colors] without a [textTheme]
  /// change the colours of the text too, but not its sizes and its font.
  KeycapThemeData copyWith({
    KeycapColors? colors,
    KeycapTextTheme? textTheme,
    RawDensity? density,
    KeycapDevice? device,
    RawShapeScheme? shapeScheme,
    KeycapProfile? profile,
    KeycapLegendPlacement? legend,
    KeycapFinish? finish,
    double? wellDepth,
    KeycapStrength? strength,
    double? halfDepth,
    bool? sockets,
    bool? tabTray,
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
    KeycapStyle? animatedRowsStyle,
    KeycapStyle? arrivingTextStyle,
    KeycapStyle? codeBlockStyle,
    KeycapStyle? counterStyle,
    KeycapStyle? followEndStyle,
    KeycapStyle? soundBarsStyle,
    KeycapStyle? swapStyle,
    KeycapStyle? workMarkStyle,
    KeycapStyle? confirmStyle,
    KeycapStyle? mentionsStyle,
    KeycapStyle? imageViewerStyle,
    KeycapStyle? boardStyle,
  }) => KeycapThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? _density,
    device: device ?? this.device,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    profile: profile ?? this.profile,
    legend: legend ?? this.legend,
    finish: finish ?? this.finish,
    wellDepth: wellDepth ?? this.wellDepth,
    strength: strength ?? this.strength,
    halfDepth: halfDepth ?? this.halfDepth,
    sockets: sockets ?? this.sockets,
    tabTray: tabTray ?? this.tabTray,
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
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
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
    animatedRowsStyle,
    arrivingTextStyle,
    codeBlockStyle,
    counterStyle,
    followEndStyle,
    soundBarsStyle,
    swapStyle,
    workMarkStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
  ];

  /// The theme at [t] between [a] and [b].
  static KeycapThemeData lerp(KeycapThemeData a, KeycapThemeData b, double t) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    KeycapStyle? at(int i) => RawStyle.lerp(x[i], y[i], t);
    return KeycapThemeData(
      colors: KeycapColors.lerp(a.colors, b.colors, t),
      textTheme: KeycapTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: a._density == null && b._density == null
          ? null
          : RawDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      profile: KeycapProfile.lerp(a.profile, b.profile, t),
      legend: t < 0.5 ? a.legend : b.legend,
      finish: KeycapFinish.lerp(a.finish, b.finish, t),
      wellDepth: lerpDouble(a.wellDepth, b.wellDepth, t)!,
      strength: t < 0.5 ? a.strength : b.strength,
      halfDepth: lerpDouble(a.halfDepth, b.halfDepth, t)!,
      sockets: t < 0.5 ? a.sockets : b.sockets,
      tabTray: t < 0.5 ? a.tabTray : b.tabTray,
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
      animatedRowsStyle: at(62),
      arrivingTextStyle: at(63),
      codeBlockStyle: at(64),
      counterStyle: at(65),
      followEndStyle: at(66),
      soundBarsStyle: at(67),
      swapStyle: at(68),
      workMarkStyle: at(69),
      confirmStyle: at(70),
      mentionsStyle: at(71),
      imageViewerStyle: at(72),
      boardStyle: at(73),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other._density == _density &&
      other.device == device &&
      other.shapeScheme == shapeScheme &&
      other.profile == profile &&
      other.legend == legend &&
      other.finish == finish &&
      other.wellDepth == wellDepth &&
      other.strength == strength &&
      other.halfDepth == halfDepth &&
      other.sockets == sockets &&
      other.tabTray == tabTray &&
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
    _density,
    device,
    shapeScheme,
    profile,
    legend,
    finish,
    wellDepth,
    strength,
    halfDepth,
    sockets,
    tabTray,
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
      ..add(EnumProperty<KeycapDevice>('device', device, defaultValue: null))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<KeycapProfile>('profile', profile))
      ..add(EnumProperty<KeycapLegendPlacement>('legend', legend))
      ..add(DiagnosticsProperty<KeycapFinish>('finish', finish))
      ..add(
        DoubleProperty(
          'wellDepth',
          wellDepth,
          defaultValue: KeycapMetrics.plateDepth,
        ),
      )
      ..add(
        EnumProperty<KeycapStrength>(
          'strength',
          strength,
          defaultValue: KeycapStrength.full,
        ),
      )
      ..add(DoubleProperty('halfDepth', halfDepth, defaultValue: 0.45))
      ..add(FlagProperty('sockets', value: sockets, ifFalse: 'no sockets'))
      ..add(FlagProperty('tabTray', value: tabTray, ifTrue: 'tabs in a tray'))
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

/// Gives Keycap's theme to [child], with its text, icons and selection colours.
/// Put it once in the `builder` of the app.
///
/// ```dart
/// KeycapTheme(data: KeycapThemeData.dark(), child: const NotesHome())
/// ```
class KeycapTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const KeycapTheme({super.key, required this.data, required this.child});

  /// The theme.
  final KeycapThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  static final KeycapThemeData _fallback = KeycapThemeData.light();

  /// The theme above [context]; Keycap's light theme when there is none.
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
    Widget under = _InheritedKeycapTheme(
      theme: this,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          // What is made for a finger is as large to press with a mouse.
          targets: data.device == KeycapDevice.mobile
              ? data.tapTargets.copyWith(pointer: data.tapTargets.touch)
              : data.tapTargets,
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
    );
    return under;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<KeycapThemeData>('data', data));
  }
}

class _InheritedKeycapTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedKeycapTheme({required this.theme, required super.child});

  final KeycapTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      KeycapTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedKeycapTheme old) =>
      theme.data != old.theme.data;
}

/// A theme that changes to a new [data] slowly, as `AnimatedTheme` does. With
/// Reduce Motion it changes at once.
///
/// ```dart
/// AnimatedKeycapTheme(data: dark ? KeycapThemeData.dark() : KeycapThemeData.light(), child: page)
/// ```
class AnimatedKeycapTheme extends StatefulWidget {
  /// Gives [data] to [child], and changes slowly to a new one.
  const AnimatedKeycapTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme.
  final KeycapThemeData data;

  /// The widgets that use the theme.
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

/// Keycap's theme from a [BuildContext].
extension KeycapThemeContext on BuildContext {
  /// The theme at this context, as [KeycapTheme.of].
  KeycapThemeData get keycapTheme => KeycapTheme.of(this);
}
