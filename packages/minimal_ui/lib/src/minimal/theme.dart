import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'chrome_metrics.dart';
import 'component_themes.dart';
import 'components/routes.dart';
import 'device.dart';
import 'glyphs.dart';
import 'helpers/bundled.dart';
import 'knobs.dart';
import 'shapes.dart';

/// Minimal's spacing, on a 4 px grid.
abstract final class MinimalSpacing {
  /// 2 px.
  static const double s2 = 2;

  /// 4 px: between a label and its help text.
  static const double s4 = 4;

  /// 8 px: between things in a row.
  static const double s8 = 8;

  /// 12 px: between controls.
  static const double s12 = 12;

  /// 16 px: between the rows of a form.
  static const double s16 = 16;

  /// 20 px.
  static const double s20 = 20;

  /// 24 px: between the sections of a page.
  static const double s24 = 24;

  /// 32 px.
  static const double s32 = 32;

  /// 40 px: below the last row of a page.
  static const double s40 = 40;

  /// 48 px.
  static const double s48 = 48;

  /// 64 px: around an empty page's message.
  static const double s64 = 64;
}

/// Fixed corner radii. The corners that components use belong to the theme:
/// [MinimalThemeData.shapeScheme].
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

  /// Round ends.
  static const double rFull = 999;
}

/// Icon sizes.
abstract final class MinimalIconSize {
  /// 14 px: in a small button or a pill.
  static const double i14 = 14;

  /// 16 px: in a button or a field.
  static const double i16 = 16;

  /// 18 px: in a row, and the default.
  static const double i18 = 18;

  /// 20 px: in a tab.
  static const double i20 = 20;

  /// 24 px: a large icon.
  static const double i24 = 24;

  /// 32 px: a very large icon.
  static const double i32 = 32;
}

/// How long Minimal's changes take, and their curve. With Reduce Motion on,
/// they happen at once.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(motion: const MinimalMotion(base: Duration(milliseconds: 200)))
/// ```
@immutable
class MinimalMotion with Diagnosticable {
  /// Durations and a curve; Minimal's own by default.
  const MinimalMotion({
    this.fast = const Duration(milliseconds: 90),
    this.base = const Duration(milliseconds: 120),
    this.slow = const Duration(milliseconds: 160),
    this.curve = Curves.easeOutCubic,
  });

  /// Minimal's own: 90, 120 and 160 ms.
  static const MinimalMotion standard = MinimalMotion();

  /// No motion: every change happens at once.
  static const MinimalMotion off = MinimalMotion(
    fast: Duration.zero,
    base: Duration.zero,
    slow: Duration.zero,
  );

  /// The motion at [context]: the theme's, or [off] with Reduce Motion on.
  static MinimalMotion of(BuildContext context) =>
      rawReduceMotionOf(context) ? off : MinimalTheme.of(context).motion;

  /// The time for a press or a check.
  final Duration fast;

  /// The time for a fade or a change of state.
  final Duration base;

  /// The time for something that appears.
  final Duration slow;

  /// The curve of every change.
  final Curve curve;

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t]; the curve changes halfway.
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

/// Minimal's shadows. Only what floats has one, such as a menu or a dialog;
/// everything else is set apart by thin lines.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(elevation: MinimalElevation.none)
/// ```
@immutable
class MinimalElevation with Diagnosticable {
  /// The given shadows; one that isn't given is empty.
  const MinimalElevation({
    this.sm = const [],
    this.md = const [],
    this.lg = const [],
  });

  /// Minimal's own shadows for [brightness].
  factory MinimalElevation.of(Brightness brightness) =>
      brightness == Brightness.dark ? _lookDark : _lookLight;

  /// No shadows.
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

  /// The smallest: a raised card.
  final List<BoxShadow> sm;

  /// For what floats over the page: a menu or a toast.
  final List<BoxShadow> md;

  /// For a sheet or a dialog.
  final List<BoxShadow> lg;

