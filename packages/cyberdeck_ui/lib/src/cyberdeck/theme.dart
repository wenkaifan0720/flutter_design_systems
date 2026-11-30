/// Cyberdeck's theme: the inks, the type, the cut and the motion every part
/// reads. [CyberdeckTheme] installs a [CyberdeckThemeData]; parts read it with
/// [CyberdeckTheme.of] (or `context.cyberdeckTheme`).
library;

import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'page_transitions.dart';

/// How one Cyberdeck part looks in each of its states: ui_core's
/// [RawStyle] under Cyberdeck's name. Every part takes one as `style:`, over
/// its component theme on [CyberdeckThemeData].
///
/// Its `corners` slot gives a part a step per corner ([RawCorners]), over
/// the part's own: [RawCorner.none] leaves a corner square, any other step
/// cuts it in the theme's scale, held to [CyberdeckThemeData.shapeLimits]
/// (`perCorner`, none to extra large) and to the look's shape law: the
/// corners stay symmetric ([CyberdeckThemeData] says how). The button, icon button, text field,
/// checkbox, switch, chip, card and dialog read it, and their focus pips
/// follow the corners they have. Its `shape` slot is the raw path, as
/// Material's: a corner border given is drawn as it is, and wins.
///
/// ```dart
/// CyberdeckStyle(corners: const WidgetStatePropertyAll(RawCorners(bottomStart: RawCorner.none, bottomEnd: RawCorner.none)))
/// ```
typedef CyberdeckStyle = RawStyle;

/// How tight Cyberdeck's controls stand: ui_core's [RawDensity]. A step takes
/// height off a control's face, never its tap target.
typedef CyberdeckDensity = RawDensity;

/// The contrast between two colours, from 1 to 21, as WCAG reads it.
double cyberdeckContrast(Color a, Color b) => RawPalette.contrastRatio(a, b);

/// Cyberdeck's inks, by night or by day. Each has one job.
///
/// The ground and its surfaces are flat: [ground] the page, [surface] a card,
/// [raised] what lies over the page (a dialog, a sheet, a menu, a toast),
/// [well] a field's or a track's floor. [rule] divides, [edge] outlines a
/// control. Three inks with fixed jobs: [fill] for the primary action, a
/// selection and a section's label tab, with [onFill] on it; [line] for an
/// outline that acts and for the focus; [mark] for a chart's second series.
///
/// ```dart
/// CyberdeckThemeData.night().colors.fill
/// ```
@immutable
class CyberdeckColors with Diagnosticable {
  /// Every ink given.
  const CyberdeckColors({
    required this.brightness,
    required this.ground,
    required this.surface,
    required this.raised,
    required this.well,
    required this.rule,
    required this.edge,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.disabled,
    required this.scrim,
    required this.fill,
    required this.onFill,
    required this.fillEdge,
    required this.line,
    required this.lineInk,
    required this.mark,
    required this.focus,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
  });

  /// Night or day.
  final Brightness brightness;

  /// The page.
  final Color ground;

  /// A card or a panel on the page.
  final Color surface;

  /// What lies over the page: a dialog, a sheet, a menu, a toast.
  final Color raised;

  /// A field's floor, a switch's track.
  final Color well;

  /// A divider between rows, and round a quiet card.
  final Color rule;

  /// A control's outline: a field, a chip, a switch's track.
  final Color edge;

  /// The words.
  final Color ink;

  /// Supporting words: a row's second line, a field's label.
  final Color inkMuted;

  /// Words that step back: a hint, a disabled part's words.
  final Color inkFaint;

  /// A disabled part's face.
  final Color disabled;

  /// The veil under a dialog or a sheet.
  final Color scrim;

  /// The fill ink: the primary action, a selection, a label tab.
  final Color fill;

  /// Words and marks on [fill].
  final Color onFill;

  /// A filled part's edge, and the rule under a label tab or a tab bar: the
  /// fill ink by night; by day, where a light fill would vanish on paper,
  /// the ink that holds it.
  final Color fillEdge;

  /// The line ink: a secondary action's outline, a text field's caret.
  final Color line;

  /// The line ink as words: a text button, a link.
  final Color lineInk;

  /// The mark ink: a chart's second series.
  final Color mark;

  /// The keyboard's focus: the corner pips.
  final Color focus;

  /// Information.
  final Color info;

  /// Done, paid, delivered.
  final Color success;

  /// Due, delayed, needs a look.
  final Color warning;

  /// Failed, overdue, a loss.
  final Color danger;

  /// Words on [danger].
  final Color onDanger;

  /// The night inks of the default palette, acid.
  static final CyberdeckColors night = _palettes['acid']!.build(
    Brightness.dark,
  );

  /// The day inks of the default palette, acid.
  static final CyberdeckColors day = _palettes['acid']!.build(Brightness.light);

  /// A brand's inks over the default palette: its [fill] for the primary
  /// action and a selection, its [line] for outlines and the focus. The
  /// words on the fill take the page's ink or the ground's, whichever reads
  /// better, and the line's words are toned until they read 4.5:1 on every
  /// surface, so a brand keeps the look's contrast.
  ///
  /// ```dart
  /// CyberdeckColors.from(brightness: Brightness.dark, fill: const Color(0xFF7CFFB2))
  /// ```
  factory CyberdeckColors.from({
    required Brightness brightness,
    Color? fill,
    Color? line,
  }) {
    final base = brightness == Brightness.dark
        ? CyberdeckColors.night
        : CyberdeckColors.day;
    final f = fill ?? base.fill;
    final l = line ?? base.line;
    final onFill =
        cyberdeckContrast(base.ink, f) >= cyberdeckContrast(base.ground, f)
        ? base.ink
        : base.ground;
    final night = brightness == Brightness.dark;
    final fillEdge = night || cyberdeckContrast(f, base.ground) >= 3
        ? f
        : base.ink;
    final lineInk = RawPalette.readableTone(
      l,
      on: [base.ground, base.surface, base.raised, base.well],
    );
    return base.copyWith(
      fill: f,
      onFill: onFill,
      fillEdge: fillEdge,
      line: l,
      lineInk: lineInk,
      focus: night ? l : Color.lerp(base.ground, fillEdge, 0.88),
    );
  }

  /// This with the given inks changed.
  CyberdeckColors copyWith({
    Brightness? brightness,
    Color? ground,
    Color? surface,
    Color? raised,
    Color? well,
    Color? rule,
    Color? edge,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? disabled,
    Color? scrim,
    Color? fill,
    Color? onFill,
    Color? fillEdge,
    Color? line,
    Color? lineInk,
    Color? mark,
    Color? focus,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
  }) => CyberdeckColors(
    brightness: brightness ?? this.brightness,
    ground: ground ?? this.ground,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    well: well ?? this.well,
    rule: rule ?? this.rule,
    edge: edge ?? this.edge,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    disabled: disabled ?? this.disabled,
    scrim: scrim ?? this.scrim,
    fill: fill ?? this.fill,
    onFill: onFill ?? this.onFill,
    fillEdge: fillEdge ?? this.fillEdge,
    line: line ?? this.line,
    lineInk: lineInk ?? this.lineInk,
    mark: mark ?? this.mark,
    focus: focus ?? this.focus,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
  );

