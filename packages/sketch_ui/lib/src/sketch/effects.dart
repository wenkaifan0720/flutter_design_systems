/// Sketch's effects: the decorative layers an app may turn down, never the
/// look itself. [SketchEffects.full] (the default) is the look as drawn;
/// [SketchEffects.quiet] keeps the hand with the loud layers off;
/// [SketchEffects.plain] is the identity core alone. Whatever the effects,
/// a part keeps a fine steady line on a regular shape, paper and ink
/// surfaces, its handwritten labels apart from the reading text, and every
/// law: words at 4.5:1, marks at 3:1, the 40 dp touch floor, symmetric
/// shapes, nothing behind words, focus inside the look's material, and
/// mirroring right to left.
library;

import 'package:flutter/foundation.dart';

/// How a second pass of the line marks emphasis (a chosen part, an error,
/// a field's focus after a key).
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

/// How hatching fills a patch (a status tag's band, an on switch's track,
/// the keyboard's focus inside a small control).
enum SketchHatch {
  /// Pencil strokes 3.6 apart: the look's.
  dense,

  /// Strokes twice as far apart.
  sparse,

  /// A flat tint of the hatch's ink, no strokes.
  flat,
}

/// The decorative layers of [SketchThemeData], each its own knob: how much
/// the line [wobble]s and [overshoot]s past corners, the [secondPass] of
/// emphasis, the [hatch]ing, the focus scribble's [drawOn], the page's
/// [pageTravel] and the dialog's [tilt]. Start from a preset and change
/// what the app needs: SketchEffects.quiet.copyWith(hatch: SketchHatch.dense).
///
/// ```dart
/// SketchThemeData.light().copyWith(effects: SketchEffects.quiet)
/// ```
@immutable
class SketchEffects with Diagnosticable {
  /// Each layer given; the look's (= [full]) by default.
  const SketchEffects({
    this.wobble = 1,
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

  /// The identity core alone: a steady line at [leastWobble], square
  /// corners met exactly, one line (heavier for emphasis), flat tints, and
  /// still motion.
  static const SketchEffects plain = SketchEffects(
    wobble: leastWobble,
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

  /// The least a line wobbles, as a share of the look's: under it a line
  /// would be a ruler's, and the look gone. A [wobble] below it draws at it.
  static const double leastWobble = 0.3;

  /// How much the line wobbles, [leastWobble] to 1 (the look's).
  final double wobble;

  /// How far the line runs past a square corner (and a loop past its
  /// start), 0 (meeting exactly) to 1 (the look's).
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

  /// [wobble] held to [leastWobble] and 1: what the pencil draws with.
  double get line => wobble.clamp(leastWobble, 1.0);

  /// [overshoot] held to 0 and 1.
  double get past => overshoot.clamp(0.0, 1.0);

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
    double? overshoot,
    SketchSecondPass? secondPass,
    SketchHatch? hatch,
    bool? drawOn,
    bool? pageTravel,
    bool? tilt,
  }) => SketchEffects(
    wobble: wobble ?? this.wobble,
    overshoot: overshoot ?? this.overshoot,
    secondPass: secondPass ?? this.secondPass,
    hatch: hatch ?? this.hatch,
    drawOn: drawOn ?? this.drawOn,
    pageTravel: pageTravel ?? this.pageTravel,
    tilt: tilt ?? this.tilt,
  );

  /// Between [a] and [b] at [t]: the wobble and the overshoot run between
  /// them; each other knob is [a]'s to the middle, then [b]'s.
  static SketchEffects lerp(SketchEffects a, SketchEffects b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final near = t < 0.5 ? a : b;
    return near.copyWith(
      wobble: a.wobble + (b.wobble - a.wobble) * t,
      overshoot: a.overshoot + (b.overshoot - a.overshoot) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchEffects &&
      other.wobble == wobble &&
      other.overshoot == overshoot &&
      other.secondPass == secondPass &&
      other.hatch == hatch &&
      other.drawOn == drawOn &&
      other.pageTravel == pageTravel &&
      other.tilt == tilt;

  @override
  int get hashCode => Object.hash(
    wobble,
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
      ..add(DoubleProperty('overshoot', overshoot, defaultValue: 1))
      ..add(
        EnumProperty<SketchSecondPass>(
          'secondPass',
          secondPass,
          defaultValue: SketchSecondPass.apart,
        ),
      )
      ..add(
        EnumProperty<SketchHatch>(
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
