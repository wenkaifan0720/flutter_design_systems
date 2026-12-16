import 'package:flutter/foundation.dart';

/// How chrome is polished.
///
/// {@category Theme}
enum StreamlineFinish {
  /// A mirror with every change of tone eased: sky, a soft horizon, the dark
  /// ground and one warm bounce. Streamline's own.
  mirror,

  /// Satin polish: a light top easing to mid grey, a quiet bounce.
  satin,

  /// Brushed metal: the simplest ramp, almost flat.
  brushed,
}

/// How strongly Streamline's materials answer the light and the pointer.
///
/// Four presets run from [vivid] to [plain]; every knob can be set on its own.
/// Text stays solid in every preset, and the contrast floor (4.5:1 for text,
/// 3:1 for marks) holds at every pointer position.
///
/// {@category Theme}
@immutable
class StreamlineEffects with Diagnosticable {
  /// Every knob given explicitly; the defaults are [standard]'s.
  const StreamlineEffects({
    this.finish = StreamlineFinish.mirror,
    this.reflection = 0.5,
    this.glossReflection = 1 / 6,
    this.ornament = true,
    this.lampGlow = 1,
  }) : assert(reflection >= 0 && reflection <= 1),
       assert(glossReflection >= 0 && glossReflection <= 1),
       assert(lampGlow >= 0 && lampGlow <= 1);

  /// A brighter reflection under the pointer.
  static const StreamlineEffects vivid = StreamlineEffects(
    reflection: 0.75,
    glossReflection: 0.25,
  );

  /// Streamline's default.
  static const StreamlineEffects standard = StreamlineEffects();

  /// Satin chrome, a fainter reflection, a softer lamp.
  static const StreamlineEffects quiet = StreamlineEffects(
    finish: StreamlineFinish.satin,
    reflection: 1 / 3,
    glossReflection: 1 / 9,
    lampGlow: 0.6,
  );

  /// Brushed chrome, no reflection under the pointer, no ornament. Focus still
  /// shows: the lamp lights the gap round the part.
  static const StreamlineEffects plain = StreamlineEffects(
    finish: StreamlineFinish.brushed,
    reflection: 0,
    glossReflection: 0,
    ornament: false,
    lampGlow: 0.3,
  );

  /// How chrome is polished.
  final StreamlineFinish finish;

  /// The lamp's reflection in chrome under a mouse pointer, 0 for none.
  ///
  /// One upright streak stands exactly under the pointer and follows it; it
  /// fades in within 80 ms and out within 150 ms, and is never there at rest.
  /// By Space night it is half as strong, since cream on navy shows far more
  /// than white on silver.
  final double reflection;

  /// The same reflection in glossy catalin and enamel and in a window's glass,
  /// 0 for none.
  ///
  /// On a key or a row it shows as much by Space night as by day, and a little
  /// more on a small key than on a large one; on flat enamel it is round. A
  /// window's glass keeps it faint, behind what is written there.
  final double glossReflection;

  /// Speed lines, halftone, portholes and sparkles on large
  /// surfaces (pages, hero cards, bars). Parts never carry ornament.
  final bool ornament;

  /// How far a lit lamp's light spills past a part (focus, lit legends),
  /// 0 to 1. The lit gap round a focused part always shows.
  final double lampGlow;

  /// A copy with the given knobs replaced.
  StreamlineEffects copyWith({
    StreamlineFinish? finish,
    double? reflection,
    double? glossReflection,
    bool? ornament,
    double? lampGlow,
  }) => StreamlineEffects(
    finish: finish ?? this.finish,
    reflection: reflection ?? this.reflection,
    glossReflection: glossReflection ?? this.glossReflection,
    ornament: ornament ?? this.ornament,
    lampGlow: lampGlow ?? this.lampGlow,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineEffects &&
      other.finish == finish &&
      other.reflection == reflection &&
      other.glossReflection == glossReflection &&
      other.ornament == ornament &&
      other.lampGlow == lampGlow;

  @override
  int get hashCode =>
      Object.hash(finish, reflection, glossReflection, ornament, lampGlow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StreamlineFinish>('finish', finish))
      ..add(DoubleProperty('reflection', reflection))
      ..add(DoubleProperty('glossReflection', glossReflection))
      ..add(FlagProperty('ornament', value: ornament, ifFalse: 'no ornament'))
      ..add(DoubleProperty('lampGlow', lampGlow));
  }
}