  List<Color> get _inks => [
    ground,
    surface,
    raised,
    well,
    rule,
    edge,
    ink,
    inkMuted,
    inkFaint,
    disabled,
    scrim,
    fill,
    onFill,
    fillEdge,
    line,
    lineInk,
    mark,
    focus,
    info,
    success,
    warning,
    danger,
    onDanger,
  ];

  /// Between [a] and [b] by [t], ink by ink.
  static CyberdeckColors lerp(CyberdeckColors a, CyberdeckColors b, double t) {
    if (identical(a, b)) return a;
    final x = a._inks;
    final y = b._inks;
    Color at(int i) => Color.lerp(x[i], y[i], t)!;
    return CyberdeckColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      ground: at(0),
      surface: at(1),
      raised: at(2),
      well: at(3),
      rule: at(4),
      edge: at(5),
      ink: at(6),
      inkMuted: at(7),
      inkFaint: at(8),
      disabled: at(9),
      scrim: at(10),
      fill: at(11),
      onFill: at(12),
      fillEdge: at(13),
      line: at(14),
      lineInk: at(15),
      mark: at(16),
      focus: at(17),
      info: at(18),
      success: at(19),
      warning: at(20),
      danger: at(21),
      onDanger: at(22),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckColors &&
      other.brightness == brightness &&
      listEquals(other._inks, _inks);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_inks));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('ground', ground))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line))
      ..add(ColorProperty('mark', mark))
      ..add(ColorProperty('focus', focus))
      ..add(ColorProperty('danger', danger));
  }
}

// One palette's inks by night and by day, and its status inks where they
// differ from the shared ones.
class _Palette {
  const _Palette({
    required this.night,
    required this.day,
    this.nightStatus = _nightStatus,
    this.dayStatus = _dayStatus,
  });

  // fill, onFill, fillEdge, line, lineInk, mark, and the focus (null: the
  // line by night, the fill's edge over the paper by day).
  final (int, int, int, int, int, int, int?) night;
  final (int, int, int, int, int, int, int?) day;
  // info, success, warning, danger, onDanger.
  final (int, int, int, int, int) nightStatus;
  final (int, int, int, int, int) dayStatus;

  CyberdeckColors build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final (fill, onFill, fillEdge, line, lineInk, mark, focus) = dark
        ? night
        : day;
    final (info, success, warning, danger, onDanger) = dark
        ? nightStatus
        : dayStatus;
    final ground = dark ? const Color(0xFF0B0912) : const Color(0xFFECEBE4);
    final edge = Color(fillEdge);
    return CyberdeckColors(
      brightness: brightness,
      ground: ground,
      surface: dark ? const Color(0xFF13101D) : const Color(0xFFF8F7F2),
      raised: dark ? const Color(0xFF191526) : const Color(0xFFFFFFFF),
      well: dark ? const Color(0xFF0E0B17) : const Color(0xFFF4F3EE),
      rule: dark ? const Color(0xFF2C2640) : const Color(0xFFCFCDC3),
      edge: dark ? const Color(0xFF8B84A6) : const Color(0xFF5F5B70),
      ink: dark ? const Color(0xFFF4F2FB) : const Color(0xFF0B0912),
      inkMuted: dark ? const Color(0xFFB3ADC8) : const Color(0xFF45415A),
      inkFaint: dark ? const Color(0xFF8A84A2) : const Color(0xFF605C73),
      disabled: dark ? const Color(0xFF1F1A2E) : const Color(0xFFDEDCD3),
      scrim: dark ? const Color(0xCC030208) : const Color(0x800B0912),
      fill: Color(fill),
      onFill: Color(onFill),
      fillEdge: edge,
      line: Color(line),
      lineInk: Color(lineInk),
      mark: Color(mark),
      focus: focus != null
          ? Color(focus)
          : dark
          ? Color(line)
          : Color.lerp(ground, edge, 0.88)!,
      info: Color(info),
      success: Color(success),
      warning: Color(warning),
      danger: Color(danger),
      onDanger: Color(onDanger),
    );
  }
}

const _nightStatus = (
  0xFF8FA6FF,
  0xFF44F0A2,
  0xFFFF8F40,
  0xFFFF4F6E,
  0xFF12000A,
);
const _dayStatus = (0xFF2443C4, 0xFF0B7442, 0xFF9A4700, 0xFFB51034, 0xFFFFFFFF);

const Map<String, _Palette> _palettes = {
  // Acid yellow fills, cyan lines, magenta marks: the default.
  'acid': _Palette(
    night: (
      0xFFF3E600,
      0xFF0B0912,
      0xFFF3E600,
      0xFF2FE3FF,
      0xFF2FE3FF,
      0xFFFF3FC2,
      null,
    ),
    day: (
      0xFFF3E600,
      0xFF0B0912,
      0xFF0B0912,
      0xFF0A6E85,
      0xFF0A6A80,
      0xFFB8127F,
      null,
    ),
    nightStatus: _nightStatus,
    dayStatus: _dayStatus,
  ),
};

/// Cyberdeck's type: Saira, its width axis condensing the capitals of
/// titles, labels and keys, its normal width setting the body; Share Tech
/// Mono for read-outs. Nothing is set under 11 px.
///
/// The capitals are the parts' to set: a part that shows a label in
/// capitals (a button, a tab, a label tab) cases it, and drops the capitals
/// and their tracking right to left, where the scripts have none.
///
/// ```dart
/// Text('Total balance', style: context.cyberdeckTheme.textTheme.caption)
/// ```
@immutable
class CyberdeckTextTheme with Diagnosticable {
  /// Every style given.
  const CyberdeckTextTheme({
    required this.display,
    required this.title,
    required this.headline,
    required this.figure,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.secondary,
    required this.label,
    required this.labelSmall,
    required this.tab,
    required this.caption,
    required this.tag,
    required this.nav,
    required this.mono,
    this.capHeightFactor = cyberdeckCapHeightFactor,
  });

