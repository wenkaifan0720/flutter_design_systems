import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How glass moves under a finger: how quickly what moves on it settles, how far it swings past its place, how far glass stretches and
/// clings to glass near it, and how much it grows.
///
/// [GlassFeel.standard] moves as Apple's glass does. Whatever the feel, a pane never moves further than Apple's does under a finger: a feel
/// shows in what moves on glass, as a tab bar's lens or a switch's knob, and between pieces of glass that meet. With 0 [growth] and 0
/// [stickiness] glass is hard: it keeps its place and size under a finger and answers it with light alone. With Reduce Motion every feel
/// moves as the standard one does.
@immutable
class GlassFeel {
  /// Creates a feel. The defaults are Apple's.
  const GlassFeel({
    this.rigidity = 1,
    this.bounciness = 1,
    this.stickiness = 1,
    this.growth = 1,
  }) : assert(rigidity > 0),
       assert(bounciness >= 0),
       assert(stickiness >= 0),
       assert(growth >= 0);

  /// How quickly what moves on glass settles: its springs run this many times as fast as Apple's. Below 1 it only rises and sinks more
  /// slowly: it never follows a finger later.
  final double rigidity;

  /// How far what moves on glass swings past its place: 0 never, 1 as Apple's, more a little further.
  final double bounciness;

  /// How far glass stretches after a finger, gives past its ends and flows into glass near it in a [GlassGroup]: 0 never, 1 as Apple's.
  /// Above 1, glass that has flowed together and is pulled apart keeps a thread between it for a while.
  final double stickiness;

  /// How much glass grows under a finger: 0 not at all, 1 as Apple's. Above 1 only a lens or a knob grows more.
  final double growth;

  /// Apple's.
  static const standard = GlassFeel();