  /// A copy with the given shadows replaced.
  MinimalElevation copyWith({
    List<BoxShadow>? sm,
    List<BoxShadow>? md,
    List<BoxShadow>? lg,
  }) =>
      MinimalElevation(sm: sm ?? this.sm, md: md ?? this.md, lg: lg ?? this.lg);

  /// These shadows made lighter or darker: 0 is none, 1 the same, 2 twice as
  /// dark.
  ///
  /// ```dart
  /// theme.copyWith(elevation: theme.elevation.withStrength(0.5))
  /// ```
  MinimalElevation withStrength(double strength) {
    assert(strength >= 0);
    if (strength == 1) return this;
    if (strength == 0) return none;
    List<BoxShadow> cast(List<BoxShadow> shadows) => [
      for (final shadow in shadows)
        shadow.copyWith(
          color: shadow.color.withValues(
            alpha: math.min(1, shadow.color.a * strength),
          ),
        ),
    ];
    return MinimalElevation(sm: cast(sm), md: cast(md), lg: cast(lg));
  }

  /// Between [a] and [b] at [t].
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

/// Common paddings.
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

  /// The page margin at both sides, for a list whose rows reach the edges of
  /// the screen.
  static const EdgeInsets gutter = EdgeInsets.symmetric(
    horizontal: MinimalChromeMetrics.gutter,
  );

  /// The padding of a page: the page margin at the sides, 16 above and 40
  /// below.
  static const EdgeInsets screen = EdgeInsets.fromLTRB(
    MinimalChromeMetrics.gutter,
    MinimalSpacing.s16,
    MinimalChromeMetrics.gutter,
    MinimalSpacing.s40,
  );
}

/// An icon drawn as thin as the theme says ([MinimalThemeData.iconStroke]).
///
/// Only Lucide's icons have a thinner version; other icons stay as they are.
///
/// ```dart
/// MinimalIcon(LucideIcons.bell, color: t.foreground)
/// ```
class MinimalIcon extends StatelessWidget {
  /// An [icon] of [size].
  const MinimalIcon(
    this.icon, {
    super.key,
    this.size = MinimalIconSize.i18,
    this.color,
    this.semanticLabel,
  });

  /// The icon.
  final IconData icon;

  /// Its size.
  final double size;

  /// Its colour; [MinimalThemeData.mutedForeground] when null.
  final Color? color;

  /// The name for a screen reader; null for an icon beside text that says the
  /// same.
  final String? semanticLabel;

  static const String _lucidePackage = 'lucide_icons_flutter';

  /// The stroke of Lucide's thin icons, and of its normal ones, on a 24 px
  /// grid.
  static const double _cutStroke = 1.55;
  static const double _faceStroke = 2.0;

  /// Lucide's [icon] in its thin or its normal version, whichever is nearer to
  /// [stroke]. Another icon stays as it is.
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

/// The window widths where Minimal's layout changes, and the widest that
/// content gets. Below [compact] is a phone with a bottom bar, from [expanded]
/// a desktop with a sidebar, and between them a rail.
abstract final class MinimalLayout {
  /// Below this width the layout is a phone's.
  static const double compact = 600;

  /// From this width the layout is a desktop's.
  static const double expanded = 960;

  /// The minimum tap targets: 40 for a finger and 24 for a pointer, at any
  /// density. Read them with `RawTapTargets.of(context).sizeOn()`.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  /// Whether the window is narrower than [compact].
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;

  /// The widest a page's content gets: 840 from [expanded], 680 from [compact],
  /// and the whole width on a phone.
  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expanded) return 840;
    if (width >= compact) return 680;
    return width;
  }

  /// The widest a control gets that fills its column, such as an expanded
  /// button, from [compact] on.
  static const double controlMax = 320;

  /// [child] at most [controlMax] wide, at the start; on a phone as wide as it
  /// is.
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

  /// [child] at its own width, at the start, also in a column that stretches
  /// it. On a phone the column may stretch it.
  static Widget holdWidth(BuildContext context, Widget child) =>
      isCompact(context)
      ? child
      : Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: child,
        );

  /// The widest a form or a settings page gets: 640 from [compact], and the
  /// whole width on a phone.
  static double formWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= compact ? 640 : width;
  }
}

