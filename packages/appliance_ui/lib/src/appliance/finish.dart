/// Settings of [ApplianceThemeData] for how the components are made:
/// [ApplianceMotion], [ApplianceTexture], [ApplianceMoulding],
/// [ApplianceLampStyle], [ApplianceKnobStyle] and [ApplianceDisplayKind].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How the components move. A [RawMotion] is a spring or a duration, and
/// [RawMotion.none] moves at once.
///
/// ```dart
/// ApplianceThemeData.light().copyWith(motion: ApplianceMotion.off)
/// ```
@immutable
class ApplianceMotion with Diagnosticable {
  /// Appliance's own movements, each of which can be replaced.
  const ApplianceMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 2600),
    this.release = const RawMotion.spring(dampingRatio: 0.72, stiffness: 2000),
    this.snap = const RawMotion.spring(dampingRatio: 0.8, stiffness: 1900),
    this.lamp = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.lid = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.slide = const RawMotion.spring(dampingRatio: 1, stiffness: 520),
  });

  /// Appliance's own movements.
  static const ApplianceMotion standard = ApplianceMotion();

  /// No movement: everything changes at once.
  static const ApplianceMotion off = ApplianceMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    snap: RawMotion.none,
    lamp: RawMotion.none,
    lid: RawMotion.none,
    slide: RawMotion.none,
  );

  /// A button going down.
  final RawMotion press;

  /// A button coming up, with a small bounce.
  final RawMotion release;

  /// The knob of a switch, or the chosen part of a segmented button, moving to
  /// its new place.
  final RawMotion snap;

  /// A light going on or off, a check mark, or a change of colour.
  final RawMotion lamp;

  /// A dialog, a menu or the list of a select opening.
  final RawMotion lid;

  /// A sheet sliding in.
  final RawMotion slide;

  /// A copy with the given values replaced.
  ApplianceMotion copyWith({
    RawMotion? press,
    RawMotion? release,
    RawMotion? snap,
    RawMotion? lamp,
    RawMotion? lid,
    RawMotion? slide,
  }) => ApplianceMotion(
    press: press ?? this.press,
    release: release ?? this.release,
    snap: snap ?? this.snap,
    lamp: lamp ?? this.lamp,
    lid: lid ?? this.lid,
    slide: slide ?? this.slide,
  );

  /// The step between [a] and [b] at [t].
  static ApplianceMotion lerp(ApplianceMotion a, ApplianceMotion b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return ApplianceMotion(
      press: l(a.press, b.press),
      release: l(a.release, b.release),
      snap: l(a.snap, b.snap),
      lamp: l(a.lamp, b.lamp),
      lid: l(a.lid, b.lid),
      slide: l(a.slide, b.slide),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceMotion &&
      other.press == press &&
      other.release == release &&
      other.snap == snap &&
      other.lamp == lamp &&
      other.lid == lid &&
      other.slide == slide;

  @override
  int get hashCode => Object.hash(press, release, snap, lamp, lid, slide);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('release', release))
      ..add(DiagnosticsProperty<RawMotion>('snap', snap))
      ..add(DiagnosticsProperty<RawMotion>('lamp', lamp))
      ..add(DiagnosticsProperty<RawMotion>('lid', lid))
      ..add(DiagnosticsProperty<RawMotion>('slide', slide));
  }
}

/// [motion] as a spring: a duration becomes a spring that stops in that time,
/// and [RawMotion.none] a very stiff one.
({double dampingRatio, double stiffness}) applianceSpringOf(RawMotion motion) =>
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

/// How a list, a menu, a popover or a calendar closes: twice as stiff as
/// [ApplianceMotion.lid], with which it opens, and so as fast as the menu of a
/// menu bar. It fades only once it has moved most of its way, and with the
/// softer spring it stood there for a moment first.
RawMotion applianceListCloses(ApplianceMotion motion) {
  final spring = applianceSpringOf(motion.lid);
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: 2 * spring.stiffness,
  );
}

/// The texture of the plastic.
enum ApplianceTextureKind {
  /// Smooth.
  smooth,

  /// A fine grain, which is the default.
  grain,

  /// Coarser dots.
  stipple,

  /// Fine lines across, as brushed.
  satin,

  /// Raised ribs across.
  ribbed,

  /// A grid of round holes, as in front of a loudspeaker.
  perforated,
}

/// The texture of the page's background and the bars: its [kind], its
/// [strength] and its size ([scale]). With high contrast there is none.
///
/// ```dart
/// ApplianceThemeData.light().copyWith(texture: const ApplianceTexture(kind: ApplianceTextureKind.perforated, strength: 0.6))
/// ```
@immutable
class ApplianceTexture with Diagnosticable {
  /// A texture of [kind].
  const ApplianceTexture({
    this.kind = ApplianceTextureKind.grain,
    this.strength = 1,
    this.scale = 1,
  }) : decoration = null;

