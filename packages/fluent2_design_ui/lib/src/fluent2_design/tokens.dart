import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'knobs.dart';
import 'theme.dart' show Fluent2Motion, Fluent2Spacing, Fluent2Stroke;

/// Fluent's type ramp: the seventeen steps a Fluent 2 page sets its text in,
/// by Fluent's names, each a [TextStyle] of size, line, weight and typeface. The
/// theme draws every part's words from it ([Fluent2ThemeData.typeRamp]),
/// coloured in the theme's text colour where a step names none, so a ramp of an
/// app's own reaches every part. [Fluent2TypeRamp.from] makes Fluent's own in
/// any surface and at any scale; [copyWith] changes single steps.
///
/// ```dart
/// final theme = Fluent2ThemeData.lapis().copyWith(
///   typeRamp: Fluent2TypeRamp.from(
///     const Fluent2Typeface.app(family: 'Inter'),
///     scale: 1.125,
///     titles: const Fluent2Typeface.app(family: 'Fraunces'),
///   ),
/// );
/// ```
@immutable
class Fluent2TypeRamp with Diagnosticable {
  /// A ramp of the given steps.
  const Fluent2TypeRamp({
    required this.caption2,
    required this.caption2Strong,
    required this.caption1,
    required this.caption1Strong,
    required this.caption1Stronger,
    required this.body1,
    required this.body1Strong,
    required this.body1Stronger,
    required this.body2,
    required this.subtitle2,
    required this.subtitle2Stronger,
    required this.subtitle1,
    required this.title3,
    required this.title2,
    required this.title1,
    required this.largeTitle,
    required this.display,
  });

  /// Fluent's ramp in [typeface], its sizes and lines times [scale] (1:
  /// Fluent's own, 10/14 to 68/92); [titles], when given, sets the title
  /// steps ([subtitle1] up to [display]) in a surface of their own.
  factory Fluent2TypeRamp.from(
    Fluent2Typeface typeface, {
    double scale = 1,
    Fluent2Typeface? titles,
  }) {
    TextStyle step(
      double size,
      double line,
      int weight, [
      bool title = false,
    ]) => (title ? titles ?? typeface : typeface).style(
      size * scale,
      line * scale,
      weight,
      null,
    );
    return Fluent2TypeRamp(
      caption2: step(10, 14, 400),
      caption2Strong: step(10, 14, 600),
      caption1: step(12, 16, 400),
      caption1Strong: step(12, 16, 600),
      caption1Stronger: step(12, 16, 700),
      body1: step(14, 20, 400),
      body1Strong: step(14, 20, 600),
      body1Stronger: step(14, 20, 700),
      body2: step(16, 22, 400),
      subtitle2: step(16, 22, 600),
      subtitle2Stronger: step(16, 22, 700),
      subtitle1: step(20, 28, 600, true),
      title3: step(24, 32, 600, true),
      title2: step(28, 36, 600, true),
      title1: step(32, 40, 600, true),
      largeTitle: step(40, 52, 600, true),
      display: step(68, 92, 600, true),
    );
  }

  /// Fluent's own ramp, in Fluent2 Text.
  static final Fluent2TypeRamp standard = Fluent2TypeRamp.from(
    Fluent2Typeface.look,
  );

  /// Fluent's `caption2`, 10/14 regular.
  final TextStyle caption2;

  /// `caption2Strong`, 10/14 semibold.
  final TextStyle caption2Strong;

  /// `caption1`, 12/16 regular: a timestamp, a hint, a tab bar's label.
  final TextStyle caption1;

  /// `caption1Strong`, 12/16 semibold: a badge, a small button.
  final TextStyle caption1Strong;

  /// `caption1Stronger`, 12/16 bold.
  final TextStyle caption1Stronger;

  /// `body1`, 14/20 regular: the running text of every control and row.
  final TextStyle body1;

  /// `body1Strong`, 14/20 semibold: a button, a row's title, a label.
  final TextStyle body1Strong;

  /// `body1Stronger`, 14/20 bold.
  final TextStyle body1Stronger;

  /// `body2`, 16/22 regular: a large control, a reading paragraph.
  final TextStyle body2;