  /// Cyberdeck's type in [colors]' inks, in [family] (Saira when null) from
  /// [package].
  ///
  /// An app's face takes the width axis as Saira does, so a variable face
  /// with one condenses the capitals as far as its axis goes (a face without
  /// one sets them at its own width); [capHeightFactor] is its capitals'
  /// height over its size (its OS/2 cap height over its units per em), which
  /// centres labels on their capitals. Its letters fall back to
  /// [fontFamilyFallback] (names as Flutter registers them), then to
  /// Cyberdeck's Arabic face.
  ///
  /// ```dart
  /// CyberdeckTextTheme.from(CyberdeckColors.night, family: 'Jost', capHeightFactor: 0.7)
  /// ```
  factory CyberdeckTextTheme.from(
    CyberdeckColors colors, {
    String? family,
    String? package,
    double? capHeightFactor,
    List<String>? fontFamilyFallback,
  }) {
    final own = family == null;
    // An app's face goes by its registered name, so Cyberdeck's Arabic face
    // can follow it from Cyberdeck's own package.
    final fam = own
        ? cyberdeckFontFamily
        : package == null
        ? family
        : 'packages/$package/$family';
    final pkg = own ? cyberdeckFontPackage : null;
    final fallback = own
        ? const [cyberdeckArabicFontFamily]
        : [
            ...?fontFamilyFallback,
            cyberdeckRegisteredFamily(cyberdeckArabicFontFamily),
          ];
    TextStyle face(
      double size,
      double height, {
      double weight = 400,
      double width = 100,
      double tracking = 0,
      Color? color,
      List<FontFeature>? features,
    }) => TextStyle(
      inherit: false,
      fontFamily: fam,
      package: pkg,
      fontFamilyFallback: fallback,
      fontSize: size,
      height: height / size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('wdth', width),
      ],
      letterSpacing: tracking * size,
      color: color ?? colors.ink,
      fontFeatures: features,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    const figures = [FontFeature.tabularFigures()];
    return CyberdeckTextTheme(
      display: face(34, 38, weight: 800, width: 62, tracking: 0.015),
      title: face(28, 32, weight: 800, width: 62, tracking: 0.015),
      headline: face(24, 28, weight: 800, width: 62, tracking: 0.015),
      figure: face(40, 44, weight: 800, width: 68, features: figures),
      heading: face(17, 24, weight: 700),
      body: face(15, 22),
      bodyStrong: face(15, 22, weight: 600),
      secondary: face(13.5, 19, color: colors.inkMuted),
      label: face(15, 20, weight: 700, width: 78, tracking: 0.08),
      labelSmall: face(13.5, 18, weight: 700, width: 78, tracking: 0.08),
      tab: face(14, 18, weight: 700, width: 78, tracking: 0.07),
      caption: face(
        12,
        16,
        weight: 700,
        width: 78,
        tracking: 0.12,
        color: colors.inkMuted,
      ),
      tag: face(12, 16, weight: 700, width: 78, tracking: 0.08),
      nav: face(
        11.5,
        14,
        weight: 700,
        width: 78,
        tracking: 0.1,
        color: colors.inkMuted,
      ),
      mono: TextStyle(
        inherit: false,
        fontFamily: own ? cyberdeckMonoFontFamily : fam,
        package: pkg,
        fontFamilyFallback: fallback,
        fontSize: 13.5,
        height: 19 / 13.5,
        color: colors.inkMuted,
        fontFeatures: figures,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      ),
      capHeightFactor: capHeightFactor ?? cyberdeckCapHeightFactor,
    );
  }

  /// The capitals' height as a fraction of the size: what `RawCapCenter`
  /// centres a label by. Saira's is 0.688.
  final double capHeightFactor;

  /// A screen's title on a tablet or a desktop: condensed capitals.
  final TextStyle display;

  /// A screen's title in a phone's top bar.
  final TextStyle title;

  /// A dialog's or a sheet's title; a pane's heading.
  final TextStyle headline;

  /// The one figure a screen leads with: a balance, a count.
  final TextStyle figure;

  /// A card's or an object's name, at the body's width.
  final TextStyle heading;

  /// Reading text.
  final TextStyle body;

  /// A row's first line.
  final TextStyle bodyStrong;

  /// A row's second line, a supporting sentence.
  final TextStyle secondary;

  /// A button's label: condensed, tracked capitals.
  final TextStyle label;

  /// A small button's or a chip's label.
  final TextStyle labelSmall;

  /// A tab's label.
  final TextStyle tab;

  /// A field's label, a label tab's words, a table's head.
  final TextStyle caption;

  /// A tag's word.
  final TextStyle tag;

  /// A navigation bar's labels.
  final TextStyle nav;

  /// A read-out: a code, a time, a count in a fixed width.
  final TextStyle mono;

  List<TextStyle> get _styles => [
    display,
    title,
    headline,
    figure,
    heading,
    body,
    bodyStrong,
    secondary,
    label,
    labelSmall,
    tab,
    caption,
    tag,
    nav,
    mono,
  ];

  /// Between [a] and [b] by [t].
  static CyberdeckTextTheme lerp(
    CyberdeckTextTheme a,
    CyberdeckTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    TextStyle at(int i) => TextStyle.lerp(x[i], y[i], t)!;
    return CyberdeckTextTheme(
      display: at(0),
      title: at(1),
      headline: at(2),
      figure: at(3),
      heading: at(4),
      body: at(5),
      bodyStrong: at(6),
      secondary: at(7),
      label: at(8),
      labelSmall: at(9),
      tab: at(10),
      caption: at(11),
      tag: at(12),
      nav: at(13),
      mono: at(14),
      capHeightFactor: lerpDouble(a.capHeightFactor, b.capHeightFactor, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckTextTheme &&
      other.capHeightFactor == capHeightFactor &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(capHeightFactor, Object.hashAll(_styles));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label));
  }
}

/// The sizes Cyberdeck's parts stand at.
abstract final class CyberdeckMetrics {
  /// A button's, a field's and a select's face.
  static const double controlHeight = 44;

  /// A chip's face; its tap target is the floor.
  static const double chipHeight = 32;

  /// A tag's face.
  static const double tagHeight = 22;

  /// A tab's face.
  static const double tabHeight = 40;

  /// A list row's least height.
  static const double rowHeight = 56;

  /// A checkbox's square.
  static const double checkbox = 22;

  /// A radio's diamond's box.
  static const double radio = 24;

  /// A switch's track.
  static const Size switchTrack = Size(54, 28);

  /// The gap between a frame and the block inside it: a switch's thumb in
  /// its track, a segment's block in its strip.
  static const double inset = 3;

  /// The fill-ink bar at a toast's start.
  static const double toastBar = 6;

  /// A switch's thumb: a cut block with three grip ticks.
  static const Size switchThumb = Size(24, 20);

  /// A slider's bar thumb.
  static const Size sliderThumb = Size(10, 26);

  /// A segmented progress bar's height.
  static const double progressHeight = 8;

  /// How far a corner pip stands off the part's box.
  static const double pipGap = 3;

