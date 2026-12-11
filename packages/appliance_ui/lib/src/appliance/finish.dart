/// Appliance's finish and movement, each a value on [ApplianceThemeData]: how
/// its parts move ([ApplianceMotion]), what its housing is moulded with
/// ([ApplianceTexture]), how deep its keys travel and how its parting lines
/// and light read ([ApplianceMoulding]), what its lamps ([ApplianceLampStyle])
/// and knobs ([ApplianceKnobStyle]) look like, and what its readout windows
/// are ([ApplianceDisplayKind]).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Appliance's motion, as ui_core's motion tokens: springs from the physics
/// of its objects. A key goes down firmly and comes back with a little
/// spring; a switch or a selector's block snaps through to its detent; a lamp
/// warms up and cools down; a lid rises and settles. Each runs under the
/// motion mode in force (`RawMotionScope`, the reader's Reduce Motion). A
/// timed token runs as a critically damped spring that settles in its time,
/// and [RawMotion.none] lands at once.
///
/// ```dart
/// ApplianceThemeData.light().copyWith(motion: ApplianceMotion.off)
/// ```
@immutable
class ApplianceMotion with Diagnosticable {
  /// Appliance's tokens, each replaceable.
  const ApplianceMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 2600),
    this.release = const RawMotion.spring(dampingRatio: 0.72, stiffness: 2000),
    this.snap = const RawMotion.spring(dampingRatio: 0.8, stiffness: 1900),
    this.lamp = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.lid = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.slide = const RawMotion.spring(dampingRatio: 1, stiffness: 520),
  });

  /// Appliance's own motion.
  static const ApplianceMotion standard = ApplianceMotion();

  /// No motion: every part lands where it goes at once.
  static const ApplianceMotion off = ApplianceMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    snap: RawMotion.none,
    lamp: RawMotion.none,
    lid: RawMotion.none,
    slide: RawMotion.none,
  );

  /// A key going down: firm, no bounce.
  final RawMotion press;

  /// A key coming back up on its spring: a touch of give, settled within
  /// 150 ms.
  final RawMotion release;

  /// A switch's cap or a selector's block snapping through to its detent,
  /// settled within 150 ms.
  final RawMotion snap;

  /// A lamp lighting or going out, a tick latching, a print changing colour:
  /// settled within 150 ms, so a frequent control never lags a finger.
  final RawMotion lamp;

  /// A lid (a dialog, a menu, a select's list) rising and settling.
  final RawMotion lid;

  /// A sheet sliding up its track.
  final RawMotion slide;

  /// A copy with the given tokens replaced.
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

  /// Between [a] and [b] at [t]: like tokens blend, unlike ones step at half
  /// way.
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

/// [motion] as a spring, for Appliance's parts and ui_core's that run on
/// one: a spring as it is, a timed token as a critically damped spring that
/// settles (to 1%) in its time, [RawMotion.none] as one stiff enough to land
/// within a frame.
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

/// What a housing's plastic is moulded with.
enum ApplianceTextureKind {
  /// Plain plastic: the housing's light alone.
  smooth,

  /// A fine moulded speckle, light and dark: Appliance's own.
  grain,

  /// A coarser spark-eroded stipple, as on a toy's case.
  stipple,

  /// Fine brushed lines across, as on a satin-finished case.
  satin,

  /// Raised ribs across, as on a grip.
  ribbed,

  /// A grid of round holes, as on a speaker grille.
  perforated,
}

/// The texture a housing is moulded with: its [kind], how strongly it shows
/// ([strength], 0 to 1; Appliance's grain at 1) and its pattern's size
/// ([scale], 1 for Appliance's). It lies under the housing's light, and the
/// platform's high contrast takes it away whatever it says.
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

  /// An app's own [decoration] painted over the housing's light in place of
  /// a moulded texture (an image, a gradient).
  const ApplianceTexture.decoration(Decoration this.decoration)
    : kind = ApplianceTextureKind.smooth,
      strength = 1,
      scale = 1;

  /// Appliance's own: the fine grain at full strength.
  static const ApplianceTexture grain = ApplianceTexture();

  /// No texture: smooth plastic.
  static const ApplianceTexture none = ApplianceTexture(
    kind: ApplianceTextureKind.smooth,
  );

  /// The pattern moulded in.
  final ApplianceTextureKind kind;

  /// How strongly it shows, 0 (not at all) to 1 (Appliance's grain).
  final double strength;

  /// The pattern's size: 1 is Appliance's, 2 twice as coarse.
  final double scale;

  /// An app's own decoration in place of the pattern, or null.
  final Decoration? decoration;

  /// Whether anything is drawn.
  bool get isVisible =>
      decoration != null ||
      (kind != ApplianceTextureKind.smooth && strength > 0);

  /// A copy with the given settings replaced.
  ApplianceTexture copyWith({
    ApplianceTextureKind? kind,
    double? strength,
    double? scale,
  }) => ApplianceTexture(
    kind: kind ?? this.kind,
    strength: strength ?? this.strength,
    scale: scale ?? this.scale,
  );

  /// Between [a] and [b] at [t]: the strength and scale blend, the kind
  /// steps at half way.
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

