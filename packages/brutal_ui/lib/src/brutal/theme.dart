/// Brutal's theme: its colours, its type, its one rule and one shadow, its
/// density, and the [BrutalTheme] every app installs once in its `builder:`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app.dart' show brutalPageTransitions;
import 'fonts.dart';
import 'options.dart';
import 'shared/glyph_slot.dart' show BrutalGlyph;
import 'shared/platform_words.dart';

/// How one part of Brutal looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// component theme on [BrutalThemeData], then from the look's own default.
///
/// ```dart
/// final wide = BrutalStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef BrutalStyle = RawStyle;

/// How tight Brutal's controls stand: [RawDensity.standard] (a 48 px
/// control), [RawDensity.comfortable] (44) or [RawDensity.compact] (40).
/// A control's tap target stays at the minimum for the input whatever the
/// density.
typedef BrutalDensity = RawDensity;

/// The look's measures by default: one rule and one shadow, the same on every
/// part. A theme moves the rule ([BrutalThemeData.borderWidth]) and the
/// shadow ([BrutalThemeData.shadow]) to any value.
abstract final class BrutalMetrics {
  /// The width of every rule by default: a control's border, a cell's
  /// divider, a table's grid line. [BrutalThemeData.borderWidth] is the one
  /// parts read.
  static const double borderWidth = 2;

  /// How far the hard shadow stands from its surface by default, down and
  /// toward the end side (right in left-to-right text), and how far a press
  /// moves the surface. [BrutalThemeData.shadow]'s offset is the one parts read.
  static const double shadowOffset = 4;

  /// The inset of a focus bar in a cell with shared dividers by default
  /// ([BrutalFocusStyle.gap]).
  static const double focusGap = 2;

  /// The thickness of a focus bar by default ([BrutalFocusStyle.width]).
  static const double focusWidth = 2;

  /// A control's height at [RawDensity.standard], before density.
  static const double controlHeight = 48;

  /// The widest a form, a dialog or a reading column stands.
  static const double readingWidth = 560;
}

/// Brutal's spacing, on a 4 px grid ([RawSpacingScope] declares it).
abstract final class BrutalSpacing {
  /// The grid every gap, inset and offset stands on.
  static const double grid = 4;

  /// Inside a control: an icon and its text.
  static const double tight = 4;

  /// Between a label and its field, between lines of one item.
  static const double small = 8;

  /// Inside a cell: the space round a tag, a short gap in a row.
  static const double medium = 12;

  /// A block's and a row's inset, and the page margin on a phone.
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

/// Brutal's motion, as ui_core's motion tokens: by default springs only, all
/// critically damped, so nothing overshoots or bounces. Each runs under the
/// motion mode in force (`RawMotionScope`, the reader's Reduce Motion), and
/// a part's own style `motion` wins over its token here. ui_core's overlays
/// (a dialog, a sheet, a menu, a toast) and moving indicators run as springs:
/// a timed token runs there as a critically damped spring that settles in its
/// time, and [RawMotion.none] lands at once.
///
/// ```dart
/// BrutalThemeData.light().copyWith(motion: BrutalMotion.off)
/// ```
@immutable
class BrutalMotion with Diagnosticable {
  /// Brutal's tokens, each replaceable.
  const BrutalMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 3000),
    this.color = const RawMotion.spring(dampingRatio: 1, stiffness: 2400),
    this.move = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.overlay = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
  });

  /// Brutal's own motion.
  static const BrutalMotion standard = BrutalMotion();

  /// No motion: every part lands where it goes at once.
  static const BrutalMotion off = BrutalMotion(
    press: RawMotion.none,
    color: RawMotion.none,
    move: RawMotion.none,
    overlay: RawMotion.none,
  );

  /// A press and its release: the surface sliding into its shadow and back.
  final RawMotion press;

  /// A fill, a rule or a word changing colour: by default settled within
  /// 150 ms, so a frequent control never lags a finger.
  final RawMotion color;

  /// A thumb, an indicator or a check moving across its control.
  final RawMotion move;

  /// A dialog, a sheet, a menu or a toast arriving or leaving.
  final RawMotion overlay;

  /// [move] as a spring ([brutalSpringOf]), for an indicator that runs on
  /// one.
  ({double dampingRatio, double stiffness}) get moveSpring =>
      brutalSpringOf(move);

  /// [overlay] as a spring ([brutalSpringOf]), for ui_core's overlays.
  ({double dampingRatio, double stiffness}) get overlaySpring =>
      brutalSpringOf(overlay);

  /// A copy with the given tokens replaced.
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

  /// Between [a] and [b] at [t]: like tokens blend, unlike ones step at half
  /// way.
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

/// [motion] as a spring, for ui_core's parts that run on one (overlays,
/// indicators): a spring as it is, a timed token as a critically damped
/// spring that settles (to 1%) in its time, [RawMotion.none] as one stiff
/// enough to land within a frame.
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