  /// How much longer a pip's legs are than its corner's cut.
  static const double pipReach = 4;

  /// The rule under a label tab or a tab bar, and over a navigation bar.
  static const double ruleWidth = 2;

  /// The widest a column of reading or of a form stands.
  static const double readingWidth = 720;

  /// The width from which a page lays out as a tablet's.
  static const double tabletWidth = 600;

  /// The width from which a page lays out as a desktop's.
  static const double desktopWidth = 1024;

  /// The width from which a page lays out in two columns or list-detail panes.
  static const double wideWidth = 1200;
}

/// Cyberdeck's spacing, on a 4 px grid.
abstract final class CyberdeckSpacing {
  /// The grid.
  static const double grid = 4;

  /// The least gap.
  static const double tight = 4;

  /// Between a label and its control; between parts in a row.
  static const double small = 8;

  /// Inside a compact group.
  static const double medium = 12;

  /// A card's padding; between the rows of a form.
  static const double regular = 16;

  /// Between groups.
  static const double large = 24;

  /// Between sections.
  static const double extraLarge = 32;

  /// Above a page's first section on a desktop.
  static const double huge = 48;

  /// A page's margin at [width]: 16 on a phone, 24 on a tablet, 32 on a
  /// desktop.
  static double pageMargin(double width) =>
      width >= CyberdeckMetrics.desktopWidth
      ? extraLarge
      : width >= CyberdeckMetrics.tabletWidth
      ? large
      : regular;
}

/// Cyberdeck's motion: short and linear, with no easing and no bounce, as a
/// read-out changes. Every state still moves, so nothing snaps; under Reduce
/// Motion each is a cut ([of]).
abstract final class CyberdeckMotion {
  /// Hover and press: a state layer, a press's inversion.
  static const Duration state = Duration(milliseconds: 70);

  /// A switch's thumb, a check, a radio's stone.
  static const Duration toggle = Duration(milliseconds: 90);

  /// The inverted block sliding to a new tab or segment.
  static const Duration strip = Duration(milliseconds: 110);

  /// The corner pips closing onto the cut.
  static const Duration pips = Duration(milliseconds: 90);

  /// A menu, a dialog, a toast arriving.
  static const Duration raise = Duration(milliseconds: 140);

  /// A sheet travelling up; a page cut in.
  static const Duration travel = Duration(milliseconds: 220);

  /// The one curve: linear.
  static const Curve curve = Curves.linear;

  /// [duration] at [context]: a cut under Reduce Motion.
  static Duration of(BuildContext context, Duration duration) =>
      rawReduceMotionOf(context) ? Duration.zero : duration;
}

/// Cyberdeck's own shape scheme: every corner cut at 45 degrees (a bevel),
/// sized by step, and a 1 px line.
///
/// | step | cut | parts |
/// |---|---|---|
/// | extra small | 4 | checkbox |
/// | small | 6 | chip, tag, tab, small button; a switch and a segment take 7 |
/// | medium | 10 | button, field, select, menu, toast |
/// | large | 16 | card, panel |
/// | extra large | 18 | dialog, sheet |
const RawShapeScheme cyberdeckShapeScheme = RawShapeScheme(
  corners: RawCornerScale(
    style: RawCornerStyle.bevel,
    extraSmall: 4,
    small: 6,
    medium: 10,
    large: 16,
    extraLarge: 18,
  ),
  stroke: 1,
);

/// How strongly [CyberdeckScreen] draws its background coordinate grid.
///
/// - [on]: full contrast-certified grid lines, intersection crosshairs, and
///   the open desktop diagnostic bay.
/// - [faint]: subtle orthogonal grid lines alone, with no crosshairs or
///   diagnostic bay hatch.
/// - [off]: flat [CyberdeckColors.ground] with no grid.
///
/// ```dart
/// const CyberdeckEffects(grid: CyberdeckGrid.faint)
/// ```
enum CyberdeckGrid {
  /// Full HUD coordinate grid, intersection crosshairs, and open desktop bay.
  on,

  /// Quiet half-strength orthogonal grid lines with no crosshairs or bay hatch.
  faint,

  /// No background grid; pages rest on flat [CyberdeckColors.ground].
  off,
}

/// Which corners Cyberdeck cuts, theme-wide ([CyberdeckThemeData.cuts]).
///
/// Every pattern keeps the look's shape law (see [CyberdeckThemeData]): a
/// part's corners are symmetric, and start and end swap right to left. The
/// pattern shapes every part cut on all four corners; a tab, cut on its top
/// pair over its panel, keeps its own.
///
/// ```dart
/// CyberdeckThemeData.night().copyWith(cuts: CyberdeckCuts.diagonal)
/// ```
enum CyberdeckCuts {
  /// All four corners: Cyberdeck's own.
  all,

  /// The top pair; the bottom corners square.
  top,

  /// The bottom pair; the top corners square.
  bottom,

  /// The top corner at the reading start and the bottom corner at the
  /// reading end: a pair symmetric about the middle.
  diagonal,
}

/// How Cyberdeck draws a part's edge ([CyberdeckThemeData.lineStyle]): at the
/// theme's stroke weight ([CyberdeckThemeData.stroke]), in the part's own
/// ink, following its cut.
///
/// ```dart
/// CyberdeckThemeData.night().copyWith(lineStyle: CyberdeckLineStyle.dashed)
/// ```
enum CyberdeckLineStyle {
  /// One unbroken line: Cyberdeck's own.
  solid,

  /// Dashes six strokes long, four apart, spaced evenly round the outline
  /// so the pattern closes on itself.
  dashed,

  /// Two lines a stroke apart, the inner one following the cut. A part
  /// under 24 px across (a checkbox, a radio's stone) keeps one line: two
  /// would fill it.
  doubled,
}

/// Decorative HUD layers on a [CyberdeckThemeData].
///
/// Tuning effects down lets an app dial Cyberdeck's chrome from the full
/// cockpit ([full], the default) to a calmer dashboard ([quiet]) or the bare
/// control identity ([plain]). The identity core—45° chamfered cuts, condensed
/// capitals, inverted fill-ink selection blocks, and keyboard-only corner focus
/// pips—never turns off, and every contrast, touch-target, and RTL law holds in
/// every preset and combination.
///
/// ```dart
/// CyberdeckThemeData.night(effects: CyberdeckEffects.quiet)
/// ```
@immutable
class CyberdeckEffects with Diagnosticable {
  /// Every decorative layer given explicitly; defaults match [full].
  const CyberdeckEffects({
    this.grid = CyberdeckGrid.on,
    this.frameBrackets = true,
    this.connectors = true,
    this.hazardStripes = true,
    this.rulerTicks = true,
    this.sectionIndices = true,
    this.readoutCasing = true,
  });