  /// A [decoration] of your own in place of a texture, as an image or a
  /// gradient.
  const ApplianceTexture.decoration(Decoration this.decoration)
    : kind = ApplianceTextureKind.smooth,
      strength = 1,
      scale = 1;

  /// Appliance's own texture, a fine grain.
  static const ApplianceTexture grain = ApplianceTexture();

  /// No texture.
  static const ApplianceTexture none = ApplianceTexture(
    kind: ApplianceTextureKind.smooth,
  );

  /// The kind.
  final ApplianceTextureKind kind;

  /// How strong it is, from 0 (none) to 1.
  final double strength;

  /// How large its pattern is: 1 is Appliance's own, 2 is twice as coarse.
  final double scale;

  /// A decoration in place of the texture; null uses the texture.
  final Decoration? decoration;

  /// Whether anything is drawn.
  bool get isVisible =>
      decoration != null ||
      (kind != ApplianceTextureKind.smooth && strength > 0);

  /// A copy with the given values replaced.
  ApplianceTexture copyWith({
    ApplianceTextureKind? kind,
    double? strength,
    double? scale,
  }) => ApplianceTexture(
    kind: kind ?? this.kind,
    strength: strength ?? this.strength,
    scale: scale ?? this.scale,
  );

  /// The step between [a] and [b] at [t].
  static ApplianceTexture lerp(
    ApplianceTexture a,
    ApplianceTexture b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    if (a.decoration != null || b.decoration != null) return t < 0.5 ? a : b;
    if (a.kind != b.kind) {
      // Down to nothing and up again, so the change never shows two kinds.
      return t < 0.5
          ? a.copyWith(strength: a.strength * (1 - 2 * t))
          : b.copyWith(strength: b.strength * (2 * t - 1));
    }
    return ApplianceTexture(
      kind: a.kind,
      strength: a.strength + (b.strength - a.strength) * t,
      scale: a.scale + (b.scale - a.scale) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceTexture &&
      other.kind == kind &&
      other.strength == strength &&
      other.scale == scale &&
      other.decoration == decoration;

  @override
  int get hashCode => Object.hash(kind, strength, scale, decoration);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ApplianceTextureKind>('kind', kind))
      ..add(DoubleProperty('strength', strength, defaultValue: 1))
      ..add(DoubleProperty('scale', scale, defaultValue: 1))
      ..add(
        DiagnosticsProperty<Decoration>(
          'decoration',
          decoration,
          defaultValue: null,
        ),
      );
  }
}

/// How far a button goes down ([travel]), how wide the lines between two
/// surfaces are ([seamWidth]) and how strong the light on them is.
///
/// ```dart
/// ApplianceThemeData.light().copyWith(moulding: const ApplianceMoulding(travel: 1, seamWidth: 1))
/// ```
@immutable
class ApplianceMoulding with Diagnosticable {
  /// A form for the surfaces.
  const ApplianceMoulding({
    this.travel = 1.5,
    this.seamWidth = 2,
    @Deprecated('Focus draws no border. This has no effect.')
    this.focusWidth = 1.5,
    this.light = 1,
  });

  /// Appliance's own form.
  static const ApplianceMoulding standard = ApplianceMoulding();

  /// How far a pressed button goes down.
  final double travel;

  /// The width of the line between two surfaces, of which half is dark and half
  /// is light.
  final double seamWidth;

  /// Has no effect: the keyboard focus has no border.
  @Deprecated('Focus draws no border. This has no effect.')
  final double focusWidth;

  /// How strong the light and shadow on a surface are: 1 is Appliance's own and
  /// 0 is flat.
  final double light;

  /// A copy with the given values replaced.
  ApplianceMoulding copyWith({
    double? travel,
    double? seamWidth,
    @Deprecated('Focus draws no border. This has no effect.')
    double? focusWidth,
    double? light,
  }) => ApplianceMoulding(
    travel: travel ?? this.travel,
    seamWidth: seamWidth ?? this.seamWidth,
    focusWidth: focusWidth ?? this.focusWidth,
    light: light ?? this.light,
  );

  /// The step between [a] and [b] at [t].
  static ApplianceMoulding lerp(
    ApplianceMoulding a,
    ApplianceMoulding b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double l(double x, double y) => x + (y - x) * t;
    return ApplianceMoulding(
      travel: l(a.travel, b.travel),
      seamWidth: l(a.seamWidth, b.seamWidth),
      focusWidth: l(a.focusWidth, b.focusWidth),
      light: l(a.light, b.light),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceMoulding &&
      other.travel == travel &&
      other.seamWidth == seamWidth &&
      other.focusWidth == focusWidth &&
      other.light == light;

  @override
  int get hashCode => Object.hash(travel, seamWidth, focusWidth, light);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('travel', travel, defaultValue: 1.5))
      ..add(DoubleProperty('seamWidth', seamWidth, defaultValue: 2))
      ..add(DoubleProperty('focusWidth', focusWidth, defaultValue: 1.5))
      ..add(DoubleProperty('light', light, defaultValue: 1));
  }
}