  /// [spring] with this feel: for motion of your own that should move as the glass does.
  SpringDescription spring(SpringDescription spring) {
    if (this == standard) return spring;
    final rate = math.sqrt(spring.stiffness / spring.mass),
        ratio =
            spring.damping / (2 * math.sqrt(spring.stiffness * spring.mass));
    final stiffness = spring.mass * math.pow(rate * rigidity, 2);
    return SpringDescription(
      mass: spring.mass,
      stiffness: stiffness,
      damping: 2 * damping(ratio) * math.sqrt(stiffness * spring.mass),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassFeel &&
      other.rigidity == rigidity &&
      other.bounciness == bounciness &&
      other.stickiness == stickiness &&
      other.growth == growth;

  @override
  int get hashCode => Object.hash(rigidity, bounciness, stickiness, growth);
}

/// How a [GlassFeel] changes a spring. Not exported.
extension FeelSprings on GlassFeel {
  /// A damping ratio with this [GlassFeel.bounciness]: unchanged at 1, a little past critical at 0, and divided by it above 1. Never
  /// critical itself, where a spring's two ways of settling meet.
  double damping(double ratio) {
    final felt = bounciness >= 1
        ? math.max(ratio / bounciness, .08)
        : ratio + (1 - bounciness) * (math.max(ratio, 1.02) - ratio);
    return (felt - 1).abs() < 2e-3 ? 1.002 : felt;
  }

  /// A spring of radians per second and a share of critical damping, with this feel.
  ({double rate, double damping}) rated(
    ({double rate, double damping}) spring,
  ) => this == GlassFeel.standard
      ? spring
      : (rate: spring.rate * rigidity, damping: damping(spring.damping));
}

/// How glass lets the page through, frosts it, bends it and catches the light. The defaults are Apple's glass.
///
/// With Reduce Transparency or Increase Contrast glass is drawn as Apple draws it for those settings: none of these apply then.
@immutable
class GlassOptics {
  /// Creates optics. The defaults are Apple's.
  const GlassOptics({
    this.clarity = 0,
    this.frost = 1,
    this.thickness = 1,
    this.rimLight = 1,
    this.shadow = 1,
    this.milk = 0,
    this.rimSoftness = 0,
    this.rimFilm = 0,
  }) : assert(clarity >= -1 && clarity <= 1),
       assert(frost >= 0 && frost <= 2),
       assert(thickness >= 0 && thickness <= 3),
       assert(rimLight >= 0),
       assert(shadow >= 0),
       assert(milk >= 0 && milk <= 1),
       assert(rimSoftness >= 0 && rimSoftness <= 1),
       assert(rimFilm >= 0 && rimFilm <= 1);

  /// How much of the page shows through glass that no words are read on, from -1 to 1: 1 as through a window, 0 as through Apple's glass,
  /// -1 hidden behind the glass's own tone. Glass that words are read on, a bar's, a button's, a menu's or a sidebar's, keeps Apple's tone,
  /// so that it stands apart from the page as Apple's does.
  final double clarity;

  /// How blurred the page behind is, from 0 to 2: 0 sharp, 1 as behind Apple's glass, 2 only its colours. Under words the page is frosted
  /// at least as behind Apple's glass, so that its own words never read behind them (our own rule): a style's frost shows around them, in
  /// the rim and on glass without words. Below .25 it is frosted so along the whole of a bar or a button that words or symbols lie on, so
  /// that the print under its ends never shows there bent; only glass without them shows the page sharp.
  final double frost;

  /// How strongly the rim bends the page behind it, from 0 to 3: 0 not at all, 1 as Apple's glass does. Thicker glass also bends it over a
  /// wider rim.
  final double thickness;

  /// How bright the light along the rim is: 0 none, 1 as on Apple's glass.
  final double rimLight;

  /// How dark its shadow is: 0 none, 1 as Apple's glass casts.
  final double shadow;

  /// How milky the glass is, from 0 to 1: 0 as Apple's, 1 one even tone of its own, light by day and dark by night, whatever lies behind.
  final double milk;

  /// How soft the light along the rim is, from 0 to 1: 0 a fine bright line, as on Apple's glass, 1 a soft glow without one.
  final double rimSoftness;

  /// How strongly the colours of a thin film show in the light along the rim while the glass is touched or moves, from 0 (not at all) to 1.
  /// Never at rest, and never on a large pane.
  final double rimFilm;

  /// Apple's.
  static const standard = GlassOptics();

  @override
  bool operator ==(Object other) =>
      other is GlassOptics &&
      other.clarity == clarity &&
      other.frost == frost &&
      other.thickness == thickness &&
      other.rimLight == rimLight &&
      other.shadow == shadow &&
      other.milk == milk &&
      other.rimSoftness == rimSoftness &&
      other.rimFilm == rimFilm;

  @override
  int get hashCode => Object.hash(
    clarity,
    frost,
    thickness,
    rimLight,
    shadow,
    milk,
    rimSoftness,
    rimFilm,
  );
}

/// The optics of a bar's glass that words are read on, as a sidebar growing out of it starts from (see GlassFromBar): Apple's tone; and on
/// a style that shows the page sharp, frosted along it as under its words, as pane.glsl calms such a bar (see [GlassOptics.frost]). Not
/// exported.
GlassOptics barOptics(GlassOptics o) {
  final sharp = (1 - 2 * o.frost).clamp(0.0, 1.0),
      k = ((sharp - .5) / .5).clamp(0.0, 1.0),
      along = k * k * (3 - 2 * k);
  return GlassOptics(
    frost: o.frost + (1 - o.frost) * along,
    thickness: o.thickness,
    rimLight: o.rimLight,
    shadow: o.shadow,
    milk: o.milk,
    rimSoftness: o.rimSoftness,
    rimFilm: o.rimFilm,
  );
}

/// How all glass of an app looks and moves: how it lets the page through, frosts and bends it and catches the light ([optics]), and how it
/// moves under a finger ([feel]). A style has no colour of its own: an app colours glass by its accent, and a part by its own tint.
///
/// [GlassStyle.standard] is Apple's glass and the default. The others are this package's own, each after a material of the real world:
/// [ice] and [soapBubble]. A style is chosen for a whole app:
///
/// ```dart
/// GlassApp(style: GlassStyle.ice, home: const Home())
/// ```
///
/// or made from optics and a feel:
///
/// ```dart
/// const lens = GlassStyle(
///   optics: GlassOptics(frost: .4, thickness: 2),
///   feel: GlassFeel(bounciness: 0),
/// );
/// ```
///
/// Words on glass read at 4.5:1 or better in every style. With Reduce Transparency or Increase Contrast glass is drawn as Apple draws it for
/// those settings; with Reduce Motion every style moves as the standard one does.
@immutable
class GlassStyle {
  /// Creates a style. The defaults are Apple's.
  const GlassStyle({
    this.optics = GlassOptics.standard,
    this.feel = GlassFeel.standard,
  });

  /// How the glass lets the page through, frosts it, bends it and catches the light.
  final GlassOptics optics;

  /// How the glass moves under a finger.
  final GlassFeel feel;

  /// Apple's glass, as it looks and moves.
  static const standard = GlassStyle();

  /// Ice: milky and matt, in an even tone of its own, light by day and grey by night: nothing behind it keeps an edge. Its rim is a soft
  /// glow. Hard: it keeps its place and size under a finger and answers it with light.
  static const ice = GlassStyle(
    optics: GlassOptics(
      frost: 2,
      thickness: .4,
      rimLight: .75,
      shadow: .8,
      milk: .6,
      rimSoftness: .8,
    ),
    feel: GlassFeel(rigidity: 1.4, bounciness: 0, stickiness: 0, growth: 0),
  );

  /// Soap bubble: thin and clear, hardly bending the page, calm under its words. While it is pressed a thin film's colours show in the
  /// light along its rim, as on a bubble. Light: it swings a breath past its place, once, and clings a little to glass near it.
  static const soapBubble = GlassStyle(
    optics: GlassOptics(
      clarity: .3,
      frost: .45,
      thickness: .25,
      shadow: .2,
      rimFilm: 1,
    ),
    feel: GlassFeel(bounciness: 1.05, stickiness: 1.1),
  );

  @override
  bool operator ==(Object other) =>
      other is GlassStyle && other.optics == optics && other.feel == feel;

  @override
  int get hashCode => Object.hash(optics, feel);
}

/// Hands [style] to the glass in [child].
class GlassStyleScope extends InheritedWidget {
  /// Creates a scope.
  const GlassStyleScope({super.key, required this.style, required super.child});

  /// The style of the glass inside.
  final GlassStyle style;

  @override
  bool updateShouldNotify(GlassStyleScope oldWidget) =>
      style != oldWidget.style;
}

/// The style of the glass at [context]: its page's, or [GlassStyle.standard].
GlassStyle pageStyle(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<GlassStyleScope>()?.style ??
    GlassStyle.standard;