  /// Every HUD layer active: Cyberdeck's default look.
  ///
  /// ```dart
  /// CyberdeckThemeData.night(effects: CyberdeckEffects.full)
  /// ```
  static const CyberdeckEffects full = CyberdeckEffects();

  /// A calmer dashboard: faint grid, no viewport brackets or corner clamps, no
  /// bus traces or ruler ticks, while keeping hazard tape, section indices, and
  /// boxed status readouts.
  ///
  /// ```dart
  /// CyberdeckThemeData.night(effects: CyberdeckEffects.quiet)
  /// ```
  static const CyberdeckEffects quiet = CyberdeckEffects(
    grid: CyberdeckGrid.faint,
    frameBrackets: false,
    connectors: false,
    hazardStripes: true,
    rulerTicks: false,
    sectionIndices: true,
    readoutCasing: true,
  );

  /// The bare identity core: 45° cuts, condensed capitals, inverted selection
  /// blocks, and corner focus pips, with every decorative HUD layer turned off.
  ///
  /// ```dart
  /// CyberdeckThemeData.night(effects: CyberdeckEffects.plain)
  /// ```
  static const CyberdeckEffects plain = CyberdeckEffects(
    grid: CyberdeckGrid.off,
    frameBrackets: false,
    connectors: false,
    hazardStripes: false,
    rulerTicks: false,
    sectionIndices: false,
    readoutCasing: false,
  );

  /// How strongly [CyberdeckScreen] draws its background coordinate grid.
  final CyberdeckGrid grid;

  /// Armored corner L-brackets on the viewport frame, corner-lock clamps on
  /// cards, data frames, dialogs, fields, and outlined buttons, button plinth
  /// rails, and top-bar accent crowns.
  final bool frameBrackets;

  /// Connecting bus traces and junction nodes: [CyberdeckScreen]'s start-edge
  /// vertical bus spine, block tap lines, the selected sidebar plate's bridge
  /// trace into the page frame, and dialog rule end nodes.
  final bool connectors;

  /// Diagonal 45° hazard stripe bands on hero cards and dialogs.
  final bool hazardStripes;

  /// Graduated calibration ticks along app-bar, section, tab, sidebar, slider,
  /// progress-bar, and open-bay rails, plus section telemetry tail blocks.
  final bool rulerTicks;

  /// Inverted tabular index boxes (`01`, `02`, …) on [CyberdeckSectionHeader].
  final bool sectionIndices;

  /// Chamfered box casings, fills, and vertical accent bars around
  /// [CyberdeckStatusStrip] readouts; when false, readouts render inline.
  final bool readoutCasing;

  /// This with the given layers changed.
  ///
  /// ```dart
  /// CyberdeckEffects.full.copyWith(grid: CyberdeckGrid.off, hazardStripes: false)
  /// ```
  CyberdeckEffects copyWith({
    CyberdeckGrid? grid,
    bool? frameBrackets,
    bool? connectors,
    bool? hazardStripes,
    bool? rulerTicks,
    bool? sectionIndices,
    bool? readoutCasing,
  }) => CyberdeckEffects(
    grid: grid ?? this.grid,
    frameBrackets: frameBrackets ?? this.frameBrackets,
    connectors: connectors ?? this.connectors,
    hazardStripes: hazardStripes ?? this.hazardStripes,
    rulerTicks: rulerTicks ?? this.rulerTicks,
    sectionIndices: sectionIndices ?? this.sectionIndices,
    readoutCasing: readoutCasing ?? this.readoutCasing,
  );

  /// Between [a] and [b] by [t].
  static CyberdeckEffects lerp(
    CyberdeckEffects a,
    CyberdeckEffects b,
    double t,
  ) => t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is CyberdeckEffects &&
      other.grid == grid &&
      other.frameBrackets == frameBrackets &&
      other.connectors == connectors &&
      other.hazardStripes == hazardStripes &&
      other.rulerTicks == rulerTicks &&
      other.sectionIndices == sectionIndices &&
      other.readoutCasing == readoutCasing;

  @override
  int get hashCode => Object.hash(
    grid,
    frameBrackets,
    connectors,
    hazardStripes,
    rulerTicks,
    sectionIndices,
    readoutCasing,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<CyberdeckGrid>(
          'grid',
          grid,
          defaultValue: CyberdeckGrid.on,
        ),
      )
      ..add(
        FlagProperty(
          'frameBrackets',
          value: frameBrackets,
          ifFalse: 'noFrameBrackets',
        ),
      )
      ..add(
        FlagProperty('connectors', value: connectors, ifFalse: 'noConnectors'),
      )
      ..add(
        FlagProperty(
          'hazardStripes',
          value: hazardStripes,
          ifFalse: 'noHazardStripes',
        ),
      )
      ..add(
        FlagProperty('rulerTicks', value: rulerTicks, ifFalse: 'noRulerTicks'),
      )
      ..add(
        FlagProperty(
          'sectionIndices',
          value: sectionIndices,
          ifFalse: 'noSectionIndices',
        ),
      )
      ..add(
        FlagProperty(
          'readoutCasing',
          value: readoutCasing,
          ifFalse: 'noReadoutCasing',
        ),
      );
  }
}

