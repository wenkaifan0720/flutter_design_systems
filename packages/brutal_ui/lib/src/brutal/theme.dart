/// The theme of Brutalism: its colours, text styles, border, shadow, density and component styles.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'device.dart';
import 'fonts.dart';
import 'options.dart';
import 'shared/glyph_slot.dart' show BrutalGlyph;

/// The style of a component, as Material's `ButtonStyle`: each property can depend on the state. A component uses its
/// own `style` first, then the one for its kind in the [BrutalThemeData], then its default.
///
/// A component uses `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `side`, `shape`, `borderRadius`,
/// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
/// `backgroundBuilder` and `foregroundBuilder`. Where that differs, its `style` says so.
///
/// ```dart
/// final wide = BrutalStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef BrutalStyle = RawStyle;

/// How close the controls are: [RawDensity.standard] makes them 48 high, [RawDensity.comfortable] 44 and
/// [RawDensity.compact] 40. The smallest tap target stays the same.
typedef BrutalDensity = RawDensity;

/// The default sizes of Brutalism.
abstract final class BrutalMetrics {
  /// The default width of a border or a line. Components use [BrutalThemeData.borderWidth].
  static const double borderWidth = 2;

  /// How far the hard shadow is from its surface by default, down and towards the end, which is also how far a press
  /// moves it. Components use [BrutalThemeData.shadow].
  static const double shadowOffset = 4;

  /// The default distance of the bar for the keyboard focus from the edge of its cell ([BrutalFocusStyle.gap]).
  static const double focusGap = 2;

  /// The default width of the outline for the keyboard focus ([BrutalFocusStyle.width]). A bar is twice as thick.
  static const double focusWidth = 2;

  /// The height of a control at [RawDensity.standard].
  static const double controlHeight = 48;

  /// The greatest width of a form, a dialog or a column of text.
  static const double readingWidth = 560;
}

/// The distances of Brutalism, in steps of 4.
abstract final class BrutalSpacing {
  /// The step that all distances are made of: 4.
  static const double grid = 4;

  /// Inside a control, as between an icon and its label: 4.
  static const double tight = 4;

  /// Between a label and its field, or two lines that belong together: 8.
  static const double small = 8;

  /// Inside a cell or between things in a row: 12.
  static const double medium = 12;

  /// Inside a card or a row, and at the sides of a page on a phone: 16.
  static const double regular = 16;

  /// Between groups, and at the sides of a page on a tablet: 24.
  static const double large = 24;

  /// Between sections, and at the sides of a page on a desktop: 32.
  static const double extraLarge = 32;

  /// Above the first heading of a page on a wide screen: 48.
  static const double huge = 48;

  /// The space at the sides of a page in a window of this [width]: 16 up to 600, 24 up to 1024, and 32 above.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// Brutalism's animations: springs without a bounce.
///
/// With Reduce Motion they change as `RawMotionScope` says. A `motion` in the style of a component comes before these.
/// For a dialog, a sheet, a menu, a toast or an indicator, a timed animation becomes a spring that ends in the same
/// time.
///
/// ```dart
/// BrutalThemeData.light().copyWith(motion: BrutalMotion.off)
/// ```
@immutable
class BrutalMotion with Diagnosticable {
  /// The animations, each of which can be replaced.
  const BrutalMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 3000),
    this.color = const RawMotion.spring(dampingRatio: 1, stiffness: 2400),
    this.move = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.overlay = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
  });

  /// Brutalism's animations.
  static const BrutalMotion standard = BrutalMotion();

  /// No animations.
  static const BrutalMotion off = BrutalMotion(
    press: RawMotion.none,
    color: RawMotion.none,
    move: RawMotion.none,
    overlay: RawMotion.none,
  );

  /// A press, which moves a surface into its shadow and back.
  final RawMotion press;

  /// A change of colour, within 150 ms.
  final RawMotion color;

  /// The knob of a switch, an indicator or a tick that moves.
  final RawMotion move;

  /// A dialog, a sheet, a menu or a toast that appears or goes.
  final RawMotion overlay;

  /// [move] as a spring ([brutalSpringOf]).
  ({double dampingRatio, double stiffness}) get moveSpring =>
      brutalSpringOf(move);

  /// [overlay] as a spring ([brutalSpringOf]).
  ({double dampingRatio, double stiffness}) get overlaySpring =>
      brutalSpringOf(overlay);

  /// A copy with the given values replaced.
  BrutalMotion copyWith({
    RawMotion? press,
    RawMotion? color,
    RawMotion? move,
    RawMotion? overlay,
  }) => BrutalMotion(
    press: press ?? this.press,
    color: color ?? this.color,
    move: move ?? this.move,
    overlay: overlay ?? this.overlay,
  );

  /// Animations between [a] and [b]. Those of the same kind change gradually, and others in the middle.
  static BrutalMotion lerp(BrutalMotion a, BrutalMotion b, double t) {
    if (identical(a, b)) return a;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return BrutalMotion(
      press: l(a.press, b.press),
      color: l(a.color, b.color),
      move: l(a.move, b.move),
      overlay: l(a.overlay, b.overlay),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalMotion &&
      other.press == press &&
      other.color == color &&
      other.move == move &&
      other.overlay == overlay;

  @override
  int get hashCode => Object.hash(press, color, move, overlay);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('color', color))
      ..add(DiagnosticsProperty<RawMotion>('move', move))
      ..add(DiagnosticsProperty<RawMotion>('overlay', overlay));
  }
}

/// A [motion] as a spring: a timed one becomes a spring without a bounce that ends in the same time, and
/// [RawMotion.none] one that ends within a frame.
({double dampingRatio, double stiffness}) brutalSpringOf(RawMotion motion) =>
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

/// Brutalism's colours.
///
/// [foreground] is used for all borders, shadows and text and for what is selected, and [signal] for the main action.
/// [lead], [blue], [pink] and [violet] are for a coloured card, one on a page, with text in [onBlock].
@immutable
class BrutalColors with Diagnosticable {
  /// The colours, each given.
  const BrutalColors({
    required this.brightness,
    required this.paper,
    required this.surface,
    required this.foreground,
    required this.textMuted,
    required this.disabled,
    required this.signal,
    required this.onSignal,
    required this.danger,
    required this.onDanger,
    Color? lead,
    required this.blue,
    required this.pink,
    required this.violet,
    required this.onBlock,
    required this.scrim,
    List<Color>? blocks,
    Color? focusOnLight,
    Color? focusOnDark,
  }) : lead = lead ?? const Color(0xFFB8F229),
       // ignore: prefer_initializing_formals, the getter keeps the name.
       _blocks = blocks,
       // ignore: prefer_initializing_formals, the getter keeps the name.
       _focusOnLight = focusOnLight,
       // ignore: prefer_initializing_formals, the getter keeps the name.
       _focusOnDark = focusOnDark;

  /// The colours in light mode: a white background with black borders and shadows.
  const BrutalColors.light()
    : brightness = Brightness.light,
      paper = const Color(0xFFFFFFFF),
      surface = const Color(0xFFFFFFFF),
      foreground = const Color(0xFF000000),
      textMuted = const Color(0xFF4D4D4D),
      disabled = const Color(0xFF737373),
      signal = const Color(0xFFFF6A13),
      onSignal = const Color(0xFF000000),
      danger = const Color(0xFFD7000F),
      onDanger = const Color(0xFFFFFFFF),
      lead = const Color(0xFFB8F229),
      blue = const Color(0xFF5C8DFF),
      pink = const Color(0xFFFF85C8),
      violet = const Color(0xFFA68BFF),
      onBlock = const Color(0xFF000000),
      scrim = const Color(0x80000000),
      _blocks = null,
      _focusOnLight = const Color(0xFFFA660D),
      _focusOnDark = null;

  /// The colours in dark mode: an almost black background with light borders and shadows. The bright colours stay, with
  /// black text on them.
  const BrutalColors.dark()
    : brightness = Brightness.dark,
      paper = const Color(0xFF121212),
      surface = const Color(0xFF1E1E1E),
      foreground = const Color(0xFFF2F2F2),
      textMuted = const Color(0xFFB3B3B3),
      disabled = const Color(0xFF888888),
      signal = const Color(0xFFFF7A2E),
      onSignal = const Color(0xFF000000),
      danger = const Color(0xFFFF5A5F),
      onDanger = const Color(0xFF000000),
      lead = const Color(0xFFB8F229),
      blue = const Color(0xFF6E9BFF),
      pink = const Color(0xFFFF85C8),
      violet = const Color(0xFFAE96FF),
      onBlock = const Color(0xFF000000),
      scrim = const Color(0xB3000000),
      _blocks = null,
      _focusOnLight = const Color(0xFFE46619),
      _focusOnDark = null;

