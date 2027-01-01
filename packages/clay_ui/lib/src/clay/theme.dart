/// Claymorphism's theme: its colours, text styles, spacing, corners, depth,
/// motion and density, and a style for each component.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'device.dart';
import 'display.dart' show ClayTagTone;
import 'fonts.dart';
import 'merge.dart';
import 'shared/glyph_slot.dart';
import 'page_transitions.dart';

/// The style of a component, as `ButtonStyle` is in Material. For each
/// property, a component's own `style` comes first, then its style in
/// `ClayThemeData`, then Claymorphism's default.
///
/// A component uses `backgroundColor`, `foregroundColor`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`, unless its
/// `style` says otherwise. Surfaces have no outline of their own; `side` gives
/// them one.
///
/// ```dart
/// const ClayStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)))
/// ```
typedef ClayStyle = RawStyle;

/// How much space the controls take: a button is 48 high with
/// [RawDensity.standard], 44 with [RawDensity.comfortable] and 40 with
/// [RawDensity.compact]. By default it is compact on a desktop and standard on
/// a phone. The area that can be pressed stays large enough.
typedef ClayDensity = RawDensity;

/// The sizes of Claymorphism's components and pages. They can't be changed.
abstract final class ClayMetrics {
  /// The height of a button with [RawDensity.standard].
  static const double controlHeight = 48;

  /// The space between the edge of a field and its text. The label, the help
  /// text and the error text begin there too.
  static const double fieldInset = ClaySpacing.regular;

  /// The smallest height of a row in a list, with [RawDensity.standard].
  static const double rowHeight = 56;

  /// The largest width of a text to read or of a form. Set it as the
  /// [ClayScreen.maxWidth] of such a page.
  static const double readingWidth = 640;

  /// The largest width of the content of a page. The bar at the top and the
  /// footer have the same width.
  static const double pageWidth = 1080;

  /// The width of a window from which the bar at the bottom becomes a rail.
  static const double railBreakpoint = 600;

  /// The width of a window from which the rail becomes a sidebar.
  static const double sidebarBreakpoint = 1024;

  /// The width of the rail.
  static const double railWidth = 96;

  /// The width of the sidebar.
  static const double sidebarWidth = 264;
}

/// Claymorphism's distances, in steps of 4. [pageMargin] is the margin of a
/// page.
abstract final class ClaySpacing {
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

  /// 20.
  static const double roomy = 20;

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

/// How Claymorphism's components move, for [ClayThemeData.motion]: a spring for
/// each kind of change. If the user asks for less motion, the components follow
/// that. The `motion` in the style of a component comes before the value here.
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(motion: ClayMotion.off)
/// ```
@immutable
class ClayMotion with Diagnosticable {
  /// Claymorphism's motion, unless you give another.
  const ClayMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
    this.lift = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.slide = const RawMotion.spring(dampingRatio: 0.92, stiffness: 1800),
    this.color = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.panel = const RawMotion.spring(dampingRatio: 0.95, stiffness: 480),
  });

  /// Claymorphism's default motion.
  static const ClayMotion standard = ClayMotion();

  /// No motion: every change happens at once.
  static const ClayMotion off = ClayMotion(
    press: RawMotion.none,
    lift: RawMotion.none,
    slide: RawMotion.none,
    color: RawMotion.none,
    panel: RawMotion.none,
  );

  /// A press on a button.
  final RawMotion press;

  /// A component that rises, under the mouse or with the keyboard focus.
  final RawMotion lift;

  /// Something that moves to another place, such as the knob of a switch.
  final RawMotion slide;

  /// A change of colour, such as in a checkbox.
  final RawMotion color;

  /// A dialog, a sheet or a menu that opens.
  final RawMotion panel;

  /// [press] as a spring.
  ({double dampingRatio, double stiffness}) get pressSpring =>
      claySpringOf(press);

  /// [lift] as a spring.
  ({double dampingRatio, double stiffness}) get liftSpring =>
      claySpringOf(lift);

  /// [slide] as a spring.
  ({double dampingRatio, double stiffness}) get slideSpring =>
      claySpringOf(slide);

  /// [color] as a spring.
  ({double dampingRatio, double stiffness}) get colorSpring =>
      claySpringOf(color);

  /// [panel] as a spring.
  ({double dampingRatio, double stiffness}) get panelSpring =>
      claySpringOf(panel);

  /// A copy with the given values replaced.
  ClayMotion copyWith({
    RawMotion? press,
    RawMotion? lift,
    RawMotion? slide,
    RawMotion? color,
    RawMotion? panel,
  }) => ClayMotion(
    press: press ?? this.press,
    lift: lift ?? this.lift,
    slide: slide ?? this.slide,
    color: color ?? this.color,
    panel: panel ?? this.panel,
  );

  /// Between [a] and [b] at [t].
  static ClayMotion lerp(ClayMotion a, ClayMotion b, double t) {
    if (identical(a, b)) return a;
    if (t == 0) return a;
    if (t == 1) return b;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return ClayMotion(
      press: l(a.press, b.press),
      lift: l(a.lift, b.lift),
      slide: l(a.slide, b.slide),
      color: l(a.color, b.color),
      panel: l(a.panel, b.panel),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayMotion &&
      other.press == press &&
      other.lift == lift &&
      other.slide == slide &&
      other.color == color &&
      other.panel == panel;

  @override
  int get hashCode => Object.hash(press, lift, slide, color, panel);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('lift', lift))
      ..add(DiagnosticsProperty<RawMotion>('slide', slide))
      ..add(DiagnosticsProperty<RawMotion>('color', color))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel));
  }
}

/// The spring for [motion]. A motion with a duration becomes a spring that
/// stops in that time, and [RawMotion.none] one that stops at once.
({double dampingRatio, double stiffness}) claySpringOf(RawMotion motion) =>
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

/// A pastel colour, for a card, an icon or an avatar. Each has a light and a
/// dark version.
enum ClayTint {
  /// A warm orange.
  peach,

  /// A soft yellow.
  butter,

  /// A fresh green.
  mint,

  /// A clear blue.
  sky,

  /// A pale violet.
  lilac,

  /// A soft pink.
  rose,
}

// The six pastels in light mode: soft, light enough for dark words.
const _dayTints = {
  ClayTint.peach: Color(0xFFFFD9C6),
  ClayTint.butter: Color(0xFFFFE9A6),
  ClayTint.mint: Color(0xFFC8EFD9),
  ClayTint.sky: Color(0xFFCFE3FF),
  ClayTint.lilac: Color(0xFFE2D8FF),
  ClayTint.rose: Color(0xFFFFD4E1),
};

// The six pastels in dark mode: deep and saturated, for light words.
const _nightTints = {
  ClayTint.peach: Color(0xFF8E4A33),
  ClayTint.butter: Color(0xFF7A6118),
  ClayTint.mint: Color(0xFF22654F),
  ClayTint.sky: Color(0xFF2B4F86),
  ClayTint.lilac: Color(0xFF4D3E8C),
  ClayTint.rose: Color(0xFF833552),
};

/// Claymorphism's colours. [accent] is for the main button and for what is
/// chosen, [background] for the page, and [clay] for the raised surfaces on it.
///
/// [ClayThemeData.from] uses your own accent colour. To change single colours,
/// use [copyWith].
@immutable
class ClayColors with Diagnosticable {
  /// Colours with every value given.
  const ClayColors({
    required this.brightness,
    required this.background,
    required this.backgroundShade,
    required this.clay,
    required this.clayShade,
    required this.well,
    required this.text,
    required this.textSecondary,
    required this.textDisabled,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.danger,
    required this.onDanger,
    required this.dangerText,
    required this.success,
    required this.focus,
    required this.inverse,
    required this.onInverse,
    required this.scrim,
    required this.light,
    required this.tints,
    this.paletteTint = ClayTint.lilac,
    Color? chosenTextSecondary,
    Color? risenTextSecondary,
    Color? textQuiet,
    Color? wellAccentText,
    Map<ClayTagTone, Color>? tagTextColors,
  }) : // The tones Clay's palettes set for what they sit on; null falls back
       // to the base colour (see each getter).
       // ignore: prefer_initializing_formals
       _chosenInkSecondary = chosenTextSecondary,
       // ignore: prefer_initializing_formals
       _risenInkSecondary = risenTextSecondary,
       // ignore: prefer_initializing_formals
       _inkQuiet = textQuiet,
       // ignore: prefer_initializing_formals
       _wellAccentInk = wellAccentText,
       // ignore: prefer_initializing_formals
       _tagInks = tagTextColors;

  /// The colours for light mode: white surfaces on pale lilac, with a coral
  /// accent.
  const ClayColors.light()
    : brightness = Brightness.light,
      background = const Color(0xFFECEAF6),
      backgroundShade = const Color(0xFF6B5FA8),
      clay = const Color(0xFFFBFAFF),
      clayShade = const Color(0xFF7A6EB8),
      well = const Color(0xFFE1DEF0),
      text = const Color(0xFF2A2440),
      textSecondary = const Color(0xFF5E5878),
      textDisabled = const Color(0xFF89869C),
      accent = const Color(0xFFFF7A5C),
      onAccent = const Color(0xFF2B1630),
      accentText = const Color(0xFFB53A1C),
      danger = const Color(0xFFF0577F),
      onDanger = const Color(0xFF2B0E16),
      dangerText = const Color(0xFFB4213C),
      success = const Color(0xFF2E7D5B),
      focus = const Color(0xFFFF7A5C),
      inverse = const Color(0xFF2E2848),
      onInverse = const Color(0xFFF6F4FF),
      scrim = const Color(0x592A2440),
      light = const Color(0xFFFFFFFF),
      tints = _dayTints,
      paletteTint = ClayTint.lilac,
      _chosenInkSecondary = null,
      _risenInkSecondary = null,
      _inkQuiet = const Color(0xFF88859B),
      _wellAccentInk = const Color(0xFFB3391B),
      _tagInks = const {
        ClayTagTone.neutral: Color(0xFF544E6E),
        ClayTagTone.accent: Color(0xFF9B280A),
        ClayTagTone.danger: Color(0xFF790020),
      };

