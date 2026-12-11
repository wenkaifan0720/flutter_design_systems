import '../theme.dart';

/// How long a press takes: it lands in half of [FrostedMotion.fast] (about
/// 60 ms), so the face sinks almost under the finger, and a release eases out
/// over [FrostedMotion.base]. [FrostedMotion.still] stills both. Plumbing of
/// the components.
Duration frostedPressTiming(FrostedMotion motion, {required bool pressed}) =>
    pressed ? motion.fast ~/ 2 : motion.base;