  /// `subtitle2`, 16/22 semibold: a card's title, a dialog's section.
  final TextStyle subtitle2;

  /// `subtitle2Stronger`, 16/22 bold.
  final TextStyle subtitle2Stronger;

  /// `subtitle1`, 20/28 semibold: a dialog's title, a drawer's title, a
  /// phone page's title.
  final TextStyle subtitle1;

  /// `title3`, 24/32 semibold: a section's title on the desktop.
  final TextStyle title3;

  /// `title2`, 28/36 semibold: a page's title on the desktop.
  final TextStyle title2;

  /// `title1`, 32/40 semibold: a hero's title.
  final TextStyle title1;

  /// `largeTitle`, 40/52 semibold: a lead figure.
  final TextStyle largeTitle;

  /// `display`, 68/92 semibold: the one display figure of a page.
  final TextStyle display;

  List<TextStyle> get _all => [
    caption2,
    caption2Strong,
    caption1,
    caption1Strong,
    caption1Stronger,
    body1,
    body1Strong,
    body1Stronger,
    body2,
    subtitle2,
    subtitle2Stronger,
    subtitle1,
    title3,
    title2,
    title1,
    largeTitle,
    display,
  ];

  /// This with the given steps changed.
  Fluent2TypeRamp copyWith({
    TextStyle? caption2,
    TextStyle? caption2Strong,
    TextStyle? caption1,
    TextStyle? caption1Strong,
    TextStyle? caption1Stronger,
    TextStyle? body1,
    TextStyle? body1Strong,
    TextStyle? body1Stronger,
    TextStyle? body2,
    TextStyle? subtitle2,
    TextStyle? subtitle2Stronger,
    TextStyle? subtitle1,
    TextStyle? title3,
    TextStyle? title2,
    TextStyle? title1,
    TextStyle? largeTitle,
    TextStyle? display,
  }) => Fluent2TypeRamp(
    caption2: caption2 ?? this.caption2,
    caption2Strong: caption2Strong ?? this.caption2Strong,
    caption1: caption1 ?? this.caption1,
    caption1Strong: caption1Strong ?? this.caption1Strong,
    caption1Stronger: caption1Stronger ?? this.caption1Stronger,
    body1: body1 ?? this.body1,
    body1Strong: body1Strong ?? this.body1Strong,
    body1Stronger: body1Stronger ?? this.body1Stronger,
    body2: body2 ?? this.body2,
    subtitle2: subtitle2 ?? this.subtitle2,
    subtitle2Stronger: subtitle2Stronger ?? this.subtitle2Stronger,
    subtitle1: subtitle1 ?? this.subtitle1,
    title3: title3 ?? this.title3,
    title2: title2 ?? this.title2,
    title1: title1 ?? this.title1,
    largeTitle: largeTitle ?? this.largeTitle,
    display: display ?? this.display,
  );

  /// Every step with [style] merged over it, as `TextTheme.apply` reaches
  /// every style: `ramp.apply(const TextStyle(letterSpacing: 0.2))`.
  Fluent2TypeRamp apply(TextStyle style) {
    TextStyle m(TextStyle s) => s.merge(style);
    return Fluent2TypeRamp(
      caption2: m(caption2),
      caption2Strong: m(caption2Strong),
      caption1: m(caption1),
      caption1Strong: m(caption1Strong),
      caption1Stronger: m(caption1Stronger),
      body1: m(body1),
      body1Strong: m(body1Strong),
      body1Stronger: m(body1Stronger),
      body2: m(body2),
      subtitle2: m(subtitle2),
      subtitle2Stronger: m(subtitle2Stronger),
      subtitle1: m(subtitle1),
      title3: m(title3),
      title2: m(title2),
      title1: m(title1),
      largeTitle: m(largeTitle),
      display: m(display),
    );
  }