  /// The colours for dark mode.
  const ClayColors.dark()
    : brightness = Brightness.dark,
      background = const Color(0xFF17142A),
      backgroundShade = const Color(0xFF05030D),
      clay = const Color(0xFF29243F),
      clayShade = const Color(0xFF0B0818),
      well = const Color(0xFF100E1F),
      text = const Color(0xFFF3F0FF),
      textSecondary = const Color(0xFFB9B3D6),
      textDisabled = const Color(0xFF6E6889),
      accent = const Color(0xFFF2785A),
      onAccent = const Color(0xFF240F14),
      accentText = const Color(0xFFFF9C82),
      danger = const Color(0xFFE85C76),
      onDanger = const Color(0xFF22080F),
      dangerText = const Color(0xFFFF8FA3),
      success = const Color(0xFFB5E6A0),
      focus = const Color(0xFFFF9C82),
      inverse = const Color(0xFFEDEAFB),
      onInverse = const Color(0xFF221D36),
      scrim = const Color(0x99050310),
      light = const Color(0xFFFFFFFF),
      tints = _nightTints,
      paletteTint = ClayTint.lilac,
      _chosenInkSecondary = const Color(0xFFCEC8EB),
      _risenInkSecondary = const Color(0xFFC6BFE3),
      _inkQuiet = const Color(0xFF736C8E),
      _wellAccentInk = null,
      _tagInks = const {ClayTagTone.danger: Color(0xFFFFD3D8)};

  /// Light or dark.
  final Brightness brightness;

  /// The background of a page.
  final Color background;

  /// The colour of shadows on the [background].
  final Color backgroundShade;

  /// The colour of raised surfaces, such as buttons, cards and menus.
  final Color clay;

  /// The colour of the shadows of [clay].
  final Color clayShade;

  /// The colour of recessed surfaces, such as fields and tracks.
  final Color well;

  /// Text and icons.
  final Color text;

  /// Less important text, such as a subtitle, a help text or a caption.
  final Color textSecondary;

  /// Text and icons of a disabled component.
  final Color textDisabled;

  /// The accent colour: the main button and what is chosen.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Text in the accent colour, such as a link.
  final Color accentText;

  /// The surface of a button that destroys something.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// Text about an error, or for an action that destroys something.
  final Color dangerText;

  /// Text and icons for something that is done or going well.
  final Color success;

  /// The light round a component with the keyboard focus.
  final Color focus;

  /// The surface of a tooltip and of the values that a chart shows for a picked
  /// point.
  final Color inverse;

  /// Text on [inverse].
  final Color onInverse;

  /// The colour over a page behind a dialog or a sheet.
  final Color scrim;

  /// The light at the edge of a raised surface.
  final Color light;

  /// The pastel colours.
  final Map<ClayTint, Color> tints;

  /// The pastel colour that goes with the accent colour. A [ClayIconTile]
  /// without a colour of its own has it.
  final ClayTint paletteTint;

  /// Less important text on a chosen row; [textSecondary] if none is given.
  Color get chosenTextSecondary => _chosenInkSecondary ?? textSecondary;

  final Color? _chosenInkSecondary;

  /// Less important text on a surface in the colour [risen]; [textSecondary] if
  /// none is given.
  Color get risenTextSecondary => _risenInkSecondary ?? textSecondary;

  final Color? _risenInkSecondary;

  /// Text that is even less important than [textSecondary], such as a day of
  /// another month; [textDisabled] if none is given.
  Color get textQuiet => _inkQuiet ?? textDisabled;

  final Color? _inkQuiet;

  /// Text in the accent colour on a recessed surface; [accentText] if none is
  /// given.
  Color get wellAccentText => _wellAccentInk ?? accentText;

  final Color? _wellAccentInk;

  /// The text of a [ClayTag], for each of its tones.
  Map<ClayTagTone, Color> get tagTextColors => {
    ClayTagTone.neutral: textSecondary,
    ClayTagTone.accent: accentText,
    ClayTagTone.success: text,
    ClayTagTone.danger: dangerText,
    ...?_tagInks,
  };

  final Map<ClayTagTone, Color>? _tagInks;

  /// The pastel colour [tint].
  Color tint(ClayTint tint) => tints[tint]!;

  /// The surface of a chosen option, such as in a segmented button, in tabs or
  /// in a sidebar.
  Color get risen =>
      brightness == Brightness.dark ? Color.lerp(clay, text, 0.20)! : clay;

  /// The knob of a switch or a slider.
  Color get knob =>
      brightness == Brightness.dark ? Color.lerp(clay, text, 0.85)! : clay;

  /// The knob of a disabled switch or slider.
  Color get knobDisabled => Color.lerp(clay, knob, 0.5)!;

  /// The track of a switch that is off, and the edge of an empty checkbox.
  Color get track =>
      Color.lerp(well, text, brightness == Brightness.dark ? 0.45 : 0.44)!;

  /// The track of a disabled switch or slider.
  Color get trackOff => Color.lerp(well, track, 0.3)!;

  /// The colour for text and icons on [fill]: a dark or a light one, whichever
  /// can be read better.
  Color onColor(Color fill) {
    final dark = brightness == Brightness.dark ? onInverse : text;
    final pale = brightness == Brightness.dark ? text : onInverse;
    return RawPalette.contrastRatio(dark, fill) >=
            RawPalette.contrastRatio(pale, fill)
        ? dark
        : pale;
  }

  /// The colour of the shadows of a surface in [fill].
  Color shadeOf(Color fill) {
    if (fill == clay) return clayShade;
    if (fill == well || fill == background) return backgroundShade;
    final hsl = HSLColor.fromColor(fill);
    if (hsl.saturation < 0.12) {
      return HSLColor.fromColor(clayShade)
          .withLightness(
            brightness == Brightness.dark
                ? 0.04
                : (hsl.lightness * 0.5).clamp(0.2, 0.5),
          )
          .toColor();
    }
    if (_neutralShade(fill) case final shade?) return shade;
    if (brightness == Brightness.dark) {
      return hsl
          .withLightness((hsl.lightness * 0.28).clamp(0.02, 0.12))
          .withSaturation(math.min(1, hsl.saturation + 0.1))
          .toColor();
    }
    return hsl
        .withLightness((hsl.lightness * 0.62).clamp(0.22, 0.56))
        .withSaturation(math.min(1, hsl.saturation * 0.9 + 0.18))
        .toColor();
  }

  // The shade of a light neutral that lies between [clay], [background] and
  // [well], or a hair beside; null where [fill] has a hue of its own. So near
  // white a trace of lilac counts as saturated, and its own hue made richer
  // would be a violet.
  Color? _neutralShade(Color fill) {
    if (brightness == Brightness.dark) return null;
    for (final (from, to, shade) in [
      (clay, background, clayShade),
      (background, well, backgroundShade),
    ]) {
      final r = to.r - from.r, g = to.g - from.g, b = to.b - from.b;
      final length = r * r + g * g + b * b;
      final along =
          (fill.r - from.r) * r + (fill.g - from.g) * g + (fill.b - from.b) * b;
      final t = length == 0 ? 0.0 : (along / length).clamp(0.0, 1.0);
      final near = Color.lerp(from, to, t)!;
      final apart = [
        (fill.r - near.r).abs(),
        (fill.g - near.g).abs(),
        (fill.b - near.b).abs(),
      ].reduce(math.max);
      if (apart <= 0.02) return Color.lerp(shade, backgroundShade, t);
    }
    return null;
  }