  /// Light or dark.
  final Brightness brightness;

  /// The background of a page.
  final Color paper;

  /// A button, a field, or a card without a colour. In dark mode it is a little lighter than [paper].
  final Color surface;

  /// Borders, shadows, text, and what is selected.
  final Color foreground;

  /// Secondary text, as the second line of a row or a help text.
  final Color textMuted;

  /// The border and the text of a disabled control.
  final Color disabled;

  /// The accent colour, for the main action.
  final Color signal;

  /// Text and icons on [signal].
  final Color onSignal;

  /// The colour for errors and for actions that destroy something.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// The colour of the most important card on a page, of a selected row, and of a range of days: lime by default.
  final Color lead;

  /// Blue, for a card.
  final Color blue;

  /// Pink, for a card.
  final Color pink;

  /// Violet, for a card.
  final Color violet;

  /// Text and icons on [lead], [blue], [pink], [violet] and the other [blocks].
  final Color onBlock;

  /// What covers the page behind a dialog or a sheet.
  final Color scrim;

  final List<Color>? _blocks;

  /// The colours for cards and avatars, in their order: [lead], [blue], [pink] and [violet] unless others are given.
  /// Text on them is [onBlock].
  List<Color> get blocks => _blocks ?? [lead, blue, pink, violet];

  final Color? _focusOnLight;
  final Color? _focusOnDark;

  /// The colour of the keyboard focus on a light surface: [signal] by default, or in Brutalism's own colours a deeper
  /// orange that is easier to see on white.
  Color get focusOnLight => _focusOnLight ?? signal;

  /// The colour of the keyboard focus on a dark surface: [signal] by default.
  Color get focusOnDark => _focusOnDark ?? signal;

  /// The colour of text on [fill], such as [paper] on [foreground] or [onSignal] on [signal], and [foreground] on any
  /// other.
  Color onColor(Color fill) {
    if (fill == foreground) return paper;
    if (fill == signal) return onSignal;
    if (fill == danger) return onDanger;
    if (fill == lead ||
        fill == blue ||
        fill == pink ||
        fill == violet ||
        (_blocks?.contains(fill) ?? false)) {
      return onBlock;
    }
    return textOn(fill);
  }

  /// Black or white, whichever is easier to read on [fill].
  static Color textOn(Color fill) =>
      RawPalette.contrastRatio(const Color(0xFF000000), fill) >=
          RawPalette.contrastRatio(const Color(0xFFFFFFFF), fill)
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);

  /// A copy with the given colours replaced.
  BrutalColors copyWith({
    Brightness? brightness,
    Color? paper,
    Color? surface,
    Color? foreground,
    Color? textMuted,
    Color? disabled,
    Color? signal,
    Color? onSignal,
    Color? danger,
    Color? onDanger,
    Color? lead,
    Color? blue,
    Color? pink,
    Color? violet,
    Color? onBlock,
    Color? scrim,
    List<Color>? blocks,
    Color? focusOnLight,
    Color? focusOnDark,
  }) => BrutalColors(
    brightness: brightness ?? this.brightness,
    paper: paper ?? this.paper,
    surface: surface ?? this.surface,
    foreground: foreground ?? this.foreground,
    textMuted: textMuted ?? this.textMuted,
    disabled: disabled ?? this.disabled,
    signal: signal ?? this.signal,
    onSignal: onSignal ?? this.onSignal,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    lead: lead ?? this.lead,
    blue: blue ?? this.blue,
    pink: pink ?? this.pink,
    violet: violet ?? this.violet,
    onBlock: onBlock ?? this.onBlock,
    scrim: scrim ?? this.scrim,
    blocks: blocks ?? _blocks,
    // A new signal brings its own focus mark unless one is given.
    focusOnLight: focusOnLight ?? (signal == null ? _focusOnLight : null),
    focusOnDark: focusOnDark ?? (signal == null ? _focusOnDark : null),
  );

  /// Colours between [a] and [b].
  static BrutalColors lerp(BrutalColors a, BrutalColors b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return BrutalColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      paper: c(a.paper, b.paper),
      surface: c(a.surface, b.surface),
      foreground: c(a.foreground, b.foreground),
      textMuted: c(a.textMuted, b.textMuted),
      disabled: c(a.disabled, b.disabled),
      signal: c(a.signal, b.signal),
      onSignal: c(a.onSignal, b.onSignal),
      danger: c(a.danger, b.danger),
      onDanger: c(a.onDanger, b.onDanger),
      lead: c(a.lead, b.lead),
      blue: c(a.blue, b.blue),
      pink: c(a.pink, b.pink),
      violet: c(a.violet, b.violet),
      onBlock: c(a.onBlock, b.onBlock),
      scrim: c(a.scrim, b.scrim),
      blocks: a._blocks == null && b._blocks == null
          ? null
          : a.blocks.length == b.blocks.length
          ? [
              for (var i = 0; i < a.blocks.length; i++)
                c(a.blocks[i], b.blocks[i]),
            ]
          : (t < 0.5 ? a.blocks : b.blocks),
      focusOnLight: a._focusOnLight == null && b._focusOnLight == null
          ? null
          : c(a.focusOnLight, b.focusOnLight),
      focusOnDark: a._focusOnDark == null && b._focusOnDark == null
          ? null
          : c(a.focusOnDark, b.focusOnDark),
    );
  }

  static bool _sameBlocks(List<Color>? a, List<Color>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalColors &&
      other.brightness == brightness &&
      other.paper == paper &&
      other.surface == surface &&
      other.foreground == foreground &&
      other.textMuted == textMuted &&
      other.disabled == disabled &&
      other.signal == signal &&
      other.onSignal == onSignal &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.lead == lead &&
      other.blue == blue &&
      other.pink == pink &&
      other.violet == violet &&
      other.onBlock == onBlock &&
      other.scrim == scrim &&
      _sameBlocks(other.blocks, blocks) &&
      other.focusOnLight == focusOnLight &&
      other.focusOnDark == focusOnDark;

  @override
  int get hashCode => Object.hash(
    brightness,
    paper,
    surface,
    foreground,
    textMuted,
    disabled,
    signal,
    onSignal,
    danger,
    onDanger,
    lead,
    blue,
    pink,
    violet,
    onBlock,
    scrim,
    Object.hashAll(blocks),
    focusOnLight,
    focusOnDark,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('paper', paper))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('textMuted', textMuted))
      ..add(ColorProperty('disabled', disabled))
      ..add(ColorProperty('signal', signal))
      ..add(ColorProperty('onSignal', onSignal))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('onDanger', onDanger))
      ..add(ColorProperty('lead', lead))
      ..add(ColorProperty('blue', blue))
      ..add(ColorProperty('pink', pink))
      ..add(ColorProperty('violet', violet))
      ..add(ColorProperty('onBlock', onBlock))
      ..add(ColorProperty('scrim', scrim))
      ..add(IterableProperty<Color>('blocks', _blocks, defaultValue: null))
      ..add(ColorProperty('focusOnLight', _focusOnLight, defaultValue: null))
      ..add(ColorProperty('focusOnDark', _focusOnDark, defaultValue: null));
  }
}

/// Where the hard shadow is, [by] pixels from its surface: down, and right in a text from left to right, or left in one
/// from right to left.
Offset brutalTravelOffset(
  TextDirection direction, [
  double by = BrutalMetrics.shadowOffset,
]) => Offset(direction == TextDirection.rtl ? -by : by, by);

