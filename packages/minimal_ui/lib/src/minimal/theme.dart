import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'chrome_metrics.dart';
import 'component_themes.dart';
import 'components/routes.dart';
import 'glyphs.dart';
import 'helpers/bundled.dart';
import 'internal/platform_words.dart';
import 'knobs.dart';
import 'shapes.dart';

/// Design tokens and theme assembly — the only styling vocabulary a
/// Minimal screen uses.
///
/// Fixed scales (spacing, radius, icon size) are compile-time consts.
/// Theme-dependent tokens (colour, type, the corner scale, the row and
/// hairline geometry) live on [MinimalThemeData], a value an app installs
/// once with a [MinimalTheme] in its `builder:` and every widget reads via
/// `context.minimalTheme`. Screens never write raw numbers, hex colours or
/// TextStyles — everything routes through this file's names. A theme comes
/// from Minimal's own palette ([MinimalThemeData.standard]) or an app's own
/// colours ([MinimalThemeData.from]), and [MinimalThemeData.copyWith] moves it
/// toward a brand.
///
/// Material's `ThemeData` is not the token carrier: [MinimalTheme] installs
/// a thin one for the platform primitives beneath it (a text field's caret
/// and selection, a divider, a scaffold's background), and no Minimal component
/// reads it for a token.

/// The spacing scale: steps of 4 px, with 2 px for a hairline's space.
abstract final class MinimalSpacing {
  /// 2 px: a hairline's space, a badge's offset.
  static const double s2 = 2;

  /// 4 px: between a label and its help line.
  static const double s4 = 4;

  /// 8 px: between related parts of a row.
  static const double s8 = 8;

  /// 12 px: a card's tight padding, between stacked controls.
  static const double s12 = 12;

  /// 16 px: a card's padding, between rows of a form.
  static const double s16 = 16;

  /// 20 px.
  static const double s20 = 20;

  /// 24 px: between sections of a page.
  static const double s24 = 24;

  /// 32 px.
  static const double s32 = 32;

  /// 40 px: space below a page's last row.
  static const double s40 = 40;

  /// 48 px.
  static const double s48 = 48;

  /// 64 px: an empty state's space.
  static const double s64 = 64;
}

/// Corner radii for component identity (true circles and pills). The
/// theme's corner language (card/control/small/sheet) lives on
/// [MinimalThemeData].
abstract final class MinimalCorners {
  /// 4 px.
  static const double r4 = 4;

  /// 8 px.
  static const double r8 = 8;

  /// 12 px.
  static const double r12 = 12;

  /// 16 px.
  static const double r16 = 16;

  /// 24 px.
  static const double r24 = 24;

  /// Fully round: a pill's or a circle's ends.
  static const double rFull = 999;
}

/// Icon sizes. [i18] is Minimal's own default glyph; [i14] is the glyph a
/// 28 px pill or a small button carries.
abstract final class MinimalIconSize {
  /// 14 px: a 28 px pill's or a small button's glyph.
  static const double i14 = 14;

  /// 16 px: a button's or a field's glyph.
  static const double i16 = 16;

  /// 18 px: Minimal's default glyph, a row's.
  static const double i18 = 18;

  /// 20 px: a tab's glyph.
  static const double i20 = 20;

  /// 24 px: a feature glyph.
  static const double i24 = 24;

  /// 32 px: an empty state's glyph.
  static const double i32 = 32;
}

/// Minimal's motion: how long a press, a change of state and an entrance
/// take, and the one curve they run on. Minimal motion is instant: fades
/// finish inside [base], nothing bounces and nothing scales.
///
/// A theme holds one ([MinimalThemeData.motion]); a part reads
/// [MinimalMotion.of], which is [off] where the platform asks for less
/// motion or a `RawMotionScope` turns it down, so every part lands at once.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(motion: const MinimalMotion(base: Duration(milliseconds: 200)))
/// ```
@immutable
class MinimalMotion with Diagnosticable {
  /// Minimal's own timings unless named.
  const MinimalMotion({
    this.fast = const Duration(milliseconds: 90),
    this.base = const Duration(milliseconds: 120),
    this.slow = const Duration(milliseconds: 160),
    this.curve = Curves.easeOutCubic,
  });

  /// Minimal's own: 90, 120 and 160 ms on a decelerate.
  static const MinimalMotion standard = MinimalMotion();

  /// No motion: every change lands at once.
  static const MinimalMotion off = MinimalMotion(
    fast: Duration.zero,
    base: Duration.zero,
    slow: Duration.zero,
  );

  /// The motion in force at [context]: the theme's, or [off] where the
  /// platform asks for less motion or a `RawMotionScope` turns it down.
  static MinimalMotion of(BuildContext context) =>
      rawReduceMotionOf(context) ? off : MinimalTheme.of(context).motion;

  /// A press, a check: 90 ms in Minimal's own.
  final Duration fast;

  /// A fade or a change of state: 120 ms in Minimal's own.
  final Duration base;

  /// An entrance, a slide between pages: 160 ms in Minimal's own.
  final Duration slow;

  /// The curve every change runs on: a decelerate, no overshoot, in
  /// Minimal's own.
  final Curve curve;

  /// This with the named timings changed.
  MinimalMotion copyWith({
    Duration? fast,
    Duration? base,
    Duration? slow,
    Curve? curve,
  }) => MinimalMotion(
    fast: fast ?? this.fast,
    base: base ?? this.base,
    slow: slow ?? this.slow,
    curve: curve ?? this.curve,
  );

  /// Between [a] and [b]: the timings blend; the curve flips at the middle.
  static MinimalMotion lerp(MinimalMotion a, MinimalMotion b, double t) {
    if (identical(a, b)) return a;
    Duration between(Duration x, Duration y) => Duration(
      microseconds: lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round(),
    );
    return MinimalMotion(
      fast: between(a.fast, b.fast),
      base: between(a.base, b.base),
      slow: between(a.slow, b.slow),
      curve: t < .5 ? a.curve : b.curve,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalMotion &&
          other.fast == fast &&
          other.base == base &&
          other.slow == slow &&
          other.curve == curve;

  @override
  int get hashCode => Object.hash(fast, base, slow, curve);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('fast', fast))
      ..add(DiagnosticsProperty<Duration>('base', base))
      ..add(DiagnosticsProperty<Duration>('slow', slow))
      ..add(DiagnosticsProperty<Curve>('curve', curve));
  }
}

/// The three shadows Minimal casts: [sm] under a raised chip or a pressed
/// segment's plate, [md] under what floats over the page (a menu, a snack
/// bar), [lg] under a sheet or a dialog. Minimal separates with hairlines, so
/// only what floats casts one.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(elevation: MinimalElevation.none)
/// ```
@immutable
class MinimalElevation with Diagnosticable {
  /// The shadows as given; each empty unless named.
  const MinimalElevation({
    this.sm = const [],
    this.md = const [],
    this.lg = const [],
  });

  /// Minimal's own, cast for [brightness]: soft neutral drops, deeper by
  /// night.
  factory MinimalElevation.of(Brightness brightness) =>
      brightness == Brightness.dark ? _lookDark : _lookLight;

  /// No shadows: what floats is set off by its hairline alone.
  static const MinimalElevation none = MinimalElevation();

  static final MinimalElevation _lookLight = MinimalElevation(
    sm: _shadowsLight[0],
    md: _shadowsLight[1],
    lg: _shadowsLight[2],
  );
  static final MinimalElevation _lookDark = MinimalElevation(
    sm: _shadowsDark[0],
    md: _shadowsDark[1],
    lg: _shadowsDark[2],
  );

  /// The faintest lift: a pressed segment's plate, a raised chip, a raised
  /// card.
  final List<BoxShadow> sm;

  /// What floats over the page: a menu or a snack bar.
  final List<BoxShadow> md;

  /// A sheet or a dialog.
  final List<BoxShadow> lg;

  /// This with the named shadows changed.
  MinimalElevation copyWith({
    List<BoxShadow>? sm,
    List<BoxShadow>? md,
    List<BoxShadow>? lg,
  }) =>
      MinimalElevation(sm: sm ?? this.sm, md: md ?? this.md, lg: lg ?? this.lg);

  /// Between [a] and [b], shadow by shadow.
  static MinimalElevation lerp(
    MinimalElevation a,
    MinimalElevation b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return MinimalElevation(
      sm: BoxShadow.lerpList(a.sm, b.sm, t) ?? const [],
      md: BoxShadow.lerpList(a.md, b.md, t) ?? const [],
      lg: BoxShadow.lerpList(a.lg, b.lg, t) ?? const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalElevation &&
          listEquals(other.sm, sm) &&
          listEquals(other.md, md) &&
          listEquals(other.lg, lg);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(sm), Object.hashAll(md), Object.hashAll(lg));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BoxShadow>('sm', sm))
      ..add(IterableProperty<BoxShadow>('md', md))
      ..add(IterableProperty<BoxShadow>('lg', lg));
  }
}

/// EdgeInsets shortcuts on the spacing scale.
abstract final class MinimalInsets {
  /// 4 px on every side.
  static const EdgeInsets all4 = EdgeInsets.all(MinimalSpacing.s4);

  /// 8 px on every side.
  static const EdgeInsets all8 = EdgeInsets.all(MinimalSpacing.s8);

  /// 12 px on every side.
  static const EdgeInsets all12 = EdgeInsets.all(MinimalSpacing.s12);

  /// 16 px on every side.
  static const EdgeInsets all16 = EdgeInsets.all(MinimalSpacing.s16);

  /// 20 px on every side.
  static const EdgeInsets all20 = EdgeInsets.all(MinimalSpacing.s20);

  /// 24 px on every side.
  static const EdgeInsets all24 = EdgeInsets.all(MinimalSpacing.s24);

  /// 8 px at the sides.
  static const EdgeInsets horizontal8 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s8,
  );

  /// 12 px at the sides.
  static const EdgeInsets horizontal12 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s12,
  );

  /// 16 px at the sides.
  static const EdgeInsets horizontal16 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s16,
  );

  /// 20 px at the sides.
  static const EdgeInsets horizontal20 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s20,
  );

  /// 24 px at the sides.
  static const EdgeInsets horizontal24 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s24,
  );

  /// 8 px above and below.
  static const EdgeInsets vertical8 = EdgeInsets.symmetric(
    vertical: MinimalSpacing.s8,
  );

  /// 12 px above and below.
  static const EdgeInsets vertical12 = EdgeInsets.symmetric(
    vertical: MinimalSpacing.s12,
  );

  /// 16 px above and below.
  static const EdgeInsets vertical16 = EdgeInsets.symmetric(
    vertical: MinimalSpacing.s16,
  );

  /// 12 px at the sides, 8 above and below.
  static const EdgeInsets horizontal12Vertical8 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s12,
    vertical: MinimalSpacing.s8,
  );

  /// 16 px at the sides, 8 above and below.
  static const EdgeInsets horizontal16Vertical8 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s16,
    vertical: MinimalSpacing.s8,
  );

  /// 16 px at the sides, 12 above and below.
  static const EdgeInsets horizontal16Vertical12 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s16,
    vertical: MinimalSpacing.s12,
  );

  /// 20 px at the sides, 16 above and below.
  static const EdgeInsets horizontal20Vertical16 = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s20,
    vertical: MinimalSpacing.s16,
  );

  /// The screen gutter alone, for a full-bleed list whose rows run edge to
  /// edge but whose type keeps the page's measure.
  static const EdgeInsets gutter = EdgeInsets.symmetric(
    horizontal: MinimalChromeMetrics.gutter,
  );

  /// Default screen body padding: the gutter at the sides, a row's breath at
  /// the top, space for overshoot at the bottom.
  static const EdgeInsets screen = EdgeInsets.fromLTRB(
    MinimalChromeMetrics.gutter,
    MinimalSpacing.s16,
    MinimalChromeMetrics.gutter,
    MinimalSpacing.s40,
  );
}

