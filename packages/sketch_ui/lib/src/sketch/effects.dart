/// Sketch's effects: the decorative layers an app may turn down, never the
/// look itself. [SketchEffects.full] (the default) is the look as drawn;
/// [SketchEffects.quiet] keeps the hand with the loud layers off;
/// [SketchEffects.plain] keeps the type and the palette with the wobble
/// gone: straight lines, true circles and Lucide's exact icons. Whatever the
/// effects, a part keeps its line on a regular shape, paper and colour
/// surfaces, its handwritten labels apart from the reading text, and every
/// law: the 40 dp minimum touch target, symmetric shapes, nothing behind text, focus
/// inside the look's material, and mirroring right to left.
library;

import 'package:flutter/foundation.dart';

import 'hatch.dart';

export 'hatch.dart' show SketchHatch, SketchHatchPattern;

/// How a second pass of the line marks emphasis (a chosen part, an error,
/// a field's focus after a key).
///
/// {@category Theme}
enum SketchSecondPass {
  /// A second line a hair outside the first, as a hand goes round twice:
  /// the look's.
  apart,

  /// A second line close against the first.
  close,

  /// No second line: the one line is drawn heavier instead, so the
  /// emphasis still shows.
  off,
}

/// The decorative layers of [SketchThemeData], each its own knob: how much
/// the line [wobble]s, [bowing]s along its length and [overshoot]s past
/// corners, the [secondPass] of emphasis, the [hatch]ing, the focus scribble's [drawOn], the page's
/// [pageTravel] and the dialog's [tilt]. Start from a preset and change
/// what the app needs: SketchEffects.quiet.copyWith(hatch: SketchHatch.dense).
///
/// ```dart
/// SketchThemeData.light().copyWith(effects: SketchEffects.quiet)
/// ```
///
/// {@category Theme}
@immutable
class SketchEffects with Diagnosticable {
  /// Each layer given; the look's (= [full]) by default.
  const SketchEffects({
    this.wobble = 1,
    this.bowing = 0,
    this.overshoot = 1,
    this.secondPass = SketchSecondPass.apart,
    this.hatch = SketchHatch.dense,
    this.drawOn = true,
    this.pageTravel = true,
    this.tilt = true,
  });

  /// The look as drawn: every layer at its fullest.
  static const SketchEffects full = SketchEffects();

  /// The hand with the loud layers off: a calmer wobble, the line barely
  /// past its corners, the second pass close, sparse hatching, and still
  /// motion (no draw-on, no travel, no tilt).
  static const SketchEffects quiet = SketchEffects(
    wobble: 0.6,
    overshoot: 0.3,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.sparse,
    drawOn: false,
    pageTravel: false,
    tilt: false,
  );

  /// The type and the palette without the wobble: straight lines, true
  /// circles and Lucide's exact icons, square corners met exactly, one line
  /// (heavier for emphasis), flat tints, and still motion.
  static const SketchEffects plain = SketchEffects(
    wobble: 0,
    overshoot: 0,
    secondPass: SketchSecondPass.off,
    hatch: SketchHatch.flat,
    drawOn: false,
    pageTravel: false,
    tilt: false,
  );

  /// The presets by name, for a picker: full, quiet and plain.
  static const Map<String, SketchEffects> presets = {
    'full': full,
    'quiet': quiet,
    'plain': plain,
  };

  /// How much the line wobbles: 0 a ruler's line and a true circle, 1 the
  /// look's, 2 twice the look's shake: every line, circle and icon the
  /// pencil draws.
  final double wobble;

  /// How much a line curves along its whole length, as a hand's long stroke
  /// bows: 0 none (the look's), 1 a curve of about a hundredth of the
  /// line's length, each side of a box its own way. A circle keeps its
  /// round.
  final double bowing;

  /// How far the line runs past a square corner (and a framed loop past its
  /// start): 0 meeting exactly, 1 the look's, 2 twice as far. A round
  /// part's circle keeps its own short run past its start.
  final double overshoot;

  /// How a second pass marks emphasis.
  final SketchSecondPass secondPass;

  /// How hatching fills a patch.
  final SketchHatch hatch;

  /// Whether the focus scribble and a pencil tick draw on from their start;
  /// when not, they appear whole (Reduce Motion stills them either way).
  final bool drawOn;

  /// Whether a new page travels up as it settles; when not, it fades
  /// through the paper alone.
  final bool pageTravel;

  /// Whether a dialog turns a hair as it is laid down; when not, it only
  /// settles.
  final bool tilt;

  /// [wobble], as the pencil draws with it.
  double get line => wobble;

  /// [overshoot], as the pencil draws with it.
  double get past => overshoot;

  /// The preset these effects are, or null when a knob has moved.
  String? get presetName {
    for (final MapEntry(:key, :value) in presets.entries) {
      if (value == this) return key;
    }
    return null;
  }

  /// These effects with the knobs given.
  SketchEffects copyWith({
    double? wobble,
    double? bowing,
    double? overshoot,
    SketchSecondPass? secondPass,
    SketchHatch? hatch,
    bool? drawOn,
    bool? pageTravel,
    bool? tilt,
  }) => SketchEffects(
    wobble: wobble ?? this.wobble,
    bowing: bowing ?? this.bowing,
    overshoot: overshoot ?? this.overshoot,
    secondPass: secondPass ?? this.secondPass,
    hatch: hatch ?? this.hatch,
    drawOn: drawOn ?? this.drawOn,
    pageTravel: pageTravel ?? this.pageTravel,
    tilt: tilt ?? this.tilt,
  );

  /// Between [a] and [b] at [t]: the wobble, the bowing, the overshoot and
  /// the hatch's numbers run between them; each other knob is [a]'s to the
  /// middle, then [b]'s.
  static SketchEffects lerp(SketchEffects a, SketchEffects b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final near = t < 0.5 ? a : b;
    return near.copyWith(
      wobble: a.wobble + (b.wobble - a.wobble) * t,
      bowing: a.bowing + (b.bowing - a.bowing) * t,
      overshoot: a.overshoot + (b.overshoot - a.overshoot) * t,
      hatch: SketchHatch.lerp(a.hatch, b.hatch, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchEffects &&
      other.wobble == wobble &&
      other.bowing == bowing &&
      other.overshoot == overshoot &&
      other.secondPass == secondPass &&
      other.hatch == hatch &&
      other.drawOn == drawOn &&
      other.pageTravel == pageTravel &&
      other.tilt == tilt;

  @override
  int get hashCode => Object.hash(
    wobble,
    bowing,
    overshoot,
    secondPass,
    hatch,
    drawOn,
    pageTravel,
    tilt,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('wobble', wobble, defaultValue: 1))
      ..add(DoubleProperty('bowing', bowing, defaultValue: 0))
      ..add(DoubleProperty('overshoot', overshoot, defaultValue: 1))
      ..add(
        EnumProperty<SketchSecondPass>(
          'secondPass',
          secondPass,
          defaultValue: SketchSecondPass.apart,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchHatch>(
          'hatch',
          hatch,
          defaultValue: SketchHatch.dense,
        ),
      )
      ..add(FlagProperty('drawOn', value: drawOn, ifFalse: 'no draw-on'))
      ..add(FlagProperty('pageTravel', value: pageTravel, ifFalse: 'no travel'))
      ..add(FlagProperty('tilt', value: tilt, ifFalse: 'no tilt'));
  }
}