/// Minimal's colours by role.
///
/// [MinimalThemeData.standard] and [MinimalThemeData.from] make them.
/// [copyWith] takes any colour, so check that text can still be read on it.
///
/// ```dart
/// final t = MinimalThemeData.standard();
/// final quieter = t.copyWith(
///   colors: t.colors.copyWith(border: const Color(0xFFF0F0F2)),
/// );
/// ```
@immutable
class MinimalColors with Diagnosticable {
  /// Colours given one by one.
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
    required this.primaryText,
    required this.success,
    required this.onSuccess,
    required this.successSubtle,
    required this.successText,
    required this.warning,
    required this.warningSubtle,
    required this.warningText,
    required this.destructive,
    required this.destructiveForeground,
    required this.destructiveSubtle,
    required this.destructiveText,
    required this.info,
    required this.overlay,
    required this.ring,
    required this.selection,
  });

  /// Light or dark.
  final Brightness brightness;

  /// The page background.
  final Color background;

  /// The background of cards, sheets, menus and bars.
  final Color card;

  /// A quiet background: a table's header, a highlighted menu row, a flat card.
  final Color muted;

  /// A stronger one than [muted]: a code block, a disabled field.
  final Color sunken;

  /// The background of a tooltip: the text colour.
  final Color surfaceInverse;

  /// The thin lines between rows and round cards and fields.
  final Color border;

  /// A stronger line, for one that must be seen.
  final Color borderStrong;

  /// The border of a control that would otherwise not be seen: a checkbox, a
  /// radio or a switch that is off.
  final Color input;

  /// Text and icons.
  final Color foreground;

  /// Supporting text and most icons: a row's second line, a caption.
  final Color mutedForeground;

  /// Faint text and icons: disabled text, a row's arrow.
  final Color textTertiary;

  /// Text on [surfaceInverse].
  final Color textInverse;

  /// The accent colour, for the main action and for what is on.
  final Color primary;

  /// Text and icons on [primary].
  final Color primaryForeground;

  /// A light tint of the accent colour, behind a tag, a tinted card or a range
  /// of days.
  final Color primarySubtle;

  /// The accent colour for text and thin icons, such as a link. It differs from
  /// [primary] where that would be hard to read.
  final Color primaryText;

  /// The colour of success for icons, dots and bars; use [successText] for
  /// text.
  final Color success;

  /// Text on [success].
  final Color onSuccess;

  /// A light tint of the colour of success, behind text.
  final Color successSubtle;

  /// The colour of success for text.
  final Color successText;

  /// The colour of a warning for dots and bars; use [warningText] for text.
  final Color warning;

  /// A light tint of the colour of a warning, behind text.
  final Color warningSubtle;

  /// The colour of a warning for text and thin icons.
  final Color warningText;

  /// Red, for a destructive button and an error's border; use [destructiveText]
  /// for text.
  final Color destructive;

  /// Text on [destructive].
  final Color destructiveForeground;

  /// A light tint of red, behind text.
  final Color destructiveSubtle;

  /// Red for text: an error, a destructive action in a menu.
  final Color destructiveText;

  /// A colour for information in your own app; no component uses it. It is the
  /// accent colour unless you change it.
  final Color info;

  /// What covers the page behind a sheet or a dialog.
  final Color overlay;

  /// The focus ring.
  final Color ring;

  /// The background of a selected row.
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

  /// A copy with the given colours replaced.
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
    Color? success,
    Color? onSuccess,
    Color? successSubtle,
    Color? successText,
    Color? warning,
    Color? warningSubtle,
    Color? warningText,
    Color? destructive,
    Color? destructiveForeground,
    Color? destructiveSubtle,
    Color? destructiveText,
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
    primaryText: primaryText ?? this.primaryText,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successSubtle: successSubtle ?? this.successSubtle,
    successText: successText ?? this.successText,
    warning: warning ?? this.warning,
    warningSubtle: warningSubtle ?? this.warningSubtle,
    warningText: warningText ?? this.warningText,
    destructive: destructive ?? this.destructive,
    destructiveForeground: destructiveForeground ?? this.destructiveForeground,
    destructiveSubtle: destructiveSubtle ?? this.destructiveSubtle,
    destructiveText: destructiveText ?? this.destructiveText,
    info: info ?? this.info,
    overlay: overlay ?? this.overlay,
    ring: ring ?? this.ring,
    selection: selection ?? this.selection,
  );

  /// Between [a] and [b] at [t].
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