/// Minimal's glyph: an icon drawn at the theme's stroke, in the quiet text colour
/// unless told otherwise. Every Minimal component draws its icons through
/// it, and a page should too.
///
/// Lucide ships its stroke as one font family per weight (`Lucide100` …
/// `Lucide600`, the same codepoints in each), so a Lucide glyph is re-cut
/// onto the 300 family while [MinimalThemeData.iconStroke] is nearer its stroke
/// than the typeface's own (every preset's is). Any other [IconData] draws
/// exactly as given.
///
/// ```dart
/// MinimalIcon(LucideIcons.bell, color: t.foreground)
/// ```
class MinimalIcon extends StatelessWidget {
  /// Draws [icon] at [size].
  const MinimalIcon(
    this.icon, {
    super.key,
    this.size = MinimalIconSize.i18,
    this.color,
    this.semanticLabel,
  });

  /// The glyph.
  final IconData icon;

  /// Its size; [MinimalIconSize.i18] unless given.
  final double size;

  /// Null takes [MinimalThemeData.mutedForeground], the glyph colour of a Minimal
  /// row.
  final Color? color;

  /// What a screen reader says for it; null for a glyph beside words that say
  /// it.
  final String? semanticLabel;

  static const String _lucidePackage = 'lucide_icons_flutter';

  /// The stroke Lucide's 300 cut draws, and the one its own typeface draws, in
  /// the 24-unit grid.
  static const double _cutStroke = 1.55;
  static const double _faceStroke = 2.0;

  /// [icon] on Lucide's 300 cut when [stroke] is nearer that cut's stroke
  /// than the typeface's own (every preset's 1.75 is), else [icon] itself; a
  /// glyph that is not Lucide's comes back untouched.
  ///
  /// The cut is a lookup in `internal/lucide_cut.g.dart` (generated from
  /// lucide_icons_flutter), never an [IconData] made here: a release
  /// build tree-shakes icon fonts only when every [IconData] in the app is
  /// const, and refuses one made at run time.
  static IconData stroked(IconData icon, double stroke) {
    if (icon.fontPackage != _lucidePackage ||
        (stroke - _cutStroke).abs() >= (stroke - _faceStroke).abs()) {
      return icon;
    }
    return minimalLucideCutOf(icon) ?? icon;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return Icon(
      stroked(icon, t.iconStroke),
      size: size,
      color: color ?? t.mutedForeground,
      semanticLabel: semanticLabel,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IconDataProperty('icon', icon))
      ..add(DoubleProperty('size', size, defaultValue: MinimalIconSize.i18))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The window widths Minimal's layout changes at, and the measures it
/// keeps. Under [compact] a phone's layout (one column, a tab bar), from
/// [expanded] a desktop's (a sidebar, the widest measure), a rail between.
/// The shell, the sheets, the dialogs and the pickers all read these two;
/// an app that lays out by the window reads them too, not numbers of its
/// own.
abstract final class MinimalLayout {
  /// Below this width the layout is a phone's: one column, a tab bar.
  static const double compact = 600;

  /// From this width the layout is a desktop's: a sidebar, the widest
  /// measure.
  static const double expanded = 960;

  /// Minimal's minimum tap targets, declared by [MinimalTheme] for the parts under it:
  /// 40 by 40 for a finger, 24 by 24 for a pointer (WCAG 2.5.8). Density
  /// never moves them. They are ui_core's own minimum tap targets; a part reads them with
  /// `RawTapTargets.of(context).floorOn()`.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  /// Whether the screen is narrower than [compact].
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;

  /// The measure a page's content keeps at this screen's width: 840 px from
  /// [expanded], 680 from [compact], the whole width below.
  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expanded) return 840;
    if (width >= compact) return 680;
    return width;
  }

  /// The widest a control that fills its column grows from [compact] up (an
  /// expanded button, a segmented control, a select): on a phone it spans the screen,
  /// on a tablet or a laptop it stops here, on its start.
  static const double controlMax = 320;

  /// [child] (a control that fills its column) held to [controlMax] on its
  /// start from [compact] up; itself below.
  static Widget capControl(BuildContext context, Widget child) =>
      isCompact(context)
      ? child
      : Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: controlMax),
            child: child,
          ),
        );

  /// [child] (a control that keeps the width of what it shows: a button
  /// that does not expand) at that width on its start from [compact] up,
  /// whatever stretches it (a column's stretch); itself below, where a
  /// phone's column may stretch it.
  static Widget holdWidth(BuildContext context, Widget child) =>
      isCompact(context)
      ? child
      : Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: child,
        );

  /// The measure a form or a settings page keeps: 640 px from [compact], the
  /// whole width below. Narrower than [contentWidth]: each row pairs a label
  /// with its control at the far end, and past this the eye loses the pair
  /// (a switch 780 px from its label on a laptop).
  static double formWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= compact ? 640 : width;
  }
}

/// Minimal's colour roles in one appearance, as Material's `ColorScheme`:
/// the backgrounds, the hairlines, the colours, the one accent and the three
/// status tones. Every role is materialised — components read values, they
/// never derive them. `MinimalThemeData.standard` and `MinimalThemeData.from`
/// build them with every contrast bar held; [copyWith] changes roles as
/// given and checks nothing.
///
/// ```dart
/// final t = MinimalThemeData.standard();
/// final quieter = t.copyWith(
///   colors: t.colors.copyWith(border: const Color(0xFFF0F0F2)),
/// );
/// ```
@immutable
class MinimalColors with Diagnosticable {
  /// Every role, as given.
  const MinimalColors({
    required this.brightness,
    required this.background,
    required this.card,
    required this.muted,
    required this.sunken,
    required this.surfaceInverse,
    required this.border,
    required this.borderStrong,
    required this.input,
    required this.foreground,
    required this.mutedForeground,
    required this.textTertiary,
    required this.textInverse,
    required this.primary,
    required this.primaryForeground,
    required this.primarySubtle,
    Color? primaryText,
    @Deprecated('Use primaryText. This was deprecated in minimal_ui 4.1.0.')
    Color? primaryInk,
    required this.success,
    required this.onSuccess,
    required this.successSubtle,
    Color? successText,
    @Deprecated('Use successText. This was deprecated in minimal_ui 4.1.0.')
    Color? successInk,
    required this.warning,
    required this.warningSubtle,
    Color? warningText,
    @Deprecated('Use warningText. This was deprecated in minimal_ui 4.1.0.')
    Color? warningInk,
    required this.destructive,
    required this.destructiveForeground,
    required this.destructiveSubtle,
    Color? destructiveText,
    @Deprecated('Use destructiveText. This was deprecated in minimal_ui 4.1.0.')
    Color? destructiveInk,
    required this.info,
    required this.overlay,
    required this.ring,
    required this.selection,
  }) : assert(
         (primaryText ?? primaryInk) != null &&
             (successText ?? successInk) != null &&
             (warningText ?? warningInk) != null &&
             (destructiveText ?? destructiveInk) != null,
         'MinimalColors needs primaryText, successText, warningText and destructiveText.',
       ),
       primaryText = primaryText ?? primaryInk ?? const Color(0x00000000),
       successText = successText ?? successInk ?? const Color(0x00000000),
       warningText = warningText ?? warningInk ?? const Color(0x00000000),
       destructiveText =
           destructiveText ?? destructiveInk ?? const Color(0x00000000);

  /// Which appearance these colours are for.
  final Brightness brightness;

  /// The page background.
  final Color background;

  /// Cards, sheets, menus and docked bars.
  final Color card;

  /// The quiet fill: table headers, the selected filter, a set pill.
  final Color muted;

  /// A well BELOW the background: code blocks, an inset input, an empty track.
  final Color sunken;

  /// The text colour as a background: a snack bar, a tooltip, an inverted badge.
  final Color surfaceInverse;

  /// The hairline every row, bar and container draws.
  final Color border;

  /// A firmer hairline: a hovered field's border, a divider that must hold.
  final Color borderStrong;

  /// The edge that makes an idle control findable: an unchecked box, a
  /// switch's off track. Unlike the hairlines it clears 3:1 against the
  /// background, the surface and the quiet fill in every preset, so an empty
  /// checkbox never reads as a missing one.
  final Color input;

  /// The text colour every title and value prints in.
  final Color foreground;

  /// The quiet text colour: a row's meta, a caption, an idle glyph. Clears AA on
  /// the background.
  final Color mutedForeground;

  /// Faint text colour for decorative marks and secondary icons.
  final Color textTertiary;

  /// Colour on [surfaceInverse].
  final Color textInverse;

  /// The one colour spent on the thing to act on.
  final Color primary;

  /// Text and glyphs on a [primary] fill, at AA contrast for a 13 px label.
  final Color primaryForeground;

  /// The accent's quiet fill: a selected row, an accent tag.
  final Color primarySubtle;

  /// The accent as TEXT or a thin glyph (a link, an accent tag, a
  /// selection check): [primary] itself wherever it clears AA on the background
  /// and on [primarySubtle], another cut where it does not: deeper on a
  /// light background (ember's orange), lighter on a dark one (the standard
  /// indigo in dark mode). [primary] stays the fill — the primary button, a
  /// toggle's track, a bar.
  final Color primaryText;

  /// The same as [primaryText].
  @Deprecated('Use primaryText. This was deprecated in minimal_ui 4.1.0.')
  Color get primaryInk => primaryText;

  /// A status colour splits in two: the fill ([success], [warning],
  /// [destructive]) for dots, bars, heatmap cells and filled glyphs, and the text colour
  /// ([successText], ...) for words and thin strokes, which clears AA on the
  /// background and on the tone's subtle fill in every preset.
  final Color success;

  /// Text on a [success] fill: the text colour in light, where white on the green
  /// fails AA, and the dark background in dark.
  final Color onSuccess;

  /// The success tone's quiet fill.
  final Color successSubtle;

  /// [success] as text: `Paid`, `+12%`, a kept count.
  final Color successText;

  /// The same as [successText].
  @Deprecated('Use successText. This was deprecated in minimal_ui 4.1.0.')
  Color get successInk => successText;

  /// The warning tone's fill: a late dot, an in-progress ring.
  final Color warning;

  /// The warning tone's quiet fill.
  final Color warningSubtle;