  /// A copy with the given colours replaced.
  ClayColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? backgroundShade,
    Color? clay,
    Color? clayShade,
    Color? well,
    Color? text,
    Color? textSecondary,
    Color? textDisabled,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? danger,
    Color? onDanger,
    Color? dangerText,
    Color? success,
    Color? focus,
    Color? inverse,
    Color? onInverse,
    Color? scrim,
    Color? light,
    Map<ClayTint, Color>? tints,
    ClayTint? paletteTint,
    Color? chosenTextSecondary,
    Color? risenTextSecondary,
    Color? textQuiet,
    Color? wellAccentText,
    Map<ClayTagTone, Color>? tagTextColors,
  }) => ClayColors(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    backgroundShade: backgroundShade ?? this.backgroundShade,
    clay: clay ?? this.clay,
    clayShade: clayShade ?? this.clayShade,
    well: well ?? this.well,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textDisabled: textDisabled ?? this.textDisabled,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentText: accentText ?? this.accentText,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerText: dangerText ?? this.dangerText,
    success: success ?? this.success,
    focus: focus ?? this.focus,
    inverse: inverse ?? this.inverse,
    onInverse: onInverse ?? this.onInverse,
    scrim: scrim ?? this.scrim,
    light: light ?? this.light,
    tints: tints ?? this.tints,
    paletteTint: paletteTint ?? this.paletteTint,
    // A tone Clay's palettes set for what it sits on goes with a change to
    // either: the new colours are then used as given.
    chosenTextSecondary:
        chosenTextSecondary ??
        (_none([brightness, textSecondary, clay, text, accent])
            ? _chosenInkSecondary
            : null),
    risenTextSecondary:
        risenTextSecondary ??
        (_none([brightness, textSecondary, clay, text])
            ? _risenInkSecondary
            : null),
    textQuiet:
        textQuiet ??
        (_none([brightness, textDisabled, clay, background])
            ? _inkQuiet
            : null),
    wellAccentText:
        wellAccentText ??
        (_none([brightness, accentText, well]) ? _wellAccentInk : null),
    tagTextColors:
        tagTextColors ??
        (_none([
              brightness,
              text,
              textSecondary,
              accentText,
              dangerText,
              accent,
              success,
              danger,
              well,
            ])
            ? _tagInks
            : null),
  );

  static bool _none(List<Object?> given) => given.every((v) => v == null);

  List<Color> get _all => [
    background,
    backgroundShade,
    clay,
    clayShade,
    well,
    text,
    textSecondary,
    textDisabled,
    accent,
    onAccent,
    accentText,
    danger,
    onDanger,
    dangerText,
    success,
    focus,
    inverse,
    onInverse,
    scrim,
    light,
  ];

  static const List<String> _names = [
    'ground',
    'groundShade',
    'clay',
    'clayShade',
    'well',
    'ink',
    'inkSecondary',
    'inkDisabled',
    'accent',
    'onAccent',
    'accentInk',
    'danger',
    'onDanger',
    'dangerInk',
    'success',
    'focus',
    'inverse',
    'onInverse',
    'scrim',
    'light',
  ];

  /// Between [a] and [b] at [t].
  static ClayColors lerp(ClayColors a, ClayColors b, double t) {
    if (identical(a, b)) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return ClayColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: l(a.background, b.background),
      backgroundShade: l(a.backgroundShade, b.backgroundShade),
      clay: l(a.clay, b.clay),
      clayShade: l(a.clayShade, b.clayShade),
      well: l(a.well, b.well),
      text: l(a.text, b.text),
      textSecondary: l(a.textSecondary, b.textSecondary),
      textDisabled: l(a.textDisabled, b.textDisabled),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      accentText: l(a.accentText, b.accentText),
      danger: l(a.danger, b.danger),
      onDanger: l(a.onDanger, b.onDanger),
      dangerText: l(a.dangerText, b.dangerText),
      success: l(a.success, b.success),
      focus: l(a.focus, b.focus),
      inverse: l(a.inverse, b.inverse),
      onInverse: l(a.onInverse, b.onInverse),
      scrim: l(a.scrim, b.scrim),
      light: l(a.light, b.light),
      tints: {
        for (final tint in ClayTint.values)
          tint: l(a.tints[tint]!, b.tints[tint]!),
      },
      paletteTint: t < 0.5 ? a.paletteTint : b.paletteTint,
      chosenTextSecondary: l(a.chosenTextSecondary, b.chosenTextSecondary),
      risenTextSecondary: l(a.risenTextSecondary, b.risenTextSecondary),
      textQuiet: l(a.textQuiet, b.textQuiet),
      wellAccentText: l(a.wellAccentText, b.wellAccentText),
      tagTextColors: {
        for (final tone in ClayTagTone.values)
          tone: l(a.tagTextColors[tone]!, b.tagTextColors[tone]!),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all) &&
      mapEquals(other.tints, tints) &&
      other.paletteTint == paletteTint &&
      listEquals(other._tones, _tones);

  // The tones Clay's palettes set for what they sit on, as drawn.
  List<Color> get _tones => [
    chosenTextSecondary,
    risenTextSecondary,
    textQuiet,
    wellAccentText,
    for (final tone in ClayTagTone.values) tagTextColors[tone]!,
  ];

  @override
  int get hashCode => Object.hash(
    brightness,
    Object.hashAll(_all),
    Object.hashAll(tints.values),
    paletteTint,
    Object.hashAll(_tones),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    for (final (i, c) in _all.indexed) {
      properties.add(ColorProperty(_names[i], c));
    }
    properties
      ..add(EnumProperty<ClayTint>('paletteTint', paletteTint))
      ..add(ColorProperty('chosenInkSecondary', chosenTextSecondary))
      ..add(ColorProperty('risenInkSecondary', risenTextSecondary))
      ..add(ColorProperty('inkQuiet', textQuiet))
      ..add(ColorProperty('wellAccentInk', wellAccentText));
    for (final tone in ClayTagTone.values) {
      properties.add(
        ColorProperty('tagInks.${tone.name}', tagTextColors[tone]),
      );
    }
  }
}

/// Claymorphism's text styles, all in one font, Rubik.
@immutable
class ClayTextTheme with Diagnosticable {
  /// Text styles with each one given; [ClayTextTheme.from] makes them all.
  const ClayTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.caption,
  });

  /// Claymorphism's text styles in [typeface] and in two colours. For languages
  /// that the font doesn't have, set the `fallback` of the [typeface].
  factory ClayTextTheme.from({
    required Color color,
    required Color secondaryColor,
    RawTypeface typeface = ClayThemeData.rubik,
  }) {
    TextStyle s(double size, double height, FontWeight weight, Color colour) =>
        TextStyle(
          // The package's name prefixes the face by hand
          // (RawTypeface.fontFamily): TextStyle.package would prefix the
          // app's fallback faces too.
          fontFamily: typeface.fontFamily,
          fontFamilyFallback: rawWithKeySigns(
            typeface.fallback.isEmpty ? null : typeface.fallback,
          ),
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          fontVariations: clayWeight(weight),
          color: colour,
          leadingDistribution: TextLeadingDistribution.even,
          decoration: TextDecoration.none,
        );
    return ClayTextTheme(
      display: s(32, 40, FontWeight.w700, color),
      headline: s(24, 30, FontWeight.w600, color),
      title: s(18, 24, FontWeight.w600, color),
      body: s(16, 24, FontWeight.w400, color),
      label: s(16, 20, FontWeight.w500, color),
      secondary: s(14, 20, FontWeight.w400, secondaryColor),
      caption: s(12, 16, FontWeight.w500, secondaryColor),
    );
  }

  /// A large number, or the title of a start page: 32.
  final TextStyle display;

  /// The title of a page: 24.
  final TextStyle headline;

  /// The title of a card or a dialog: 18.
  final TextStyle title;

  /// Text to read: 16.
  final TextStyle body;

  /// The label of a button, a tab or a field: 16.
  final TextStyle label;

  /// Less important text, such as a subtitle or a help text: 14.
  final TextStyle secondary;

  /// A caption: 12.
  final TextStyle caption;

  /// A copy with the given values replaced.
  ClayTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? secondary,
    TextStyle? caption,
  }) => ClayTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    secondary: secondary ?? this.secondary,
    caption: caption ?? this.caption,
  );

  /// These styles in another font, [typeface].
  ClayTextTheme inTypeface(RawTypeface typeface) {
    TextStyle f(TextStyle s) => TextStyle(
      inherit: s.inherit,
      color: s.color,
      fontSize: s.fontSize,
      fontWeight: s.fontWeight,
      fontStyle: s.fontStyle,
      letterSpacing: s.letterSpacing,
      wordSpacing: s.wordSpacing,
      height: s.height,
      leadingDistribution: s.leadingDistribution,
      decoration: s.decoration,
      fontFeatures: s.fontFeatures,
      fontVariations: s.fontVariations,
      fontFamily: typeface.fontFamily,
      fontFamilyFallback: rawWithKeySigns(
        typeface.fallback.isEmpty ? null : typeface.fallback,
      ),
    );
    final set = f(body);
    if (body.fontFamily == set.fontFamily &&
        listEquals(body.fontFamilyFallback, set.fontFamilyFallback)) {
      return this;
    }
    return ClayTextTheme(
      display: f(display),
      headline: f(headline),
      title: f(title),
      body: f(body),
      label: f(label),
      secondary: f(secondary),
      caption: f(caption),
    );
  }

  List<TextStyle> get _all => [
    display,
    headline,
    title,
    body,
    label,
    secondary,
    caption,
  ];

  /// Between [a] and [b] at [t].
  static ClayTextTheme lerp(ClayTextTheme a, ClayTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return ClayTextTheme(
      display: l(a.display, b.display),
      headline: l(a.headline, b.headline),
      title: l(a.title, b.title),
      body: l(a.body, b.body),
      label: l(a.label, b.label),
      secondary: l(a.secondary, b.secondary),
      caption: l(a.caption, b.caption),
    );
  }

  /// These styles with the text colours of [to] in place of those of [from].
  /// Other colours, the sizes and the fonts stay.
  ClayTextTheme _recoloured(ClayColors from, ClayColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.text && !(quiet && c == from.textSecondary) =>
            style.copyWith(color: to.text),
          final c when c == from.textSecondary => style.copyWith(
            color: to.textSecondary,
          ),
          _ => style,
        };
    return ClayTextTheme(
      display: on(display),
      headline: on(headline),
      title: on(title),
      body: on(body),
      label: on(label),
      secondary: on(secondary, quiet: true),
      caption: on(caption, quiet: true),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const names = [
      'display',
      'headline',
      'title',
      'body',
      'label',
      'secondary',
      'caption',
    ];
    for (final (i, s) in _all.indexed) {
      properties.add(DiagnosticsProperty<TextStyle>(names[i], s));
    }
  }
}

/// How strong and how soft the light and the shadows of all surfaces are, for
/// [ClayThemeData.relief]. 1 is the default of each value. How far the surfaces
/// are raised is `depth` in [ClayThemeData.shapeScheme].
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(relief: const ClayRelief(light: 1.2, shadow: 0.6))
/// ```
@immutable
class ClayRelief with Diagnosticable {
  /// A relief with the given values.
  const ClayRelief({
    this.light = 1,
    this.shade = 1,
    this.shadow = 1,
    this.softness = 1,
    this.edgeSoftness,
  });

  /// Claymorphism's default relief.
  static const ClayRelief standard = ClayRelief();

  /// How strong the light at the edge of a surface is.
  final double light;

  /// How strong the shadow inside the edge of a surface is.
  final double shade;

  /// How strong the shadow below a raised surface is.
  final double shadow;