/// Cyberdeck's theme: its inks, type, density, shape scheme, [effects] and the
/// component themes of its parts.
///
/// The shape scheme is held to [shapeLimits]: the corners stay cut (a round
/// or continuous corner given comes back cut), each step within its band,
/// the line from 1 to 2. Depth is not drawn.
///
/// | value | default | band | why |
/// |---|---|---|---|
/// | style | bevel | bevel only | the cut is the material |
/// | extra small | 4 | 3 to 6 | under 3 a checkbox's cut reads as a stray pixel, over 6 as an octagon |
/// | small | 6 | 4 to 9 | a 22 to 32 high chip or tag keeps a cut that reads |
/// | medium | 10 | 6 to 14 | a 44 high button stays a block, never a hexagon |
/// | large | 16 | 10 to 22 | a card's cut reads across a room, short of a bezel |
/// | extra large | 18 | 12 to 26 | a dialog and a sheet, the largest cut |
/// | stroke | 1 | 1 to 2 | flat lines; heavier reads as a frame |
/// | depth | none | not drawn | flat: no shadow |
/// | a part's corners | per corner | none to extra large | an app may square or re-cut any corner of one part, kept symmetric (the shape law below) |
/// | [cuts] | all | all, top, bottom, diagonal | which corners every part cuts; each pattern symmetric |
/// | [lineStyle] | solid | solid, dashed, doubled | the edge's line; no glow (no depth), no corner-only brackets (the corners are the focus pips') |
/// | a part's full corner | extra large | not drawn | a corner cut to the middle turns a block into an arrow |
///
/// A part's own corners come from its style's `corners` ([CyberdeckStyle]),
/// a step per corner, held by [shapeLimits]; its `shape` is the raw path.
/// Radios keep their diamond geometry and skip this corner freedom.
///
/// The shape law: a part's corners are symmetric. They mirror across the
/// part (each top corner as the other, each bottom corner as the other),
/// flip top for bottom (each side's pair alike), or turn about the middle
/// (each corner as the one opposite); start and end swap right to left.
/// A style's corners that break it take their mirror across the part, unless
/// that mirror is given too; what is still uneven takes the start side's (a
/// debug build says so once). [cuts] keeps it for every part at once.
///
/// The cuts' size is [shapeScheme]'s, each step within its band: `shapeScheme:
/// RawShapeScheme(corners: cyberdeckShapeScheme.corners.scaled(1.25))` cuts
/// a quarter deeper everywhere.
///
/// ```dart
/// CyberdeckThemeData.of(Brightness.dark)
/// ```
@immutable
class CyberdeckThemeData with Diagnosticable {
  /// Every setting given; [shapeScheme] held to [shapeLimits].
  CyberdeckThemeData({
    required this.colors,
    CyberdeckTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    this.effects = CyberdeckEffects.full,
    this.cuts = CyberdeckCuts.all,
    this.lineStyle = CyberdeckLineStyle.solid,
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.menuStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.chipStyle,
    this.segmentedButtonStyle,
    this.sliderStyle,
    this.progressStyle,
    this.listTileStyle,
    this.cardStyle,
    this.sectionHeaderStyle,
    this.tagStyle,
    this.tabBarStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.sheetStyle,
    this.toastStyle,
  }) : textTheme = textTheme ?? CyberdeckTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapeScheme = shapeLimits.clamp(shapeScheme, look: 'Cyberdeck');

  const CyberdeckThemeData._raw({
    required this.colors,
    required this.textTheme,
    required this.density,
    required this.shapeScheme,
    required this.effects,
    required this.cuts,
    required this.lineStyle,
    required this.buttonStyle,
    required this.primaryButtonStyle,
    required this.textButtonStyle,
    required this.iconButtonStyle,
    required this.textFieldStyle,
    required this.selectStyle,
    required this.menuStyle,
    required this.checkboxStyle,
    required this.radioStyle,
    required this.switchStyle,
    required this.chipStyle,
    required this.segmentedButtonStyle,
    required this.sliderStyle,
    required this.progressStyle,
    required this.listTileStyle,
    required this.cardStyle,
    required this.sectionHeaderStyle,
    required this.tagStyle,
    required this.tabBarStyle,
    required this.appBarStyle,
    required this.navigationStyle,
    required this.dialogStyle,
    required this.sheetStyle,
    required this.toastStyle,
  });