  /// [warning] as text or a thin glyph: `Late`, a due time, the
  /// in-progress ring.
  final Color warningText;

  /// The same as [warningText].
  @Deprecated('Use warningText. This was deprecated in minimal_ui 4.1.0.')
  Color get warningInk => warningText;

  /// The danger tone's fill: the destructive button, an error dot.
  final Color destructive;

  /// Text on a [destructive] fill (the destructive button's label).
  final Color destructiveForeground;

  /// The danger tone's quiet fill.
  final Color destructiveSubtle;

  /// [destructive] as text: an error line, a `Bug` label, a negative delta.
  final Color destructiveText;

  /// The same as [destructiveText].
  @Deprecated('Use destructiveText. This was deprecated in minimal_ui 4.1.0.')
  Color get destructiveInk => destructiveText;

  /// An informational note or highlight an app wants to name for the job
  /// (a hint, a "new" marker): the accent's Colour, so a word in it clears AA
  /// on the background in every preset (ember's orange fill would not). It is
  /// an app-level role — no Minimal component reads it; a status speaks in
  /// its own tone (work in progress is [warning]).
  final Color info;

  /// The scrim under a sheet or a dialog.
  final Color overlay;

  /// The keyboard focus ring every focusable control draws.
  final Color ring;

  /// A highlighted row: selected, or the current match.
  final Color selection;

  List<Color> get _roles => [
    background,
    card,
    muted,
    sunken,
    surfaceInverse,
    border,
    borderStrong,
    input,
    foreground,
    mutedForeground,
    textTertiary,
    textInverse,
    primary,
    primaryForeground,
    primarySubtle,
    primaryText,
    success,
    onSuccess,
    successSubtle,
    successText,
    warning,
    warningSubtle,
    warningText,
    destructive,
    destructiveForeground,
    destructiveSubtle,
    destructiveText,
    info,
    overlay,
    ring,
    selection,
  ];

  static const List<String> _names = [
    'background',
    'surface',
    'surfaceAlt',
    'sunken',
    'surfaceInverse',
    'border',
    'borderStrong',
    'controlBorder',
    'textPrimary',
    'textSecondary',
    'textTertiary',
    'textInverse',
    'accent',
    'onAccent',
    'accentSubtle',
    'accentInk',
    'success',
    'onSuccess',
    'successSubtle',
    'successText',
    'warning',
    'warningSubtle',
    'warningText',
    'danger',
    'onDanger',
    'dangerSubtle',
    'dangerInk',
    'info',
    'overlay',
    'focusRing',
    'selection',
  ];

  static MinimalColors _fromRoles(Brightness brightness, List<Color> r) =>
      MinimalColors(
        brightness: brightness,
        background: r[0],
        card: r[1],
        muted: r[2],
        sunken: r[3],
        surfaceInverse: r[4],
        border: r[5],
        borderStrong: r[6],
        input: r[7],
        foreground: r[8],
        mutedForeground: r[9],
        textTertiary: r[10],
        textInverse: r[11],
        primary: r[12],
        primaryForeground: r[13],
        primarySubtle: r[14],
        primaryText: r[15],
        success: r[16],
        onSuccess: r[17],
        successSubtle: r[18],
        successText: r[19],
        warning: r[20],
        warningSubtle: r[21],
        warningText: r[22],
        destructive: r[23],
        destructiveForeground: r[24],
        destructiveSubtle: r[25],
        destructiveText: r[26],
        info: r[27],
        overlay: r[28],
        ring: r[29],
        selection: r[30],
      );

  /// These colours with the named roles changed.
  MinimalColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? card,
    Color? muted,
    Color? sunken,
    Color? surfaceInverse,
    Color? border,
    Color? borderStrong,
    Color? input,
    Color? foreground,
    Color? mutedForeground,
    Color? textTertiary,
    Color? textInverse,
    Color? primary,
    Color? primaryForeground,
    Color? primarySubtle,
    Color? primaryText,
    @Deprecated('Use primaryText. This was deprecated in minimal_ui 4.1.0.')
    Color? primaryInk,
    Color? success,
    Color? onSuccess,
    Color? successSubtle,
    Color? successText,
    @Deprecated('Use successText. This was deprecated in minimal_ui 4.1.0.')
    Color? successInk,
    Color? warning,
    Color? warningSubtle,
    Color? warningText,
    @Deprecated('Use warningText. This was deprecated in minimal_ui 4.1.0.')
    Color? warningInk,
    Color? destructive,
    Color? destructiveForeground,
    Color? destructiveSubtle,
    Color? destructiveText,
    @Deprecated('Use destructiveText. This was deprecated in minimal_ui 4.1.0.')
    Color? destructiveInk,
    Color? info,
    Color? overlay,
    Color? ring,
    Color? selection,
  }) => MinimalColors(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    card: card ?? this.card,
    muted: muted ?? this.muted,
    sunken: sunken ?? this.sunken,
    surfaceInverse: surfaceInverse ?? this.surfaceInverse,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    input: input ?? this.input,
    foreground: foreground ?? this.foreground,
    mutedForeground: mutedForeground ?? this.mutedForeground,
    textTertiary: textTertiary ?? this.textTertiary,
    textInverse: textInverse ?? this.textInverse,
    primary: primary ?? this.primary,
    primaryForeground: primaryForeground ?? this.primaryForeground,
    primarySubtle: primarySubtle ?? this.primarySubtle,
    primaryText: primaryText ?? primaryInk ?? this.primaryText,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successSubtle: successSubtle ?? this.successSubtle,
    successText: successText ?? successInk ?? this.successText,
    warning: warning ?? this.warning,
    warningSubtle: warningSubtle ?? this.warningSubtle,
    warningText: warningText ?? warningInk ?? this.warningText,
    destructive: destructive ?? this.destructive,
    destructiveForeground: destructiveForeground ?? this.destructiveForeground,
    destructiveSubtle: destructiveSubtle ?? this.destructiveSubtle,
    destructiveText: destructiveText ?? destructiveInk ?? this.destructiveText,
    info: info ?? this.info,
    overlay: overlay ?? this.overlay,
    ring: ring ?? this.ring,
    selection: selection ?? this.selection,
  );

  /// Between [a] and [b], role by role; the appearance flips at the middle.
  static MinimalColors lerp(MinimalColors a, MinimalColors b, double t) {
    if (identical(a, b)) return a;
    final x = a._roles, y = b._roles;
    return _fromRoles(t < .5 ? a.brightness : b.brightness, [
      for (var i = 0; i < x.length; i++) Color.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalColors &&
          other.brightness == brightness &&
          listEquals(other._roles, _roles);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_roles));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    final roles = _roles;
    for (var i = 0; i < roles.length; i++) {
      properties.add(ColorProperty(_names[i], roles[i]));
    }
  }
}

/// Minimal's type scale, as Material's `TextTheme`: complete styles with
/// family, size, weight, height and colour baked in. Geist for words, Geist
/// Mono (tabular figures) for [giant], [figure] and [mono], whose word gap is
/// Geist's space rather than a full mono cell, so `25 Sep` reads as one
/// space and a column of stamps still aligns (a code block restores the
/// cell, `MinimalCodeBlock`). [label] is the uppercase group-header register:
/// components print it upper-cased.
///
/// ```dart
/// final t = MinimalThemeData.standard();
/// final own = t.copyWith(
///   typeface: MinimalTypeface.app(sans: 'Inter', mono: 'JetBrainsMono'),
/// );
/// ```
@immutable
class MinimalTextTheme with Diagnosticable {
  /// Every step, as given.
  const MinimalTextTheme({
    required this.giant,
    required this.hero,
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.bodyLarge,
    required this.body,
    required this.bodySmall,
    required this.caption,
    required this.label,
    required this.mono,
    required this.figure,
    required this.control,
  });

  /// The look's scale in [typeface], coloured in [colors]: the primary colour for
  /// every step but [caption] and [label], which take the quiet one.
  factory MinimalTextTheme.from(
    MinimalColors colors, [
    MinimalTypeface typeface = MinimalTypeface.look,
  ]) {
    const w4 = FontWeight.w400;
    const w5 = FontWeight.w500;
    const w6 = FontWeight.w600;
    final ink = colors.foreground;
    final quiet = colors.mutedForeground;
    TextStyle type(
      double size,
      double lineHeight,
      FontWeight weight,
      Color color, {
      double tracking = 0,
      bool mono = false,
    }) => _type(
      typeface,
      size,
      lineHeight,
      weight,
      color,
      tracking: tracking,
      mono: mono,
    );
    return MinimalTextTheme(
      giant: type(34, 38, w6, ink, tracking: -0.5, mono: true),
      hero: type(28, 34, w6, ink, tracking: -0.4),
      display: type(24, 30, w6, ink, tracking: -0.3),
      h1: type(21, 28, w6, ink, tracking: -0.2),
      h2: type(17, 24, w6, ink),
      h3: type(15, 20, w6, ink),
      bodyLarge: type(15, 22, w4, ink),
      body: type(14, 20, w4, ink),
      bodySmall: type(13, 18, w4, ink),
      caption: type(12, 16, w4, quiet),
      label: type(11, 14, w6, quiet, tracking: 0.7),
      mono: type(12, 16, w4, ink, mono: true),
      figure: type(15, 20, w6, ink, mono: true),
      control: type(13, 16, w5, ink),
    );
  }

  /// The largest figure: a KPI's value, a balance. Geist Mono.
  final TextStyle giant;

  /// A landing's headline.
  final TextStyle hero;

  /// A page's display title.
  final TextStyle display;

  /// A page title.
  final TextStyle h1;

  /// A section title.
  final TextStyle h2;

  /// A card's or a row group's title.
  final TextStyle h3;

  /// A lead paragraph.
  final TextStyle bodyLarge;

  /// The default text: a row's title, a paragraph.
  final TextStyle body;

  /// Dense text: a table cell, a field's value.
  final TextStyle bodySmall;

  /// A caption or a row's meta, in the quiet text colour.
  final TextStyle caption;

  /// The uppercase group-header register, in the quiet text colour: components
  /// print it upper-cased.
  final TextStyle label;

  /// Stamps, ids and code: Geist Mono with tabular figures.
  final TextStyle mono;

  /// A figure that leads its line — a total, a count, a time: [h3]'s size
  /// and weight in Geist Mono with tabular figures. The action bar's
  /// summary prints in it.
  final TextStyle figure;

  /// A control's label: 13/16 medium. Buttons at sm and md print in it; lg
  /// steps up to [body] medium.
  final TextStyle control;

  List<TextStyle> get _steps => [
    giant,
    hero,
    display,
    h1,
    h2,
    h3,
    bodyLarge,
    body,
    bodySmall,
    caption,
    label,
    mono,
    figure,
    control,
  ];

  static const List<String> _names = [
    'giant',
    'hero',
    'display',
    'h1',
    'h2',
    'h3',
    'bodyLarge',
    'body',
    'bodySmall',
    'caption',
    'label',
    'mono',
    'figure',
    'control',
  ];