  /// How soft the light and the shadows are: sharper below 1, and softer above
  /// it.
  final double softness;

  /// How soft the light and the shadow inside the edge are; 0 makes sharp
  /// lines. Null uses [softness].
  final double? edgeSoftness;

  /// A copy with the given values replaced.
  ClayRelief copyWith({
    double? light,
    double? shade,
    double? shadow,
    double? softness,
    double? edgeSoftness,
  }) => ClayRelief(
    light: light ?? this.light,
    shade: shade ?? this.shade,
    shadow: shadow ?? this.shadow,
    softness: softness ?? this.softness,
    edgeSoftness: edgeSoftness ?? this.edgeSoftness,
  );

  /// Between [a] and [b] at [t].
  static ClayRelief lerp(ClayRelief a, ClayRelief b, double t) {
    if (identical(a, b)) return a;
    // An app can supply an unbounded relief factor.
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    return ClayRelief(
      light: l(a.light, b.light),
      shade: l(a.shade, b.shade),
      shadow: l(a.shadow, b.shadow),
      softness: l(a.softness, b.softness),
      edgeSoftness: a.edgeSoftness == null && b.edgeSoftness == null
          ? null
          : l(a.edgeSoftness ?? a.softness, b.edgeSoftness ?? b.softness),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayRelief &&
      other.light == light &&
      other.shade == shade &&
      other.shadow == shadow &&
      other.softness == softness &&
      other.edgeSoftness == edgeSoftness;

  @override
  int get hashCode => Object.hash(light, shade, shadow, softness, edgeSoftness);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('light', light, defaultValue: 1.0))
      ..add(DoubleProperty('shade', shade, defaultValue: 1.0))
      ..add(DoubleProperty('shadow', shadow, defaultValue: 1.0))
      ..add(DoubleProperty('softness', softness, defaultValue: 1.0))
      ..add(DoubleProperty('edgeSoftness', edgeSoftness, defaultValue: null));
  }
}

/// How much a surface shines.
enum ClaySheenKind {
  /// Not at all.
  matte,

  /// A little; the default.
  satin,

  /// Strongly, with a bright line across the light side.
  gloss,
}

/// How much all surfaces shine, for [ClayThemeData.sheen].
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 0.8))
/// ```
@immutable
class ClaySheen with Diagnosticable {
  /// A sheen of [kind].
  const ClaySheen({this.kind = ClaySheenKind.satin, this.strength = 0.6});

  /// Surfaces that don't shine.
  static const ClaySheen matte = ClaySheen(kind: ClaySheenKind.matte);

  /// Surfaces that shine a little; the default.
  static const ClaySheen satin = ClaySheen();

  /// Surfaces that shine strongly.
  static const ClaySheen gloss = ClaySheen(kind: ClaySheenKind.gloss);

  /// How much they shine.
  final ClaySheenKind kind;

  /// How bright the line of a [gloss] is, from 0 to 1.
  final double strength;

  /// A copy with the given values replaced.
  ClaySheen copyWith({ClaySheenKind? kind, double? strength}) =>
      ClaySheen(kind: kind ?? this.kind, strength: strength ?? this.strength);

  /// Between [a] and [b] at [t]. The [kind] changes in the middle.
  static ClaySheen lerp(ClaySheen a, ClaySheen b, double t) {
    if (identical(a, b)) return a;
    return ClaySheen(
      kind: t < 0.5 ? a.kind : b.kind,
      strength: a.strength + (b.strength - a.strength) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClaySheen && other.kind == kind && other.strength == strength;

  @override
  int get hashCode => Object.hash(kind, strength);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ClaySheenKind>('kind', kind))
      ..add(DoubleProperty('strength', strength));
  }
}

/// The colour of the shadows below raised surfaces, for
/// [ClayThemeData.shadowTint].
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(shadowTint: const ClayShadowTint.color(Color(0xFF7C4DFF)))
/// ```
@immutable
class ClayShadowTint with Diagnosticable {
  /// Shadows in [color]. They stay as transparent as usual.
  const ClayShadowTint.color(Color this.color) : _neutral = false;

  const ClayShadowTint._(this.color, this._neutral);

  /// Shadows in a darker shade of the surface's own colour; the default.
  static const ClayShadowTint ofFill = ClayShadowTint._(null, false);

  /// Grey shadows.
  static const ClayShadowTint neutral = ClayShadowTint._(null, true);

  /// The colour; null for [ofFill] and [neutral].
  final Color? color;

  final bool _neutral;

  /// The colour of the shadow for a surface whose own shadow colour is [shade].
  Color of(Color shade) {
    if (color case final c?) return c.withValues(alpha: shade.a);
    if (!_neutral) return shade;
    return HSLColor.fromColor(shade).withSaturation(0).toColor();
  }

  /// Between [a] and [b] at [t]. Only two given colours are mixed; anything
  /// else changes in the middle.
  static ClayShadowTint lerp(ClayShadowTint a, ClayShadowTint b, double t) {
    if (identical(a, b)) return a;
    if (a.color != null && b.color != null) {
      return ClayShadowTint.color(Color.lerp(a.color, b.color, t)!);
    }
    return t < 0.5 ? a : b;
  }

  @override
  bool operator ==(Object other) =>
      other is ClayShadowTint &&
      other.color == color &&
      other._neutral == _neutral;

  @override
  int get hashCode => Object.hash(color, _neutral);

  @override
  String toStringShort() => color != null
      ? 'ClayShadowTint.color'
      : (_neutral ? 'ClayShadowTint.neutral' : 'ClayShadowTint.ofFill');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color, defaultValue: null));
  }
}

/// Where the light on all surfaces comes from, for [ClayThemeData.light]. It
/// decides which edges are light and which are dark. The shadow of a surface is
/// always below it.
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(light: ClayLight.angle(-math.pi / 6))
/// ```
@immutable
class ClayLight with Diagnosticable {
  /// Light from [direction]. The centre counts as the top.
  const ClayLight(this.direction);

  /// Light from an angle in radians, clockwise from the top. In a right-to-left
  /// language it is mirrored.
  ClayLight.angle(double radians)
    : direction = AlignmentDirectional(math.sin(radians), -math.cos(radians));

  /// Light from the top at the start; the default.
  static const ClayLight topStart = ClayLight(AlignmentDirectional.topStart);

  /// Light from the top.
  static const ClayLight top = ClayLight(Alignment.topCenter);

  /// Light from the top at the end.
  static const ClayLight topEnd = ClayLight(AlignmentDirectional.topEnd);

  /// Where the light comes from.
  final AlignmentGeometry direction;

  /// Between [a] and [b] at [t].
  static ClayLight lerp(ClayLight a, ClayLight b, double t) {
    if (a == b || t == 0) return a;
    if (t == 1) return b;
    return ClayLight(AlignmentGeometry.lerp(a.direction, b.direction, t)!);
  }

  @override
  bool operator ==(Object other) =>
      other is ClayLight && other.direction == direction;

  @override
  int get hashCode => direction.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>('direction', direction),
    );
  }
}

/// What a raised surface does when it is pressed, for [ClayThemeData.press].
enum ClayPress {
  /// It is pressed in; the default.
  sink,

  /// It gets a little smaller.
  squash,

  /// It doesn't move; only its colours change.
  none,
}

/// Claymorphism's theme: the colours, the text styles, the density, the
/// corners, how the surfaces are drawn, and a style for each component.
///
/// [ClayThemeData.light] and [ClayThemeData.dark] are Claymorphism's own.
/// [ClayThemeData.from] uses your own accent colour.
@immutable
class ClayThemeData with Diagnosticable {
  /// A theme with the given values. What isn't given is Claymorphism's own, in
  /// light mode; without a [density], the platform decides it.
  ClayThemeData({
    ClayColors? colors,
    ClayTextTheme? textTheme,
    this._density,
    this.device,
    RawShapeScheme? shapeScheme,
    this.typeface = rubik,
    this.glyphs = lucide,
    this.motion = ClayMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.tapTargets = RawTapTargets.fallback,
    this.relief = ClayRelief.standard,
    this.sheen = ClaySheen.satin,
    this.shadowTint = ClayShadowTint.ofFill,
    this.light = ClayLight.topStart,
    this.press = ClayPress.sink,
    this.edge = BorderSide.none,
    this.merges = const ClayMerges(),
    this.buttonStyle,
    this.filledButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.segmentedButtonStyle,
    this.chipStyle,
    this.listTileStyle,
    this.groupStyle,
    this.cardStyle,
    this.sectionHeaderStyle,
    this.tabBarStyle,
    this.topBarStyle,
    this.navigationBarStyle,
    this.navigationRailStyle,
    this.sidebarStyle,
    this.dialogStyle,
    this.sheetStyle,
    this.menuStyle,
    this.toastStyle,
    this.progressStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.searchFieldStyle,
    this.inputGroupStyle,
    this.otpFieldStyle,
    this.numberFieldStyle,
    this.comboboxStyle,
    this.tagInputStyle,
    this.sliderStyle,
    this.ratingStyle,
    this.fileDropStyle,
    this.calendarStyle,
    this.timeFieldStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.dataTableStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.treeStyle,
    this.iconTileStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.timelineStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.tagStyle,
    this.meterStyle,
    this.bannerStyle,
    this.stateViewStyle,
    this.lineChartStyle,
    this.areaChartStyle,
    this.barChartStyle,
    this.pieChartStyle,
    this.sparklineStyle,
    this.datePickerStyle,
    this.dateRangePickerStyle,
    this.wheelPickerStyle,
    this.timePickerStyle,
    this.colorPickerStyle,
    this.carouselStyle,
    this.reorderableListStyle,
    this.swipeRowStyle,
    this.pullToRefreshStyle,
    this.descriptionListStyle,
    this.avatarGroupStyle,
    this.mediaStyle,
    this.skeletonStyle,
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
    this.formFieldStyle,
    this.spinnerStyle,
    this.grooveStyle,
    this.scaffoldStyle,
    this.contextMenuStyle,
    this.fieldLabelStyle,
    this.fieldMessageStyle,
  }) : colors = colors ?? const ClayColors.light(),
       textTheme =
           textTheme ??
           ClayTextTheme.from(
             color: (colors ?? const ClayColors.light()).text,
             secondaryColor: (colors ?? const ClayColors.light()).textSecondary,
             typeface: typeface,
           ),
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Claymorphism's theme for light mode, in [typeface] if you give one.
  factory ClayThemeData.light({
    ClayDensity? density,
    ClayDevice? device,
    RawTypeface typeface = rubik,
  }) => _of(const ClayColors.light(), density, device, typeface);