/// How Appliance's plastic is moulded: how far a key travels into the
/// panel when pressed ([travel]), how wide a parting line is ([seamWidth])
/// and how strong the light from above reads on every surface ([light]: 1
/// is Appliance's, 0 flat, above 1 deeper).
///
/// ```dart
/// ApplianceThemeData.light().copyWith(moulding: const ApplianceMoulding(travel: 1, seamWidth: 1))
/// ```
@immutable
class ApplianceMoulding with Diagnosticable {
  /// A moulding.
  const ApplianceMoulding({
    this.travel = 1.5,
    this.seamWidth = 2,
    @Deprecated('Focus draws no border. This has no effect.')
    this.focusWidth = 1.5,
    this.light = 1,
  });

  /// Appliance's own.
  static const ApplianceMoulding standard = ApplianceMoulding();

  /// How far a pressed key travels into the panel.
  final double travel;

  /// A parting line's width: half a shaded line, half a highlighted one.
  final double seamWidth;

  /// Has no effect: focus draws no border. A raised part's light leaks from
  /// under it, a window lights its backlight and a printed part a lamp
  /// beside it.
  @Deprecated('Focus draws no border. This has no effect.')
  final double focusWidth;

  /// How strong a surface's highlight and shade read: 1 is Appliance's.
  final double light;

  /// A copy with the given settings replaced.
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

  /// Between [a] and [b] at [t].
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

/// The shape of an indicator lamp.
enum ApplianceLampForm {
  /// A round LED: Appliance's own.
  dot,

  /// A short pill, lying across.
  pill,

  /// A highlighted ring round a dark centre.
  ring,

  /// A square LED.
  square,

  /// A long bar, lying across.
  bar,
}

/// What every indicator lamp looks like: its [form], its [size] (a round
/// lamp's diameter, a long one's height) and how far its light blooms round
/// it ([glow]: 1 is Appliance's, 0 none).
///
/// ```dart
/// ApplianceThemeData.light().copyWith(lamp: const ApplianceLampStyle(form: ApplianceLampForm.ring))
/// ```
@immutable
class ApplianceLampStyle with Diagnosticable {
  /// A lamp style.
  const ApplianceLampStyle({
    this.form = ApplianceLampForm.dot,
    this.size = 8,
    this.glow = 1,
  });

  /// Appliance's own: a round LED, 8 across.
  static const ApplianceLampStyle dot = ApplianceLampStyle();

  /// The lamp's shape.
  final ApplianceLampForm form;

  /// A round lamp's diameter; a pill's or bar's height.
  final double size;

  /// How far the light blooms: 1 is Appliance's, 0 none.
  final double glow;

  /// A copy with the given settings replaced.
  ApplianceLampStyle copyWith({
    ApplianceLampForm? form,
    double? size,
    double? glow,
  }) => ApplianceLampStyle(
    form: form ?? this.form,
    size: size ?? this.size,
    glow: glow ?? this.glow,
  );

  /// Between [a] and [b] at [t]: size and glow blend, the form steps at half
  /// way.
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

/// A knob's grip.
enum ApplianceKnobForm {
  /// A knurled metal ring under a moulded cap: Appliance's own.
  knurled,

  /// Fluted: broad grooves round its border.
  fluted,

  /// A smooth moulded cap, no ring.
  smooth,
}

/// How a knob shows where it points.
enum ApplianceKnobMark {
  /// A line from the centre to the border: Appliance's own.
  line,

  /// A dot near the border.
  dot,
}

/// What every knob looks like: its grip ([form]) and its pointer ([mark]).
///
/// ```dart
/// ApplianceThemeData.light().copyWith(knob: const ApplianceKnobStyle(form: ApplianceKnobForm.smooth, mark: ApplianceKnobMark.dot))
/// ```
@immutable
class ApplianceKnobStyle with Diagnosticable {
  /// A knob style.
  const ApplianceKnobStyle({
    this.form = ApplianceKnobForm.knurled,
    this.mark = ApplianceKnobMark.line,
  });

  /// Appliance's own: a knurled ring and a pointer line.
  static const ApplianceKnobStyle knurled = ApplianceKnobStyle();

  /// The grip.
  final ApplianceKnobForm form;

  /// The pointer.
  final ApplianceKnobMark mark;

  /// A copy with the given settings replaced.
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

/// What a readout window is: its colours stay [ApplianceColors.display] and
/// [ApplianceColors.onDisplay]; the kind sets how its figures are highlighted.
enum ApplianceDisplayKind {
  /// A liquid-crystal window: flat dark figures in light mode, lit ones in dark mode.
  /// Appliance's own.
  lcd,

  /// A vacuum-fluorescent window: figures that glow in their own colour,
  /// in light and dark mode. The glow reads on dark glass: give it a dark
  /// [ApplianceColors.display] and bright [ApplianceColors.onDisplay] in light mode
  /// too (`colors.copyWith(display: ..., onDisplay: ...)`).
  vfd,

  /// An e-text colour window: flat figures, no glow, no glass.
  eInk,
}