/// Minimal's text styles: Geist for text, Geist Mono for numbers and code.
///
/// ```dart
/// final t = MinimalThemeData.standard();
/// final own = t.copyWith(
///   typeface: MinimalTypeface.app(sans: 'Inter', mono: 'JetBrainsMono'),
/// );
/// ```
@immutable
class MinimalTextTheme with Diagnosticable {
  /// Styles given one by one; Minimal's own come from [MinimalTextTheme.from].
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

  /// Minimal's styles in [typeface] and the text colours of [colors].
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

  /// The largest number: a balance, the value of a statistic. In Geist Mono.
  final TextStyle giant;

  /// The headline of a landing page.
  final TextStyle hero;

  /// The large title of a page.
  final TextStyle display;

  /// The title of a page.
  final TextStyle h1;

  /// The title of a section.
  final TextStyle h2;

  /// The title of a card or a group of rows.
  final TextStyle h3;

  /// A first paragraph.
  final TextStyle bodyLarge;

  /// Text to read, and the title of a row.
  final TextStyle body;

  /// Small text: a table's cells, the text in a field.
  final TextStyle bodySmall;

  /// Supporting text: a caption, a row's second line.
  final TextStyle caption;

  /// The header of a group, which components show in capitals.
  final TextStyle label;

  /// Times, ids and code, in Geist Mono with digits of equal width.
  final TextStyle mono;

  /// A number that matters: a total, a count or a time. Like [h3], in Geist
  /// Mono.
  final TextStyle figure;

  /// The label of a control. A large button uses [body] instead.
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

  /// Every style changed by [f]: `text.map((s) => s.copyWith(height: 1.3))`.
  MinimalTextTheme map(TextStyle Function(TextStyle style) f) =>
      _fromSteps([for (final s in _steps) f(s)]);

  /// These styles with [from]'s text colours replaced by [to]'s. Other colours
  /// stay.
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

  /// A copy with the given styles replaced.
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

  /// Between [a] and [b] at [t].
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

/// What Minimal's components read: colours, text styles, corners, density and a
/// [MinimalStyle] for each component. Get it with `context.minimalTheme`.
///
/// Use [MinimalThemeData.standard], or [MinimalThemeData.from] for your own
/// colour, and give it to a `MinimalApp` or a [MinimalTheme]. Colours and text
/// styles can be read from it directly: `t.primary`, `t.body`.
///
/// ```dart
/// final dark = MinimalThemeData.from(
///   primary: const Color(0xFFFF8A5C),
///   brightness: Brightness.dark,
/// );
/// final mine = dark.copyWith(
///   shapeScheme: const MinimalShapes(radius: 12).scheme,
///   density: MinimalDensity.compact,
///   components: const MinimalComponentThemes(
///     chip: MinimalStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
///   ),
/// );
/// ```
@immutable
class MinimalThemeData with Diagnosticable {
  /// A theme of [colors]. A null [text] is made from them and [typeface]; a
  /// null [density] follows the platform.
  MinimalThemeData({
    this.id = 'custom',
    required this.colors,
    MinimalTextTheme? text,
    RawShapeScheme? shapeScheme,
    MinimalDensity? density,
    this.device,
    this.typeface = MinimalTypeface.look,
    this.components = const MinimalComponentThemes(),
    this.iconStroke = 1.75,
    this.hairline = 1,
    this.borderWidth = 1,
    this.focusWidth = 2,
    this.disabledOpacity = .45,
    MinimalElevation? elevation,
    this.cardTreatment = MinimalCardTreatment.outlined,
    this.dividers = MinimalDividers.standard,
    this.motion = MinimalMotion.standard,
    this.glyphs = MinimalGlyphs.lucide,
    this.extensions = RawThemeExtensions.empty,
  }) : assert(iconStroke > 0, 'MinimalThemeData.iconStroke is $iconStroke.'),
       assert(hairline >= 0 && borderWidth >= 0 && focusWidth >= 0),
       assert(disabledOpacity >= 0 && disabledOpacity <= 1),
       _chosenDensity = density,
       shapeScheme = shapeScheme ?? defaultShapeScheme,
       text = text ?? MinimalTextTheme.from(colors, typeface),
       elevation = elevation ?? MinimalElevation.of(colors.brightness);