  /// Between [a] and [b], step by step ([TextStyle.lerp]).
  static Fluent2TypeRamp lerp(Fluent2TypeRamp a, Fluent2TypeRamp b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return Fluent2TypeRamp(
      caption2: l(a.caption2, b.caption2),
      caption2Strong: l(a.caption2Strong, b.caption2Strong),
      caption1: l(a.caption1, b.caption1),
      caption1Strong: l(a.caption1Strong, b.caption1Strong),
      caption1Stronger: l(a.caption1Stronger, b.caption1Stronger),
      body1: l(a.body1, b.body1),
      body1Strong: l(a.body1Strong, b.body1Strong),
      body1Stronger: l(a.body1Stronger, b.body1Stronger),
      body2: l(a.body2, b.body2),
      subtitle2: l(a.subtitle2, b.subtitle2),
      subtitle2Stronger: l(a.subtitle2Stronger, b.subtitle2Stronger),
      subtitle1: l(a.subtitle1, b.subtitle1),
      title3: l(a.title3, b.title3),
      title2: l(a.title2, b.title2),
      title1: l(a.title1, b.title1),
      largeTitle: l(a.largeTitle, b.largeTitle),
      display: l(a.display, b.display),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Fluent2TypeRamp && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const names = [
      'caption2',
      'caption2Strong',
      'caption1',
      'caption1Strong',
      'caption1Stronger',
      'body1',
      'body1Strong',
      'body1Stronger',
      'body2',
      'subtitle2',
      'subtitle2Stronger',
      'subtitle1',
      'title3',
      'title2',
      'title1',
      'largeTitle',
      'display',
    ];
    for (final (i, s) in _all.indexed) {
      properties.add(DiagnosticsProperty<TextStyle>(names[i], s));
    }
  }
}

/// Fluent's `strokeWidth*` tokens as the theme's
/// ([Fluent2ThemeData.strokes]): the outline of a button, a field, a check
/// box, a card ([thin]); a field's underline and a selected tab's bar
/// ([thick], [thicker]). The parts draw these, so a theme's strokes reach
/// every edge; [Fluent2Stroke] holds Fluent's own values.
///
/// ```dart
/// final heavy = Fluent2ThemeData.lapis().copyWith(
///   strokes: const Fluent2Strokes(thin: 2, thick: 3),
/// );
/// ```
@immutable
class Fluent2Strokes with Diagnosticable {
  /// Strokes; Fluent's own unless given.
  const Fluent2Strokes({
    this.thin = Fluent2Stroke.thin,
    this.thick = Fluent2Stroke.thick,
    this.thicker = Fluent2Stroke.thicker,
    this.thickest = Fluent2Stroke.thickest,
  });

  /// Fluent's own: 1, 2, 3 and 4.
  static const Fluent2Strokes standard = Fluent2Strokes();

  /// Fluent's `strokeWidthThin`: 1 unless given.
  final double thin;

  /// Fluent's `strokeWidthThick`: 2 unless given.
  final double thick;

  /// Fluent's `strokeWidthThicker`: 3 unless given.
  final double thicker;

  /// Fluent's `strokeWidthThickest`: 4 unless given.
  final double thickest;

  /// This with the given widths changed.
  Fluent2Strokes copyWith({
    double? thin,
    double? thick,
    double? thicker,
    double? thickest,
  }) => Fluent2Strokes(
    thin: thin ?? this.thin,
    thick: thick ?? this.thick,
    thicker: thicker ?? this.thicker,
    thickest: thickest ?? this.thickest,
  );

  /// Every width times [factor].
  Fluent2Strokes scaled(double factor) => Fluent2Strokes(
    thin: thin * factor,
    thick: thick * factor,
    thicker: thicker * factor,
    thickest: thickest * factor,
  );