  /// The default palette, acid, by night: Cyberdeck's first theme.
  factory CyberdeckThemeData.night({
    RawDensity? density,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => CyberdeckThemeData(
    colors: CyberdeckColors.night,
    density: density,
    effects: effects,
  );

  /// The default palette, acid, by day.
  factory CyberdeckThemeData.day({
    RawDensity? density,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => CyberdeckThemeData(
    colors: CyberdeckColors.day,
    density: density,
    effects: effects,
  );

  /// [brightness]'s theme: [CyberdeckThemeData.night] or
  /// [CyberdeckThemeData.day].
  factory CyberdeckThemeData.of(
    Brightness brightness, {
    RawDensity? density,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => brightness == Brightness.dark
      ? CyberdeckThemeData.night(density: density, effects: effects)
      : CyberdeckThemeData.day(density: density, effects: effects);

  /// Cyberdeck's own palette, acid, as ui_core's [RawNamedPalette], for an
  /// app's palette picker beside its own: its swatches are the fill, line
  /// and mark inks, by day and by night. [CyberdeckThemeData.fromPalette]
  /// gives its theme, as [CyberdeckThemeData.of] does.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'acid',
    label: 'Acid',
    swatches: [Color(0xFFF3E600), Color(0xFF0A6E85), Color(0xFFB8127F)],
    darkSwatches: [Color(0xFFF3E600), Color(0xFF2FE3FF), Color(0xFFFF3FC2)],
  );

  /// [palette]'s theme for [brightness]. [defaultPalette] is Cyberdeck's
  /// own; an app's own palette gives its first swatch the fill's job (the
  /// primary action, a selection), its second the line's (outlines, the
  /// focus) and its third the mark's (a chart's second series), each by day
  /// and by night, kept readable as [CyberdeckColors.from] keeps a brand's.
  ///
  /// ```dart
  /// const neon = RawNamedPalette(
  ///   id: 'neon',
  ///   label: 'Neon',
  ///   swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  ///   darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)],
  /// );
  /// final theme = CyberdeckThemeData.fromPalette(neon, Brightness.dark);
  /// ```
  factory CyberdeckThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) {
    final dark = brightness == Brightness.dark;
    if (palette == defaultPalette) {
      return CyberdeckThemeData(
        colors: dark ? CyberdeckColors.night : CyberdeckColors.day,
        density: density,
        shapeScheme: shapeScheme,
        effects: effects,
      );
    }
    final inks = palette.swatchesFor(brightness);
    final colors = CyberdeckColors.from(
      brightness: brightness,
      fill: inks.isEmpty ? null : inks[0],
      line: inks.length > 1 ? inks[1] : null,
    );
    return CyberdeckThemeData(
      colors: inks.length > 2 ? colors.copyWith(mark: inks[2]) : colors,
      density: density,
      shapeScheme: shapeScheme,
      effects: effects,
    );
  }

  /// A brand's Cyberdeck: its [fill] and [line] inks ([CyberdeckColors.from]),
  /// set in [fontFamily] when given ([CyberdeckTextTheme.from] says how its
  /// [fontCapHeight] and [fontFamilyFallback] are read), its corners cut in
  /// [cuts] and its edges drawn in [lineStyle]. The cut, the pips and the inks'
  /// jobs stay the look's.
  ///
  /// ```dart
  /// CyberdeckThemeData.from(brightness: Brightness.dark, fill: const Color(0xFF7CFFB2))
  /// ```
  factory CyberdeckThemeData.from({
    required Brightness brightness,
    Color? fill,
    Color? line,
    String? fontFamily,
    String? fontPackage,
    double? fontCapHeight,
    List<String>? fontFamilyFallback,
    RawDensity? density,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    CyberdeckEffects effects = CyberdeckEffects.full,
    CyberdeckCuts cuts = CyberdeckCuts.all,
    CyberdeckLineStyle lineStyle = CyberdeckLineStyle.solid,
  }) {
    final colors = CyberdeckColors.from(
      brightness: brightness,
      fill: fill,
      line: line,
    );
    return CyberdeckThemeData(
      colors: colors,
      textTheme: fontFamily == null
          ? null
          : CyberdeckTextTheme.from(
              colors,
              family: fontFamily,
              package: fontPackage,
              capHeightFactor: fontCapHeight,
              fontFamilyFallback: fontFamilyFallback,
            ),
      density: density,
      shapeScheme: shapeScheme,
      effects: effects,
      cuts: cuts,
      lineStyle: lineStyle,
    );
  }

  /// Cyberdeck's bands for [shapeScheme]: the corners cut (bevel), each step
  /// within its band, the line from 1 to 2, no depth; a part's corners one
  /// by one, none to extra large. The table in this class's documentation
  /// says why.
  static const RawShapeLimits shapeLimits = RawShapeLimits(
    styles: {RawCornerStyle.bevel},
    extraSmall: RawBand(3, 6),
    small: RawBand(4, 9),
    medium: RawBand(6, 14),
    large: RawBand(10, 22),
    extraLarge: RawBand(12, 26),
    stroke: RawBand(1, 2),
    cornerFreedom: RawCornerFreedom.perCorner,
    cornerSteps: {
      RawCorner.none,
      RawCorner.extraSmall,
      RawCorner.small,
      RawCorner.medium,
      RawCorner.large,
      RawCorner.extraLarge,
    },
  );

  /// The inks.
  final CyberdeckColors colors;

  /// The type.
  final CyberdeckTextTheme textTheme;

  /// How tight the controls stand.
  final RawDensity density;

  /// The corners' cuts and the line's weight, held to [shapeLimits].
  final RawShapeScheme shapeScheme;

  /// Which decorative HUD layers are painted; defaults to [CyberdeckEffects.full].
  final CyberdeckEffects effects;

  /// Which corners every part cuts; defaults to [CyberdeckCuts.all].
  final CyberdeckCuts cuts;

  /// How a part's edge is drawn; defaults to [CyberdeckLineStyle.solid].
  final CyberdeckLineStyle lineStyle;

  /// `CyberdeckButton`: the outlined, secondary action.
  final CyberdeckStyle? buttonStyle;

  /// `CyberdeckButton.primary`, and a dialog's destructive confirm.
  final CyberdeckStyle? primaryButtonStyle;

  /// `CyberdeckButton.text`.
  final CyberdeckStyle? textButtonStyle;

  /// `CyberdeckIconButton`.
  final CyberdeckStyle? iconButtonStyle;

  /// `CyberdeckTextField`.
  final CyberdeckStyle? textFieldStyle;

  /// `CyberdeckSelect`'s field.
  final CyberdeckStyle? selectStyle;

  /// An open list's panel and its rows: a select's, a menu's.
  final CyberdeckStyle? menuStyle;

  /// `CyberdeckCheckbox`.
  final CyberdeckStyle? checkboxStyle;

  /// `CyberdeckRadio`.
  final CyberdeckStyle? radioStyle;

  /// `CyberdeckSwitch`.
  final CyberdeckStyle? switchStyle;

  /// `CyberdeckChip`.
  final CyberdeckStyle? chipStyle;

  /// `CyberdeckSegmentedButton`.
  final CyberdeckStyle? segmentedButtonStyle;

  /// `CyberdeckSlider`.
  final CyberdeckStyle? sliderStyle;

  /// `CyberdeckProgressBar`.
  final CyberdeckStyle? progressStyle;

  /// `CyberdeckListTile`.
  final CyberdeckStyle? listTileStyle;

  /// `CyberdeckCard`.
  final CyberdeckStyle? cardStyle;

  /// `CyberdeckSectionHeader`: the label tab.
  final CyberdeckStyle? sectionHeaderStyle;

  /// `CyberdeckTag`.
  final CyberdeckStyle? tagStyle;

  /// `CyberdeckTabBar`.
  final CyberdeckStyle? tabBarStyle;

  /// `CyberdeckAppBar`.
  final CyberdeckStyle? appBarStyle;

  /// `CyberdeckScaffold`'s bar, rail and side column.
  final CyberdeckStyle? navigationStyle;

  /// `CyberdeckDialog`.
  final CyberdeckStyle? dialogStyle;

  /// A sheet from `showCyberdeckBottomSheet`.
  final CyberdeckStyle? sheetStyle;

  /// A toast from `showCyberdeckToast`.
  final CyberdeckStyle? toastStyle;

  /// The line's weight: an outline's width (an acting outline's is half as
  /// much again, a rule's twice).
  double get stroke => shapeScheme.stroke ?? 1;

  /// A control's face height at this theme's density.
  double get controlHeight =>
      (CyberdeckMetrics.controlHeight + density.heightDelta).clamp(32, 56);

  /// The capitals' height as a fraction of the size, for `RawCapCenter`:
  /// [textTheme]'s.
  double get capHeightFactor => textTheme.capHeightFactor;

  List<CyberdeckStyle?> get _styles => [
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    menuStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    chipStyle,
    segmentedButtonStyle,
    sliderStyle,
    progressStyle,
    listTileStyle,
    cardStyle,
    sectionHeaderStyle,
    tagStyle,
    tabBarStyle,
    appBarStyle,
    navigationStyle,
    dialogStyle,
    sheetStyle,
    toastStyle,
  ];

  /// This with the given settings changed; a [shapeScheme] given is held to
  /// [shapeLimits]. New [colors] without a [textTheme] set the type again in
  /// them.
  CyberdeckThemeData copyWith({
    CyberdeckColors? colors,
    CyberdeckTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    CyberdeckEffects? effects,
    CyberdeckCuts? cuts,
    CyberdeckLineStyle? lineStyle,
    CyberdeckStyle? buttonStyle,
    CyberdeckStyle? primaryButtonStyle,
    CyberdeckStyle? textButtonStyle,
    CyberdeckStyle? iconButtonStyle,
    CyberdeckStyle? textFieldStyle,
    CyberdeckStyle? selectStyle,
    CyberdeckStyle? menuStyle,
    CyberdeckStyle? checkboxStyle,
    CyberdeckStyle? radioStyle,
    CyberdeckStyle? switchStyle,
    CyberdeckStyle? chipStyle,
    CyberdeckStyle? segmentedButtonStyle,
    CyberdeckStyle? sliderStyle,
    CyberdeckStyle? progressStyle,
    CyberdeckStyle? listTileStyle,
    CyberdeckStyle? cardStyle,
    CyberdeckStyle? sectionHeaderStyle,
    CyberdeckStyle? tagStyle,
    CyberdeckStyle? tabBarStyle,
    CyberdeckStyle? appBarStyle,
    CyberdeckStyle? navigationStyle,
    CyberdeckStyle? dialogStyle,
    CyberdeckStyle? sheetStyle,
    CyberdeckStyle? toastStyle,
  }) => CyberdeckThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? (colors == null ? this.textTheme : null),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    effects: effects ?? this.effects,
    cuts: cuts ?? this.cuts,
    lineStyle: lineStyle ?? this.lineStyle,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    toastStyle: toastStyle ?? this.toastStyle,
  );

  /// Between [a] and [b] by [t], as `ThemeData.lerp`. Two held schemes are
  /// not held again in between.
  static CyberdeckThemeData lerp(
    CyberdeckThemeData a,
    CyberdeckThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    CyberdeckStyle? at(int i) => RawStyle.lerp(x[i], y[i], t);
    return CyberdeckThemeData._raw(
      colors: CyberdeckColors.lerp(a.colors, b.colors, t),
      textTheme: CyberdeckTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: RawDensity.lerp(a.density, b.density, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      effects: CyberdeckEffects.lerp(a.effects, b.effects, t),
      cuts: t < 0.5 ? a.cuts : b.cuts,
      lineStyle: t < 0.5 ? a.lineStyle : b.lineStyle,
      buttonStyle: at(0),
      primaryButtonStyle: at(1),
      textButtonStyle: at(2),
      iconButtonStyle: at(3),
      textFieldStyle: at(4),
      selectStyle: at(5),
      menuStyle: at(6),
      checkboxStyle: at(7),
      radioStyle: at(8),
      switchStyle: at(9),
      chipStyle: at(10),
      segmentedButtonStyle: at(11),
      sliderStyle: at(12),
      progressStyle: at(13),
      listTileStyle: at(14),
      cardStyle: at(15),
      sectionHeaderStyle: at(16),
      tagStyle: at(17),
      tabBarStyle: at(18),
      appBarStyle: at(19),
      navigationStyle: at(20),
      dialogStyle: at(21),
      sheetStyle: at(22),
      toastStyle: at(23),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.shapeScheme == shapeScheme &&
      other.effects == effects &&
      other.cuts == cuts &&
      other.lineStyle == lineStyle &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    effects,
    cuts,
    lineStyle,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<CyberdeckColors>('colors', colors))
      ..add(DiagnosticsProperty<CyberdeckTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(
        DiagnosticsProperty<CyberdeckEffects>(
          'effects',
          effects,
          defaultValue: CyberdeckEffects.full,
        ),
      )
      ..add(
        EnumProperty<CyberdeckCuts>(
          'cuts',
          cuts,
          defaultValue: CyberdeckCuts.all,
        ),
      )
      ..add(
        EnumProperty<CyberdeckLineStyle>(
          'lineStyle',
          lineStyle,
          defaultValue: CyberdeckLineStyle.solid,
        ),
      );
  }
}

/// Cyberdeck for [child]: the one widget an app installs, in its
/// `builder:` (`MaterialApp(builder: (context, child) => CyberdeckTheme(data: ..., child: child!))`).
///
/// It sets the words, the glyphs and the text selection in the look's inks,
/// declares the look's 4 px grid ([RawSpacingScope]) and its tap floors
/// ([tapTargets]), and lays a Material theme under the look (its ink off,
/// its page change Cyberdeck's) so the Material parts it draws with never
/// show.
///
/// ```dart
/// CyberdeckTheme(data: CyberdeckThemeData.night(), child: const ShelfHome())
/// ```
class CyberdeckTheme extends StatelessWidget {
  /// Cyberdeck in [data] for [child].
  const CyberdeckTheme({super.key, required this.data, required this.child});

  /// The theme.
  final CyberdeckThemeData data;

  /// What wears it.
  final Widget child;

  /// Cyberdeck's tap floors: 40 by 40 for a finger, 24 by 24 for a pointer.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final CyberdeckThemeData _fallback = CyberdeckThemeData.night();

  /// The theme above [context], or the look by night when there is none, as
  /// `Theme.of` falls back to its default.
  static CyberdeckThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static CyberdeckThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedCyberdeckTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(data);
    // Over the app's navigator, the routes change pages by this theme:
    // Cyberdeck's, unless the app's own theme chose another.
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedCyberdeckTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.line,
              selectionColor: colors.line.withValues(alpha: 0.32),
              child: IconTheme(
                data: IconThemeData(color: colors.ink, size: 20),
                child: DefaultTextStyle(
                  style: data.textTheme.body,
                  child: child,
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

  static final Expando<ThemeData> _bridges = Expando('CyberdeckTheme bridges');

  static ThemeData _materialUnder(CyberdeckThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: cyberdeckPageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.ground,
      canvasColor: colors.raised,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.fill,
        brightness: colors.brightness,
        primary: colors.fill,
        onPrimary: colors.onFill,
        secondary: colors.line,
        surface: colors.surface,
        onSurface: colors.ink,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.line,
        selectionColor: colors.line.withValues(alpha: 0.32),
        selectionHandleColor: colors.line,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CyberdeckThemeData>('data', data));
  }
}

class _InheritedCyberdeckTheme extends InheritedTheme {
  const _InheritedCyberdeckTheme({required this.theme, required super.child});

  final CyberdeckTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      CyberdeckTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedCyberdeckTheme old) =>
      theme.data != old.theme.data;
}

/// [CyberdeckTheme] that moves to a new [data] (night to day, one palette
/// to another) in a short linear blend; at once under Reduce Motion.
///
/// ```dart
/// AnimatedCyberdeckTheme(data: night ? CyberdeckThemeData.night() : CyberdeckThemeData.day(), child: page)
/// ```
class AnimatedCyberdeckTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedCyberdeckTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final CyberdeckThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedCyberdeckTheme> createState() => _AnimatedCyberdeckThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CyberdeckThemeData>('data', data));
  }
}

class _AnimatedCyberdeckThemeState extends State<AnimatedCyberdeckTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: CyberdeckMotion.travel,
  )..value = 1;
  late CyberdeckThemeData _from = widget.data;
  late CyberdeckThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedCyberdeckTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = CyberdeckThemeData.lerp(_from, _to, _t.value);
    _to = widget.data;
    if (rawReduceMotionOf(context)) {
      _t.value = 1;
      return;
    }
    _t.forward(from: 0);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => CyberdeckTheme(
      data: _t.value >= 1 ? _to : CyberdeckThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads Cyberdeck's theme from a [BuildContext].
extension CyberdeckThemeContext on BuildContext {
  /// [CyberdeckTheme.of] this context.
  CyberdeckThemeData get cyberdeckTheme => CyberdeckTheme.of(this);
}

// The words of the Material and Cupertino libraries Cyberdeck is built on,
// which CyberdeckTheme gives its parts when the app gives none: English.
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