/// Brutal's colours, by role.
///
/// [foreground] draws every rule, every shadow and every word, and fills a chosen
/// thing; [paper] is the page. One [signal] marks the main action. The four
/// block colours ([lead], [blue], [pink], [violet]) are spent one per screen
/// on its lead block, to say which part of an app it is; words on them are
/// [onBlock].
@immutable
class BrutalColors with Diagnosticable {
  /// Colours given one by one; [BrutalColors.light] and [BrutalColors.dark]
  /// are the look's own.
  const BrutalColors({
    required this.brightness,
    required this.paper,
    required this.surface,
    Color? foreground,
    @Deprecated('Use foreground. This was deprecated in brutal_ui 4.1.0.')
    Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in brutal_ui 4.1.0.')
    Color? inkMuted,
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
  }) : assert((textMuted ?? inkMuted) != null, 'BrutalColors needs textMuted.'),
       textMuted = textMuted ?? inkMuted ?? const Color(0x00000000),
       assert((foreground ?? ink) != null, 'BrutalColors needs foreground.'),
       foreground = foreground ?? ink ?? const Color(0x00000000),
       lead = lead ?? const Color(0xFFB8F229),
       // ignore: prefer_initializing_formals, the getter keeps the name.
       _blocks = blocks,
       // ignore: prefer_initializing_formals, the getter keeps the name.
       _focusOnLight = focusOnLight,
       // ignore: prefer_initializing_formals, the getter keeps the name.
       _focusOnDark = focusOnDark;

  /// The look in light mode: a white page, black rules and shadows.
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

  /// The look in dark mode: a near-black page, white rules and shadows, and the
  /// blocks still saturated, with black words on them.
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

  /// Whether these are colours in light or dark mode.
  final Brightness brightness;

  /// The page.
  final Color paper;

  /// A surface: a button's, a field's, a block's without a colour. In dark mode a
  /// step lighter than [paper].
  final Color surface;

  /// Rules, shadows, words, and the fill of a chosen thing.
  final Color foreground;

  /// The same as [foreground].
  @Deprecated('Use foreground. This was deprecated in brutal_ui 4.1.0.')
  Color get ink => foreground;

  /// Supporting words: a row's second line, a field's help.
  final Color textMuted;

  /// The same as [textMuted].
  @Deprecated('Use textMuted. This was deprecated in brutal_ui 4.1.0.')
  Color get inkMuted => textMuted;

  /// The rule and words of a control that is off.
  final Color disabled;

  /// The main action's surface.
  final Color signal;

  /// Words and icons on [signal].
  final Color onSignal;

  /// A destructive action's colour, and an error's.
  final Color danger;

  /// Words and icons on [danger].
  final Color onDanger;

  /// The lead block's colour, the block colour a palette makes its own: a
  /// screen's one block, a chosen row, a span's days. The look's own lime by
  /// default; a palette recolours it (peach in Zine, yellow in Riso).
  final Color lead;

  /// A block colour: blue.
  final Color blue;

  /// A block colour: pink.
  final Color pink;

  /// A block colour: violet.
  final Color violet;

  /// Words and icons on a block colour.
  final Color onBlock;

  /// What a dialog or a sheet lays over the page.
  final Color scrim;

  final List<Color>? _blocks;

  /// The block colours, in the order a part takes them (an avatar picks one
  /// by its name): [lead], [blue], [pink] and [violet] unless given, and any
  /// number when given. Each carries [onBlock] words.
  List<Color> get blocks => _blocks ?? [lead, blue, pink, violet];

  final Color? _focusOnLight;
  final Color? _focusOnDark;

  /// The keyboard focus mark on a light background (one that takes black
  /// words): the signal unless given. Brutal's own palettes give a deeper
  /// orange here, so the mark stands out on white.
  Color get focusOnLight => _focusOnLight ?? signal;

  /// The keyboard focus mark on a dark background: the signal unless given.
  Color get focusOnDark => _focusOnDark ?? signal;

  /// The text on [fill]: [paper] on [foreground], [onSignal] on [signal], and so
  /// on; [foreground] on anything else.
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

