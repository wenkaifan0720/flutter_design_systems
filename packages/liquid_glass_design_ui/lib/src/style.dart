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
    this.dispersion = 0,
    this.rimLight = 1,
    this.iridescence = 0,
    this.shadow = 1,
  }) : assert(clarity >= -1 && clarity <= 1),
       assert(frost >= 0 && frost <= 2),
       assert(thickness >= 0 && thickness <= 3),
       assert(dispersion >= 0 && dispersion <= 1),
       assert(rimLight >= 0),
       assert(iridescence >= 0 && iridescence <= 1),
       assert(shadow >= 0);

  /// How much of the page shows through, from -1 to 1: 1 as through a window, 0 as through Apple's glass, -1 hidden behind the glass's own
  /// tone.
  final double clarity;

  /// How blurred the page behind is, from 0 to 2: 0 sharp, 1 as behind Apple's glass, 2 only its colours. Bars with words on them are
  /// frosted at least as much as Apple's, so that text behind doesn't run into their words.
  final double frost;

  /// How strongly the rim bends the page behind it, from 0 to 3: 0 not at all, 1 as Apple's glass does. Thicker glass also bends it over a
  /// wider rim.
  final double thickness;

  /// How far colours part where the rim bends the edges of what lies behind, as in a prism, from 0 (not at all) to 1.
  final double dispersion;

  /// How bright the light along the rim is: 0 none, 1 as on Apple's glass.
  final double rimLight;

  /// How strongly the colours of a thin film show, as on a soap bubble, from 0 (not at all) to 1: faint, several at once, drifting as the
  /// glass moves.
  final double iridescence;

  /// How dark its shadow is: 0 none, 1 as Apple's glass casts.
  final double shadow;

  /// Apple's.
  static const standard = GlassOptics();

  @override
  bool operator ==(Object other) =>
      other is GlassOptics &&
      other.clarity == clarity &&
      other.frost == frost &&
      other.thickness == thickness &&
      other.dispersion == dispersion &&
      other.rimLight == rimLight &&
      other.iridescence == iridescence &&
      other.shadow == shadow;

  @override
  int get hashCode => Object.hash(
    clarity,
    frost,
    thickness,
    dispersion,
    rimLight,
    iridescence,
    shadow,
  );
}

/// How all glass of an app looks and moves: how it lets the page through, frosts and bends it and catches the light ([optics]), and how it
/// moves under a finger ([feel]). A style has no colour of its own: an app colours glass by its accent, and a part by its own tint.
///
/// [GlassStyle.standard] is Apple's glass and the default. The others are this package's own, each after a glass of the real world: [ice],
/// [soapBubble] and [crystal]. A style is chosen for a whole app:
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

  /// Ice: frosted the most, bending the page little, with a bright edge. Hard: it keeps its place and size under a finger and answers it
  /// with light.
  static const ice = GlassStyle(
    optics: GlassOptics(
      clarity: -.25,
      frost: 2,
      thickness: .5,
      rimLight: 1.6,
      shadow: .8,
    ),
    feel: GlassFeel(rigidity: 1.4, bounciness: 0, stickiness: 0, growth: 0),
  );

  /// Soap bubble: a clear film in faint colours that drift as it moves, hardly bending the page. Light: it swings a breath past its place,
  /// once, and clings a little to glass near it.
  static const soapBubble = GlassStyle(
    optics: GlassOptics(
      frost: .6,
      thickness: .3,
      rimLight: .8,
      iridescence: 1,
      shadow: .25,
    ),
    feel: GlassFeel(bounciness: 1.05, stickiness: 1.1),
  );

  /// Crystal: clear and nearly sharp, bending the page strongly at its rim, where the colours of what lies behind part as in a prism. Hard:
  /// it keeps its place and size under a finger and answers it with light.
  static const crystal = GlassStyle(
    optics: GlassOptics(frost: .1, thickness: 2.6, dispersion: 1),
    feel: GlassFeel(rigidity: 1.5, bounciness: 0, stickiness: 0, growth: 0),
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

/// [style] for a bar that words lie on: frosted at least as Apple's glass is, so that text behind it doesn't run into its words (our own
/// rule). Other glass keeps the style's frost.
GlassStyle barStyle(GlassStyle style) {
  final o = style.optics;
  if (o.frost >= 1) return style;
  return GlassStyle(
    feel: style.feel,
    optics: GlassOptics(
      clarity: o.clarity,
      thickness: o.thickness,
      dispersion: o.dispersion,
      rimLight: o.rimLight,
      iridescence: o.iridescence,
      shadow: o.shadow,
    ),
  );
}

/// Gives the glass in [child], a bar, [barStyle] of the page's style where [words] lie on it.
class BarFrost extends StatelessWidget {
  /// Creates the frost of a bar.
  const BarFrost({super.key, this.words = true, required this.child});

  /// Whether words lie on the bar.
  final bool words;

  /// The bar.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = pageStyle(context);
    return GlassStyleScope(
      style: words ? barStyle(style) : style,
      child: child,
    );
  }
}