/// Brutalism's text styles, in one font.
@immutable
class BrutalTextTheme with Diagnosticable {
  /// The text styles, each given.
  const BrutalTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.caption,
  });

  /// Brutalism's text styles in [typeface] and the colours of [colors].
  factory BrutalTextTheme.from(
    BrutalColors colors, {
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) {
    TextStyle face(
      double size,
      double height,
      FontWeight weight, {
      double tracking = 0,
      Color? color,
    }) => TextStyle(
      fontFamily: typeface.fontFamily,
      fontFamilyFallback: rawWithKeySigns(
        typeface.fallback.isEmpty ? null : typeface.fallback,
      ),
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color ?? colors.foreground,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    return BrutalTextTheme(
      display: face(40, 44, FontWeight.w700, tracking: -1.2),
      headline: face(28, 32, FontWeight.w700, tracking: -0.6),
      title: face(20, 24, FontWeight.w700, tracking: -0.2),
      body: face(16, 24, FontWeight.w400),
      label: face(16, 20, FontWeight.w600),
      secondary: face(14, 20, FontWeight.w400, color: colors.textMuted),
      caption: face(12, 16, FontWeight.w700, tracking: 0.8),
    );
  }

  /// The largest text, as a number on a coloured card: 40, bold.
  final TextStyle display;

  /// The title of a page: 28, bold.
  final TextStyle headline;

  /// The title of a card, a dialog or a group: 20, bold.
  final TextStyle title;

  /// Text to read: 16.
  final TextStyle body;

  /// The label of a control or the title of a row: 16, semibold.
  final TextStyle label;

  /// Secondary text: 14.
  final TextStyle secondary;

  /// Small headings and tags, shown in capitals: 12, bold.
  final TextStyle caption;

  /// A copy with the given styles replaced.
  BrutalTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? secondary,
    TextStyle? caption,
  }) => BrutalTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    secondary: secondary ?? this.secondary,
    caption: caption ?? this.caption,
  );

  /// These styles with the text colours of [from] changed to those of [to]. Your own colours stay.
  BrutalTextTheme recoloured(BrutalColors from, BrutalColors to) {
    if (identical(from, to) || from == to) return this;
    TextStyle r(TextStyle s) => s.color == from.foreground
        ? s.copyWith(color: to.foreground)
        : s.color == from.textMuted
        ? s.copyWith(color: to.textMuted)
        : s;
    return copyWith(
      display: r(display),
      headline: r(headline),
      title: r(title),
      body: r(body),
      label: r(label),
      secondary: r(secondary),
      caption: r(caption),
    );
  }

  /// These styles in another font, with the same sizes, weights and colours.
  BrutalTextTheme inTypeface(RawTypeface typeface) {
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
    return copyWith(
      display: f(display),
      headline: f(headline),
      title: f(title),
      body: f(body),
      label: f(label),
      secondary: f(secondary),
      caption: f(caption),
    );
  }

  /// Text styles between [a] and [b].
  static BrutalTextTheme lerp(BrutalTextTheme a, BrutalTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return BrutalTextTheme(
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      body: s(a.body, b.body),
      label: s(a.label, b.label),
      secondary: s(a.secondary, b.secondary),
      caption: s(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalTextTheme &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.body == body &&
      other.label == label &&
      other.secondary == secondary &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(display, headline, title, body, label, secondary, caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, style) in [
      ('display', display),
      ('headline', headline),
      ('title', title),
      ('body', body),
      ('label', label),
      ('secondary', secondary),
      ('caption', caption),
    ]) {
      properties.add(DiagnosticsProperty<TextStyle>(name, style));
    }
  }
}

/// The theme of Brutalism: its colours, text styles and font, its density, border and shadow, and the style of each
/// kind of component.
///
/// A component uses its own `style` first, then the one here, then its default.
///
/// ```dart
/// BrutalThemeData.from(signal: const Color(0xFF0A7D4F)).copyWith(filledButtonStyle: const BrutalStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32))))
/// ```
@immutable
class BrutalThemeData with Diagnosticable {
  /// A theme with these values. [BrutalThemeData.light] and [BrutalThemeData.dark] are Brutalism's own.
  ///
  /// By default the border is 2 wide, the shadow is 4 pixels down and towards the end, corners are square, a press
  /// moves a surface into its shadow, small headings are in capitals, and the keyboard focus is a bar in the accent
  /// colour.
  BrutalThemeData({
    required this.colors,
    BrutalTextTheme? textTheme,
    this.typeface = BrutalThemeData.spaceGrotesk,
    this._density,
    this.device,
    this.borderWidth = BrutalMetrics.borderWidth,
    this.borderColor,
    this.borderLine = BrutalBorderLine.single,
    this.shadow = const BrutalShadow(),
    this.shape,
    this.cornerScale = const RawCornerScale(),
    this.press = BrutalPress.sink,
    this.lettering = BrutalLettering.upper,
    this.focusStyle = const BrutalFocusStyle(),
    this.tapTargets = RawTapTargets.fallback,
    this.glyphs = BrutalThemeData.lucide,
    this.motion = BrutalMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.filledButtonStyle,
    this.framedButtonStyle,
    this.textButtonStyle,
    this.destructiveButtonStyle,
    this.iconButtonStyle,
    this.floatingButtonStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.linkStyle,
    this.kbdStyle,
    this.blockStyle,
    this.tagStyle,
    this.chartStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.segmentedButtonStyle,
    this.stepperStyle,
    this.dataTableStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.carouselStyle,
    this.reorderableListStyle,
    this.swipeRowStyle,
    this.pullToRefreshStyle,
    this.treeStyle,
    this.disclosureStyle,
    this.descriptionListStyle,
    this.timelineStyle,
    this.avatarStyle,
    this.badgeStyle,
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
    this.meterStyle,
    this.textFieldStyle,
    this.fieldLabelStyle,
    this.fieldMessageStyle,
    this.noticeStyle,
    this.stateViewStyle,
    this.spinnerStyle,
    this.progressBarStyle,
    this.toastStyle,
    this.sectionHeaderStyle,
    this.listGroupStyle,
    this.ruleStyle,
    this.listTileStyle,
    this.menuStyle,
    this.appBarStyle,
    this.navigationBarStyle,
    this.navigationRailStyle,
    this.sideNavigationStyle,
    this.tabBarStyle,
    this.dialogStyle,
    this.bottomSheetStyle,
    this.sideSheetStyle,
    this.actionSheetStyle,
    this.calendarStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.sliderStyle,
    this.chipStyle,
    this.ratingStyle,
    this.fileDropStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.dialogActionStyle,
    this.formFieldStyle,
    this.brandStyle,
  }) : assert(borderWidth >= 0, 'A rule is 0 px (none) or wider.'),
       textTheme =
           textTheme ?? BrutalTextTheme.from(colors, typeface: typeface);

  /// The theme for light mode.
  factory BrutalThemeData.light({
    BrutalDensity? density,
    BrutalDevice? device,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) => BrutalThemeData(
    colors: const BrutalColors.light(),
    density: density,
    device: device,
    typeface: typeface,
  );

  /// The theme for dark mode.
  factory BrutalThemeData.dark({
    BrutalDensity? density,
    BrutalDevice? device,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) => BrutalThemeData(
    colors: const BrutalColors.dark(),
    density: density,
    device: device,
    typeface: typeface,
  );

  /// A theme with your own accent colour, [signal], and your own font. Borders, shadows and backgrounds stay.
  ///
  /// The main button has exactly this colour, with black or white text, whichever is easier to read. [lead] is the
  /// colour of the most important card; null uses the hue of [signal] with the brightness of Brutalism's lime. [blue],
  /// [pink] and [violet] stay unless given; charts and avatars use them too. The text on them is black, so give light
  /// colours, or change [BrutalColors.onBlock].
  ///
  /// ```dart
  /// final theme = BrutalThemeData.from(signal: const Color(0xFF00C2A8), blue: const Color(0xFF3D7BFF));
  /// ```
  factory BrutalThemeData.from({
    required Color signal,
    Color? lead,
    Color? blue,
    Color? pink,
    Color? violet,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
    Brightness brightness = Brightness.light,
    BrutalDensity? density,
    BrutalDevice? device,
  }) {
    final base = brightness == Brightness.dark
        ? const BrutalColors.dark()
        : const BrutalColors.light();
    return BrutalThemeData(
      colors: base.copyWith(
        signal: signal,
        onSignal: BrutalColors.textOn(signal),
        lead: lead ?? _leadFrom(signal, base),
        blue: blue,
        pink: pink,
        violet: violet,
      ),
      typeface: typeface,
      density: density,
      device: device,
    );
  }

  // The lead block for [signal]: its hue at [base]'s own lead's tone and
  // chroma.
  static Color _leadFrom(Color signal, BrutalColors base) {
    final own = RawHct.fromColor(base.lead);
    return RawHct.fromColor(signal)
        .withTone(own.tone)
        .withChroma(own.chroma)
        .toColor();
  }

  /// Brutalism's own colours, for a list of palettes to choose from.
  ///
  /// Your own palettes are further [RawNamedPalette]s. [BrutalThemeData.fromPalette] makes a theme from one, and
  /// [BrutalApp.palette] and [BrutalHost.palette] take one directly.
  ///
  /// ```dart
  /// BrutalApp(palette: BrutalThemeData.defaultPalette, home: const Text('Shelf'))
  /// ```
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'raw',
    label: 'Raw',
    swatches: [Color(0xFFFF6A13), Color(0xFFB8F229), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFFF7A2E), Color(0xFFB8F229), Color(0xFF121212)],
  );