  /// Minimal's own theme, grey with a blue accent, in light or dark mode. This
  /// is what an app gets when it sets none.
  factory MinimalThemeData.standard([
    Brightness brightness = Brightness.light,
  ]) => _presets[('standard', brightness)] ??= MinimalThemeData(
    id: 'standard',
    colors: _colors(
      brightness == Brightness.dark ? _standardDark : _standardLight,
    ),
  );

  static final Map<(String, Brightness), MinimalThemeData> _presets = {};

  /// A theme from your own colour: [primary] is the accent colour, and
  /// [neutral] tints the greys.
  ///
  /// [primary] is used as it is, and its label is light or dark, whichever can
  /// be read. Links, text on tints and the greys are made lighter or darker
  /// until they can be read. When [primary] is close to the red or the amber,
  /// those change a little.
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

  /// The theme above [context]; the same as [MinimalTheme.of].
  static MinimalThemeData of(BuildContext context) => MinimalTheme.of(context);

  /// The theme's name: `standard` for Minimal's own, `custom` for yours unless
  /// you give one.
  final String id;

  /// The colours.
  final MinimalColors colors;

  /// The text styles.
  final MinimalTextTheme text;

  /// The shadows.
  final MinimalElevation elevation;

  /// The smallest shadow, [MinimalElevation.sm].
  List<BoxShadow> get shadowSm => elevation.sm;

  /// The shadow of what floats, [MinimalElevation.md].
  List<BoxShadow> get shadowMd => elevation.md;

  /// The shadow of a sheet or a dialog, [MinimalElevation.lg].
  List<BoxShadow> get shadowLg => elevation.lg;

  /// How cards stand out from the page, unless a card sets its own.
  final MinimalCardTreatment cardTreatment;

  /// What separates the rows of a [MinimalListSection], unless a section sets
  /// its own.
  final MinimalDividers dividers;

  /// How long changes take. Read it with [MinimalMotion.of], which follows
  /// Reduce Motion.
  final MinimalMotion motion;

  /// The icons that components draw themselves, such as close or a check mark.
  /// Replace one with `glyphs.merge(RawGlyphs({...}))`.
  final RawGlyphs glyphs;

  /// Your app's own theme values, read with [extension].
  final RawThemeExtensions extensions;

  /// Your app's own theme value of type [T], or null:
  /// `context.minimalTheme.extension<BrandTokens>()`.
  T? extension<T>() => extensions.get<T>();