  /// Claymorphism's theme for dark mode, in [typeface] if you give one.
  factory ClayThemeData.dark({
    ClayDensity? density,
    ClayDevice? device,
    RawTypeface typeface = rubik,
  }) => _of(const ClayColors.dark(), density, device, typeface);

  /// Claymorphism's theme for [brightness].
  factory ClayThemeData.clay(
    Brightness brightness, {
    ClayDensity? density,
    ClayDevice? device,
    RawTypeface typeface = rubik,
  }) => brightness == Brightness.dark
      ? ClayThemeData.dark(density: density, device: device, typeface: typeface)
      : ClayThemeData.light(
          density: density,
          device: device,
          typeface: typeface,
        );

  // A preset's colours, set in [typeface].
  static ClayThemeData _of(
    ClayColors colors,
    ClayDensity? density,
    ClayDevice? device,
    RawTypeface typeface,
  ) => ClayThemeData(
    colors: colors,
    typeface: typeface,
    density: density,
    device: device,
  );

  /// Claymorphism with your own [accent] colour, and with your own font if you
  /// give a [typeface]. The accent colour is used as given; the text on it is
  /// dark or light, whichever can be read better.
  ///
  /// To change the background and other colours too, use [ClayColors.copyWith].
  ///
  /// ```dart
  /// ClayThemeData.from(accent: const Color(0xFF4F7BF7), brightness: Brightness.light)
  /// ```
  factory ClayThemeData.from({
    required Color accent,
    Brightness brightness = Brightness.light,
    RawTypeface typeface = rubik,
    ClayDensity? density,
    ClayDevice? device,
  }) {
    final base = brightness == Brightness.dark
        ? const ClayColors.dark()
        : const ClayColors.light();
    // The accent is drawn as given; its words are the ink or the ground's
    // opposite, whichever stands further from it. Its text ink: its hue at
    // the tone of Clay's own accent ink; its focus glow, a light: its hue at
    // the tone of Clay's own glow.
    final ink = RawHct.fromColor(accent)
        .withTone(RawHct.fromColor(base.accentText).tone)
        .toColor();
    final glow = RawHct.fromColor(accent)
        .withTone(RawHct.fromColor(base.focus).tone)
        .toColor();
    final colors = base.copyWith(
      accent: accent,
      onAccent: base.onColor(accent),
      accentText: ink,
      focus: glow,
      paletteTint: _nearestTint(accent),
    );
    return ClayThemeData(
      colors: colors,
      typeface: typeface,
      density: density,
      device: device,
    );
  }

  // The pastel whose hue stands nearest [accent]'s, round the colour wheel:
  // a brand's own palette's tiles follow its key.
  static ClayTint _nearestTint(Color accent) {
    final hue = HSVColor.fromColor(accent).hue;
    double apart(ClayTint tint) {
      final d = (HSVColor.fromColor(_dayTints[tint]!).hue - hue).abs() % 360;
      return math.min(d, 360 - d);
    }

    return ClayTint.values.reduce((a, b) => apart(b) < apart(a) ? b : a);
  }