  /// A theme in the colours of [palette], for [brightness]. The first colour is the accent colour, from which the
  /// colour of the most important card is made too; the others aren't used.
  ///
  /// To choose all colours yourself, use the [BrutalThemeData] constructor with your own [BrutalColors].
  ///
  /// ```dart
  /// BrutalThemeData.fromPalette(BrutalThemeData.defaultPalette, Brightness.dark)
  /// ```
  factory BrutalThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    BrutalDensity? density,
    BrutalDevice? device,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) {
    if (palette == defaultPalette) {
      return brightness == Brightness.dark
          ? BrutalThemeData.dark(
              density: density,
              device: device,
              typeface: typeface,
            )
          : BrutalThemeData.light(
              density: density,
              device: device,
              typeface: typeface,
            );
    }
    return BrutalThemeData.from(
      signal: palette.swatchesFor(brightness).first,
      brightness: brightness,
      density: density,
      device: device,
      typeface: typeface,
    );
  }

  /// The colours.
  final BrutalColors colors;

  /// The text styles.
  final BrutalTextTheme textTheme;

  /// The font: Space Grotesk by default.
  final RawTypeface typeface;

  /// How close the controls are. By default they are compact on macOS, Windows and Linux.
  BrutalDensity get density =>
      _density ?? device?.density ?? BrutalDensity.adaptivePlatformDensity;
  final BrutalDensity? _density;

  /// The device that the components are made for: [BrutalDevice.desktop] or
  /// [BrutalDevice.mobile]. When null, it is the one that the app runs on.
  final BrutalDevice? device;

  /// The width of all borders and lines: 2 by default, and 0 for none.
  final double borderWidth;

  /// The colour of all borders and lines; null uses [BrutalColors.foreground]. Disabled controls and errors keep their
  /// own colour.
  final Color? borderColor;

  /// Whether borders are one line or two, as in a newspaper.
  final BrutalBorderLine borderLine;

  /// The hard shadow of what can be pressed: its distance, colour and pattern.
  final BrutalShadow shadow;

  /// The shape of buttons, fields, chips, cards and dialogs; null leaves them square.
  ///
  /// It can be any [OutlinedBorder], and the border, the shadow and the keyboard focus follow it. A `shape` in a style
  /// comes before it. Cells that share their borders, as in a table, stay square.
  final OutlinedBorder? shape;

  /// The corner radii for `corners` in a style ([RawCorners]). Nothing else uses them.
  final RawCornerScale cornerScale;

  /// What a press does to a surface with a shadow: it moves into it, away from it, or not at all.
  final BrutalPress press;

  /// Whether small headings, tags and the names in a bar are in capitals or as written.
  final BrutalLettering lettering;

  /// How the keyboard focus looks: a bar in the accent colour by default.
  final BrutalFocusStyle focusStyle;

  /// The smallest tap targets: 40 by 40 for a finger and 24 by 24 for the pointer by default.
  final RawTapTargets tapTargets;

  /// The icons that components use, by their names: those of Lucide by default. `glyphs.merge` replaces some.
  final RawGlyphs glyphs;

  /// The animations.
  final BrutalMotion motion;

  /// Your own values in the theme, found by their type with [extension].
  final RawThemeExtensions extensions;

  /// Space Grotesk, which comes with the package.
  static const RawTypeface spaceGrotesk = RawTypeface(
    family: brutalFontFamily,
    package: brutalFontPackage,
    capHeight: brutalCapHeightFactor,
  );

  /// The icons of Lucide, by their names.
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
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.check,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    BrutalGlyph.previous: LucideIcons.arrowLeft,
    BrutalGlyph.next: LucideIcons.arrowRight,
    BrutalGlyph.pull: LucideIcons.arrowDown,
    BrutalGlyph.dateRange: LucideIcons.calendarRange,
    BrutalGlyph.empty: LucideIcons.inbox,
    BrutalGlyph.retry: LucideIcons.rotateCw,
    BrutalGlyph.rating: LucideIcons.star,
    BrutalGlyph.file: LucideIcons.file,
    BrutalGlyph.image: LucideIcons.image,
  });

  /// Your own value of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// The style of [BrutalButton.filled] and a filled [BrutalSplitButton].
  final BrutalStyle? filledButtonStyle;

  /// The style of [BrutalButton] and [BrutalSplitButton].
  final BrutalStyle? framedButtonStyle;

  /// The style of [BrutalButton.text].
  final BrutalStyle? textButtonStyle;

  /// The style of a [BrutalButton] with `isDestructiveAction`, before the one for its kind.
  final BrutalStyle? destructiveButtonStyle;

  /// The style of [BrutalIconButton] and [BrutalAppBarAction].
  final BrutalStyle? iconButtonStyle;

  /// The style of [BrutalFloatingButton].
  final BrutalStyle? floatingButtonStyle;

  /// The style of [BrutalButtonGroup].
  final BrutalStyle? buttonGroupStyle;

  /// The style of [BrutalToggleGroup].
  final BrutalStyle? toggleGroupStyle;

  /// The style of [BrutalLink].
  final BrutalStyle? linkStyle;

  /// The style of [BrutalKbd].
  final BrutalStyle? kbdStyle;

  /// The style of [BrutalBlock].
  final BrutalStyle? blockStyle;

  /// The style of [BrutalTag].
  final BrutalStyle? tagStyle;

  /// The style of [BrutalLineChart], [BrutalAreaChart], [BrutalBarChart], [BrutalPieChart] and [BrutalSparkline].
  final BrutalStyle? chartStyle;

  /// The style of [BrutalCheckbox].
  final BrutalStyle? checkboxStyle;

  /// The style of [BrutalRadio].
  final BrutalStyle? radioStyle;

  /// The style of [BrutalSwitch].
  final BrutalStyle? switchStyle;

  /// The style of [BrutalSegmentedButton].
  final BrutalStyle? segmentedButtonStyle;

  /// The style of [BrutalStepper].
  final BrutalStyle? stepperStyle;

  /// The style of [BrutalDataTable] and [BrutalTable].
  final BrutalStyle? dataTableStyle;

  /// The style of [BrutalScrollArea].
  final BrutalStyle? scrollAreaStyle;

  /// The style of [BrutalSplitView].
  final BrutalStyle? splitViewStyle;

  /// The style of [BrutalCarousel].
  final BrutalStyle? carouselStyle;

  /// The style of [BrutalReorderableList].
  final BrutalStyle? reorderableListStyle;

  /// The style of [BrutalSwipeRow].
  final BrutalStyle? swipeRowStyle;

  /// The style of [BrutalPullToRefresh].
  final BrutalStyle? pullToRefreshStyle;

  /// The style of [BrutalTree].
  final BrutalStyle? treeStyle;

  /// The style of [BrutalDisclosure] and [BrutalDisclosureGroup].
  final BrutalStyle? disclosureStyle;

  /// The style of [BrutalDescriptionList].
  final BrutalStyle? descriptionListStyle;

  /// The style of [BrutalTimeline].
  final BrutalStyle? timelineStyle;

  /// The style of [BrutalAvatar] and [BrutalAvatarGroup].
  final BrutalStyle? avatarStyle;

  /// The style of [BrutalBadge].
  final BrutalStyle? badgeStyle;

  /// The style of [BrutalMedia] and [BrutalThumbnail].
  final BrutalStyle? mediaStyle;

  /// The style of [BrutalSkeleton].
  final BrutalStyle? skeletonStyle;

  /// The style of [BrutalAnimatedRows].
  final BrutalStyle? animatedRowsStyle;

  /// The style of [BrutalArrivingText].
  final BrutalStyle? arrivingTextStyle;

  /// The style of [BrutalCodeBlock].
  final BrutalStyle? codeBlockStyle;

  /// The style of [BrutalCounter].
  final BrutalStyle? counterStyle;

  /// The style of [BrutalFollowEnd].
  final BrutalStyle? followEndStyle;

  /// The style of [BrutalSoundBars].
  final BrutalStyle? soundBarsStyle;

  /// The style of [BrutalSwap].
  final BrutalStyle? swapStyle;

  /// The style of [BrutalWorkMark].
  final BrutalStyle? workMarkStyle;

  /// The style of [BrutalSlideToConfirm] and [BrutalHoldToConfirm].
  final BrutalStyle? confirmStyle;

  /// The style of the list of [BrutalMentions], before [menuStyle].
  final BrutalStyle? mentionsStyle;

  /// The style of the image viewer that [showBrutalImageViewer] opens: `backgroundColor` for the background,
  /// `sideColor` for the lines, and `foregroundColor` and `textStyle` for the title.
  final BrutalStyle? imageViewerStyle;

  /// The style of the cards of [BrutalBoard].
  final BrutalStyle? boardStyle;

  /// The style of [BrutalMeter].
  final BrutalStyle? meterStyle;

  /// The style of all text fields: [BrutalTextField], [BrutalSearchField], [BrutalPasswordField], [BrutalInputGroup],
  /// [BrutalCodeField], [BrutalCombobox], [BrutalTagInput], [BrutalSelect] and [BrutalFieldButton], the fields of the
  /// date pickers, and [BrutalRulerPicker].
  final BrutalStyle? textFieldStyle;

  /// The style of [BrutalFieldLabel], the label above a field.
  final BrutalStyle? fieldLabelStyle;

  /// The style of [BrutalFieldMessage], the help or error text below a field.
  final BrutalStyle? fieldMessageStyle;

  /// The style of [BrutalNotice].
  final BrutalStyle? noticeStyle;

  /// The style of [BrutalStateView].
  final BrutalStyle? stateViewStyle;

  /// The style of [BrutalSpinner].
  final BrutalStyle? spinnerStyle;

  /// The style of [BrutalProgressBar].
  final BrutalStyle? progressBarStyle;

  /// The style of the toasts of [BrutalToaster].
  final BrutalStyle? toastStyle;

  /// The style of [BrutalSectionHeader].
  final BrutalStyle? sectionHeaderStyle;

  /// The style of [BrutalListGroup].
  final BrutalStyle? listGroupStyle;

  /// The style of [BrutalRule].
  final BrutalStyle? ruleStyle;

  /// The style of [BrutalListTile].
  final BrutalStyle? listTileStyle;

  /// The style of all menus and lists that open: [BrutalMenu], [BrutalMenuPanel] and [BrutalMenuRow], and those of a
  /// select, a combobox, a split button, a menu bar and selected text.
  final BrutalStyle? menuStyle;

  /// The style of [BrutalAppBar].
  final BrutalStyle? appBarStyle;

  /// The style of [BrutalNavigationBar], also in a [BrutalScaffold].
  final BrutalStyle? navigationBarStyle;

  /// The style of [BrutalNavigationRail], also in a [BrutalScaffold].
  final BrutalStyle? navigationRailStyle;

  /// The style of [BrutalSideNavigation], also in a [BrutalScaffold].
  final BrutalStyle? sideNavigationStyle;

  /// The style of [BrutalTabBar].
  final BrutalStyle? tabBarStyle;

  /// The style of [BrutalDialog].
  final BrutalStyle? dialogStyle;

  /// The style of [BrutalSheet].
  final BrutalStyle? bottomSheetStyle;

  /// The style of the sheet that [showBrutalSideSheet] opens.
  final BrutalStyle? sideSheetStyle;

  /// The style of the rows that [showBrutalActionSheet] opens.
  final BrutalStyle? actionSheetStyle;

  /// The style of [BrutalCalendar], also in [BrutalDatePicker] and [BrutalDateRangePicker].
  final BrutalStyle? calendarStyle;

  /// The style of [BrutalWheelPicker] and [BrutalTimePicker].
  final BrutalStyle? wheelPickerStyle;

  /// The style of [BrutalColorPicker].
  final BrutalStyle? colorPickerStyle;

  /// The style of [BrutalPopover] and [BrutalHoverCard].
  final BrutalStyle? popoverStyle;

  /// The style of [BrutalTooltip].
  final BrutalStyle? tooltipStyle;

  /// The style of [BrutalSlider], [BrutalRangeSlider] and the knob of [BrutalDialPicker].
  final BrutalStyle? sliderStyle;

  /// The style of [BrutalChip].
  final BrutalStyle? chipStyle;

  /// The style of [BrutalRating].
  final BrutalStyle? ratingStyle;

  /// The style of [BrutalFileDrop].
  final BrutalStyle? fileDropStyle;

  /// The style of [BrutalBreadcrumb].
  final BrutalStyle? breadcrumbStyle;

  /// The style of [BrutalPagination].
  final BrutalStyle? paginationStyle;

  /// The style of [BrutalStepProgress].
  final BrutalStyle? stepProgressStyle;

  /// The style of [BrutalPageDots].
  final BrutalStyle? pageDotsStyle;

  /// The style of [BrutalMenuBar].
  final BrutalStyle? menuBarStyle;

  /// The style of [BrutalCommandPalette].
  final BrutalStyle? commandPaletteStyle;

  /// The style of [BrutalDialogAction].
  final BrutalStyle? dialogActionStyle;

  /// The style of [BrutalFormField]; null uses [textFieldStyle].
  final BrutalStyle? formFieldStyle;

  /// The style of [BrutalBrand].
  final BrutalStyle? brandStyle;

  /// Whether this is a theme for light or dark mode.
  Brightness get brightness => colors.brightness;

  /// The height of a control at this [density]: 48 at [RawDensity.standard], 44 at [RawDensity.comfortable] and 40 at
  /// [RawDensity.compact].
  double get controlHeight => BrutalMetrics.controlHeight + density.heightDelta;

  /// The height of the font's capitals, as a part of its size, by which labels are centred.
  double? get capHeightFactor => typeface.capHeight;

  /// Where the shadow is from its surface in a text of this [direction].
  Offset shadowIn(TextDirection direction) => shadow.shiftIn(direction);

  /// How far the shadow goes past its surface at the most.
  double get shadowReach => shadow.offset.dx.abs() > shadow.offset.dy.abs()
      ? shadow.offset.dx.abs()
      : shadow.offset.dy.abs();

  /// The colour of borders and lines: [borderColor], else [BrutalColors.foreground].
  Color get ruleColor => borderColor ?? colors.foreground;

  /// The colour of the shadow: that of [shadow], else [BrutalColors.foreground].
  Color get shadowColor => shadow.color ?? colors.foreground;

  /// The colour of the keyboard focus on a [background]: that of [focusStyle], else [BrutalColors.focusOnLight] or
  /// [BrutalColors.focusOnDark].
  Color focusColorOn(Color background) =>
      focusStyle.color ??
      (BrutalColors.textOn(background) == const Color(0xFF000000)
          ? colors.focusOnLight
          : colors.focusOnDark);

  /// The colour of the keyboard focus on a page.
  Color get focusColor => focusColorOn(colors.paper);

  /// [words] in capitals as in the language of [locale], or as they are with [BrutalLettering.asWritten].
  String letters(String words, {Locale? locale}) =>
      lettering == BrutalLettering.upper ? upperCaseFor(words, locale) : words;

  /// A copy with the given values replaced. Text styles take new [colors] and a new [typeface] and keep their sizes and
  /// weights.
  BrutalThemeData copyWith({
    BrutalColors? colors,
    BrutalTextTheme? textTheme,
    RawTypeface? typeface,
    BrutalDensity? density,
    BrutalDevice? device,
    double? borderWidth,
    Color? borderColor,
    BrutalBorderLine? borderLine,
    BrutalShadow? shadow,
    OutlinedBorder? shape,
    RawCornerScale? cornerScale,
    BrutalPress? press,
    BrutalLettering? lettering,
    BrutalFocusStyle? focusStyle,
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    BrutalMotion? motion,
    RawThemeExtensions? extensions,
    BrutalStyle? filledButtonStyle,
    BrutalStyle? framedButtonStyle,
    BrutalStyle? textButtonStyle,
    BrutalStyle? destructiveButtonStyle,
    BrutalStyle? iconButtonStyle,
    BrutalStyle? floatingButtonStyle,
    BrutalStyle? buttonGroupStyle,
    BrutalStyle? toggleGroupStyle,
    BrutalStyle? linkStyle,
    BrutalStyle? kbdStyle,
    BrutalStyle? blockStyle,
    BrutalStyle? tagStyle,
    BrutalStyle? chartStyle,
    BrutalStyle? checkboxStyle,
    BrutalStyle? radioStyle,
    BrutalStyle? switchStyle,
    BrutalStyle? segmentedButtonStyle,
    BrutalStyle? stepperStyle,
    BrutalStyle? dataTableStyle,
    BrutalStyle? scrollAreaStyle,
    BrutalStyle? splitViewStyle,
    BrutalStyle? carouselStyle,
    BrutalStyle? reorderableListStyle,
    BrutalStyle? swipeRowStyle,
    BrutalStyle? pullToRefreshStyle,
    BrutalStyle? treeStyle,
    BrutalStyle? disclosureStyle,
    BrutalStyle? descriptionListStyle,
    BrutalStyle? timelineStyle,
    BrutalStyle? avatarStyle,
    BrutalStyle? badgeStyle,
    BrutalStyle? mediaStyle,
    BrutalStyle? skeletonStyle,
    BrutalStyle? animatedRowsStyle,
    BrutalStyle? arrivingTextStyle,
    BrutalStyle? codeBlockStyle,
    BrutalStyle? counterStyle,
    BrutalStyle? followEndStyle,
    BrutalStyle? soundBarsStyle,
    BrutalStyle? swapStyle,
    BrutalStyle? workMarkStyle,
    BrutalStyle? confirmStyle,
    BrutalStyle? mentionsStyle,
    BrutalStyle? imageViewerStyle,
    BrutalStyle? boardStyle,
    BrutalStyle? meterStyle,
    BrutalStyle? textFieldStyle,
    BrutalStyle? fieldLabelStyle,
    BrutalStyle? fieldMessageStyle,
    BrutalStyle? noticeStyle,
    BrutalStyle? stateViewStyle,
    BrutalStyle? spinnerStyle,
    BrutalStyle? progressBarStyle,
    BrutalStyle? toastStyle,
    BrutalStyle? sectionHeaderStyle,
    BrutalStyle? listGroupStyle,
    BrutalStyle? ruleStyle,
    BrutalStyle? listTileStyle,
    BrutalStyle? menuStyle,
    BrutalStyle? appBarStyle,
    BrutalStyle? navigationBarStyle,
    BrutalStyle? navigationRailStyle,
    BrutalStyle? sideNavigationStyle,
    BrutalStyle? tabBarStyle,
    BrutalStyle? dialogStyle,
    BrutalStyle? bottomSheetStyle,
    BrutalStyle? sideSheetStyle,
    BrutalStyle? actionSheetStyle,
    BrutalStyle? calendarStyle,
    BrutalStyle? wheelPickerStyle,
    BrutalStyle? colorPickerStyle,
    BrutalStyle? popoverStyle,
    BrutalStyle? tooltipStyle,
    BrutalStyle? sliderStyle,
    BrutalStyle? chipStyle,
    BrutalStyle? ratingStyle,
    BrutalStyle? fileDropStyle,
    BrutalStyle? breadcrumbStyle,
    BrutalStyle? paginationStyle,
    BrutalStyle? stepProgressStyle,
    BrutalStyle? pageDotsStyle,
    BrutalStyle? menuBarStyle,
    BrutalStyle? commandPaletteStyle,
    BrutalStyle? dialogActionStyle,
    BrutalStyle? formFieldStyle,
    BrutalStyle? brandStyle,
  }) => BrutalThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null && typeface == null
            ? this.textTheme
            : _restyled(
                this.textTheme.recoloured(this.colors, colors ?? this.colors),
                typeface,
              )),
    typeface: typeface ?? this.typeface,
    density: density ?? _density,
    device: device ?? this.device,
    borderWidth: borderWidth ?? this.borderWidth,
    borderColor: borderColor ?? this.borderColor,
    borderLine: borderLine ?? this.borderLine,
    shadow: shadow ?? this.shadow,
    shape: shape ?? this.shape,
    cornerScale: cornerScale ?? this.cornerScale,
    press: press ?? this.press,
    lettering: lettering ?? this.lettering,
    focusStyle: focusStyle ?? this.focusStyle,
    tapTargets: tapTargets ?? this.tapTargets,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    extensions: extensions ?? this.extensions,
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    framedButtonStyle: framedButtonStyle ?? this.framedButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    destructiveButtonStyle:
        destructiveButtonStyle ?? this.destructiveButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    floatingButtonStyle: floatingButtonStyle ?? this.floatingButtonStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    blockStyle: blockStyle ?? this.blockStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    stepperStyle: stepperStyle ?? this.stepperStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeRowStyle: swipeRowStyle ?? this.swipeRowStyle,
    pullToRefreshStyle: pullToRefreshStyle ?? this.pullToRefreshStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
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
    meterStyle: meterStyle ?? this.meterStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    fieldLabelStyle: fieldLabelStyle ?? this.fieldLabelStyle,
    fieldMessageStyle: fieldMessageStyle ?? this.fieldMessageStyle,
    noticeStyle: noticeStyle ?? this.noticeStyle,
    stateViewStyle: stateViewStyle ?? this.stateViewStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    progressBarStyle: progressBarStyle ?? this.progressBarStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    listGroupStyle: listGroupStyle ?? this.listGroupStyle,
    ruleStyle: ruleStyle ?? this.ruleStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationBarStyle: navigationBarStyle ?? this.navigationBarStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    sideNavigationStyle: sideNavigationStyle ?? this.sideNavigationStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    bottomSheetStyle: bottomSheetStyle ?? this.bottomSheetStyle,
    sideSheetStyle: sideSheetStyle ?? this.sideSheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileDropStyle: fileDropStyle ?? this.fileDropStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    dialogActionStyle: dialogActionStyle ?? this.dialogActionStyle,
    formFieldStyle: formFieldStyle ?? this.formFieldStyle,
    brandStyle: brandStyle ?? this.brandStyle,
  );

  static BrutalTextTheme _restyled(
    BrutalTextTheme type,
    RawTypeface? typeface,
  ) => typeface == null ? type : type.inTypeface(typeface);

  /// A theme between [a] and [b], for [AnimatedBrutalTheme].
  static BrutalThemeData lerp(BrutalThemeData a, BrutalThemeData b, double t) {
    if (identical(a, b)) return a;
    double between(double x, double y) => x + (y - x) * t;
    return BrutalThemeData(
      colors: BrutalColors.lerp(a.colors, b.colors, t),
      textTheme: BrutalTextTheme.lerp(a.textTheme, b.textTheme, t),
      typeface: t < 0.5 ? a.typeface : b.typeface,
      density: a._density == null && b._density == null
          ? null
          : BrutalDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
      borderWidth: between(a.borderWidth, b.borderWidth),
      borderColor: Color.lerp(a.borderColor, b.borderColor, t),
      borderLine: t < 0.5 ? a.borderLine : b.borderLine,
      shadow: BrutalShadow.lerp(a.shadow, b.shadow, t),
      shape: t < 0.5 ? a.shape : b.shape,
      cornerScale: RawCornerScale.lerp(a.cornerScale, b.cornerScale, t),
      press: t < 0.5 ? a.press : b.press,
      lettering: t < 0.5 ? a.lettering : b.lettering,
      focusStyle: BrutalFocusStyle.lerp(a.focusStyle, b.focusStyle, t),
      tapTargets: RawTapTargets.lerp(a.tapTargets, b.tapTargets, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: BrutalMotion.lerp(a.motion, b.motion, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      filledButtonStyle: RawStyle.lerp(
        a.filledButtonStyle,
        b.filledButtonStyle,
        t,
      ),
      framedButtonStyle: RawStyle.lerp(
        a.framedButtonStyle,
        b.framedButtonStyle,
        t,
      ),
      textButtonStyle: RawStyle.lerp(a.textButtonStyle, b.textButtonStyle, t),
      destructiveButtonStyle: RawStyle.lerp(
        a.destructiveButtonStyle,
        b.destructiveButtonStyle,
        t,
      ),
      iconButtonStyle: RawStyle.lerp(a.iconButtonStyle, b.iconButtonStyle, t),
      floatingButtonStyle: RawStyle.lerp(
        a.floatingButtonStyle,
        b.floatingButtonStyle,
        t,
      ),
      buttonGroupStyle: RawStyle.lerp(
        a.buttonGroupStyle,
        b.buttonGroupStyle,
        t,
      ),
      toggleGroupStyle: RawStyle.lerp(
        a.toggleGroupStyle,
        b.toggleGroupStyle,
        t,
      ),
      linkStyle: RawStyle.lerp(a.linkStyle, b.linkStyle, t),
      kbdStyle: RawStyle.lerp(a.kbdStyle, b.kbdStyle, t),
      blockStyle: RawStyle.lerp(a.blockStyle, b.blockStyle, t),
      tagStyle: RawStyle.lerp(a.tagStyle, b.tagStyle, t),
      chartStyle: RawStyle.lerp(a.chartStyle, b.chartStyle, t),
      checkboxStyle: RawStyle.lerp(a.checkboxStyle, b.checkboxStyle, t),
      radioStyle: RawStyle.lerp(a.radioStyle, b.radioStyle, t),
      switchStyle: RawStyle.lerp(a.switchStyle, b.switchStyle, t),
      segmentedButtonStyle: RawStyle.lerp(
        a.segmentedButtonStyle,
        b.segmentedButtonStyle,
        t,
      ),
      stepperStyle: RawStyle.lerp(a.stepperStyle, b.stepperStyle, t),
      dataTableStyle: RawStyle.lerp(a.dataTableStyle, b.dataTableStyle, t),
      scrollAreaStyle: RawStyle.lerp(a.scrollAreaStyle, b.scrollAreaStyle, t),
      splitViewStyle: RawStyle.lerp(a.splitViewStyle, b.splitViewStyle, t),
      carouselStyle: RawStyle.lerp(a.carouselStyle, b.carouselStyle, t),
      reorderableListStyle: RawStyle.lerp(
        a.reorderableListStyle,
        b.reorderableListStyle,
        t,
      ),
      swipeRowStyle: RawStyle.lerp(a.swipeRowStyle, b.swipeRowStyle, t),
      pullToRefreshStyle: RawStyle.lerp(
        a.pullToRefreshStyle,
        b.pullToRefreshStyle,
        t,
      ),
      treeStyle: RawStyle.lerp(a.treeStyle, b.treeStyle, t),
      disclosureStyle: RawStyle.lerp(a.disclosureStyle, b.disclosureStyle, t),
      descriptionListStyle: RawStyle.lerp(
        a.descriptionListStyle,
        b.descriptionListStyle,
        t,
      ),
      timelineStyle: RawStyle.lerp(a.timelineStyle, b.timelineStyle, t),
      avatarStyle: RawStyle.lerp(a.avatarStyle, b.avatarStyle, t),
      badgeStyle: RawStyle.lerp(a.badgeStyle, b.badgeStyle, t),
      mediaStyle: RawStyle.lerp(a.mediaStyle, b.mediaStyle, t),
      skeletonStyle: RawStyle.lerp(a.skeletonStyle, b.skeletonStyle, t),
      animatedRowsStyle: RawStyle.lerp(
        a.animatedRowsStyle,
        b.animatedRowsStyle,
        t,
      ),
      arrivingTextStyle: RawStyle.lerp(
        a.arrivingTextStyle,
        b.arrivingTextStyle,
        t,
      ),
      codeBlockStyle: RawStyle.lerp(a.codeBlockStyle, b.codeBlockStyle, t),
      counterStyle: RawStyle.lerp(a.counterStyle, b.counterStyle, t),
      followEndStyle: RawStyle.lerp(a.followEndStyle, b.followEndStyle, t),
      soundBarsStyle: RawStyle.lerp(a.soundBarsStyle, b.soundBarsStyle, t),
      swapStyle: RawStyle.lerp(a.swapStyle, b.swapStyle, t),
      workMarkStyle: RawStyle.lerp(a.workMarkStyle, b.workMarkStyle, t),
      confirmStyle: RawStyle.lerp(a.confirmStyle, b.confirmStyle, t),
      mentionsStyle: RawStyle.lerp(a.mentionsStyle, b.mentionsStyle, t),
      imageViewerStyle: RawStyle.lerp(
        a.imageViewerStyle,
        b.imageViewerStyle,
        t,
      ),
      boardStyle: RawStyle.lerp(a.boardStyle, b.boardStyle, t),
      meterStyle: RawStyle.lerp(a.meterStyle, b.meterStyle, t),
      textFieldStyle: RawStyle.lerp(a.textFieldStyle, b.textFieldStyle, t),
      fieldLabelStyle: RawStyle.lerp(a.fieldLabelStyle, b.fieldLabelStyle, t),
      fieldMessageStyle: RawStyle.lerp(
        a.fieldMessageStyle,
        b.fieldMessageStyle,
        t,
      ),
      noticeStyle: RawStyle.lerp(a.noticeStyle, b.noticeStyle, t),
      stateViewStyle: RawStyle.lerp(a.stateViewStyle, b.stateViewStyle, t),
      spinnerStyle: RawStyle.lerp(a.spinnerStyle, b.spinnerStyle, t),
      progressBarStyle: RawStyle.lerp(
        a.progressBarStyle,
        b.progressBarStyle,
        t,
      ),
      toastStyle: RawStyle.lerp(a.toastStyle, b.toastStyle, t),
      sectionHeaderStyle: RawStyle.lerp(
        a.sectionHeaderStyle,
        b.sectionHeaderStyle,
        t,
      ),
      listGroupStyle: RawStyle.lerp(a.listGroupStyle, b.listGroupStyle, t),
      ruleStyle: RawStyle.lerp(a.ruleStyle, b.ruleStyle, t),
      listTileStyle: RawStyle.lerp(a.listTileStyle, b.listTileStyle, t),
      menuStyle: RawStyle.lerp(a.menuStyle, b.menuStyle, t),
      appBarStyle: RawStyle.lerp(a.appBarStyle, b.appBarStyle, t),
      navigationBarStyle: RawStyle.lerp(
        a.navigationBarStyle,
        b.navigationBarStyle,
        t,
      ),
      navigationRailStyle: RawStyle.lerp(
        a.navigationRailStyle,
        b.navigationRailStyle,
        t,
      ),
      sideNavigationStyle: RawStyle.lerp(
        a.sideNavigationStyle,
        b.sideNavigationStyle,
        t,
      ),
      tabBarStyle: RawStyle.lerp(a.tabBarStyle, b.tabBarStyle, t),
      dialogStyle: RawStyle.lerp(a.dialogStyle, b.dialogStyle, t),
      bottomSheetStyle: RawStyle.lerp(
        a.bottomSheetStyle,
        b.bottomSheetStyle,
        t,
      ),
      sideSheetStyle: RawStyle.lerp(a.sideSheetStyle, b.sideSheetStyle, t),
      actionSheetStyle: RawStyle.lerp(
        a.actionSheetStyle,
        b.actionSheetStyle,
        t,
      ),
      calendarStyle: RawStyle.lerp(a.calendarStyle, b.calendarStyle, t),
      wheelPickerStyle: RawStyle.lerp(
        a.wheelPickerStyle,
        b.wheelPickerStyle,
        t,
      ),
      colorPickerStyle: RawStyle.lerp(
        a.colorPickerStyle,
        b.colorPickerStyle,
        t,
      ),
      popoverStyle: RawStyle.lerp(a.popoverStyle, b.popoverStyle, t),
      tooltipStyle: RawStyle.lerp(a.tooltipStyle, b.tooltipStyle, t),
      sliderStyle: RawStyle.lerp(a.sliderStyle, b.sliderStyle, t),
      chipStyle: RawStyle.lerp(a.chipStyle, b.chipStyle, t),
      ratingStyle: RawStyle.lerp(a.ratingStyle, b.ratingStyle, t),
      fileDropStyle: RawStyle.lerp(a.fileDropStyle, b.fileDropStyle, t),
      breadcrumbStyle: RawStyle.lerp(a.breadcrumbStyle, b.breadcrumbStyle, t),
      paginationStyle: RawStyle.lerp(a.paginationStyle, b.paginationStyle, t),
      stepProgressStyle: RawStyle.lerp(
        a.stepProgressStyle,
        b.stepProgressStyle,
        t,
      ),
      pageDotsStyle: RawStyle.lerp(a.pageDotsStyle, b.pageDotsStyle, t),
      menuBarStyle: RawStyle.lerp(a.menuBarStyle, b.menuBarStyle, t),
      commandPaletteStyle: RawStyle.lerp(
        a.commandPaletteStyle,
        b.commandPaletteStyle,
        t,
      ),
      dialogActionStyle: RawStyle.lerp(
        a.dialogActionStyle,
        b.dialogActionStyle,
        t,
      ),
      formFieldStyle: RawStyle.lerp(a.formFieldStyle, b.formFieldStyle, t),
      brandStyle: RawStyle.lerp(a.brandStyle, b.brandStyle, t),
    );
  }

  /// All component styles with their names.
  List<(String, BrutalStyle?)> get _partStyles => [
    ('filledButtonStyle', filledButtonStyle),
    ('framedButtonStyle', framedButtonStyle),
    ('textButtonStyle', textButtonStyle),
    ('destructiveButtonStyle', destructiveButtonStyle),
    ('iconButtonStyle', iconButtonStyle),
    ('floatingButtonStyle', floatingButtonStyle),
    ('buttonGroupStyle', buttonGroupStyle),
    ('toggleGroupStyle', toggleGroupStyle),
    ('linkStyle', linkStyle),
    ('kbdStyle', kbdStyle),
    ('blockStyle', blockStyle),
    ('tagStyle', tagStyle),
    ('chartStyle', chartStyle),
    ('checkboxStyle', checkboxStyle),
    ('radioStyle', radioStyle),
    ('switchStyle', switchStyle),
    ('segmentedButtonStyle', segmentedButtonStyle),
    ('stepperStyle', stepperStyle),
    ('dataTableStyle', dataTableStyle),
    ('scrollAreaStyle', scrollAreaStyle),
    ('splitViewStyle', splitViewStyle),
    ('carouselStyle', carouselStyle),
    ('reorderableListStyle', reorderableListStyle),
    ('swipeRowStyle', swipeRowStyle),
    ('pullToRefreshStyle', pullToRefreshStyle),
    ('treeStyle', treeStyle),
    ('disclosureStyle', disclosureStyle),
    ('descriptionListStyle', descriptionListStyle),
    ('timelineStyle', timelineStyle),
    ('avatarStyle', avatarStyle),
    ('badgeStyle', badgeStyle),
    ('mediaStyle', mediaStyle),
    ('skeletonStyle', skeletonStyle),
    ('animatedRowsStyle', animatedRowsStyle),
    ('arrivingTextStyle', arrivingTextStyle),
    ('codeBlockStyle', codeBlockStyle),
    ('counterStyle', counterStyle),
    ('followEndStyle', followEndStyle),
    ('soundBarsStyle', soundBarsStyle),
    ('swapStyle', swapStyle),
    ('workMarkStyle', workMarkStyle),
    ('confirmStyle', confirmStyle),
    ('mentionsStyle', mentionsStyle),
    ('imageViewerStyle', imageViewerStyle),
    ('boardStyle', boardStyle),
    ('meterStyle', meterStyle),
    ('textFieldStyle', textFieldStyle),
    ('fieldLabelStyle', fieldLabelStyle),
    ('fieldMessageStyle', fieldMessageStyle),
    ('noticeStyle', noticeStyle),
    ('stateViewStyle', stateViewStyle),
    ('spinnerStyle', spinnerStyle),
    ('progressBarStyle', progressBarStyle),
    ('toastStyle', toastStyle),
    ('sectionHeaderStyle', sectionHeaderStyle),
    ('listGroupStyle', listGroupStyle),
    ('ruleStyle', ruleStyle),
    ('listTileStyle', listTileStyle),
    ('menuStyle', menuStyle),
    ('appBarStyle', appBarStyle),
    ('navigationBarStyle', navigationBarStyle),
    ('navigationRailStyle', navigationRailStyle),
    ('sideNavigationStyle', sideNavigationStyle),
    ('tabBarStyle', tabBarStyle),
    ('dialogStyle', dialogStyle),
    ('bottomSheetStyle', bottomSheetStyle),
    ('sideSheetStyle', sideSheetStyle),
    ('actionSheetStyle', actionSheetStyle),
    ('calendarStyle', calendarStyle),
    ('wheelPickerStyle', wheelPickerStyle),
    ('colorPickerStyle', colorPickerStyle),
    ('popoverStyle', popoverStyle),
    ('tooltipStyle', tooltipStyle),
    ('sliderStyle', sliderStyle),
    ('chipStyle', chipStyle),
    ('ratingStyle', ratingStyle),
    ('fileDropStyle', fileDropStyle),
    ('breadcrumbStyle', breadcrumbStyle),
    ('paginationStyle', paginationStyle),
    ('stepProgressStyle', stepProgressStyle),
    ('pageDotsStyle', pageDotsStyle),
    ('menuBarStyle', menuBarStyle),
    ('commandPaletteStyle', commandPaletteStyle),
    ('dialogActionStyle', dialogActionStyle),
    ('formFieldStyle', formFieldStyle),
    ('brandStyle', brandStyle),
  ];

  @override
  bool operator ==(Object other) =>
      other is BrutalThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.typeface == typeface &&
      other._density == _density &&
      other.device == device &&
      other.borderWidth == borderWidth &&
      other.borderColor == borderColor &&
      other.borderLine == borderLine &&
      other.shadow == shadow &&
      other.shape == shape &&
      other.cornerScale == cornerScale &&
      other.press == press &&
      other.lettering == lettering &&
      other.focusStyle == focusStyle &&
      other.tapTargets == tapTargets &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.extensions == extensions &&
      listEquals(
        [for (final (_, s) in other._partStyles) s],
        [for (final (_, s) in _partStyles) s],
      );

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    typeface,
    _density,
    device,
    borderWidth,
    borderColor,
    borderLine,
    shadow,
    shape,
    cornerScale,
    Object.hash(
      press,
      lettering,
      focusStyle,
      tapTargets,
      glyphs,
      motion,
      extensions,
    ),
    Object.hashAll([for (final (_, s) in _partStyles) s]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BrutalColors>('colors', colors))
      ..add(DiagnosticsProperty<BrutalTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<BrutalDensity>('density', density))
      ..add(EnumProperty<BrutalDevice>('device', device, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth))
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(EnumProperty<BrutalBorderLine>('borderLine', borderLine))
      ..add(DiagnosticsProperty<BrutalShadow>('shadow', shadow))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(DiagnosticsProperty<RawCornerScale>('cornerScale', cornerScale))
      ..add(EnumProperty<BrutalPress>('press', press))
      ..add(EnumProperty<BrutalLettering>('lettering', lettering))
      ..add(DiagnosticsProperty<BrutalFocusStyle>('focusStyle', focusStyle))
      ..add(DiagnosticsProperty<RawTapTargets>('tapTargets', tapTargets))
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(DiagnosticsProperty<BrutalMotion>('motion', motion))
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions))
      ..add(DoubleProperty('controlHeight', controlHeight));
    for (final (name, style) in _partStyles) {
      properties.add(
        DiagnosticsProperty<BrutalStyle>(name, style, defaultValue: null),
      );
    }
  }
}