  static MinimalTextTheme _fromSteps(List<TextStyle> s) => MinimalTextTheme(
    giant: s[0],
    hero: s[1],
    display: s[2],
    h1: s[3],
    h2: s[4],
    h3: s[5],
    bodyLarge: s[6],
    body: s[7],
    bodySmall: s[8],
    caption: s[9],
    label: s[10],
    mono: s[11],
    figure: s[12],
    control: s[13],
  );

  /// Every step through [f]: `text.map((s) => s.copyWith(height: 1.3))`.
  MinimalTextTheme map(TextStyle Function(TextStyle style) f) =>
      _fromSteps([for (final s in _steps) f(s)]);

  /// The same as [recolored].
  @Deprecated('Use recolored. This was deprecated in minimal_ui 4.1.0.')
  MinimalTextTheme reinked(MinimalColors from, MinimalColors to) =>
      recolored(from, to);

  /// The scale moved from [from]'s colours to [to]'s: a step in one of
  /// [from]'s text colours takes [to]'s for the same role; any other colour
  /// stays.
  MinimalTextTheme recolored(MinimalColors from, MinimalColors to) {
    if (identical(from, to)) return this;
    final inks = <Color, Color>{
      from.textTertiary: to.textTertiary,
      from.mutedForeground: to.mutedForeground,
      from.foreground: to.foreground,
    };
    return map((s) {
      final ink = inks[s.color];
      return ink == null || ink == s.color ? s : s.copyWith(color: ink);
    });
  }

  /// This with the named steps changed.
  MinimalTextTheme copyWith({
    TextStyle? giant,
    TextStyle? hero,
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? bodyLarge,
    TextStyle? body,
    TextStyle? bodySmall,
    TextStyle? caption,
    TextStyle? label,
    TextStyle? mono,
    TextStyle? figure,
    TextStyle? control,
  }) => MinimalTextTheme(
    giant: giant ?? this.giant,
    hero: hero ?? this.hero,
    display: display ?? this.display,
    h1: h1 ?? this.h1,
    h2: h2 ?? this.h2,
    h3: h3 ?? this.h3,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    body: body ?? this.body,
    bodySmall: bodySmall ?? this.bodySmall,
    caption: caption ?? this.caption,
    label: label ?? this.label,
    mono: mono ?? this.mono,
    figure: figure ?? this.figure,
    control: control ?? this.control,
  );

  /// Between [a] and [b], step by step.
  static MinimalTextTheme lerp(
    MinimalTextTheme a,
    MinimalTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._steps, y = b._steps;
    return _fromSteps([
      for (var i = 0; i < x.length; i++) TextStyle.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalTextTheme && listEquals(other._steps, _steps);

  @override
  int get hashCode => Object.hashAll(_steps);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final steps = _steps;
    for (var i = 0; i < steps.length; i++) {
      properties.add(DiagnosticsProperty<TextStyle>(_names[i], steps[i]));
    }
  }
}

/// Minimal's theme, as `ThemeData` is Material's: the colour roles, the type
/// scale, the elevation, the corner scale and the other knobs, Minimal's own
/// row geometry, and the component themes. What `MinimalTheme.of(context)`
/// (and `context.minimalTheme`) returns. Immutable: [copyWith] and [lerp]
/// make new ones. Hand it to `MinimalApp(light:, dark:)`, or install it with
/// a [MinimalTheme] in the app's `builder:`, under a `MaterialApp`, a
/// `CupertinoApp` or a `WidgetsApp` alike.
///
/// Every colour role and type step reads straight off the theme as well
/// (`t.primary` is `t.colors.primary`, `t.body` is `t.text.body`), the way a
/// Minimal screen writes them.
///
/// ```dart
/// final night = MinimalThemeData.from(
///   primary: const Color(0xFFFF8A5C),
///   brightness: Brightness.dark,
/// );
/// final mine = night.copyWith(
///   shapeScheme: const MinimalShapes(radius: 12).scheme,
///   density: MinimalDensity.compact,
///   components: const MinimalComponentThemes(
///     chip: MinimalStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
///   ),
/// );
/// ```
@immutable
class MinimalThemeData with Diagnosticable {
  /// A theme from [colors]; every other part the look's own unless named.
  /// [text] defaults to the look's scale in [typeface], coloured in [colors].
  /// The shadows are the look's, cast for [colors]' appearance.
  MinimalThemeData({
    this.id = 'custom',
    required this.colors,
    MinimalTextTheme? text,
    RawShapeScheme? shapeScheme,
    MinimalDensity? density,
    this.typeface = MinimalTypeface.look,
    this.components = const MinimalComponentThemes(),
    this.iconStroke = 1.75,
    this.hairline = 1,
    double borderWidth = 1,
    @Deprecated('Use borderWidth. This was deprecated in minimal_ui 4.1.0.')
    double? rim,
    this.focusWidth = 2,
    this.disabledOpacity = .45,
    MinimalElevation? elevation,
    this.cardTreatment = MinimalCardTreatment.outlined,
    this.dividers = MinimalDividers.standard,
    this.motion = MinimalMotion.standard,
    this.glyphs = MinimalGlyphs.lucide,
    this.extensions = RawThemeExtensions.empty,
  }) : assert(iconStroke > 0, 'MinimalThemeData.iconStroke is $iconStroke.'),
       assert(hairline >= 0 && (rim ?? borderWidth) >= 0 && focusWidth >= 0),
       borderWidth = rim ?? borderWidth,
       assert(disabledOpacity >= 0 && disabledOpacity <= 1),
       _chosenDensity = density,
       shapeScheme = shapeScheme ?? defaultShapeScheme,
       text = text ?? MinimalTextTheme.from(colors, typeface),
       elevation = elevation ?? MinimalElevation.of(colors.brightness);

  /// Minimal's own palette: neutral greys under a blue accent, in light mode or by
  /// night, the theme an app gets when it names none. The same brightness
  /// always returns the same instance, so a rebuild that asks again notifies
  /// nothing. An app's own colours: [MinimalThemeData.from] draws every role
  /// from an accent and a neutral, and the constructor takes them all as a
  /// [MinimalColors].
  factory MinimalThemeData.standard([
    Brightness brightness = Brightness.light,
  ]) => _presets[('standard', brightness)] ??= MinimalThemeData(
    id: 'standard',
    colors: _colors(
      brightness == Brightness.dark ? _standardDark : _standardLight,
    ),
  );

  static final Map<(String, Brightness), MinimalThemeData> _presets = {};

  /// A theme in an app's own colours, in either appearance as the presets
  /// are: [primary] for the one thing to act on (the primary button, a
  /// switch that is on, a selected segment), and [neutral] to tint the
  /// greys toward (a warm or a cool grey; null keeps the standard preset's
  /// neutral greys).
  ///
  /// It adjusts rather than asserts, so any colours give a theme that holds
  /// the presets' bars: the label on the accent, the accent's colour (links,
  /// checks) on every background and on its own quiet fill, the colours on the
  /// backgrounds, the control edge, the faint text colour of secondary icons and every
  /// mark at 3:1. A colour that already
  /// holds is kept as given; read `colors.primary` and `colors.primaryText` to
  /// see where they landed. When the accent sits too close to the danger or
  /// the warning tone to tell apart, that tone moves (a cooler crimson, a
  /// yellower ochre), as the ember preset's do.
  ///
  /// ```dart
  /// final brand = MinimalThemeData.from(
  ///   primary: const Color(0xFF7A1F5C),
  ///   neutral: const Color(0xFF8B7355),
  ///   brightness: Brightness.dark,
  /// );
  /// ```
  factory MinimalThemeData.from({
    required Color primary,
    Color? neutral,
    Brightness brightness = Brightness.light,
  }) {
    final key = (primary, neutral, brightness);
    final theme =
        _fromThemes.remove(key) ??
        MinimalThemeData(colors: _derive(primary, neutral, brightness));
    _fromThemes[key] = theme;
    if (_fromThemes.length > _fromThemesKept) {
      _fromThemes.remove(_fromThemes.keys.first);
    }
    return theme;
  }

  // The last themes [MinimalThemeData.from] built, the most recent last. A
  // build that calls it each frame gets the same theme back, so nothing
  // under it rebuilds; one that sweeps colours (a live colour picker) keeps
  // only the last few instead of every colour it passed through.
  static final Map<(Color, Color?, Brightness), MinimalThemeData> _fromThemes =
      {};
  static const int _fromThemesKept = 16;

  /// What's in scope at [context]; the same as [MinimalTheme.of].
  static MinimalThemeData of(BuildContext context) => MinimalTheme.of(context);

  /// Its palette's name: `standard` for Minimal's own, else what the app
  /// calls it (`custom` unless given).
  final String id;

  /// The colour roles.
  final MinimalColors colors;

  /// The type scale.
  final MinimalTextTheme text;

  /// The shadows the theme casts: Minimal's own soft neutral drops for the
  /// colours' appearance unless given; [MinimalElevation.none] casts none.
  final MinimalElevation elevation;

  /// The faintest lift: [elevation]'s small shadow.
  List<BoxShadow> get shadowSm => elevation.sm;

  /// What floats over the page (a menu, a snack bar): [elevation]'s middle
  /// shadow.
  List<BoxShadow> get shadowMd => elevation.md;

  /// A sheet or a dialog: [elevation]'s large shadow.
  List<BoxShadow> get shadowLg => elevation.lg;

  /// How a card sets itself off the page, unless a card names its own:
  /// [MinimalCardTreatment.outlined], the card fill inside its hairline, in
  /// Minimal's own.
  final MinimalCardTreatment cardTreatment;

  /// How a [MinimalListSection] divides its rows, unless a section names its
  /// own: [MinimalDividers.standard], a hairline under every row but the
  /// last, in Minimal's own.
  final MinimalDividers dividers;

  /// The timings and the curve every part moves on; parts read them through
  /// [MinimalMotion.of], which stills them where the platform asks.
  final MinimalMotion motion;

  /// The glyphs the parts draw for their own marks (a close, a chevron, a
  /// check, the status marks): Lucide's, at [iconStroke], unless given. An
  /// app swaps a role with `glyphs.merge(RawGlyphs({...}))`.
  final RawGlyphs glyphs;

  /// An app's own values riding on the theme, read with [extension].
  final RawThemeExtensions extensions;

  /// The extension of type [T] on [extensions], or null:
  /// `context.minimalTheme.extension<BrandTokens>()`.
  T? extension<T>() => extensions.get<T>();

  /// The corners every framed part reads, through [shapes]: Minimal's own
  /// by default ([defaultShapeScheme]: 4, 8, 10, 14 and 18), drawn as given
  /// ([shapeRanges] holds the bands Minimal's own design keeps to). Round
  /// corners only; no stroke and no depth are opened (Minimal draws hairlines and casts shadows only
  /// under what floats). A change of corners eases across with the theme
  /// ([lerp]). `MinimalShapes(radius: r).scheme` sets every step from one
  /// radius.
  ///
  /// ```dart
  /// final square = MinimalThemeData.standard().copyWith(
  ///   shapeScheme: const MinimalShapes(radius: 0).scheme,
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Minimal's own corners: round, 4, 8, 10, 14 and 18.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 4,
      small: 8,
      medium: 10,
      large: 14,
      extraLarge: 18,
    ),
  );