  /// Black or white, whichever reads better on [fill]: the text an
  /// off-palette fill takes.
  static Color textOn(Color fill) =>
      RawPalette.contrastRatio(const Color(0xFF000000), fill) >=
          RawPalette.contrastRatio(const Color(0xFFFFFFFF), fill)
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);

  /// The same as [textOn].
  @Deprecated('Use textOn. This was deprecated in brutal_ui 4.1.0.')
  static Color wordsOn(Color fill) => textOn(fill);

  /// A copy with the given colours replaced.
  BrutalColors copyWith({
    Brightness? brightness,
    Color? paper,
    Color? surface,
    Color? foreground,
    @Deprecated('Use foreground. This was deprecated in brutal_ui 4.1.0.')
    Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in brutal_ui 4.1.0.')
    Color? inkMuted,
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
    foreground: foreground ?? ink ?? this.foreground,
    textMuted: textMuted ?? inkMuted ?? this.textMuted,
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

  /// Between [a] and [b] at [t].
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

/// Where the hard shadow stands from its surface in [direction], [by] px: down,
/// and right in left-to-right text, left in right-to-left.
Offset brutalTravelOffset(
  TextDirection direction, [
  double by = BrutalMetrics.shadowOffset,
]) => Offset(direction == TextDirection.rtl ? -by : by, by);

/// Brutal's type: one grotesk, seven styles. A screen uses at most four.
@immutable
class BrutalTextTheme with Diagnosticable {
  /// Styles given one by one; [BrutalTextTheme.from] builds the look's own.
  const BrutalTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.caption,
  });

  /// The look's styles in [typeface], coloured for [colors].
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
      fontFamilyFallback: typeface.fallback.isEmpty ? null : typeface.fallback,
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

  /// A lead block's figure or headline: 40 px, bold, tight.
  final TextStyle display;

  /// A screen's title: 28 px, bold.
  final TextStyle headline;

  /// A block's, a dialog's or a group's title: 20 px, bold.
  final TextStyle title;

  /// What people read: 16 px.
  final TextStyle body;

  /// A control's words and a row's title: 16 px, semibold.
  final TextStyle label;

  /// Supporting words: 14 px, in the muted text colour.
  final TextStyle secondary;

  /// Capitals over a group or on a tag: 12 px, bold, tracked. Parts set it
  /// in capitals.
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

  /// These styles with the colours [from] gave them moved to [to]'s: text colour
  /// to text colour, muted to muted; a colour of the app's own stays.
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

  /// These styles in [typeface], their sizes, weights and colours kept; these
  /// styles as they are when they are in it already (its family and its
  /// fallbacks).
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
      fontFamilyFallback: typeface.fallback.isEmpty ? null : typeface.fallback,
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

  /// The same as [inTypeface].
  @Deprecated('Use inTypeface. This was deprecated in brutal_ui 4.1.0.')
  BrutalTextTheme inFace(RawTypeface typeface) => inTypeface(typeface);

  /// Between [a] and [b] at [t].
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

/// Everything Brutal draws from: its colours, its type and typeface, its density,
/// the weight of its one rule and the reach of its one shadow, and the styles
/// that set one kind of part app-wide. Immutable, as `ThemeData` is.
///
/// Every part reads its `style:` first, then its slot here, then the look's
/// own default; a value left null falls through. Every part that draws a
/// surface also takes its style's `side`, `shape`, `iconColor`, `shadows`
/// (drawn as given, in place of the hard shadow), `depth` (how far the hard
/// shadow stands: 0 lays the part flat), `motion`, `backgroundBuilder`,
/// `foregroundBuilder` and [brutalShadowSlot] (its own hard shadow), and
/// every part that takes presses its `mouseCursor`.
///
/// ```dart
/// BrutalThemeData.from(signal: const Color(0xFF0A7D4F)).copyWith(filledButtonStyle: const BrutalStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32))))
/// ```
@immutable
class BrutalThemeData with Diagnosticable {
  /// A theme from its parts; [BrutalThemeData.light] and
  /// [BrutalThemeData.dark] are the look's own.
  ///
  /// The signature elements default to the look's own: a 2 px rule in the
  /// text colour ([borderWidth], [borderColor], [borderLine]), a solid shadow 4 px
  /// down and toward the end side ([shadow]), square boxes ([shape]), a press
  /// that sinks into the shadow ([press]), capitals where the look sets them
  /// ([lettering]) and a focus bar in the signal ([focusStyle]). Every value
  /// given is drawn as given.
  BrutalThemeData({
    required this.colors,
    BrutalTextTheme? textTheme,
    this.typeface = BrutalThemeData.spaceGrotesk,
    BrutalDensity? density,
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
           textTheme ?? BrutalTextTheme.from(colors, typeface: typeface),
       density = density ?? BrutalDensity.adaptivePlatformDensity;

  /// The look in light mode.
  factory BrutalThemeData.light({
    BrutalDensity? density,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) => BrutalThemeData(
    colors: const BrutalColors.light(),
    density: density,
    typeface: typeface,
  );

  /// The look in dark mode.
  factory BrutalThemeData.dark({
    BrutalDensity? density,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) => BrutalThemeData(
    colors: const BrutalColors.dark(),
    density: density,
    typeface: typeface,
  );

  /// Brutal in an app's own colours and surface: its main action's [signal],
  /// any block colours it names, and its [typeface]. The rules, shadows,
  /// page and words stay the look's.
  ///
  /// The signal is the main action's fill exactly as given, its text black
  /// or white, whichever reads better on it ([BrutalColors.textOn]). A flat
  /// bright surface under black words is the style's core, so a gold or a
  /// pastel keeps its colour, where Material's scheme would darken it under
  /// white words.
  ///
  /// [lead] is the lead block's colour: a screen's one block, a chosen row,
  /// a span's days. Unnamed, it takes the signal's hue at the look's own
  /// lime's tone and chroma, so a screen's main action and its lead block
  /// are one family. [blue], [pink] and [violet] stay the look's own unless
  /// named: they are also a chart's series and the avatars' colours, which
  /// need four hues told apart. A named block is used as given; blocks carry
  /// [BrutalColors.onBlock] words, so pick light blocks or set the text too
  /// ([BrutalColors.copyWith]).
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

  /// Brutal's own palette, the default, for an app's palette menu: its id
  /// (`raw`), its name, and its signal, lead block and page in light and
  /// dark mode (what [BrutalPaletteSwatch] draws). An app's own palettes go
  /// beside it as [RawNamedPalette]s; [BrutalThemeData.fromPalette] turns any
  /// of them into a theme, and [BrutalHost.palette] and [BrutalApp.palette]
  /// take the stored choice.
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

  /// The theme of [palette] at [brightness]: [defaultPalette] gives Brutal's
  /// own ([BrutalThemeData.light] or [BrutalThemeData.dark]); an app's own
  /// gives [BrutalThemeData.from] its first swatch at [brightness] as the
  /// signal, the lead block taking the signal's hue. For a palette whose
  /// every colour is the app's, build its [BrutalColors]
  /// (`BrutalColors.light()` with `copyWith`) and hand
  /// `BrutalThemeData(colors:)` to the host instead.
  ///
  /// ```dart
  /// BrutalThemeData.fromPalette(BrutalThemeData.defaultPalette, Brightness.dark)
  /// ```
  factory BrutalThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    BrutalDensity? density,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) {
    if (palette == defaultPalette) {
      return brightness == Brightness.dark
          ? BrutalThemeData.dark(density: density, typeface: typeface)
          : BrutalThemeData.light(density: density, typeface: typeface);
    }
    return BrutalThemeData.from(
      signal: palette.swatchesFor(brightness).first,
      brightness: brightness,
      density: density,
      typeface: typeface,
    );
  }

  /// The colours.
  final BrutalColors colors;

  /// The type, set in [typeface].
  final BrutalTextTheme textTheme;

  /// The surface every word is set in, and the Material theme Brutal installs
  /// under its parts: Space Grotesk unless an app gives its own heavy
  /// grotesk.
  final RawTypeface typeface;

  /// How tight the controls stand. By default the platform's: compact under
  /// a pointer (macOS, Windows, Linux), standard on touch.
  final BrutalDensity density;

  /// The width of every rule: a control's border, a cell's divider, a
  /// table's grid line. 2 by default; any width draws, 0 none.
  final double borderWidth;

  /// The rule's colour; null draws it in [BrutalColors.foreground], as the look
  /// does. A part's own states (a disabled rule, a danger rule) keep their
  /// colours.
  final Color? borderColor;

  /// Whether the rule is one line or two ([BrutalBorderLine.double], a
  /// newspaper's double rule, in the same width).
  final BrutalBorderLine borderLine;

  /// The hard shadow under everything you can press: its offset, colour and
  /// fill. 4 px down and toward the end side, solid text colour, by default.
  final BrutalShadow shadow;

  /// The shape of every surface that stands alone (a button, a field, a chip,
  /// a card, a dialog): null for the look's square boxes. Any
  /// [OutlinedBorder] draws, a [RoundedRectangleBorder], a [StadiumBorder] or
  /// a [BeveledRectangleBorder]; the rule, the shadow and the focus mark
  /// follow its outline. A part's style `shape` wins for that part. Cells
  /// that share their rules (a table's, a segmented control's) stay square
  /// inside their group.
  final OutlinedBorder? shape;

  /// The radius of each corner step a part's style `corners` names
  /// ([RawCorners]): Material 3's numbers by default. Brutal's own boxes
  /// are square; this only draws an app's `corners`.
  final RawCornerScale cornerScale;

  /// What a press does to a surface on its shadow: it sinks into it (the
  /// look's own), lifts away from it, or stays put.
  final BrutalPress press;

  /// Whether the text Brutal sets in capitals (a section's heading, a tag,
  /// a column's head, a bar's places) are set in capitals or as written.
  final BrutalLettering lettering;

  /// The keyboard focus mark: a bar in the signal by default.
  final BrutalFocusStyle focusStyle;

  /// The minimum tap targets every Brutal control stands at: 40 by 40 for a finger,
  /// 24 by 24 for a pointer by default ([BrutalChromeMetrics.touchTarget]
  /// and [BrutalChromeMetrics.pointerTarget]). [BrutalTheme] declares them
  /// for its subtree; an app may lower or raise them.
  final RawTapTargets tapTargets;

  /// The glyphs Brutal's parts draw by role (a close, a check, the chevrons,
  /// search, a calendar, the sort marks, a grip, a field's reveal): Lucide's
  /// by default ([lucide]). `glyphs.merge` swaps a few, any widget a role.
  final RawGlyphs glyphs;

  /// Brutal's motion tokens: a press, a colour, a move and an overlay
  /// ([BrutalMotion.standard]; [BrutalMotion.off] for none).
  final BrutalMotion motion;

  /// An app's own tokens on Brutal's theme, found by type ([extension]),
  /// lerped with the theme.
  final RawThemeExtensions extensions;

  /// Brutal's surface: Space Grotesk, bundled, its capitals 0.7 of its size.
  static const RawTypeface spaceGrotesk = RawTypeface(
    family: brutalFontFamily,
    package: brutalFontPackage,
    capHeight: brutalCapHeightFactor,
  );

  /// Brutal's glyphs: Lucide's, by role.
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

  /// The app's extension of type [T] on this theme, or null.
  T? extension<T>() => extensions.get<T>();

  /// The style app-wide of [BrutalButton.filled] and a filled [BrutalSplitButton]: a screen's main action, under each one's own `style:`.
  final BrutalStyle? filledButtonStyle;

  /// The style app-wide of the ordinary [BrutalButton] and [BrutalSplitButton], under each one's own `style:`.
  final BrutalStyle? framedButtonStyle;

  /// The style app-wide of [BrutalButton.text], under each one's own `style:`.
  final BrutalStyle? textButtonStyle;

  /// The style app-wide of any [BrutalButton] with `isDestructiveAction`, over its kind's style, under each one's own `style:`.
  final BrutalStyle? destructiveButtonStyle;

  /// The style app-wide of [BrutalIconButton] and [BrutalAppBarAction], under each one's own `style:`.
  final BrutalStyle? iconButtonStyle;

  /// The style app-wide of [BrutalFloatingButton], under each one's own `style:`.
  final BrutalStyle? floatingButtonStyle;

  /// The style app-wide of [BrutalButtonGroup], under each one's own `style:`.
  final BrutalStyle? buttonGroupStyle;

  /// The style app-wide of [BrutalToggleGroup], under each one's own `style:`.
  final BrutalStyle? toggleGroupStyle;

  /// The style app-wide of [BrutalLink], under each one's own `style:`.
  final BrutalStyle? linkStyle;

  /// The style app-wide of [BrutalKbd], under each one's own `style:`.
  final BrutalStyle? kbdStyle;

  /// The style app-wide of [BrutalBlock], under each one's own `style:`.
  final BrutalStyle? blockStyle;

  /// The style app-wide of [BrutalTag], under each one's own `style:`.
  final BrutalStyle? tagStyle;

  /// The style app-wide of [BrutalLineChart], [BrutalAreaChart], [BrutalBarChart], [BrutalPieChart] and [BrutalSparkline], under each one's own `style:`.
  final BrutalStyle? chartStyle;

  /// The style app-wide of [BrutalCheckbox], under each one's own `style:`.
  final BrutalStyle? checkboxStyle;

  /// The style app-wide of [BrutalRadio], under each one's own `style:`.
  final BrutalStyle? radioStyle;

  /// The style app-wide of [BrutalSwitch], under each one's own `style:`.
  final BrutalStyle? switchStyle;

  /// The style app-wide of [BrutalSegmentedButton], under each one's own `style:`.
  final BrutalStyle? segmentedButtonStyle;

  /// The style app-wide of [BrutalStepper], under each one's own `style:`.
  final BrutalStyle? stepperStyle;

  /// The style app-wide of [BrutalDataTable] and [BrutalTable], under each one's own `style:`.
  final BrutalStyle? dataTableStyle;

  /// The style app-wide of [BrutalScrollArea], under each one's own `style:`.
  final BrutalStyle? scrollAreaStyle;

  /// The style app-wide of [BrutalSplitView], under each one's own `style:`.
  final BrutalStyle? splitViewStyle;

  /// The style app-wide of [BrutalCarousel], under each one's own `style:`.
  final BrutalStyle? carouselStyle;

  /// The style app-wide of [BrutalReorderableList], under each one's own `style:`.
  final BrutalStyle? reorderableListStyle;

  /// The style app-wide of [BrutalSwipeRow], under each one's own `style:`.
  final BrutalStyle? swipeRowStyle;

  /// The style app-wide of [BrutalPullToRefresh], under each one's own `style:`.
  final BrutalStyle? pullToRefreshStyle;

  /// The style app-wide of [BrutalTree], under each one's own `style:`.
  final BrutalStyle? treeStyle;

  /// The style app-wide of [BrutalDisclosure] and [BrutalDisclosureGroup], under each one's own `style:`.
  final BrutalStyle? disclosureStyle;

  /// The style app-wide of [BrutalDescriptionList], under each one's own `style:`.
  final BrutalStyle? descriptionListStyle;

  /// The style app-wide of [BrutalTimeline], under each one's own `style:`.
  final BrutalStyle? timelineStyle;

  /// The style app-wide of [BrutalAvatar] and [BrutalAvatarGroup], under each one's own `style:`.
  final BrutalStyle? avatarStyle;

  /// The style app-wide of [BrutalBadge], under each one's own `style:`.
  final BrutalStyle? badgeStyle;

  /// The style app-wide of [BrutalMedia], under each one's own `style:`.
  final BrutalStyle? mediaStyle;

  /// The style app-wide of [BrutalSkeleton], under each one's own `style:`.
  final BrutalStyle? skeletonStyle;

  /// The style app-wide of [BrutalMeter], under each one's own `style:`.
  final BrutalStyle? meterStyle;

  /// The style app-wide of every field's box: [BrutalTextField], [BrutalSearchField], [BrutalPasswordField], [BrutalInputGroup], [BrutalCodeField], [BrutalCombobox], [BrutalTagInput], [BrutalSelect] and [BrutalFieldButton], under each one's own `style:`.
  final BrutalStyle? textFieldStyle;

  /// The style app-wide of [BrutalFieldLabel], the text over every field, under each one's own `style:`.
  final BrutalStyle? fieldLabelStyle;

  /// The style app-wide of [BrutalFieldMessage], the help or the failure under every field, under each one's own `style:`.
  final BrutalStyle? fieldMessageStyle;

  /// The style app-wide of [BrutalNotice], under each one's own `style:`.
  final BrutalStyle? noticeStyle;

  /// The style app-wide of [BrutalStateView], under each one's own `style:`.
  final BrutalStyle? stateViewStyle;

  /// The style app-wide of [BrutalSpinner], under each one's own `style:`.
  final BrutalStyle? spinnerStyle;

  /// The style app-wide of [BrutalProgressBar], under each one's own `style:`.
  final BrutalStyle? progressBarStyle;

  /// The style app-wide of the toasts [BrutalToaster] shows, under each one's own `style:`.
  final BrutalStyle? toastStyle;

  /// The style app-wide of [BrutalSectionHeader], under each one's own `style:`.
  final BrutalStyle? sectionHeaderStyle;

  /// The style app-wide of [BrutalListGroup], under each one's own `style:`.
  final BrutalStyle? listGroupStyle;

  /// The style app-wide of [BrutalRule], under each one's own `style:`.
  final BrutalStyle? ruleStyle;

  /// The style app-wide of [BrutalListTile], under each one's own `style:`.
  final BrutalStyle? listTileStyle;

  /// The style app-wide of every menu: [BrutalMenu], [BrutalMenuPanel] and [BrutalMenuRow], and the menus a select, a combobox, a split button and a menu bar open, under each one's own `style:`.
  final BrutalStyle? menuStyle;

  /// The style app-wide of [BrutalAppBar], under each one's own `style:`.
  final BrutalStyle? appBarStyle;

  /// The style app-wide of [BrutalNavigationBar], under each one's own `style:`.
  final BrutalStyle? navigationBarStyle;

  /// The style app-wide of [BrutalNavigationRail], under each one's own `style:`.
  final BrutalStyle? navigationRailStyle;

  /// The style app-wide of [BrutalSideNavigation], under each one's own `style:`.
  final BrutalStyle? sideNavigationStyle;

  /// The style app-wide of [BrutalTabBar], under each one's own `style:`.
  final BrutalStyle? tabBarStyle;

  /// The style app-wide of [BrutalDialog], under each one's own `style:`.
  final BrutalStyle? dialogStyle;

  /// The style app-wide of a [BrutalSheet]'s panel, under each one's own `style:`.
  final BrutalStyle? bottomSheetStyle;

  /// The style app-wide of the panel [showBrutalSideSheet] opens, under each one's own `style:`.
  final BrutalStyle? sideSheetStyle;

  /// The style app-wide of the rows [showBrutalActionSheet] opens, under each one's own `style:`.
  final BrutalStyle? actionSheetStyle;

  /// The style app-wide of [BrutalCalendar], [BrutalDatePicker] and [BrutalDateRangePicker], under each one's own `style:`.
  final BrutalStyle? calendarStyle;

  /// The style app-wide of [BrutalWheelPicker] and [BrutalTimePicker], under each one's own `style:`.
  final BrutalStyle? wheelPickerStyle;

  /// The style app-wide of [BrutalColorPicker], under each one's own `style:`.
  final BrutalStyle? colorPickerStyle;

  /// The style app-wide of [BrutalPopover] and [BrutalHoverCard], under each one's own `style:`.
  final BrutalStyle? popoverStyle;

  /// The style app-wide of [BrutalTooltip], under each one's own `style:`.
  final BrutalStyle? tooltipStyle;

  /// The style app-wide of [BrutalSlider] and [BrutalRangeSlider], under each one's own `style:`.
  final BrutalStyle? sliderStyle;

  /// The style app-wide of [BrutalChip], under each one's own `style:`.
  final BrutalStyle? chipStyle;

  /// The style app-wide of [BrutalRating], under each one's own `style:`.
  final BrutalStyle? ratingStyle;

  /// The style app-wide of [BrutalFileDrop], under each one's own `style:`.
  final BrutalStyle? fileDropStyle;

  /// The style app-wide of [BrutalBreadcrumb], under each one's own `style:`.
  final BrutalStyle? breadcrumbStyle;

  /// The style app-wide of [BrutalPagination], under each one's own `style:`.
  final BrutalStyle? paginationStyle;

  /// The style app-wide of [BrutalStepProgress], under each one's own `style:`.
  final BrutalStyle? stepProgressStyle;

  /// The style app-wide of [BrutalPageDots], under each one's own `style:`.
  final BrutalStyle? pageDotsStyle;

  /// The style app-wide of [BrutalMenuBar], under each one's own `style:`.
  final BrutalStyle? menuBarStyle;

  /// The style app-wide of [BrutalCommandPalette], under each one's own `style:`.
  final BrutalStyle? commandPaletteStyle;

  /// The style app-wide of [BrutalDialogAction], under each one's own
  /// `style:`; null takes [framedButtonStyle] (or [filledButtonStyle] for a
  /// default action).
  final BrutalStyle? dialogActionStyle;

  /// The style app-wide of [BrutalFormField]'s box, under each one's own
  /// `style:`; null takes [textFieldStyle].
  final BrutalStyle? formFieldStyle;

  /// The style app-wide of [BrutalBrand], under each one's own `style:`.
  final BrutalStyle? brandStyle;

  /// Whether this is the look in light or dark mode.
  Brightness get brightness => colors.brightness;

  /// The height every control that can share a line takes at [density]:
  /// 48 standard, 44 comfortable, 40 compact.
  double get controlHeight => BrutalMetrics.controlHeight + density.heightDelta;

  /// The surface's capitals as a fraction of its size: what a label is centred
  /// by.
  double? get capHeightFactor => typeface.capHeight;

  /// Where the hard shadow stands from its surface in [direction]: [shadow]'s
  /// offset, its x toward the end side.
  Offset shadowIn(TextDirection direction) => shadow.shiftIn(direction);

  /// How far the shadow reaches past its surface, below or to a side: the space
  /// a clipping parent leaves for it.
  double get shadowReach => shadow.offset.dx.abs() > shadow.offset.dy.abs()
      ? shadow.offset.dx.abs()
      : shadow.offset.dy.abs();

  /// The rule's colour where the look draws it in the text colour: [borderColor], else
  /// [BrutalColors.foreground].
  Color get ruleColor => borderColor ?? colors.foreground;

  /// The same as [ruleColor].
  @Deprecated('Use ruleColor. This was deprecated in brutal_ui 4.1.0.')
  Color get ruleInk => ruleColor;

  /// The shadow's colour where the look casts it in the text colour: [shadow]'s colour,
  /// else [BrutalColors.foreground].
  Color get shadowColor => shadow.color ?? colors.foreground;

  /// The same as [shadowColor].
  @Deprecated('Use shadowColor. This was deprecated in brutal_ui 4.1.0.')
  Color get shadowInk => shadowColor;

  /// The keyboard focus mark's colour over [background]: [focusStyle]'s colour
  /// when set, else [BrutalColors.focusOnLight] on a background that takes black
  /// words and [BrutalColors.focusOnDark] on one that takes white.
  Color focusColorOn(Color background) =>
      focusStyle.color ??
      (BrutalColors.textOn(background) == const Color(0xFF000000)
          ? colors.focusOnLight
          : colors.focusOnDark);

  /// The same as [focusColorOn].
  @Deprecated('Use focusColorOn. This was deprecated in brutal_ui 4.1.0.')
  Color focusInkOn(Color ground) => focusColorOn(ground);

  /// The keyboard focus mark's colour on the page ([focusColorOn] the paper).
  Color get focusColor => focusColorOn(colors.paper);

  /// The same as [focusColor].
  @Deprecated('Use focusColor. This was deprecated in brutal_ui 4.1.0.')
  Color get focusInk => focusColor;

  /// [words] as the look sets the text it sets in capitals ([lettering]).
  String letters(String words) =>
      lettering == BrutalLettering.upper ? words.toUpperCase() : words;

  /// A copy with the given fields replaced. New [colors] recolour the type
  /// (a custom [textTheme] keeps its own sizes and weights); a new
  /// [typeface] sets the type in it.
  BrutalThemeData copyWith({
    BrutalColors? colors,
    BrutalTextTheme? textTheme,
    RawTypeface? typeface,
    BrutalDensity? density,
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
    density: density ?? this.density,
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

  /// Between [a] and [b] at [t], for [AnimatedBrutalTheme].
  static BrutalThemeData lerp(BrutalThemeData a, BrutalThemeData b, double t) {
    if (identical(a, b)) return a;
    double between(double x, double y) => x + (y - x) * t;
    return BrutalThemeData(
      colors: BrutalColors.lerp(a.colors, b.colors, t),
      textTheme: BrutalTextTheme.lerp(a.textTheme, b.textTheme, t),
      typeface: t < 0.5 ? a.typeface : b.typeface,
      density: BrutalDensity.lerp(a.density, b.density, t),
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

  /// Every part style by name.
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
      other.density == density &&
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
    density,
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

/// Brutal's theme over [child]'s subtree, as `Theme` is Material's: every
/// part below reads [data]. [BrutalApp] (or [BrutalHost] in another app
/// widget's builder) mounts one for the whole app; one inside a page
/// restyles that part of it, such as a dark block on a page in light mode. It
/// also installs what the parts lean on (their default words and icons,
/// Brutal's scroll bar, the 4 px grid, and the minimum tap targets, 40 for a finger
/// and 24 for a pointer), so a subtree under any app widget stands alone.
///
/// ```dart
/// BrutalTheme(data: BrutalThemeData.dark(), child: const BrutalBlock(child: Text('Night shift')))
/// ```
class BrutalTheme extends StatelessWidget {
  /// Brutal in [data] for [child].
  const BrutalTheme({super.key, required this.data, required this.child});

  /// The theme.
  final BrutalThemeData data;

  /// What wears it.
  final Widget child;

  static final BrutalThemeData _fallback = BrutalThemeData.light();

  /// The theme above [context], or the look in light mode when there is none, as
  /// `Theme.of` falls back to its default.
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
    // The Material parts Brutal draws with inside (an editable's selection,
    // its handles) take the look's colours and stand at the look's own
    // density, never the platform's.
    final bridge = _bridges[data] ??= _materialUnder(colors, data.typeface);
    // The Theme stands over the app's navigator when BrutalTheme is in the
    // app's builder, so its routes change pages by this theme: Brutal's,
    // unless the app's own theme chose another.
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedBrutalTheme(
      theme: this,
      child: Theme(
        data: material,
        // Brutal's own bar on a desktop, never Material's or Flutter's grey
        // one, whatever app widget hosts it.
        child: ScrollConfiguration(
          behavior: BrutalScrollBehavior(colors.textMuted),
          child: RawTypefaceScope(
            typefaces: [data.typeface],
            child: RawSpacingScope(
              // Brutal keeps ui_core's 4 px grid.
              spacing: RawSpacing.fallback,
              child: RawTapTargetScope(
                targets: data.tapTargets,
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
      ),
    );
    // Brutal's text field asks for the words of the Material library Brutal
    // is built on, and its menu on iOS for Cupertino's. An app with none of
    // either (a WidgetsApp, or an app whose words are another library's type,
    // as flutter_localizations' are) gets Brutal's own, never a throw; an app
    // that has them keeps its own. A Localizations sets the direction from its
    // locale: the app's own direction is kept.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              brutalMaterialWords,
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              brutalCupertinoWords,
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

  static final Expando<ThemeData> _bridges = Expando('BrutalTheme bridges');

  static ThemeData _materialUnder(BrutalColors colors, RawTypeface typeface) =>
      ThemeData(
        brightness: colors.brightness,
        fontFamily: typeface.fontFamily,
        fontFamilyFallback: typeface.fallback.isEmpty
            ? null
            : typeface.fallback,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: brutalPageTransitions,
        ),
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        splashFactory: NoSplash.splashFactory,
        highlightColor: const Color(0x00000000),
        splashColor: const Color(0x00000000),
        hoverColor: const Color(0x00000000),
        focusColor: const Color(0x00000000),
        scaffoldBackgroundColor: colors.paper,
        canvasColor: colors.paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: colors.signal,
          brightness: colors.brightness,
          primary: colors.foreground,
          onPrimary: colors.paper,
          surface: colors.paper,
          onSurface: colors.foreground,
          error: colors.danger,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: colors.foreground,
          selectionColor: colors.signal.withValues(alpha: 0.4),
          selectionHandleColor: colors.foreground,
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<BrutalThemeData>('data', data));
  }
}

class _InheritedBrutalTheme extends InheritedTheme {
  const _InheritedBrutalTheme({required this.theme, required super.child});

  final BrutalTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BrutalTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedBrutalTheme old) =>
      theme.data != old.theme.data;
}

/// [BrutalTheme] that moves to a new [data] smoothly (day to night, one
/// density to another), as `AnimatedTheme` does; at once under Reduce
/// Motion.
///
/// ```dart
/// AnimatedBrutalTheme(data: night ? BrutalThemeData.dark() : BrutalThemeData.light(), child: page)
/// ```
class AnimatedBrutalTheme extends ImplicitlyAnimatedWidget {
  /// Animates to [data] whenever it changes.
  const AnimatedBrutalTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 160),
    super.onEnd,
  });

  /// The theme to arrive at.
  final BrutalThemeData data;

  /// What wears it.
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

/// Reads Brutal's theme from a [BuildContext].
extension BrutalThemeContext on BuildContext {
  /// [BrutalTheme.of] this context.
  BrutalThemeData get brutalTheme => BrutalTheme.of(this);
}

/// How a scroll looks under Brutal: a square bar in [thumb] on a desktop
/// (macOS, Windows, Linux, a browser on one), the stretch on Android, and
/// nothing of Material's. [BrutalTheme] installs it, so an app's own scroll
/// views take it under [BrutalApp] and under any other app widget's host;
/// [BrutalScrollArea] draws its own ruled bar instead.
///
/// ```dart
/// ScrollConfiguration(behavior: BrutalScrollBehavior(BrutalTheme.of(context).colors.textMuted), child: ListView(children: const [Text('Stoner')]))
/// ```
@immutable
class BrutalScrollBehavior extends ScrollBehavior {
  /// A behaviour whose bar is drawn in [thumb].
  const BrutalScrollBehavior(this.thumb);

  /// The bar's colour, solid: Brutal draws no tints.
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