/// Gives Brutalism's theme to everything below it. [BrutalApp] and [BrutalHost] have one for the whole app; another one
/// inside a page changes only what it holds.
///
/// It also sets the text style, the scrollbar and the smallest tap targets.
///
/// ```dart
/// BrutalTheme(data: BrutalThemeData.dark(), child: const BrutalBlock(child: Text('Night shift')))
/// ```
class BrutalTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const BrutalTheme({super.key, required this.data, required this.child});

  /// The theme.
  final BrutalThemeData data;

  /// What uses the theme.
  final Widget child;

  static final BrutalThemeData _fallback = BrutalThemeData.light();

  /// The theme above [context], or the one for light mode when there is none.
  static BrutalThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static BrutalThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedBrutalTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return _InheritedBrutalTheme(
      theme: this,
      child: ScrollConfiguration(
        behavior: BrutalScrollBehavior(colors.textMuted),
        child: RawTypefaceScope(
          typefaces: [data.typeface],
          child: RawSpacingScope(
            // Brutal keeps ui_core's 4 px grid.
            spacing: RawSpacing.fallback,
            child: RawTapTargetScope(
              // What is made for a finger is as large to press with a mouse.
              targets: data.device == BrutalDevice.mobile
                  ? data.tapTargets.copyWith(pointer: data.tapTargets.touch)
                  : data.tapTargets,
              child: DefaultSelectionStyle(
                cursorColor: colors.foreground,
                selectionColor: colors.signal.withValues(alpha: 0.4),
                child: IconTheme(
                  data: IconThemeData(color: colors.foreground, size: 20),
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
    properties.add(DiagnosticsProperty<BrutalThemeData>('data', data));
  }
}

class _InheritedBrutalTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedBrutalTheme({required this.theme, required super.child});

  final BrutalTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BrutalTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedBrutalTheme old) =>
      theme.data != old.theme.data;
}

/// A [BrutalTheme] that changes gradually when [data] changes, as `AnimatedTheme` does. With Reduce Motion it changes
/// at once.
///
/// ```dart
/// AnimatedBrutalTheme(data: dark ? BrutalThemeData.dark() : BrutalThemeData.light(), child: page)
/// ```
class AnimatedBrutalTheme extends ImplicitlyAnimatedWidget {
  /// Changes to a new [data] gradually.
  const AnimatedBrutalTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 160),
    super.onEnd,
  });

  /// The theme.
  final BrutalThemeData data;

  /// What uses the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedBrutalTheme> createState() =>
      _AnimatedBrutalThemeState();
}