  /// The corners, in steps: each component uses the one for its size
  /// ([MinimalShapes]). Set all of them from one radius with
  /// `MinimalShapes(radius: r)`.
  ///
  /// ```dart
  /// final square = MinimalThemeData.standard().copyWith(
  ///   shapeScheme: const MinimalShapes(radius: 0).scheme,
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Minimal's own corners: 4, 8, 10, 14 and 18.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 4,
      small: 8,
      medium: 10,
      large: 14,
      extraLarge: 18,
    ),
  );

  /// The range each step was drawn for. A theme can go outside it.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 12),
    medium: RawBand(0, 14),
    large: RawBand(0, 20),
    extraLarge: RawBand(0, 24),
  );

  /// [shapeScheme] as the shape of each kind of component.
  late final MinimalShapes shapes = MinimalShapes.of(shapeScheme);

  /// How tall and wide controls are. Unless you set it, standard on a phone and
  /// compact on a desktop.
  MinimalDensity get density =>
      _chosenDensity ??
      device?.density ??
      MinimalDensity.adaptivePlatformDensity;
  final MinimalDensity? _chosenDensity;

  /// The device that the components are made for: [MinimalDevice.desktop] or
  /// [MinimalDevice.mobile]. When null, it is the one that the app runs on.
  final MinimalDevice? device;

  /// Whether [density] follows the platform, because you set neither it nor a
  /// [device].
  bool get followsPlatformDensity => _chosenDensity == null && device == null;

  /// This theme with stronger text and lines. [MinimalTheme] uses it when the
  /// platform asks for more contrast.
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

  /// The typefaces of [text].
  final MinimalTypeface typeface;

  /// The style of each component.
  final MinimalComponentThemes components;

  /// The height of a list row at [density]: 44 at standard, and never less than
  /// a finger needs.
  double get rowHeight => density.height(
    MinimalChromeMetrics.row,
    least: MinimalLayout.tapTargets.touch.height,
  );

  /// The height of a dense list row at [density]: 36 at standard.
  double get rowHeightCompact =>
      density.height(MinimalChromeMetrics.rowCompact);

  /// How thick icons are drawn, on a 24 px grid. Lucide's icons come in 1.55
  /// and 2, and [MinimalIcon] takes the nearer one.
  final double iconStroke;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// Whether the theme is light.
  bool get isLightAppearance => colors.brightness == Brightness.light;

  /// The width of the lines between rows and round sections; 0 for none.
  final double hairline;

  /// The width of a control's border; 0 for none.
  final double borderWidth;

  /// The width of the focus ring; 0 for none.
  final double focusWidth;

  /// The opacity of a disabled control.
  final double disabledOpacity;

  /// A line in the theme's colour and width, for a [Border].
  BorderSide get rule => hairline <= 0
      ? BorderSide.none
      : BorderSide(color: colors.border, width: hairline);

  /// The corner radius of cards, list sections, menus and toasts.
  double get cardRadius => shapeScheme.corners.medium;

  /// The corner radius of buttons, fields and selects.
  double get controlRadius => shapeScheme.corners.small;

  /// The corner radius of tags, a shortcut's keys and checkboxes (at most 5).
  double get smallRadius => shapeScheme.corners.extraSmall;

  /// The corner radius of dialogs and bottom sheets.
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

  /// [MinimalColors.success].
  Color get success => colors.success;

  /// [MinimalColors.onSuccess].
  Color get onSuccess => colors.onSuccess;

  /// [MinimalColors.successSubtle].
  Color get successSubtle => colors.successSubtle;

  /// [MinimalColors.successText].
  Color get successText => colors.successText;

  /// [MinimalColors.warning].
  Color get warning => colors.warning;

  /// [MinimalColors.warningSubtle].
  Color get warningSubtle => colors.warningSubtle;

  /// [MinimalColors.warningText].
  Color get warningText => colors.warningText;

  /// [MinimalColors.destructive].
  Color get destructive => colors.destructive;

  /// [MinimalColors.destructiveForeground].
  Color get destructiveForeground => colors.destructiveForeground;

  /// [MinimalColors.destructiveSubtle].
  Color get destructiveSubtle => colors.destructiveSubtle;

  /// [MinimalColors.destructiveText].
  Color get destructiveText => colors.destructiveText;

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

  /// A copy with the given values replaced.
  ///
  /// New [colors] also recolour the text and Minimal's own shadows; a new
  /// [typeface] sets all text styles anew. Give [text] or [elevation] to keep
  /// your own.
  MinimalThemeData copyWith({
    String? id,
    MinimalColors? colors,
    MinimalTextTheme? text,
    RawShapeScheme? shapeScheme,
    MinimalDensity? density,
    MinimalDevice? device,
    MinimalTypeface? typeface,
    MinimalComponentThemes? components,
    double? iconStroke,
    double? hairline,
    double? borderWidth,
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
      device: device ?? this.device,
      typeface: nextFace,
      components: components ?? this.components,
      iconStroke: iconStroke ?? this.iconStroke,
      hairline: hairline ?? this.hairline,
      borderWidth: borderWidth ?? this.borderWidth,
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

  /// Between [a] and [b] at [t]. The name, typefaces, card style and dividers
  /// change halfway.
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
      device: t < .5 ? a.device : b.device,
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
          other.device == device &&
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
    device,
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
      ..add(EnumProperty<MinimalDevice>('device', device, defaultValue: null))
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

class _MinimalScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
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

/// Provides [data] to every Minimal component below. [MinimalApp] includes it;
/// in another app put it in the `builder:`.
///
/// It also sets Minimal's text style, text selection colours and scroll bar for
/// everything below. Use another one further down to change part of the app.
/// Page transitions of a `MaterialApp` are set in its `ThemeData`, with
/// [minimalPageTransitions].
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
  /// [data] for [child] and everything below it.
  const MinimalTheme({
    super.key,
    required this.data,
    required this.child,
    this.darkData,
  });

  /// The theme.
  final MinimalThemeData data;

  /// The dark theme, for what stands on a video or photo
  /// ([MinimalBackground.media]) also in light mode; [data] when null.
  final MinimalThemeData? darkData;

  /// What the theme is for.
  final Widget child;

  /// The theme above [context], or Minimal's own light theme when there is
  /// none.
  static MinimalThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  static final MinimalThemeData _fallback = MinimalThemeData.standard();

  /// The theme above [context], or null.
  static MinimalThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalScope>()?.data;

  /// The theme for what stands on a video or photo at [context]: [darkData], or
  /// the theme itself when that is null.
  static MinimalThemeData darkOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MinimalScope>();
    if (scope == null) return of(context);
    return scope.dark ?? scope.data;
  }

  @override
  Widget build(BuildContext context) {
    // The platform's Increase Contrast setting: every part reads the theme
    // in scope, so stepping the theme reaches them all.
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final shown = contrast ? data.highContrast : data;
    return _MinimalScope(
      data: shown,
      dark: contrast ? darkData?.highContrast : darkData,
      // The caret and the selection of any editable text under the look.
      child: DefaultSelectionStyle(
        cursorColor: shown.primary,
        selectionColor: shown.primary.withValues(alpha: 0.24),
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
                // What is made for a finger is as large to press with a
                // mouse.
                targets: data.device == MinimalDevice.mobile
                    ? MinimalLayout.tapTargets.copyWith(
                        pointer: MinimalLayout.tapTargets.touch,
                      )
                    : MinimalLayout.tapTargets,
                // Each label centres its capitals by its own face's cap
                // height: an app's face as the look's.
                child: RawTypefaceScope.merge(
                  typefaces: [shown.typeface.sans, shown.typeface.mono],
                  child: child,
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

/// A [MinimalTheme] that changes to new [data] over [duration], as
/// `AnimatedTheme` does.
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
  /// [child] in a theme that changes to [data].
  const AnimatedMinimalTheme({
    super.key,
    required this.data,
    required this.child,
    this.darkData,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to change to.
  final MinimalThemeData data;

  /// As [MinimalTheme.darkData]; it changes at once.
  final MinimalThemeData? darkData;

  /// What the theme is for.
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

/// A tween between two themes, with [MinimalThemeData.lerp].
class MinimalThemeDataTween extends Tween<MinimalThemeData> {
  /// From [begin] to [end].
  MinimalThemeDataTween({super.begin, super.end});

  @override
  MinimalThemeData lerp(double t) => MinimalThemeData.lerp(begin!, end!, t);
}

/// How scrolling looks: a thin scroll bar on a desktop, and Android's stretch.
/// [MinimalTheme] sets it.
class MinimalScrollBehavior extends ScrollBehavior {
  /// A scroll bar in [thumb].
  const MinimalScrollBehavior(this.thumb);

  /// The colour of the scroll bar.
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

/// Reads the theme as `context.minimalTheme`.
extension MinimalThemeContext on BuildContext {
  /// The [MinimalThemeData] above this context ([MinimalTheme.of]).
  MinimalThemeData get minimalTheme => MinimalTheme.of(this);
}

/// Reads whether to animate as `context.minimalStill`.
extension MinimalMotionContext on BuildContext {
  /// Whether to show changes at once, because Reduce Motion is on. Read it in
  /// `build`, so that it follows the setting.
  bool get minimalStill => rawReduceMotionOf(this);
}

/// Short ways to change a text style.
extension MinimalTextStyle on TextStyle {
  /// This style in [color]: `t.body.c(t.mutedForeground)`.
  TextStyle c(Color color) => copyWith(color: color);

  /// This style in weight 600.
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);

  /// This style in weight 500.
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
}

// ── Presets ──────────────────────────────────────────────────────────────

/// The colours of Minimal's own theme in light or dark mode.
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
  // In dark mode as in light mode a card is the ground in a hairline, and every
  // quiet fill steps away from the ground the same way: lighter, the well more.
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
  // The destructive fill is light mode's deep red under white words (4.75:1),
  // 4.1:1 on the ground; danger words and thin marks take the lighter red
  // (6.4:1 on the ground, 5.7:1 on the subtle fill).
  destructive: _dangerLight,
  destructiveSubtle: _dangerSubtleDark,
  destructiveText: _dangerDark,
  overlay: _overlayDark,
  dark: true,
);

const List<FontFeature> _tabular = <FontFeature>[FontFeature.tabularFigures()];

/// The width of a space in Geist Mono and in Geist, in em.
const double _monoSpaceEm = 0.6;
const double _sansSpaceEm = 0.25;

/// What makes a space in Geist Mono as narrow as in Geist, so `25 Sep` doesn't
/// look like two spaces. A code block sets it back to 0.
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

/// [p] as the theme's colours.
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
  // every red but ember's dark-mode pink, which takes the dark ink.
  destructiveForeground: RawPalette.contrastRatio(_white, p.destructive) >= 4.5
      ? _white
      : p.textInverse,
  destructiveSubtle: p.destructiveSubtle,
  destructiveText: p.destructiveText,
  info: p.primaryText,
  overlay: p.overlay,
  // In dark mode the ring is the accent's ink: a thin mark that stands 7.3:1 on
  // the ground and 5.9:1 on a selected row's wash (the solid accent, 3.2:1).
  ring: p.dark ? p.primaryText : p.primary,
  selection: p.primarySubtle,
);

/// The shadows of light mode, from small to large.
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

/// How far apart two colours are (CIE76).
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

/// The greys tinted with [neutral]. They stay greys, however strong its colour
/// is.
RawNeutralTones _neutralTones(Color neutral) {
  final hct = RawHct.fromColor(neutral);
  return RawNeutralTones.of(
    hct.withChroma(math.min(hct.chroma, _neutralChroma)).toColor(),
  );
}

/// The strongest tint of a grey.
const double _neutralChroma = 8;

/// The colours of one status: for a surface, for a tint and for text.
typedef _Tone = ({Color fill, Color subtle, Color ink});

/// The reds for a theme from your own colour. The first one that is far enough
/// from the accent colour is used.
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

/// The ambers for a theme from your own colour, used in the same way.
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

/// The first of [tones] that is far enough from [primary], or else the
/// farthest.
_Tone _apart(Color primary, List<_Tone> tones) {
  for (final tone in tones) {
    if (_deltaE(tone.fill, primary) >= 40) return tone;
  }
  return tones.reduce(
    (a, b) => _deltaE(a.fill, primary) >= _deltaE(b.fill, primary) ? a : b,
  );
}

/// The colours for [MinimalThemeData.from].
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