  /// The bands Minimal's own design keeps a [shapeScheme] in: round corners
  /// alone; each step from square (Minimal reads as itself square, its hairlines and
  /// dense rows carrying it) to the most a 32 px control holds before it
  /// reads as a pill: a mark to 8, a control to 12, a card to 14, a dialog
  /// to 20, the extra large step to 24; no stroke and no depth. An app's
  /// part may take its own step on each corner (its style's `corners`),
  /// any step from square to a capsule: Minimal's corners carry no material
  /// or light, so no step breaks it. Nothing applies these bands: a scheme
  /// past them is drawn as given.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 12),
    medium: RawBand(0, 14),
    large: RawBand(0, 20),
    extraLarge: RawBand(0, 24),
  );

  /// The corner scale every framed part reads: [shapeScheme] as the outline
  /// each role draws.
  late final MinimalShapes shapes = MinimalShapes.of(shapeScheme);

  /// How compact the controls stand. Unset, the platform's own
  /// ([MinimalDensity.adaptivePlatformDensity]): standard on a phone,
  /// compact on a desktop.
  MinimalDensity get density =>
      _chosenDensity ?? MinimalDensity.adaptivePlatformDensity;
  final MinimalDensity? _chosenDensity;

  /// Whether [density] is the platform's own, no density having been set.
  bool get followsPlatformDensity => _chosenDensity == null;

  /// This theme under the platform's Increase Contrast setting, which
  /// `MinimalTheme` applies by itself: the quiet colours step up one, and the
  /// hairlines take the colours' strength.
  MinimalThemeData get highContrast => _contrasted[this] ??= copyWith(
    colors: colors.copyWith(
      mutedForeground: colors.foreground,
      textTertiary: colors.mutedForeground,
      border: colors.textTertiary,
      borderStrong: colors.mutedForeground,
      input: colors.mutedForeground,
    ),
  );

  static final Expando<MinimalThemeData> _contrasted =
      Expando<MinimalThemeData>('minimal contrast');

  /// The surfaces [text] was set in.
  final MinimalTypeface typeface;

  /// The component themes.
  final MinimalComponentThemes components;

  /// A list row's height, at [density]: 44 at standard; a denser step
  /// tightens it down to a finger's minimum tap target (the row is its own tap target),
  /// a looser one grows it.
  double get rowHeight => density.height(
    MinimalChromeMetrics.row,
    least: MinimalLayout.tapTargets.touch.height,
  );

  /// A dense list row's height, at [density]: 36 at standard.
  double get rowHeightCompact =>
      density.height(MinimalChromeMetrics.rowCompact);

  /// The stroke weight of a Lucide glyph (the icon font draws it; a painted
  /// status glyph matches it): 1.75 in Minimal's own, any width above 0. The
  /// font ships two cuts (1.55 and 2.0) and [MinimalIcon] draws the nearer;
  /// a painted mark draws the width itself.
  final double iconStroke;

  /// Which appearance this theme is for.
  Brightness get brightness => colors.brightness;

  /// Which appearance this theme IS: true in light.
  bool get isLightAppearance => colors.brightness == Brightness.light;

  /// The width of every rule between rows and around a section: 1 in
  /// Minimal's own; 0.5 for a print feel, 0 for none (rows keep their
  /// rhythm).
  final double hairline;

  /// The width of a control's border: 1 in Minimal's own, 0 for none.
  final double borderWidth;

  /// The width of a control's border.
  @Deprecated('Use borderWidth. This was deprecated in minimal_ui 4.1.0.')
  double get rim => borderWidth;

  /// The width of the keyboard's focus ring: 2 in Minimal's own, 0 for none.
  final double focusWidth;

  /// How far a disabled control fades: its opacity, 0.45 in Minimal's own.
  final double disabledOpacity;

  /// A rule in the theme's hairline colour and width, for a Border.
  BorderSide get rule => hairline <= 0
      ? BorderSide.none
      : BorderSide(color: colors.border, width: hairline);

  /// The corner radius of a card, a list section, a menu and a snack bar:
  /// [shapeScheme]'s medium step.
  double get cardRadius => shapeScheme.corners.medium;

  /// The corner radius of a button, a field and a select: [shapeScheme]'s
  /// small step.
  double get controlRadius => shapeScheme.corners.small;

  /// The corner radius of a tag, a key cap and a checkbox's box: [shapes]'
  /// extra small step.
  double get smallRadius => shapeScheme.corners.extraSmall;

  /// The corner radius of a dialog and a bottom sheet: [shapeScheme]'s large
  /// step.
  double get sheetRadius => shapeScheme.corners.large;

  // The colour roles, read straight off the theme.

  /// [MinimalColors.background].
  Color get background => colors.background;

  /// [MinimalColors.card].
  Color get card => colors.card;

  /// [MinimalColors.muted].
  Color get muted => colors.muted;

  /// [MinimalColors.sunken].
  Color get sunken => colors.sunken;

  /// [MinimalColors.surfaceInverse].
  Color get surfaceInverse => colors.surfaceInverse;

  /// [MinimalColors.border].
  Color get border => colors.border;

  /// [MinimalColors.borderStrong].
  Color get borderStrong => colors.borderStrong;

  /// [MinimalColors.input].
  Color get input => colors.input;

  /// [MinimalColors.foreground].
  Color get foreground => colors.foreground;

  /// [MinimalColors.mutedForeground].
  Color get mutedForeground => colors.mutedForeground;

  /// [MinimalColors.textTertiary].
  Color get textTertiary => colors.textTertiary;

  /// [MinimalColors.textInverse].
  Color get textInverse => colors.textInverse;

  /// [MinimalColors.primary].
  Color get primary => colors.primary;

  /// [MinimalColors.primaryForeground].
  Color get primaryForeground => colors.primaryForeground;

  /// [MinimalColors.primarySubtle].
  Color get primarySubtle => colors.primarySubtle;

  /// [MinimalColors.primaryText].
  Color get primaryText => colors.primaryText;

  /// The same as [primaryText].
  @Deprecated('Use primaryText. This was deprecated in minimal_ui 4.1.0.')
  Color get primaryInk => colors.primaryText;

  /// [MinimalColors.success].
  Color get success => colors.success;

  /// [MinimalColors.onSuccess].
  Color get onSuccess => colors.onSuccess;

  /// [MinimalColors.successSubtle].
  Color get successSubtle => colors.successSubtle;

  /// [MinimalColors.successText].
  Color get successText => colors.successText;

  /// The same as [successText].
  @Deprecated('Use successText. This was deprecated in minimal_ui 4.1.0.')
  Color get successInk => colors.successText;

  /// [MinimalColors.warning].
  Color get warning => colors.warning;

  /// [MinimalColors.warningSubtle].
  Color get warningSubtle => colors.warningSubtle;

  /// [MinimalColors.warningText].
  Color get warningText => colors.warningText;

  /// The same as [warningText].
  @Deprecated('Use warningText. This was deprecated in minimal_ui 4.1.0.')
  Color get warningInk => colors.warningText;

  /// [MinimalColors.destructive].
  Color get destructive => colors.destructive;

  /// [MinimalColors.destructiveForeground].
  Color get destructiveForeground => colors.destructiveForeground;

  /// [MinimalColors.destructiveSubtle].
  Color get destructiveSubtle => colors.destructiveSubtle;

  /// [MinimalColors.destructiveText].
  Color get destructiveText => colors.destructiveText;

  /// The same as [destructiveText].
  @Deprecated('Use destructiveText. This was deprecated in minimal_ui 4.1.0.')
  Color get destructiveInk => colors.destructiveText;

  /// [MinimalColors.info].
  Color get info => colors.info;

  /// [MinimalColors.overlay].
  Color get overlay => colors.overlay;

  /// [MinimalColors.ring].
  Color get ring => colors.ring;

  /// [MinimalColors.selection].
  Color get selection => colors.selection;

  // The type scale, read straight off the theme.

  /// [MinimalTextTheme.giant].
  TextStyle get giant => text.giant;

  /// [MinimalTextTheme.hero].
  TextStyle get hero => text.hero;

  /// [MinimalTextTheme.display].
  TextStyle get display => text.display;

  /// [MinimalTextTheme.h1].
  TextStyle get h1 => text.h1;

  /// [MinimalTextTheme.h2].
  TextStyle get h2 => text.h2;

  /// [MinimalTextTheme.h3].
  TextStyle get h3 => text.h3;

  /// [MinimalTextTheme.bodyLarge].
  TextStyle get bodyLarge => text.bodyLarge;

  /// [MinimalTextTheme.body].
  TextStyle get body => text.body;

  /// [MinimalTextTheme.bodySmall].
  TextStyle get bodySmall => text.bodySmall;

  /// [MinimalTextTheme.caption].
  TextStyle get caption => text.caption;

  /// [MinimalTextTheme.label].
  TextStyle get label => text.label;

  /// [MinimalTextTheme.mono].
  TextStyle get mono => text.mono;

  /// [MinimalTextTheme.figure].
  TextStyle get figure => text.figure;

  /// [MinimalTextTheme.control].
  TextStyle get control => text.control;

  /// This with the named parts changed. A new [colors] re-colours the type
  /// scale (a step in one of the old colours takes the new one for its role)
  /// and recasts the look's shadows; a new [typeface] sets the type anew in
  /// it. Pass [text] or the shadows to set them as given.
  MinimalThemeData copyWith({
    String? id,
    MinimalColors? colors,
    MinimalTextTheme? text,
    RawShapeScheme? shapeScheme,
    MinimalDensity? density,
    MinimalTypeface? typeface,
    MinimalComponentThemes? components,
    double? iconStroke,
    double? hairline,
    double? borderWidth,
    @Deprecated('Use borderWidth. This was deprecated in minimal_ui 4.1.0.')
    double? rim,
    double? focusWidth,
    double? disabledOpacity,
    MinimalElevation? elevation,
    MinimalCardTreatment? cardTreatment,
    MinimalDividers? dividers,
    MinimalMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
  }) {
    final nextColors = colors ?? this.colors;
    // The look's own shadows are recast for a new appearance; an app's stay.
    final lookShadows =
        this.elevation == MinimalElevation.of(this.colors.brightness);
    final nextFace = typeface ?? this.typeface;
    final MinimalTextTheme nextText;
    if (text != null) {
      nextText = text;
    } else if (typeface != null && typeface != this.typeface) {
      nextText = MinimalTextTheme.from(nextColors, nextFace);
    } else {
      nextText = this.text.recolored(this.colors, nextColors);
    }
    return MinimalThemeData(
      id: id ?? this.id,
      colors: nextColors,
      text: nextText,
      shapeScheme: shapeScheme ?? this.shapeScheme,
      density: density ?? _chosenDensity,
      typeface: nextFace,
      components: components ?? this.components,
      iconStroke: iconStroke ?? this.iconStroke,
      hairline: hairline ?? this.hairline,
      borderWidth: borderWidth ?? rim ?? this.borderWidth,
      focusWidth: focusWidth ?? this.focusWidth,
      disabledOpacity: disabledOpacity ?? this.disabledOpacity,
      elevation:
          elevation ??
          (lookShadows
              ? MinimalElevation.of(nextColors.brightness)
              : this.elevation),
      cardTreatment: cardTreatment ?? this.cardTreatment,
      dividers: dividers ?? this.dividers,
      motion: motion ?? this.motion,
      glyphs: glyphs ?? this.glyphs,
      extensions: extensions ?? this.extensions,
    );
  }

  /// Between [a] and [b]: colours, type, shadows, corners and sizes blend;
  /// the preset id, the appearance and the typefaces flip at the middle, as
  /// [ThemeData.lerp] does. `AnimatedMinimalTheme` animates with it.
  static MinimalThemeData lerp(
    MinimalThemeData a,
    MinimalThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return MinimalThemeData(
      id: t < .5 ? a.id : b.id,
      colors: MinimalColors.lerp(a.colors, b.colors, t),
      text: MinimalTextTheme.lerp(a.text, b.text, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      density: a._chosenDensity == null && b._chosenDensity == null
          ? null
          : MinimalDensity.lerp(a.density, b.density, t),
      typeface: MinimalTypeface.lerp(a.typeface, b.typeface, t),
      components: MinimalComponentThemes.lerp(a.components, b.components, t),
      // An overshooting curve never reaches a stroke of nothing.
      iconStroke: math.max(lerpDouble(a.iconStroke, b.iconStroke, t)!, .01),
      hairline: math.max(lerpDouble(a.hairline, b.hairline, t)!, 0),
      borderWidth: math.max(lerpDouble(a.borderWidth, b.borderWidth, t)!, 0),
      focusWidth: math.max(lerpDouble(a.focusWidth, b.focusWidth, t)!, 0),
      disabledOpacity: clampDouble(
        lerpDouble(a.disabledOpacity, b.disabledOpacity, t)!,
        0,
        1,
      ),
      elevation: MinimalElevation.lerp(a.elevation, b.elevation, t),
      cardTreatment: t < .5 ? a.cardTreatment : b.cardTreatment,
      dividers: t < .5 ? a.dividers : b.dividers,
      motion: MinimalMotion.lerp(a.motion, b.motion, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalThemeData &&
          other.id == id &&
          other.colors == colors &&
          other.text == text &&
          other.elevation == elevation &&
          other.shapeScheme == shapeScheme &&
          other._chosenDensity == _chosenDensity &&
          other.typeface == typeface &&
          other.components == components &&
          other.iconStroke == iconStroke &&
          other.hairline == hairline &&
          other.borderWidth == borderWidth &&
          other.focusWidth == focusWidth &&
          other.disabledOpacity == disabledOpacity &&
          other.cardTreatment == cardTreatment &&
          other.dividers == dividers &&
          other.motion == motion &&
          other.glyphs == glyphs &&
          other.extensions == extensions;

  @override
  int get hashCode => Object.hash(
    id,
    colors,
    text,
    elevation,
    shapeScheme,
    _chosenDensity,
    typeface,
    components,
    iconStroke,
    Object.hash(
      hairline,
      borderWidth,
      focusWidth,
      disabledOpacity,
      cardTreatment,
      dividers,
      motion,
      glyphs,
      extensions,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('id', id))
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(DiagnosticsProperty<MinimalColors>('colors', colors))
      ..add(DiagnosticsProperty<MinimalTextTheme>('text', text))
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: defaultShapeScheme,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalDensity>(
          'density',
          _chosenDensity,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalTypeface>(
          'typeface',
          typeface,
          defaultValue: MinimalTypeface.look,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalComponentThemes>(
          'components',
          components,
          defaultValue: const MinimalComponentThemes(),
        ),
      )
      ..add(DoubleProperty('iconStroke', iconStroke, defaultValue: 1.75))
      ..add(DoubleProperty('hairline', hairline, defaultValue: 1.0))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: 1.0))
      ..add(DoubleProperty('focusWidth', focusWidth, defaultValue: 2.0))
      ..add(
        DoubleProperty('disabledOpacity', disabledOpacity, defaultValue: .45),
      )
      ..add(DiagnosticsProperty<MinimalElevation>('elevation', elevation))
      ..add(
        EnumProperty<MinimalCardTreatment>(
          'cardTreatment',
          cardTreatment,
          defaultValue: MinimalCardTreatment.outlined,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalDividers>(
          'dividers',
          dividers,
          defaultValue: MinimalDividers.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalMotion>(
          'motion',
          motion,
          defaultValue: MinimalMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: MinimalGlyphs.lucide,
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

class _MinimalScope extends InheritedTheme {
  const _MinimalScope({
    required this.data,
    required this.dark,
    required super.child,
  });

  final MinimalThemeData data;
  final MinimalThemeData? dark;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _MinimalScope(data: data, dark: dark, child: child);

  @override
  bool updateShouldNotify(_MinimalScope oldWidget) =>
      data != oldWidget.data || dark != oldWidget.dark;
}

/// Puts Minimal in scope for everything under it, as Material's `Theme`
/// does. It is the whole install: put one in any app's `builder:`, under a
/// `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` alike, and every look
/// installs the same way (`<Look>Theme(data: <Look>ThemeData.standard())`).
/// [MinimalApp] puts one in for an app that is Minimal alone.
/// Under it, Flutter's own text field and scroll bar wear Minimal's caret,
/// selection, handles and bar, with no colour, every text has Minimal's body
/// style to fall back on, and a page route the app pushes (a
/// `MaterialPageRoute`, a router's page, of the Material Minimal stands on)
/// moves Minimal's way on every platform ([minimalPageTransitions]), not the
/// platform's slide or zoom; an app on Flutter's own `MaterialApp` puts the
/// same map in its `ThemeData`, as [minimalPageTransitions] shows.
/// Another one restyles a part of the tree. An `InheritedTheme`, so what a
/// route or an overlay captures keeps the Minimal it was raised in.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => MinimalTheme(
///     data: MinimalThemeData.standard(
///       MediaQuery.platformBrightnessOf(context),
///     ),
///     child: child!,
///   ),
///   home: const InboxPage(),
/// )
/// ```
class MinimalTheme extends StatelessWidget {
  /// Scopes [data] over [child].
  const MinimalTheme({
    super.key,
    required this.data,
    required this.child,
    this.darkData,
  });

  /// The theme for what is under it.
  final MinimalThemeData data;

  /// The tokens a media background ([MinimalGround.media]) is drawn in whatever
  /// the appearance: the app's dark theme. Null takes [data].
  final MinimalThemeData? darkData;

  /// What it styles.
  final Widget child;

  /// The theme in scope at [context], or the standard light theme when there
  /// is none, as `Theme.of` gives Material's default.
  /// `context.minimalTheme` is the same; [maybeOf] answers null instead.
  static MinimalThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  static final MinimalThemeData _fallback = MinimalThemeData.standard();

  /// The theme in scope at [context], or null.
  static MinimalThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalScope>()?.data;

  /// The tokens a media background wears at [context]: the [darkData] theme in
  /// scope, or the theme itself when none was given.
  static MinimalThemeData darkOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MinimalScope>();
    if (scope == null) return of(context);
    return scope.dark ?? scope.data;
  }

  @override
  Widget build(BuildContext context) {
    Widget under = child;
    // The Material and Cupertino machinery under the look (an editable, its
    // text menu, a route) asks for Material's and Cupertino's words: under a
    // CupertinoApp or a WidgetsApp, under an app whose words are another
    // library's (flutter_localizations' under the look's own Material), or
    // under one in a language they lack. Where the app gives none, the look
    // gives its own (helpers/bundled.dart). On iOS a field's text
    // menu reads Cupertino's.
    final words = minimalMissingPlatformWords(context);
    if (Localizations.maybeLocaleOf(context) != null && words.isNotEmpty) {
      // An override sets the direction from its locale's words again; the
      // app's own direction (a Directionality it placed) stands.
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: words,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    // The platform's Increase Contrast setting: every part reads the theme
    // in scope, so stepping the theme reaches them all.
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final shown = contrast ? data.highContrast : data;
    // The bridge keeps the platform of the theme it stands under (an app
    // that sets one, the platform a debug session switches to): a field's
    // handles and menu are that platform's.
    final platform = Theme.of(context).platform;
    return _MinimalScope(
      data: shown,
      dark: contrast ? darkData?.highContrast : darkData,
      child: Theme(
        data: (_bridges[shown] ??= {})[platform] ??= _materialUnder(
          shown,
          platform,
        ),
        child: ScrollConfiguration(
          behavior: MinimalScrollBehavior(shown.borderStrong),
          child: IconTheme.merge(
            data: IconThemeData(color: shown.mutedForeground),
            // Minimal's own text default: it replaces WidgetsApp's error
            // style for any text outside a part that sets its own.
            child: DefaultTextStyle(
              style: shown.body,
              // Minimal's tap-target floors, which its parts lay out at.
              child: RawTapTargetScope(
                targets: MinimalLayout.tapTargets,
                // Each label centres its capitals by its own face's cap
                // height: an app's face as the look's.
                child: RawTypefaceScope.merge(
                  typefaces: [shown.typeface.sans, shown.typeface.mono],
                  child: under,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: minimalPageTransitions,
  );

  static final Expando<Map<TargetPlatform, ThemeData>> _bridges =
      Expando<Map<TargetPlatform, ThemeData>>('minimal');

  /// What Flutter's own widgets under Minimal read (a text field's caret,
  /// selection and handles, a divider, a scaffold's background), in Minimal's
  /// colours, with no ink, splash or highlight. Private: an app never sees
  /// a Material type in Minimal's API, and no Minimal part reads a token
  /// from it.
  static ThemeData _materialUnder(
    MinimalThemeData t,
    TargetPlatform platform,
  ) => ThemeData(
    useMaterial3: true,
    platform: platform,
    brightness: t.brightness,
    fontFamily: t.body.fontFamily,
    fontFamilyFallback: t.body.fontFamilyFallback,
    scaffoldBackgroundColor: t.background,
    canvasColor: t.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x00000000),
    hoverColor: const Color(0x00000000),
    splashColor: const Color(0x00000000),
    focusColor: t.ring,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    // Minimal's push and pop on every platform: a web build or a desktop
    // would otherwise slide or zoom an app's own page routes in.
    pageTransitionsTheme: _pageTransitions,
    // The theme's density is read by Minimal's own parts, at its own step.
    // Material's default is compact on a desktop (and a web build opened on
    // one), which would move a text field's line 4 px under its box there.
    visualDensity: VisualDensity.standard,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: t.primary,
      selectionColor: t.primary.withValues(alpha: 0.24),
      selectionHandleColor: t.primary,
    ),
    // Material's parts print the scheme's primary and error as words (a text
    // button's label, a field's error line) as well as filling under
    // onPrimary and onError, so by night each is the tone's ink with the
    // dark ground on it, as Material's dark schemes pair them.
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: t.isLightAppearance ? t.primary : t.primaryText,
          brightness: t.brightness,
          surface: t.background,
        ).copyWith(
          primary: t.isLightAppearance ? t.primary : t.primaryText,
          onPrimary: t.isLightAppearance ? t.primaryForeground : t.textInverse,
          onSurface: t.foreground,
          error: t.isLightAppearance ? t.destructive : t.destructiveText,
          onError: t.isLightAppearance
              ? t.destructiveForeground
              : t.textInverse,
          outline: t.borderStrong,
          outlineVariant: t.border,
        ),
    dividerTheme: DividerThemeData(
      color: t.border,
      thickness: t.hairline,
      space: t.hairline,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<MinimalThemeData>('data', data))
      ..add(
        DiagnosticsProperty<MinimalThemeData>(
          'darkData',
          darkData,
          defaultValue: null,
        ),
      );
  }
}

/// Animates to a new [data] over [duration] (200 ms, Material's
/// `AnimatedTheme` default), as `AnimatedTheme` does: colours, type, corners
/// and sizes blend through [MinimalThemeData.lerp].
///
/// ```dart
/// AnimatedMinimalTheme(
///   data: MinimalThemeData.standard(
///     dark ? Brightness.dark : Brightness.light,
///   ),
///   child: page,
/// )
/// ```
class AnimatedMinimalTheme extends ImplicitlyAnimatedWidget {
  /// Animates [child]'s theme to [data].
  const AnimatedMinimalTheme({
    super.key,
    required this.data,
    required this.child,
    this.darkData,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to arrive at.
  final MinimalThemeData data;

  /// [MinimalTheme.darkData], passed through as it is.
  final MinimalThemeData? darkData;

  /// What it styles.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedMinimalTheme> createState() =>
      _AnimatedMinimalThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<MinimalThemeData>('data', data));
  }
}

class _AnimatedMinimalThemeState
    extends AnimatedWidgetBaseState<AnimatedMinimalTheme> {
  MinimalThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => MinimalThemeDataTween(begin: value as MinimalThemeData),
    ) as MinimalThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) => MinimalTheme(
    data: _data!.evaluate(animation),
    darkData: widget.darkData,
    child: widget.child,
  );
}

/// A tween between two Minimal themes, through [MinimalThemeData.lerp].
class MinimalThemeDataTween extends Tween<MinimalThemeData> {
  /// From [begin] to [end].
  MinimalThemeDataTween({super.begin, super.end});

  @override
  MinimalThemeData lerp(double t) => MinimalThemeData.lerp(begin!, end!, t);
}

/// How a scroll looks under Minimal: a thin bar in [thumb] on a desktop,
/// the stretch on Android, and nothing of Material's. [MinimalTheme]
/// installs it.
class MinimalScrollBehavior extends ScrollBehavior {
  /// A behaviour whose bar is drawn in [thumb].
  const MinimalScrollBehavior(this.thumb);

  /// The bar's colour.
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
  bool shouldNotify(MinimalScrollBehavior oldDelegate) =>
      oldDelegate.thumb != thumb;
}

/// The accessor every Minimal widget reads its tokens through.
extension MinimalThemeContext on BuildContext {
  /// The app's design tokens: `context.minimalTheme.primary`, ...
  MinimalThemeData get minimalTheme => MinimalTheme.of(this);
}

/// The one motion switch every Minimal component reads.
extension MinimalMotionContext on BuildContext {
  /// Whether to show the final frame immediately.
  ///
  /// Returns true when the platform asks for reduced motion
  /// (`MediaQuery.disableAnimations`, or iOS's Reduce Motion). Read it during
  /// build to follow changes.
  bool get minimalStill => rawReduceMotionOf(this);
}

/// Scale-step adjustments that keep a style on the scale.
extension MinimalTextStyle on TextStyle {
  /// Recolour a scale step: `t.body.c(t.mutedForeground)`.
  TextStyle c(Color color) => copyWith(color: color);

  /// Emphasise a scale step without leaving the scale.
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);

  /// The quieter emphasis register: one weight up from regular.
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
}

// ── Presets ──────────────────────────────────────────────────────────────

/// One preset's colour roles in one appearance; [_colors] turns it into
/// the theme's roles.
typedef _Palette = ({
  Color background,
  Color card,
  Color muted,
  Color sunken,
  Color border,
  Color borderStrong,
  Color input,
  Color text1,
  Color text2,
  Color text3,
  Color textInverse,
  Color primary,
  Color primaryForeground,
  Color primarySubtle,
  Color primaryText,
  Color success,
  Color successSubtle,
  Color successText,
  Color warning,
  Color warningSubtle,
  Color warningText,
  Color destructive,
  Color destructiveSubtle,
  Color destructiveText,
  Color overlay,
  bool dark,
});

// Shared status colours, per appearance. The light danger is a shade
// deeper than #D93F3F so its white label clears AA (4.75:1). The light
// amber is a shade deeper than #D98A00 (2.8:1 on white) so, as a mark — a
// badge dot, a progress bar, a snooze tile — it stands 3.4:1 off the ground
// like every other status fill. The light fills are still too bright to
// print words in (the amber 3.4:1, the green 3.4:1), so each carries a
// deeper ink that clears 4.5:1 on the ground and on its own subtle fill.
const Color _successLight = Color(0xFF2F9E66);
const Color _successSubtleLight = Color(0xFFE8F6EF);
const Color _successInkLight = Color(0xFF1E7A4C);
const Color _warningLight = Color(0xFFC27B00);
const Color _warningSubtleLight = Color(0xFFFDF4E3);
const Color _warningInkLight = Color(0xFFA15F00);
const Color _dangerLight = Color(0xFFD63535);
const Color _dangerSubtleLight = Color(0xFFFCEBEB);
const Color _dangerInkLight = Color(0xFFC22F2F);
const Color _successDark = Color(0xFF4CC38A);
const Color _successSubtleDark = Color(0xFF13261D);
const Color _warningDark = Color(0xFFF5B642);
const Color _warningSubtleDark = Color(0xFF2A2112);
const Color _dangerDark = Color(0xFFF06B6B);
const Color _dangerSubtleDark = Color(0xFF2C1515);

// The scrim: the page stays legible behind a sheet in light, and dims
// harder in dark so the raised card still stands off it.
const Color _overlayLight = Color(0x610A0A0E);
const Color _overlayDark = Color(0x99000000);

const _Palette _standardLight = (
  background: Color(0xFFFFFFFF),
  card: Color(0xFFFFFFFF),
  muted: Color(0xFFF7F7F8),
  sunken: Color(0xFFF2F2F4),
  border: Color(0xFFE8E8EB),
  borderStrong: Color(0xFFD4D4D9),
  // 3.2:1 on the paper, 3.0:1 on the quiet fill.
  input: Color(0xFF8E8E98),
  text1: Color(0xFF17171A),
  text2: Color(0xFF6E6E78),
  text3: Color(0xFFA1A1AA),
  textInverse: Color(0xFFFFFFFF),
  primary: Color(0xFF3E63DD),
  primaryForeground: Color(0xFFFFFFFF),
  primarySubtle: Color(0xFFEDF1FD),
  primaryText: Color(0xFF3E63DD),
  success: _successLight,
  successSubtle: _successSubtleLight,
  successText: _successInkLight,
  warning: _warningLight,
  warningSubtle: _warningSubtleLight,
  warningText: _warningInkLight,
  destructive: _dangerLight,
  destructiveSubtle: _dangerSubtleLight,
  destructiveText: _dangerInkLight,
  overlay: _overlayLight,
  dark: false,
);

const _Palette _standardDark = (
  background: Color(0xFF0E0E11),
  // By night as by day a card is the ground in a hairline, and every quiet
  // fill steps away from the ground the same way: lighter, the well more.
  card: Color(0xFF0E0E11),
  muted: Color(0xFF1A1A1F),
  sunken: Color(0xFF1D1D22),
  border: Color(0xFF27272C),
  borderStrong: Color(0xFF3A3A42),
  // 3.4:1 on the ground, 3.1:1 on the quiet fill.
  input: Color(0xFF66666F),
  text1: Color(0xFFEDEDF0),
  text2: Color(0xFF8B8B96),
  text3: Color(0xFF5C5C66),
  textInverse: Color(0xFF0E0E11),
  // The solid accent is a crisp indigo under white words (4.8:1); as a mark
  // it stands 4.0:1 on the ground, 3.2:1 on the subtle fill and 3.1:1 on a
  // hairline track. Words and thin marks take the lighter ink (7.3:1 on the
  // ground, 5.9:1 on the subtle fill).
  primary: Color(0xFF4669E0),
  primaryForeground: Color(0xFFFFFFFF),
  primarySubtle: Color(0xFF1C2340),
  primaryText: Color(0xFF7C9BFF),
  success: _successDark,
  successSubtle: _successSubtleDark,
  successText: _successDark,
  warning: _warningDark,
  warningSubtle: _warningSubtleDark,
  warningText: _warningDark,
  // The destructive fill is the day's deep red under white words (4.75:1),
  // 4.1:1 on the ground; danger words and thin marks take the lighter red
  // (6.4:1 on the ground, 5.7:1 on the subtle fill).
  destructive: _dangerLight,
  destructiveSubtle: _dangerSubtleDark,
  destructiveText: _dangerDark,
  overlay: _overlayDark,
  dark: true,
);

const List<FontFeature> _tabular = <FontFeature>[FontFeature.tabularFigures()];

/// The typefaces' space advances, in em: Geist Mono's is a full cell (600 of
/// 1000 units, as wide as a digit), Geist's a quarter em (250).
const double _monoSpaceEm = 0.6;
const double _sansSpaceEm = 0.25;

/// What a mono style adds to each space so its word gap is Geist's: set
/// whole in Geist Mono, a date or a stamp (`25 Sep`, `24 Sep 17:05`) reads
/// as a double space, because the space is as wide as a digit and a
/// digit's glyph sits narrower than its cell. Every word stays mono, so a
/// column of same-shaped stamps still aligns. Logical pixels at [size]: a
/// copy at another size keeps it, a close enough gap for the few that
/// resize, and a code block, whose indentation needs the full cell, sets it
/// back to zero ([MinimalCodeBlock]). Another mono typeface keeps its own gap.
double _monoWordSpacing(double size) => (_sansSpaceEm - _monoSpaceEm) * size;

TextStyle _type(
  MinimalTypeface face,
  double size,
  double lineHeight,
  FontWeight weight,
  Color color, {
  double tracking = 0,
  bool mono = false,
}) {
  // The face carries its package; its fallback faces keep their own names
  // (TextStyle.package would prefix them too).
  return (mono ? face.mono : face.sans).apply(
    TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color,
      fontFeatures: mono ? _tabular : null,
      wordSpacing: mono && face.mono == MinimalTypeface.geistMono
          ? _monoWordSpacing(size)
          : null,
      // Dense rows centre their type: the leading splits evenly above and below
      // the glyphs rather than all landing under them.
      leadingDistribution: TextLeadingDistribution.even,
    ),
  );
}

/// One preset's palette as the theme's colour roles.
MinimalColors _colors(_Palette p) => MinimalColors(
  brightness: p.dark ? Brightness.dark : Brightness.light,
  background: p.background,
  card: p.card,
  muted: p.muted,
  sunken: p.sunken,
  surfaceInverse: p.text1,
  border: p.border,
  borderStrong: p.borderStrong,
  input: p.input,
  foreground: p.text1,
  mutedForeground: p.text2,
  // A secondary icon (a row's chevron, a meta glyph) is a mark: 3:1 on
  // every ground it stands on.
  textTertiary: RawPalette.readableTone(
    p.text3,
    on: [p.background, p.card, p.sunken],
    ratio: 3,
  ),
  textInverse: p.textInverse,
  primary: p.primary,
  primaryForeground: p.primaryForeground,
  primarySubtle: p.primarySubtle,
  primaryText: p.primaryText,
  success: p.success,
  // Every success fill is mid-tone: the dark ink reads on it in both
  // appearances, where white fails AA in light.
  onSuccess: p.dark ? p.textInverse : p.text1,
  successSubtle: p.successSubtle,
  successText: p.successText,
  warning: p.warning,
  warningSubtle: p.warningSubtle,
  warningText: p.warningText,
  destructive: p.destructive,
  // White where it reads at AA on the fill, else the ground's ink: white on
  // every red but ember's night pink, which takes the dark ink.
  destructiveForeground: RawPalette.contrastRatio(_white, p.destructive) >= 4.5
      ? _white
      : p.textInverse,
  destructiveSubtle: p.destructiveSubtle,
  destructiveText: p.destructiveText,
  info: p.primaryText,
  overlay: p.overlay,
  // By night the ring is the accent's ink: a thin mark that stands 7.3:1 on
  // the ground and 5.9:1 on a selected row's wash (the solid accent, 3.2:1).
  ring: p.dark ? p.primaryText : p.primary,
  selection: p.primarySubtle,
);

/// Returns the shadows for [colors] at [level].
/// Levels 0, 1 and 2 are used for raised surfaces, floating controls and dialogs.
final List<List<BoxShadow>> _shadowsLight = _shadows(
  const Color(0xFF0A0A0E),
  0.06,
  0.12,
  0.25,
);
final List<List<BoxShadow>> _shadowsDark = _shadows(
  const Color(0xFF000000),
  0.4,
  0.5,
  0.6,
);

List<List<BoxShadow>> _shadows(Color shadow, double sm, double md, double lg) =>
    [
      <BoxShadow>[
        BoxShadow(
          color: shadow.withValues(alpha: sm),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ],
      <BoxShadow>[
        BoxShadow(
          color: shadow.withValues(alpha: md),
          blurRadius: 24,
          offset: const Offset(0, 8),
          spreadRadius: -6,
        ),
      ],
      <BoxShadow>[
        BoxShadow(
          color: shadow.withValues(alpha: lg),
          blurRadius: 50,
          offset: const Offset(0, 25),
          spreadRadius: -12,
        ),
      ],
    ];

// ── From an app's own colours ────────────────────────────────────────────

const Color _white = Color(0xFFFFFFFF);

/// CIE76 colour difference: the distance between two colours in CIELAB.
double _deltaE(Color a, Color b) {
  List<double> lab(Color c) {
    double lin(double v) =>
        v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4) * 1.0;
    final r = lin(c.r), g = lin(c.g), bl = lin(c.b);
    final x = (r * 0.4124 + g * 0.3576 + bl * 0.1805) / 0.95047;
    final y = r * 0.2126 + g * 0.7152 + bl * 0.0722;
    final z = (r * 0.0193 + g * 0.1192 + bl * 0.9505) / 1.08883;
    double f(double v) =>
        v > 0.008856 ? math.pow(v, 1 / 3) * 1.0 : 7.787 * v + 16 / 116;
    return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
  }

  final p = lab(a), q = lab(b);
  return math.sqrt(
    math.pow(p[0] - q[0], 2) +
        math.pow(p[1] - q[1], 2) +
        math.pow(p[2] - q[2], 2),
  );
}

/// The greys a named [neutral] tints: its hue at each grey's own tone, its
/// chroma held to a grey's (a warm or a cool grey, never a colour) and to
/// RawNeutralTones' cap at the dark end, so a cream's night is a warm
/// charcoal, not brown.
RawNeutralTones _neutralTones(Color neutral) {
  final hct = RawHct.fromColor(neutral);
  return RawNeutralTones.of(
    hct.withChroma(math.min(hct.chroma, _neutralChroma)).toColor(),
  );
}

/// The most chroma a tinted grey keeps.
const double _neutralChroma = 8;

/// One status tone: its fill, quiet fill and colour.
typedef _Tone = ({Color fill, Color subtle, Color ink});

/// The danger tones a theme from an app's colours may take, the shared one
/// first: then ember's cooler crimson, then a rose, so a red or an orange
/// accent never reads as the danger.
const List<_Tone> _dangersLight = [
  (fill: _dangerLight, subtle: _dangerSubtleLight, ink: _dangerInkLight),
  (fill: Color(0xFFC2305A), subtle: Color(0xFFFBE9EE), ink: Color(0xFFC2305A)),
  (fill: Color(0xFFB4307F), subtle: Color(0xFFF9E9F3), ink: Color(0xFFA42A73)),
];
const List<_Tone> _dangersDark = [
  (fill: _dangerDark, subtle: _dangerSubtleDark, ink: _dangerDark),
  (fill: Color(0xFFEA4E78), subtle: Color(0xFF2E1520), ink: Color(0xFFEA4E78)),
  (fill: Color(0xFFE062AE), subtle: Color(0xFF2C1426), ink: Color(0xFFE062AE)),
];

/// The warning tones, the shared amber first, then ember's yellower ochre,
/// then a brown (an orange accent's), then in light a burnt orange (a
/// yellow accent's, which settles to an olive the others sit near), so no
/// accent reads as the warning.
const List<_Tone> _warningsLight = [
  (fill: _warningLight, subtle: _warningSubtleLight, ink: _warningInkLight),
  (fill: Color(0xFFA88400), subtle: Color(0xFFFAF4DC), ink: Color(0xFF846800)),
  (fill: Color(0xFF9A6A3A), subtle: Color(0xFFF7EEE5), ink: Color(0xFF7D5228)),
  (fill: Color(0xFFB45309), subtle: Color(0xFFFBF0E6), ink: Color(0xFF9A4508)),
];
const List<_Tone> _warningsDark = [
  (fill: _warningDark, subtle: _warningSubtleDark, ink: _warningDark),
  (fill: Color(0xFFEACB5A), subtle: Color(0xFF26210F), ink: Color(0xFFEACB5A)),
  (fill: Color(0xFFD8A27A), subtle: Color(0xFF2A2017), ink: Color(0xFFD8A27A)),
];

/// The first of [tones] that stands 40 ΔE from [primary], or the farthest.
_Tone _apart(Color primary, List<_Tone> tones) {
  for (final tone in tones) {
    if (_deltaE(tone.fill, primary) >= 40) return tone;
  }
  return tones.reduce(
    (a, b) => _deltaE(a.fill, primary) >= _deltaE(b.fill, primary) ? a : b,
  );
}

/// The colours `MinimalThemeData.from` builds: the standard palette's
/// greys (tinted toward [neutral]), [primary] spent as given where it holds
/// and moved where it does not, and every derived role walked in its own hue
/// (ui_core's [RawPalette]) until the presets' bars hold.
MinimalColors _derive(Color primary, Color? neutral, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final p = dark ? _standardDark : _standardLight;
  final tones = neutral == null ? null : _neutralTones(neutral);
  Color tint(Color c) =>
      tones == null ? c : tones.tone(RawHct.fromColor(c).tone);
  final background = tint(p.background);
  final surface = tint(p.card);
  final surfaceAlt = tint(p.muted);
  final grounds = [background, surface, surfaceAlt];
  final text1 = RawPalette.readableTone(tint(p.text1), on: grounds, ratio: 7);
  // Secondary words also stand on the sunken fill: a read-only field's
  // prompt.
  final text2 = RawPalette.readableTone(
    tint(p.text2),
    on: [...grounds, tint(p.sunken)],
    ratio: 4.5,
  );
  final controlBorder = RawPalette.readableTone(
    tint(p.input),
    on: grounds,
    ratio: 3,
  );
  final textInverse = dark ? background : _white;

  // The primary as given (opaque): the fill and the focus ring. Its label
  // takes Minimal's white or its ink, as the named accent rule picks (a gold
  // keeps the dark ink).
  final fill = primary.withValues(alpha: 1);
  final accent = RawPalette.accentFill(
    fill,
    brightness: brightness,
    rule: RawAccentRule.named,
    lightForeground: _white,
    darkForeground: dark ? background : text1,
    ratio: 4.5,
  );
  final accentSubtle = Color.lerp(background, fill, dark ? 0.16 : 0.1)!;
  final accentInk = RawPalette.readableTone(
    fill,
    on: [...grounds, accentSubtle],
    ratio: 4.5,
  );

  _Tone settled(_Tone tone) => (
    fill: RawPalette.readableTone(tone.fill, on: [background], ratio: 3),
    subtle: tone.subtle,
    ink: RawPalette.readableTone(
      tone.ink,
      on: [background, surface, tone.subtle],
      ratio: 4.5,
    ),
  );

  final danger = settled(_apart(fill, dark ? _dangersDark : _dangersLight));
  final warning = settled(_apart(fill, dark ? _warningsDark : _warningsLight));
  final success = settled((
    fill: p.success,
    subtle: p.successSubtle,
    ink: p.successText,
  ));
  // The danger fill carries the destructive button's label.
  final dangerFill = RawPalette.readableTone(
    danger.fill,
    on: [textInverse],
    ratio: 4.5,
  );

  return MinimalColors(
    brightness: brightness,
    background: background,
    card: surface,
    muted: surfaceAlt,
    sunken: tint(p.sunken),
    surfaceInverse: text1,
    border: tint(p.border),
    borderStrong: tint(p.borderStrong),
    input: controlBorder,
    foreground: text1,
    mutedForeground: text2,
    // A secondary icon (a row's chevron, a meta glyph) is a mark: 3:1.
    textTertiary: RawPalette.readableTone(
      tint(p.text3),
      on: [background, surface, tint(p.sunken)],
      ratio: 3,
    ),
    textInverse: textInverse,
    primary: fill,
    primaryForeground: accent.foreground,
    primarySubtle: accentSubtle,
    primaryText: accentInk,
    success: success.fill,
    onSuccess: dark ? textInverse : text1,
    successSubtle: success.subtle,
    successText: success.ink,
    warning: warning.fill,
    warningSubtle: warning.subtle,
    warningText: warning.ink,
    destructive: dangerFill,
    destructiveForeground: textInverse,
    destructiveSubtle: danger.subtle,
    destructiveText: danger.ink,
    info: accentInk,
    overlay: p.overlay,
    ring: fill,
    selection: accentSubtle,
  );
}