/// The form of the small lights.
enum ApplianceLampForm {
  /// Round, which is the default.
  dot,

  /// A short bar with round ends.
  pill,

  /// A lit ring round a dark middle.
  ring,

  /// Square.
  square,

  /// A long bar.
  bar,
}

/// How all small lights look: their [form], their [size] and how much they
/// shine ([glow]).
///
/// ```dart
/// ApplianceThemeData.light().copyWith(lamp: const ApplianceLampStyle(form: ApplianceLampForm.ring))
/// ```
@immutable
class ApplianceLampStyle with Diagnosticable {
  /// A look for the small lights.
  const ApplianceLampStyle({
    this.form = ApplianceLampForm.dot,
    this.size = 8,
    this.glow = 1,
  });

  /// Appliance's own: round, 8 wide.
  static const ApplianceLampStyle dot = ApplianceLampStyle();

  /// The form.
  final ApplianceLampForm form;

  /// The diameter of a round light, or the height of a long one.
  final double size;

  /// How much the light shines round it: 1 is Appliance's own and 0 is none.
  final double glow;

  /// A copy with the given values replaced.
  ApplianceLampStyle copyWith({
    ApplianceLampForm? form,
    double? size,
    double? glow,
  }) => ApplianceLampStyle(
    form: form ?? this.form,
    size: size ?? this.size,
    glow: glow ?? this.glow,
  );

  /// The step between [a] and [b] at [t].
  static ApplianceLampStyle lerp(
    ApplianceLampStyle a,
    ApplianceLampStyle b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ApplianceLampStyle(
      form: t < 0.5 ? a.form : b.form,
      size: a.size + (b.size - a.size) * t,
      glow: a.glow + (b.glow - a.glow) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceLampStyle &&
      other.form == form &&
      other.size == size &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(form, size, glow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ApplianceLampForm>('form', form))
      ..add(DoubleProperty('size', size, defaultValue: 8))
      ..add(DoubleProperty('glow', glow, defaultValue: 1));
  }
}

/// The edge of a turning knob.
enum ApplianceKnobForm {
  /// A metal ring with fine grooves, which is the default.
  knurled,

  /// Broad grooves.
  fluted,

  /// Smooth, without a ring.
  smooth,
}

/// The mark on a turning knob that shows its value.
enum ApplianceKnobMark {
  /// A line from the middle to the edge, which is the default.
  line,

  /// A dot near the edge.
  dot,
}

/// How all turning knobs look: their edge ([form]) and their [mark].
///
/// ```dart
/// ApplianceThemeData.light().copyWith(knob: const ApplianceKnobStyle(form: ApplianceKnobForm.smooth, mark: ApplianceKnobMark.dot))
/// ```
@immutable
class ApplianceKnobStyle with Diagnosticable {
  /// A look for turning knobs.
  const ApplianceKnobStyle({
    this.form = ApplianceKnobForm.knurled,
    this.mark = ApplianceKnobMark.line,
  });

  /// Appliance's own: a metal ring and a line.
  static const ApplianceKnobStyle knurled = ApplianceKnobStyle();

  /// The edge.
  final ApplianceKnobForm form;

  /// The mark.
  final ApplianceKnobMark mark;

  /// A copy with the given values replaced.
  ApplianceKnobStyle copyWith({
    ApplianceKnobForm? form,
    ApplianceKnobMark? mark,
  }) => ApplianceKnobStyle(form: form ?? this.form, mark: mark ?? this.mark);

  @override
  bool operator ==(Object other) =>
      other is ApplianceKnobStyle && other.form == form && other.mark == mark;

  @override
  int get hashCode => Object.hash(form, mark);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ApplianceKnobForm>('form', form))
      ..add(EnumProperty<ApplianceKnobMark>('mark', mark));
  }
}

/// How the numbers on a display look. Its colours are [ApplianceColors.display]
/// and [ApplianceColors.onDisplay].
enum ApplianceDisplayKind {
  /// A liquid crystal display, which is the default: flat dark numbers in light
  /// mode, bright ones in dark mode.
  lcd,

  /// A vacuum fluorescent display, with numbers that glow. They need a dark
  /// [ApplianceColors.display] and a bright [ApplianceColors.onDisplay] in
  /// light mode too.
  vfd,

  /// An e-ink display: flat numbers without a glow.
  eInk,
}