class _AnimatedBrutalThemeState
    extends AnimatedWidgetBaseState<AnimatedBrutalTheme> {
  _BrutalThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => _BrutalThemeTween(begin: value as BrutalThemeData),
    ) as _BrutalThemeTween?;
  }

  @override
  Widget build(BuildContext context) => BrutalTheme(
    data: rawReduceMotionOf(context) ? widget.data : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _BrutalThemeTween extends Tween<BrutalThemeData> {
  _BrutalThemeTween({super.begin});

  @override
  BrutalThemeData lerp(double t) => BrutalThemeData.lerp(begin!, end!, t);
}

/// Reads the theme from a [BuildContext].
extension BrutalThemeContext on BuildContext {
  /// The theme above this context, as [BrutalTheme.of].
  BrutalThemeData get brutalTheme => BrutalTheme.of(this);
}

/// How scroll views look: with a square scrollbar on macOS, Windows and Linux, and with Android's stretch at the end.
///
/// [BrutalTheme] sets it for everything below it. [BrutalScrollArea] has a scrollbar of its own.
///
/// ```dart
/// ScrollConfiguration(behavior: BrutalScrollBehavior(BrutalTheme.of(context).colors.textMuted), child: ListView(children: const [Text('Stoner')]))
/// ```
@immutable
class BrutalScrollBehavior extends ScrollBehavior {
  /// Scroll views with a scrollbar in the colour [thumb].
  const BrutalScrollBehavior(this.thumb);

  /// The colour of the scrollbar.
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
      thumbColor: thumb,
      thickness: 6,
      radius: Radius.zero,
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
  bool shouldNotify(BrutalScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