  /// Between [a] and [b].
  static Fluent2Strokes lerp(Fluent2Strokes a, Fluent2Strokes b, double t) =>
      identical(a, b)
      ? a
      : Fluent2Strokes(
          thin: lerpDouble(a.thin, b.thin, t)!,
          thick: lerpDouble(a.thick, b.thick, t)!,
          thicker: lerpDouble(a.thicker, b.thicker, t)!,
          thickest: lerpDouble(a.thickest, b.thickest, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is Fluent2Strokes &&
      other.thin == thin &&
      other.thick == thick &&
      other.thicker == thicker &&
      other.thickest == thickest;

  @override
  int get hashCode => Object.hash(thin, thick, thicker, thickest);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('thin', thin, defaultValue: Fluent2Stroke.thin))
      ..add(DoubleProperty('thick', thick, defaultValue: Fluent2Stroke.thick))
      ..add(
        DoubleProperty('thicker', thicker, defaultValue: Fluent2Stroke.thicker),
      )
      ..add(
        DoubleProperty(
          'thickest',
          thickest,
          defaultValue: Fluent2Stroke.thickest,
        ),
      );
  }
}

/// Fluent's spacing ramp as the theme's ([Fluent2ThemeData.spacing]): the
/// gaps and paddings the parts lay out with, by Fluent's names (`spacing*`,
/// one ramp for both axes), and the two layout steps pages use. The theme's
/// density still moves a control's own padding on top. [Fluent2Spacing]
/// holds Fluent's own values.
///
/// ```dart
/// final airy = Fluent2ThemeData.lapis().copyWith(
///   spacing: Fluent2SpacingRamp.standard.scaled(1.25),
/// );
/// ```
@immutable
class Fluent2SpacingRamp with Diagnosticable {
  /// A ramp; Fluent's own unless given.
  const Fluent2SpacingRamp({
    this.none = Fluent2Spacing.none,
    this.xxs = Fluent2Spacing.xxs,
    this.xs = Fluent2Spacing.xs,
    this.sNudge = Fluent2Spacing.sNudge,
    this.s = Fluent2Spacing.s,
    this.mNudge = Fluent2Spacing.mNudge,
    this.m = Fluent2Spacing.m,
    this.l = Fluent2Spacing.l,
    this.xl = Fluent2Spacing.xl,
    this.xxl = Fluent2Spacing.xxl,
    this.xxxl = Fluent2Spacing.xxxl,
    this.x40 = Fluent2Spacing.x40,
    this.x48 = Fluent2Spacing.x48,
  });

  /// Fluent's own: 0, 2, 4, 6, 8, 10, 12, 16, 20, 24, 32, 40 and 48.
  static const Fluent2SpacingRamp standard = Fluent2SpacingRamp();

  /// `spacingHorizontalNone`: 0 unless given.
  final double none;

  /// `spacingHorizontalXXS`: 2 unless given.
  final double xxs;

  /// `spacingHorizontalXS`: 4 unless given.
  final double xs;

  /// `spacingHorizontalSNudge`: 6 unless given.
  final double sNudge;

  /// `spacingHorizontalS`: 8 unless given.
  final double s;

  /// `spacingHorizontalMNudge`: 10 unless given.
  final double mNudge;

  /// `spacingHorizontalM`: 12 unless given.
  final double m;

  /// `spacingHorizontalL`: 16 unless given.
  final double l;

  /// `spacingHorizontalXL`: 20 unless given.
  final double xl;

  /// `spacingHorizontalXXL`: 24 unless given.
  final double xxl;

  /// `spacingHorizontalXXXL`: 32 unless given.
  final double xxxl;

  /// A layout step, a section's gap on the desktop: 40 unless given.
  final double x40;

  /// A layout step, a page's foot space on the desktop: 48 unless given.
  final double x48;

  List<double> get _all => [
    none,
    xxs,
    xs,
    sNudge,
    s,
    mNudge,
    m,
    l,
    xl,
    xxl,
    xxxl,
    x40,
    x48,
  ];

  static Fluent2SpacingRamp _of(List<double> v) => Fluent2SpacingRamp(
    none: v[0],
    xxs: v[1],
    xs: v[2],
    sNudge: v[3],
    s: v[4],
    mNudge: v[5],
    m: v[6],
    l: v[7],
    xl: v[8],
    xxl: v[9],
    xxxl: v[10],
    x40: v[11],
    x48: v[12],
  );

  /// This with the given steps changed.
  Fluent2SpacingRamp copyWith({
    double? none,
    double? xxs,
    double? xs,
    double? sNudge,
    double? s,
    double? mNudge,
    double? m,
    double? l,
    double? xl,
    double? xxl,
    double? xxxl,
    double? x40,
    double? x48,
  }) => Fluent2SpacingRamp(
    none: none ?? this.none,
    xxs: xxs ?? this.xxs,
    xs: xs ?? this.xs,
    sNudge: sNudge ?? this.sNudge,
    s: s ?? this.s,
    mNudge: mNudge ?? this.mNudge,
    m: m ?? this.m,
    l: l ?? this.l,
    xl: xl ?? this.xl,
    xxl: xxl ?? this.xxl,
    xxxl: xxxl ?? this.xxxl,
    x40: x40 ?? this.x40,
    x48: x48 ?? this.x48,
  );