  /// Claymorphism's own palette, for a list to choose from. Put
  /// [RawNamedPalette]s of your own beside it, and show each with a
  /// [ClayPaletteSwatch]. [ClayApp.palette] or [ClayHost.palette] takes the
  /// chosen one.
  ///
  /// ```dart
  /// ClayApp(palette: ClayThemeData.defaultPalette, home: const Text('Shelf'))
  /// ```
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'clay',
    label: 'Clay',
    swatches: [Color(0xFFFF7A5C), Color(0xFFECEAF6)],
    darkSwatches: [Color(0xFFF2785A), Color(0xFF17142A)],
  );

  /// The theme of a [palette], such as [defaultPalette], for [brightness]. For
  /// a palette of your own, its first colour becomes the accent colour. To
  /// choose every colour, give [ClayThemeData.new] your own [ClayColors].
  factory ClayThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    ClayDensity? density,
    ClayDevice? device,
    RawTypeface typeface = rubik,
  }) {
    if (palette == defaultPalette) {
      return ClayThemeData.clay(
        brightness,
        density: density,
        device: device,
        typeface: typeface,
      );
    }
    return ClayThemeData.from(
      accent: palette.swatchesFor(brightness).first,
      brightness: brightness,
      typeface: typeface,
      density: density,
      device: device,
    );
  }

  /// The colours.
  final ClayColors colors;

  /// The text styles.
  final ClayTextTheme textTheme;

  /// How much space the controls take. By default they are smaller on a desktop
  /// than on a phone.
  ClayDensity get density =>
      _density ?? device?.density ?? ClayDensity.adaptivePlatformDensity;
  final ClayDensity? _density;

  /// The device that the components are made for: [ClayDevice.desktop] or
  /// [ClayDevice.mobile]. When null, it is the one that the app runs on.
  final ClayDevice? device;

  /// The corner radii of all components, and how far the surfaces are raised
  /// (`depth`); [defaultShapeScheme] by default. Each step is for a group of
  /// components:
  ///
  /// - `extraSmall`: the bars of a chart
  /// - `small`: checkboxes and tags
  /// - `medium`: buttons and fields
  /// - `large`: groups, cards and menus
  /// - `extraLarge`: dialogs and sheets
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(depth: 1.25))
  /// ```
  final RawShapeScheme shapeScheme;

  /// The font; [rubik] by default. Give a font of your own its `capHeight`, or
  /// read it with `RawTypeface.fromAsset`, so that labels are exactly in the
  /// middle of a button.
  ///
  /// ```dart
  /// ClayThemeData.from(accent: const Color(0xFF2F9E8F), typeface: const RawTypeface(family: 'Nunito', capHeight: 0.705))
  /// ```
  final RawTypeface typeface;

  /// Claymorphism's own font, Rubik.
  static const RawTypeface rubik = RawTypeface(
    family: clayFontFamily,
    package: clayFontPackage,
    capHeight: clayCapHeightFactor,
  );

  /// The height of a capital letter in [typeface], as a share of the font size.
  double get capHeightFactor => typeface.capHeight ?? clayCapHeightFactor;

  /// The icons in the components, such as the close button or a check; [lucide]
  /// by default. Use `glyphs.merge` to replace some of them.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(glyphs: ClayThemeData.lucide.merge(RawGlyphs.icons({RawGlyph.close: Icons.close})))
  /// ```
  final RawGlyphs glyphs;

  /// How the components move; [ClayMotion.standard] by default, and
  /// [ClayMotion.off] for no motion.
  final ClayMotion motion;

  /// Values of your own in the theme; read them with [extension].
  final RawThemeExtensions extensions;

  /// The extension of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// Claymorphism's default icons, from Lucide.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.chevronRight,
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
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loader,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    ClayGlyph.pull: LucideIcons.arrowDown,
    ClayGlyph.dateRange: LucideIcons.calendarRange,
    ClayGlyph.attach: LucideIcons.paperclip,
    ClayGlyph.file: LucideIcons.file,
    ClayGlyph.image: LucideIcons.image,
    ClayGlyph.empty: LucideIcons.inbox,
    ClayGlyph.offline: LucideIcons.cloudOff,
  });

  /// The smallest size of the area that can be pressed: 40 by 40 for a finger
  /// and 24 by 24 for a mouse by default.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(tapTargets: const RawTapTargets(touch: Size(48, 48)))
  /// ```
  final RawTapTargets tapTargets;

  /// How strong and how soft the light and the shadows are;
  /// [ClayRelief.standard] by default.
  final ClayRelief relief;

  /// How a component on a card is drawn, such as a row in a [ClayGroup]: by
  /// default with corners that fit those of the card. A [ClayMergeScope]
  /// changes it for some of them.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(
  ///   merges: const ClayMerges(byKind: {ClayListTile: ClayMerge.separate}),
  /// )
  /// ```
  final ClayMerges merges;

  /// How much the surfaces shine; [ClaySheen.satin] by default.
  final ClaySheen sheen;

  /// The colour of the shadows; [ClayShadowTint.ofFill] by default.
  final ClayShadowTint shadowTint;

  /// Where the light comes from; [ClayLight.topStart] by default.
  final ClayLight light;

  /// What a raised surface does when it is pressed; [ClayPress.sink] by
  /// default.
  final ClayPress press;

  /// An outline round every surface, inside its edge; none by default.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(edge: const BorderSide(color: Color(0x33000000)))
  /// ```
  final BorderSide edge;

  /// Claymorphism's default corners, with radii of 6, 9, 16, 24 and 32, and the
  /// default depth, 1.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      style: RawCornerStyle.continuous,
      extraSmall: 6,
      small: 9,
      medium: 16,
      large: 24,
      extraLarge: 32,
    ),
    depth: 1,
  );

  /// The style of an ordinary [ClayButton].
  final ClayStyle? buttonStyle;

  /// The style of [ClayButton.filled].
  final ClayStyle? filledButtonStyle;

  /// The style of [ClayButton.text].
  final ClayStyle? textButtonStyle;

  /// The style of every [ClayIconButton].
  final ClayStyle? iconButtonStyle;

  /// The style of every [ClayTextField], [ClayTextArea] and
  /// [ClayPasswordField].
  final ClayStyle? textFieldStyle;

  /// The style of every [ClaySelect]. The list has [menuStyle].
  final ClayStyle? selectStyle;

  /// The style of every [ClayCheckbox], also in a [ClayCheckboxGroup].
  final ClayStyle? checkboxStyle;

  /// The style of every [ClayRadio], also in a [ClayRadioGroup].
  final ClayStyle? radioStyle;

  /// The style of every [ClaySwitch].
  final ClayStyle? switchStyle;

  /// The style of every [ClaySegmentedButton].
  final ClayStyle? segmentedButtonStyle;

  /// The style of every [ClayChip].
  final ClayStyle? chipStyle;

  /// The style of every [ClayListTile].
  final ClayStyle? listTileStyle;

  /// The style of every [ClayGroup].
  final ClayStyle? groupStyle;

  /// The style of every [ClayCard].
  final ClayStyle? cardStyle;

  /// The style of every [ClaySectionHeader].
  final ClayStyle? sectionHeaderStyle;

  /// The style of every [ClayTabBar].
  final ClayStyle? tabBarStyle;

  /// The style of every [ClayTopBar].
  final ClayStyle? topBarStyle;

  /// The style of every [ClayNavigationBar], also in a [ClayScaffold].
  final ClayStyle? navigationBarStyle;

  /// The style of every [ClayNavigationRail], also in a [ClayScaffold].
  final ClayStyle? navigationRailStyle;

  /// The style of every [ClaySidebar], also in a [ClayScaffold].
  final ClayStyle? sidebarStyle;

  /// The style of every [ClayDialog].
  final ClayStyle? dialogStyle;

  /// The style of every sheet: those of [showClayBottomSheet] and
  /// [showClaySideSheet], and a [ClaySheetPage].
  final ClayStyle? sheetStyle;

  /// The style of every [ClayMenu], and of the list of a field, such as a
  /// [ClaySelect].
  final ClayStyle? menuStyle;

  /// The style of every toast.
  final ClayStyle? toastStyle;

  /// The style of every [ClayProgressBar] and [ClayProgressRing].
  final ClayStyle? progressStyle;

  /// The style of every [ClayButtonGroup].
  final ClayStyle? buttonGroupStyle;

  /// The style of every [ClayToggleGroup].
  final ClayStyle? toggleGroupStyle;

  /// The style of every [ClaySplitButton].
  final ClayStyle? splitButtonStyle;

  /// The style of every [ClayLink].
  final ClayStyle? linkStyle;

  /// The style of every [ClayKbd].
  final ClayStyle? kbdStyle;

  /// The style of every [ClaySearchField].
  final ClayStyle? searchFieldStyle;

  /// The style of every [ClayInputGroup].
  final ClayStyle? inputGroupStyle;

  /// The style of the boxes in every [ClayOtpField].
  final ClayStyle? otpFieldStyle;

  /// The style of every [ClayNumberField].
  final ClayStyle? numberFieldStyle;

  /// The style of every [ClayCombobox].
  final ClayStyle? comboboxStyle;

  /// The style of every [ClayTagInput].
  final ClayStyle? tagInputStyle;

  /// The style of every [ClaySlider] and [ClayRangeSlider].
  final ClayStyle? sliderStyle;

  /// The style of every [ClayRating].
  final ClayStyle? ratingStyle;

  /// The style of every [ClayFileDrop].
  final ClayStyle? fileDropStyle;

  /// The style of every [ClayCalendar], also in the date pickers.
  final ClayStyle? calendarStyle;

  /// The style of every [ClayTimeField].
  final ClayStyle? timeFieldStyle;

  /// The style of every [ClayBreadcrumb].
  final ClayStyle? breadcrumbStyle;

  /// The style of every [ClayPagination].
  final ClayStyle? paginationStyle;

  /// The style of every [ClayStepProgress].
  final ClayStyle? stepProgressStyle;

  /// The style of every [ClayPageDots], and of the dots of a [ClayCarousel].
  final ClayStyle? pageDotsStyle;

  /// The style of every [ClayMenuBar].
  final ClayStyle? menuBarStyle;

  /// The style of every [ClayCommandPalette].
  final ClayStyle? commandPaletteStyle;

  /// The style of every [ClayPopover], [ClayHoverCard] and [ClayTour].
  final ClayStyle? popoverStyle;

  /// The style of every [ClayTooltip].
  final ClayStyle? tooltipStyle;

  /// The style of every [ClayDataTable].
  final ClayStyle? dataTableStyle;

  /// The style of every [ClayScrollArea].
  final ClayStyle? scrollAreaStyle;

  /// The style of every [ClaySplitView].
  final ClayStyle? splitViewStyle;

  /// The style of every [ClayTree].
  final ClayStyle? treeStyle;

  /// The style of every [ClayIconTile].
  final ClayStyle? iconTileStyle;

  /// The style of every [ClayDisclosure], [ClayDisclosureGroup] and
  /// [ClayAccordion].
  final ClayStyle? disclosureStyle;

  /// The style of every [ClayTable].
  final ClayStyle? tableStyle;

  /// The style of every [ClayTimeline].
  final ClayStyle? timelineStyle;

  /// The style of every [ClayAvatar], also in a [ClayAvatarGroup].
  final ClayStyle? avatarStyle;

  /// The style of every [ClayBadge].
  final ClayStyle? badgeStyle;

  /// The style of every [ClayTag].
  final ClayStyle? tagStyle;

  /// The style of every [ClayMeter].
  final ClayStyle? meterStyle;

  /// The style of every [ClayBanner].
  final ClayStyle? bannerStyle;

  /// The style of every [ClayStateView].
  final ClayStyle? stateViewStyle;

  /// The style of every [ClayLineChart].
  final ClayStyle? lineChartStyle;

  /// The style of every [ClayAreaChart].
  final ClayStyle? areaChartStyle;

  /// The style of every [ClayBarChart].
  final ClayStyle? barChartStyle;

  /// The style of every [ClayPieChart].
  final ClayStyle? pieChartStyle;

  /// The style of every [ClaySparkline].
  final ClayStyle? sparklineStyle;

  /// The style of the field of every [ClayDatePicker].
  final ClayStyle? datePickerStyle;

  /// The style of the field of every [ClayDateRangePicker].
  final ClayStyle? dateRangePickerStyle;

  /// The style of every [ClayWheelPicker].
  final ClayStyle? wheelPickerStyle;

  /// The style of every [ClayTimePicker].
  final ClayStyle? timePickerStyle;

  /// The style of every [ClayColorPicker].
  final ClayStyle? colorPickerStyle;

  /// The style of every [ClayCarousel].
  final ClayStyle? carouselStyle;

  /// The style of every [ClayReorderableList].
  final ClayStyle? reorderableListStyle;

  /// The style of the actions in every [ClaySwipeRow].
  final ClayStyle? swipeRowStyle;

  /// The style of every [ClayPullToRefresh].
  final ClayStyle? pullToRefreshStyle;

  /// The style of every [ClayDescriptionList].
  final ClayStyle? descriptionListStyle;

  /// The style of every [ClayAvatarGroup].
  final ClayStyle? avatarGroupStyle;

  /// The style of every [ClayMedia] and [ClayThumbnail].
  final ClayStyle? mediaStyle;

  /// The style of every [ClaySkeleton].
  final ClayStyle? skeletonStyle;

  /// The style of every [ClayAnimatedRows].
  final ClayStyle? animatedRowsStyle;

  /// The style of every [ClayArrivingText].
  final ClayStyle? arrivingTextStyle;

  /// The style of every [ClayCodeBlock].
  final ClayStyle? codeBlockStyle;

  /// The style of every [ClayCounter].
  final ClayStyle? counterStyle;

  /// The style of every [ClayFollowEnd].
  final ClayStyle? followEndStyle;

  /// The style of every [ClaySoundBars].
  final ClayStyle? soundBarsStyle;

  /// The style of every [ClaySwap].
  final ClayStyle? swapStyle;

  /// The style of every [ClayWorkMark].
  final ClayStyle? workMarkStyle;

  /// The style of every [ClaySlideToConfirm] and [ClayHoldToConfirm].
  final ClayStyle? confirmStyle;

  /// The style of the list in every [ClayMentions].
  final ClayStyle? mentionsStyle;

  /// The style of the image viewer that [showClayImageViewer] opens.
  final ClayStyle? imageViewerStyle;

  /// The style of the cards in every [ClayBoard].
  final ClayStyle? boardStyle;

  /// The style of every [ClayFormField].
  final ClayStyle? formFieldStyle;

  /// The style of every [ClaySpinner].
  final ClayStyle? spinnerStyle;

  /// The style of every [ClayGroove].
  final ClayStyle? grooveStyle;

  /// The style of every [ClayScaffold].
  final ClayStyle? scaffoldStyle;

  /// The style of every [ClayContextMenu].
  final ClayStyle? contextMenuStyle;

  /// The style of every [ClayFieldLabel].
  final ClayStyle? fieldLabelStyle;

  /// The style of every [ClayFieldMessage].
  final ClayStyle? fieldMessageStyle;

  /// Whether it is a light or a dark theme.
  Brightness get brightness => colors.brightness;

  /// The height of a button at this [density].
  double get controlHeight =>
      density.height(ClayMetrics.controlHeight, least: 16);

  /// The smallest height of a row in a list at this [density].
  double get rowHeight => density.height(ClayMetrics.rowHeight, least: 16);

  // This theme's text for a copy with new colours, a new typeface or both.
  ClayTextTheme _textIn(ClayColors? colors, RawTypeface? typeface) {
    final text = colors == null
        ? textTheme
        : textTheme._recoloured(this.colors, colors);
    return typeface == null ? text : text.inTypeface(typeface);
  }

  /// A copy with the given values replaced. New [colors] without a [textTheme]
  /// change only the colours of the text styles, and a new [typeface] only
  /// their font.
  ClayThemeData copyWith({
    ClayColors? colors,
    ClayTextTheme? textTheme,
    ClayDensity? density,
    ClayDevice? device,
    RawShapeScheme? shapeScheme,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    ClayMotion? motion,
    RawThemeExtensions? extensions,
    RawTapTargets? tapTargets,
    ClayRelief? relief,
    ClaySheen? sheen,
    ClayShadowTint? shadowTint,
    ClayLight? light,
    ClayPress? press,
    BorderSide? edge,
    ClayMerges? merges,
    ClayStyle? buttonStyle,
    ClayStyle? filledButtonStyle,
    ClayStyle? textButtonStyle,
    ClayStyle? iconButtonStyle,
    ClayStyle? textFieldStyle,
    ClayStyle? selectStyle,
    ClayStyle? checkboxStyle,
    ClayStyle? radioStyle,
    ClayStyle? switchStyle,
    ClayStyle? segmentedButtonStyle,
    ClayStyle? chipStyle,
    ClayStyle? listTileStyle,
    ClayStyle? groupStyle,
    ClayStyle? cardStyle,
    ClayStyle? sectionHeaderStyle,
    ClayStyle? tabBarStyle,
    ClayStyle? topBarStyle,
    ClayStyle? navigationBarStyle,
    ClayStyle? navigationRailStyle,
    ClayStyle? sidebarStyle,
    ClayStyle? dialogStyle,
    ClayStyle? sheetStyle,
    ClayStyle? menuStyle,
    ClayStyle? toastStyle,
    ClayStyle? progressStyle,
    ClayStyle? buttonGroupStyle,
    ClayStyle? toggleGroupStyle,
    ClayStyle? splitButtonStyle,
    ClayStyle? linkStyle,
    ClayStyle? kbdStyle,
    ClayStyle? searchFieldStyle,
    ClayStyle? inputGroupStyle,
    ClayStyle? otpFieldStyle,
    ClayStyle? numberFieldStyle,
    ClayStyle? comboboxStyle,
    ClayStyle? tagInputStyle,
    ClayStyle? sliderStyle,
    ClayStyle? ratingStyle,
    ClayStyle? fileDropStyle,
    ClayStyle? calendarStyle,
    ClayStyle? timeFieldStyle,
    ClayStyle? breadcrumbStyle,
    ClayStyle? paginationStyle,
    ClayStyle? stepProgressStyle,
    ClayStyle? pageDotsStyle,
    ClayStyle? menuBarStyle,
    ClayStyle? commandPaletteStyle,
    ClayStyle? popoverStyle,
    ClayStyle? tooltipStyle,
    ClayStyle? dataTableStyle,
    ClayStyle? scrollAreaStyle,
    ClayStyle? splitViewStyle,
    ClayStyle? treeStyle,
    ClayStyle? iconTileStyle,
    ClayStyle? disclosureStyle,
    ClayStyle? tableStyle,
    ClayStyle? timelineStyle,
    ClayStyle? avatarStyle,
    ClayStyle? badgeStyle,
    ClayStyle? tagStyle,
    ClayStyle? meterStyle,
    ClayStyle? bannerStyle,
    ClayStyle? stateViewStyle,
    ClayStyle? lineChartStyle,
    ClayStyle? areaChartStyle,
    ClayStyle? barChartStyle,
    ClayStyle? pieChartStyle,
    ClayStyle? sparklineStyle,
    ClayStyle? datePickerStyle,
    ClayStyle? dateRangePickerStyle,
    ClayStyle? wheelPickerStyle,
    ClayStyle? timePickerStyle,
    ClayStyle? colorPickerStyle,
    ClayStyle? carouselStyle,
    ClayStyle? reorderableListStyle,
    ClayStyle? swipeRowStyle,
    ClayStyle? pullToRefreshStyle,
    ClayStyle? descriptionListStyle,
    ClayStyle? avatarGroupStyle,
    ClayStyle? mediaStyle,
    ClayStyle? skeletonStyle,
    ClayStyle? animatedRowsStyle,
    ClayStyle? arrivingTextStyle,
    ClayStyle? codeBlockStyle,
    ClayStyle? counterStyle,
    ClayStyle? followEndStyle,
    ClayStyle? soundBarsStyle,
    ClayStyle? swapStyle,
    ClayStyle? workMarkStyle,
    ClayStyle? confirmStyle,
    ClayStyle? mentionsStyle,
    ClayStyle? imageViewerStyle,
    ClayStyle? boardStyle,
    ClayStyle? formFieldStyle,
    ClayStyle? spinnerStyle,
    ClayStyle? grooveStyle,
    ClayStyle? scaffoldStyle,
    ClayStyle? contextMenuStyle,
    ClayStyle? fieldLabelStyle,
    ClayStyle? fieldMessageStyle,
  }) => ClayThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? _textIn(colors, typeface),
    density: density ?? _density,
    device: device ?? this.device,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    typeface: typeface ?? this.typeface,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    extensions: extensions ?? this.extensions,
    tapTargets: tapTargets ?? this.tapTargets,
    relief: relief ?? this.relief,
    sheen: sheen ?? this.sheen,
    shadowTint: shadowTint ?? this.shadowTint,
    light: light ?? this.light,
    press: press ?? this.press,
    edge: edge ?? this.edge,
    merges: merges ?? this.merges,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    groupStyle: groupStyle ?? this.groupStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    topBarStyle: topBarStyle ?? this.topBarStyle,
    navigationBarStyle: navigationBarStyle ?? this.navigationBarStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    sidebarStyle: sidebarStyle ?? this.sidebarStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    searchFieldStyle: searchFieldStyle ?? this.searchFieldStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    comboboxStyle: comboboxStyle ?? this.comboboxStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileDropStyle: fileDropStyle ?? this.fileDropStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    iconTileStyle: iconTileStyle ?? this.iconTileStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    stateViewStyle: stateViewStyle ?? this.stateViewStyle,
    lineChartStyle: lineChartStyle ?? this.lineChartStyle,
    areaChartStyle: areaChartStyle ?? this.areaChartStyle,
    barChartStyle: barChartStyle ?? this.barChartStyle,
    pieChartStyle: pieChartStyle ?? this.pieChartStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    dateRangePickerStyle: dateRangePickerStyle ?? this.dateRangePickerStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeRowStyle: swipeRowStyle ?? this.swipeRowStyle,
    pullToRefreshStyle: pullToRefreshStyle ?? this.pullToRefreshStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    avatarGroupStyle: avatarGroupStyle ?? this.avatarGroupStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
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
    formFieldStyle: formFieldStyle ?? this.formFieldStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    grooveStyle: grooveStyle ?? this.grooveStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    contextMenuStyle: contextMenuStyle ?? this.contextMenuStyle,
    fieldLabelStyle: fieldLabelStyle ?? this.fieldLabelStyle,
    fieldMessageStyle: fieldMessageStyle ?? this.fieldMessageStyle,
  );

  List<ClayStyle?> get _styles => [
    buttonStyle,
    filledButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    segmentedButtonStyle,
    chipStyle,
    listTileStyle,
    groupStyle,
    cardStyle,
    sectionHeaderStyle,
    tabBarStyle,
    topBarStyle,
    navigationBarStyle,
    navigationRailStyle,
    sidebarStyle,
    dialogStyle,
    sheetStyle,
    menuStyle,
    toastStyle,
    progressStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    searchFieldStyle,
    inputGroupStyle,
    otpFieldStyle,
    numberFieldStyle,
    comboboxStyle,
    tagInputStyle,
    sliderStyle,
    ratingStyle,
    fileDropStyle,
    calendarStyle,
    timeFieldStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    popoverStyle,
    tooltipStyle,
    dataTableStyle,
    scrollAreaStyle,
    splitViewStyle,
    treeStyle,
    iconTileStyle,
    disclosureStyle,
    tableStyle,
    timelineStyle,
    avatarStyle,
    badgeStyle,
    tagStyle,
    meterStyle,
    bannerStyle,
    stateViewStyle,
    lineChartStyle,
    areaChartStyle,
    barChartStyle,
    pieChartStyle,
    sparklineStyle,
    datePickerStyle,
    dateRangePickerStyle,
    wheelPickerStyle,
    timePickerStyle,
    colorPickerStyle,
    carouselStyle,
    reorderableListStyle,
    swipeRowStyle,
    pullToRefreshStyle,
    descriptionListStyle,
    avatarGroupStyle,
    mediaStyle,
    skeletonStyle,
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
    formFieldStyle,
    spinnerStyle,
    grooveStyle,
    scaffoldStyle,
    contextMenuStyle,
    fieldLabelStyle,
    fieldMessageStyle,
  ];

  static const List<String> _styleNames = [
    'buttonStyle',
    'filledButtonStyle',
    'textButtonStyle',
    'iconButtonStyle',
    'textFieldStyle',
    'selectStyle',
    'checkboxStyle',
    'radioStyle',
    'switchStyle',
    'segmentedButtonStyle',
    'chipStyle',
    'listTileStyle',
    'groupStyle',
    'cardStyle',
    'sectionHeaderStyle',
    'tabBarStyle',
    'topBarStyle',
    'navigationBarStyle',
    'navigationRailStyle',
    'sidebarStyle',
    'dialogStyle',
    'sheetStyle',
    'menuStyle',
    'toastStyle',
    'progressStyle',
    'buttonGroupStyle',
    'toggleGroupStyle',
    'splitButtonStyle',
    'linkStyle',
    'kbdStyle',
    'searchFieldStyle',
    'inputGroupStyle',
    'otpFieldStyle',
    'numberFieldStyle',
    'comboboxStyle',
    'tagInputStyle',
    'sliderStyle',
    'ratingStyle',
    'fileDropStyle',
    'calendarStyle',
    'timeFieldStyle',
    'breadcrumbStyle',
    'paginationStyle',
    'stepProgressStyle',
    'pageDotsStyle',
    'menuBarStyle',
    'commandPaletteStyle',
    'popoverStyle',
    'tooltipStyle',
    'dataTableStyle',
    'scrollAreaStyle',
    'splitViewStyle',
    'treeStyle',
    'iconTileStyle',
    'disclosureStyle',
    'tableStyle',
    'timelineStyle',
    'avatarStyle',
    'badgeStyle',
    'tagStyle',
    'meterStyle',
    'bannerStyle',
    'stateViewStyle',
    'lineChartStyle',
    'areaChartStyle',
    'barChartStyle',
    'pieChartStyle',
    'sparklineStyle',
    'datePickerStyle',
    'dateRangePickerStyle',
    'wheelPickerStyle',
    'timePickerStyle',
    'colorPickerStyle',
    'carouselStyle',
    'reorderableListStyle',
    'swipeRowStyle',
    'pullToRefreshStyle',
    'descriptionListStyle',
    'avatarGroupStyle',
    'mediaStyle',
    'skeletonStyle',
    'animatedRowsStyle',
    'arrivingTextStyle',
    'codeBlockStyle',
    'counterStyle',
    'followEndStyle',
    'soundBarsStyle',
    'swapStyle',
    'workMarkStyle',
    'confirmStyle',
    'mentionsStyle',
    'imageViewerStyle',
    'boardStyle',
    'formFieldStyle',
    'spinnerStyle',
    'grooveStyle',
    'scaffoldStyle',
    'contextMenuStyle',
    'fieldLabelStyle',
    'fieldMessageStyle',
  ];

  /// The theme at [t] between [a] and [b]. The styles of the components change
  /// in the middle.
  static ClayThemeData lerp(ClayThemeData a, ClayThemeData b, double t) {
    if (identical(a, b)) return a;
    final s = t < 0.5 ? a : b;
    return s.copyWith(
      colors: ClayColors.lerp(a.colors, b.colors, t),
      textTheme: ClayTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: a._density == null && b._density == null
          ? null
          : ClayDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: ClayMotion.lerp(a.motion, b.motion, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      relief: ClayRelief.lerp(a.relief, b.relief, t),
      sheen: ClaySheen.lerp(a.sheen, b.sheen, t),
      shadowTint: ClayShadowTint.lerp(a.shadowTint, b.shadowTint, t),
      light: ClayLight.lerp(a.light, b.light, t),
      press: t < 0.5 ? a.press : b.press,
      edge: BorderSide.lerp(a.edge, b.edge, t),
      merges: t < 0.5 ? a.merges : b.merges,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other._density == _density &&
      other.device == device &&
      other.shapeScheme == shapeScheme &&
      other.typeface == typeface &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.extensions == extensions &&
      other.tapTargets == tapTargets &&
      other.relief == relief &&
      other.sheen == sheen &&
      other.shadowTint == shadowTint &&
      other.light == light &&
      other.press == press &&
      other.edge == edge &&
      other.merges == merges &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    _density,
    device,
    shapeScheme,
    typeface,
    glyphs,
    motion,
    extensions,
    tapTargets,
    relief,
    sheen,
    shadowTint,
    light,
    press,
    edge,
    merges,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ClayColors>('colors', colors))
      ..add(DiagnosticsProperty<ClayTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<ClayDensity>('density', density))
      ..add(EnumProperty<ClayDevice>('device', device, defaultValue: null))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: rubik,
        ),
      )
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(DiagnosticsProperty<ClayMotion>('motion', motion))
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions))
      ..add(
        DiagnosticsProperty<RawTapTargets>(
          'tapTargets',
          tapTargets,
          defaultValue: RawTapTargets.fallback,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayRelief>(
          'relief',
          relief,
          defaultValue: ClayRelief.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<ClaySheen>(
          'sheen',
          sheen,
          defaultValue: ClaySheen.satin,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayShadowTint>(
          'shadowTint',
          shadowTint,
          defaultValue: ClayShadowTint.ofFill,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayLight>(
          'light',
          light,
          defaultValue: ClayLight.topStart,
        ),
      )
      ..add(
        EnumProperty<ClayPress>('press', press, defaultValue: ClayPress.sink),
      )
      ..add(
        DiagnosticsProperty<BorderSide>(
          'edge',
          edge,
          defaultValue: BorderSide.none,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayMerges>(
          'merges',
          merges,
          defaultValue: const ClayMerges(),
        ),
      );
    for (final (i, s) in _styles.indexed) {
      properties.add(
        DiagnosticsProperty<ClayStyle>(_styleNames[i], s, defaultValue: null),
      );
    }
  }
}

/// Gives Claymorphism's theme to [child], with its text style and its selection
/// colours. Put it once in the `builder` of the app, with a [ClayToaster]
/// inside it; a [ClayHost] has both.
///
/// It has no Material theme: Material widgets below it look as usual.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: clayPageTransitions)), builder: (context, child) => ClayTheme(data: ClayThemeData.clay(Brightness.light), child: ClayToaster(child: child!)), home: const Placeholder())
/// ```
class ClayTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const ClayTheme({super.key, required this.data, required this.child});

  /// The theme.
  final ClayThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  static final ClayThemeData _fallback = ClayThemeData.light();

  /// The theme above [context]; Claymorphism's light theme when there is none.
  static ClayThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static ClayThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedClayTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return _InheritedClayTheme(
      theme: this,
      child: ScrollConfiguration(
        behavior: ClayScrollBehavior(colors.textSecondary),
        child: RawTypefaceScope(
          typefaces: [data.typeface],
          child: RawSpacingScope(
            // Clay keeps ui_core's 4 px grid.
            spacing: RawSpacing.fallback,
            child: RawTapTargetScope(
              // What is made for a finger is as large to press with a mouse.
              targets: data.device == ClayDevice.mobile
                  ? data.tapTargets.copyWith(pointer: data.tapTargets.touch)
                  : data.tapTargets,
              child: DefaultSelectionStyle(
                cursorColor: colors.accentText,
                selectionColor: colors.accent.withValues(alpha: 0.32),
                child: IconTheme(
                  data: IconThemeData(color: colors.text, size: 20),
                  child: DefaultTextStyle(
                    style: data.textTheme.body,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ClayThemeData>('data', data));
  }
}

class _InheritedClayTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedClayTheme({required this.theme, required super.child});

  final ClayTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ClayTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedClayTheme old) =>
      theme.data != old.theme.data;
}

/// A theme that changes to a new [data] slowly, as `AnimatedTheme` does. With
/// Reduce Motion it changes at once.
class AnimatedClayTheme extends ImplicitlyAnimatedWidget {
  /// Gives [data] to [child], and takes [duration] for a change.
  const AnimatedClayTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 220),
    super.onEnd,
  });

  /// The theme.
  final ClayThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedClayTheme> createState() =>
      _AnimatedClayThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ClayThemeData>('data', data));
  }
}

class _AnimatedClayThemeState
    extends AnimatedWidgetBaseState<AnimatedClayTheme> {
  _ClayThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => _ClayThemeTween(begin: value as ClayThemeData),
    ) as _ClayThemeTween?;
  }

  @override
  Widget build(BuildContext context) => ClayTheme(
    data: rawReduceMotionOf(context) ? widget.data : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _ClayThemeTween extends Tween<ClayThemeData> {
  _ClayThemeTween({super.begin});

  @override
  ClayThemeData lerp(double t) => ClayThemeData.lerp(begin!, end!, t);
}

/// Claymorphism's theme from a [BuildContext].
extension ClayThemeContext on BuildContext {
  /// The theme at this context, as [ClayTheme.of].
  ClayThemeData get clayTheme => ClayTheme.of(this);
}

/// Claymorphism's page transition for each platform, for the `ThemeData` of a
/// `MaterialApp`. Without it, a `MaterialPageRoute` uses Material's
/// transitions. On iOS a swipe from the edge still goes back.
const Map<TargetPlatform, PageTransitionsBuilder> clayPageTransitions = {
  TargetPlatform.android: ClayPageTransitionsBuilder(),
  TargetPlatform.fuchsia: ClayPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    ClayPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: ClayPageTransitionsBuilder(),
  TargetPlatform.macOS: ClayPageTransitionsBuilder(),
  TargetPlatform.windows: ClayPageTransitionsBuilder(),
};

/// How scroll views behave in Claymorphism; [ClayApp] uses it. On a desktop
/// they have a thin scroll bar; on a phone they are as the platform's. A
/// `ClayScrollArea` has a scroll bar of its own.
///
/// ```dart
/// ScrollConfiguration(behavior: ClayScrollBehavior(ClayTheme.of(context).colors.textSecondary), child: ListView(children: const [Text('Stoner')]))
/// ```
@immutable
class ClayScrollBehavior extends ScrollBehavior {
  /// A scroll behaviour with a scroll bar in [thumb].
  const ClayScrollBehavior(this.thumb);

  /// The colour of the scroll bar, which is drawn lighter than given.
  final Color thumb;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: thumb.withValues(alpha: 0.45),
      thickness: 6,
      radius: const Radius.circular(3),
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };

  @override
  bool shouldNotify(ClayScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