  /// Every step times [factor].
  Fluent2SpacingRamp scaled(double factor) =>
      _of([for (final v in _all) v * factor]);

  /// Between [a] and [b].
  static Fluent2SpacingRamp lerp(
    Fluent2SpacingRamp a,
    Fluent2SpacingRamp b,
    double t,
  ) => identical(a, b)
      ? a
      : _of([
          for (var i = 0; i < a._all.length; i++)
            lerpDouble(a._all[i], b._all[i], t)!,
        ]);

  @override
  bool operator ==(Object other) =>
      other is Fluent2SpacingRamp && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<double>('steps', _all));
  }
}

/// Fluent's motion tokens as the theme's ([Fluent2ThemeData.motion]): the
/// durations (`duration*`) and curves (`curve*`) the parts move with, by
/// Fluent's names. [none] makes every change a cut; Reduce Motion still cuts
/// whatever the tokens say. [Fluent2Motion] holds Fluent's own values.
///
/// ```dart
/// final brisk = Fluent2ThemeData.lapis().copyWith(
///   motion: Fluent2MotionTokens.standard.scaled(0.75),
/// );
/// ```
@immutable
class Fluent2MotionTokens with Diagnosticable {
  /// Tokens; Fluent's own unless given.
  const Fluent2MotionTokens({
    this.ultraFast = Fluent2Motion.ultraFast,
    this.faster = Fluent2Motion.faster,
    this.fast = Fluent2Motion.fast,
    this.normal = Fluent2Motion.normal,
    this.gentle = Fluent2Motion.gentle,
    this.slow = Fluent2Motion.slow,
    this.slower = Fluent2Motion.slower,
    this.ultraSlow = Fluent2Motion.ultraSlow,
    this.accelerateMax = Fluent2Motion.accelerateMax,
    this.accelerateMid = Fluent2Motion.accelerateMid,
    this.accelerateMin = Fluent2Motion.accelerateMin,
    this.decelerateMax = Fluent2Motion.decelerateMax,
    this.decelerateMid = Fluent2Motion.decelerateMid,
    this.decelerateMin = Fluent2Motion.decelerateMin,
    this.easyEaseMax = Fluent2Motion.easyEaseMax,
    this.easyEase = Fluent2Motion.easyEase,
    this.linear = Fluent2Motion.linear,
  });

  /// Fluent's own: 50 to 500 ms, Fluent's curves.
  static const Fluent2MotionTokens standard = Fluent2MotionTokens();

  /// No motion: every duration zero, so every change is a cut.
  static const Fluent2MotionTokens none = Fluent2MotionTokens(
    ultraFast: Duration.zero,
    faster: Duration.zero,
    fast: Duration.zero,
    normal: Duration.zero,
    gentle: Duration.zero,
    slow: Duration.zero,
    slower: Duration.zero,
    ultraSlow: Duration.zero,
  );

  /// `durationUltraFast`: 50 ms unless given.
  final Duration ultraFast;

  /// `durationFaster`: 100 ms unless given.
  final Duration faster;

  /// `durationFast`: 150 ms unless given.
  final Duration fast;

  /// `durationNormal`: 200 ms unless given.
  final Duration normal;

  /// `durationGentle`: 250 ms unless given.
  final Duration gentle;

  /// `durationSlow`: 300 ms unless given.
  final Duration slow;

  /// `durationSlower`: 400 ms unless given.
  final Duration slower;

  /// `durationUltraSlow`: 500 ms unless given.
  final Duration ultraSlow;

  /// `curveAccelerateMax` unless given.
  final Curve accelerateMax;

  /// `curveAccelerateMid` unless given.
  final Curve accelerateMid;

  /// `curveAccelerateMin` unless given.
  final Curve accelerateMin;

  /// `curveDecelerateMax` unless given.
  final Curve decelerateMax;

  /// `curveDecelerateMid` unless given.
  final Curve decelerateMid;

  /// `curveDecelerateMin` unless given.
  final Curve decelerateMin;

  /// `curveEasyEaseMax` unless given.
  final Curve easyEaseMax;

  /// `curveEasyEase` unless given.
  final Curve easyEase;

  /// `curveLinear` unless given.
  final Curve linear;

  List<Duration> get _durations => [
    ultraFast,
    faster,
    fast,
    normal,
    gentle,
    slow,
    slower,
    ultraSlow,
  ];

  List<Curve> get _curves => [
    accelerateMax,
    accelerateMid,
    accelerateMin,
    decelerateMax,
    decelerateMid,
    decelerateMin,
    easyEaseMax,
    easyEase,
    linear,
  ];

  Fluent2MotionTokens _with(List<Duration> d, List<Curve> c) =>
      Fluent2MotionTokens(
        ultraFast: d[0],
        faster: d[1],
        fast: d[2],
        normal: d[3],
        gentle: d[4],
        slow: d[5],
        slower: d[6],
        ultraSlow: d[7],
        accelerateMax: c[0],
        accelerateMid: c[1],
        accelerateMin: c[2],
        decelerateMax: c[3],
        decelerateMid: c[4],
        decelerateMin: c[5],
        easyEaseMax: c[6],
        easyEase: c[7],
        linear: c[8],
      );

  /// This with the given tokens changed.
  Fluent2MotionTokens copyWith({
    Duration? ultraFast,
    Duration? faster,
    Duration? fast,
    Duration? normal,
    Duration? gentle,
    Duration? slow,
    Duration? slower,
    Duration? ultraSlow,
    Curve? accelerateMax,
    Curve? accelerateMid,
    Curve? accelerateMin,
    Curve? decelerateMax,
    Curve? decelerateMid,
    Curve? decelerateMin,
    Curve? easyEaseMax,
    Curve? easyEase,
    Curve? linear,
  }) => Fluent2MotionTokens(
    ultraFast: ultraFast ?? this.ultraFast,
    faster: faster ?? this.faster,
    fast: fast ?? this.fast,
    normal: normal ?? this.normal,
    gentle: gentle ?? this.gentle,
    slow: slow ?? this.slow,
    slower: slower ?? this.slower,
    ultraSlow: ultraSlow ?? this.ultraSlow,
    accelerateMax: accelerateMax ?? this.accelerateMax,
    accelerateMid: accelerateMid ?? this.accelerateMid,
    accelerateMin: accelerateMin ?? this.accelerateMin,
    decelerateMax: decelerateMax ?? this.decelerateMax,
    decelerateMid: decelerateMid ?? this.decelerateMid,
    decelerateMin: decelerateMin ?? this.decelerateMin,
    easyEaseMax: easyEaseMax ?? this.easyEaseMax,
    easyEase: easyEase ?? this.easyEase,
    linear: linear ?? this.linear,
  );

  /// Every duration times [factor], the curves kept.
  Fluent2MotionTokens scaled(double factor) =>
      _with([for (final d in _durations) d * factor], _curves);

  /// Between [a] and [b]: the durations blend, a curve changes at the
  /// middle.
  static Fluent2MotionTokens lerp(
    Fluent2MotionTokens a,
    Fluent2MotionTokens b,
    double t,
  ) {
    if (identical(a, b)) return a;
    Duration d(Duration x, Duration y) => Duration(
      microseconds: lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round(),
    );
    return a._with([
      for (var i = 0; i < 8; i++) d(a._durations[i], b._durations[i]),
    ], t < .5 ? a._curves : b._curves);
  }

  @override
  bool operator ==(Object other) =>
      other is Fluent2MotionTokens &&
      listEquals(other._durations, _durations) &&
      listEquals(other._curves, _curves);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(_durations), Object.hashAll(_curves));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<Duration>('durations', _durations));
  }
}

/// When a part draws a Fluent icon's filled twin
/// ([Fluent2ThemeData.iconFill]).
enum Fluent2IconFill {
  /// Fluent's own: the filled design under the pointer, while pressed and
  /// where the part is chosen (a selected tab); the regular one at rest.
  interactive,

  /// The filled design always.
  always,

  /// The regular design always.
  never,
}
