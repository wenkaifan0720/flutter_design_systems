import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';

import 'glass.dart' show Glass, GlassScope;
import 'group.dart' show GlassGroup;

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

/// Settings for the glass in [child]: how it looks and moves ([style]), how tinted it is ([tintAmount]), and whether it is glass at all
/// ([glass]). Each one that is null is as around it.
///
/// It starts no page, so it can go round one button, a bar or a whole screen: the glass in it still sees all of the page around it. Where
/// one is inside another, the inner one goes first for what it sets. In a [GlassGroup] glass flows together only with glass of the same
/// settings, as clear glass stands apart from regular glass; the glass of one union ([Glass.union]) takes the first one's, as it takes its
/// shape and tint.
///
/// What somebody has set in their system goes first: with Reduce Transparency glass is as Apple draws it then, whatever is set here; with
/// Increase Contrast it has more contrast; with Reduce Motion it moves as little as all glass does.
///
/// ```dart
/// GlassSettings(
///   glass: false,
///   child: GlassTabBar(index: tab, onChanged: choose, tabs: tabs),
/// )
/// ```
class GlassSettings extends StatelessWidget {
  /// Creates the settings for [child].
  const GlassSettings({
    super.key,
    this.style,
    this.tintAmount,
    this.glass,
    required this.child,
  }) : assert(tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)),
       _pageAmount = false;

  /// Those a [GlassScope] hands to the glass on its page: [style], and, where [pageAmount], that the glass takes its tint amount from that
  /// page, as the scope gives it one.
  @internal
  const GlassSettings.page({
    super.key,
    this.style,
    required bool pageAmount,
    required this.child,
  }) : tintAmount = null,
       glass = null,
       _pageAmount = pageAmount;

  /// How the glass in it looks and moves.
  ///
  /// Glass in another style than the rest of its page takes no picture of the page of its own: all glass on a page shares the same, and
  /// it is larger where a style frosts more.
  final GlassStyle? style;

  /// How tinted the glass in it is, from -1 to 1, as [GlassScope.tintAmount] has it.
  final double? tintAmount;

  /// Whether the parts in it are glass. When false every part has the colours of glass with Reduce Transparency, opaque: nothing of the
  /// page shows through it, it takes no picture of the page and costs less to draw, and its chosen place and its press are as on glass.
  /// A button in a bar or in a sidebar's head, a menu's too, has no background, as Apple's `hidesSharedBackground` leaves it; one in a
  /// colour of its own keeps that, flat and as deep as its sign needs to be read on it. A sidebar keeps a grey of its own beside the page.
  /// Apple's nearest for glass of an app's own is `Glass.identity`, which draws nothing.
  final bool? glass;

  /// Where the glass is.
  final Widget child;

  final bool _pageAmount;

  @override
  Widget build(BuildContext context) {
    final around = context.dependOnInheritedWidgetOfExactType<_Settings>();
    return _Settings(
      style: style ?? around?.style,
      amount: _pageAmount ? null : tintAmount ?? around?.amount,
      glass: glass ?? around?.glass ?? true,
      child: child,
    );
  }
}

class _Settings extends InheritedWidget {
  const _Settings({
    required this.style,
    required this.amount,
    required this.glass,
    required super.child,
  });

  final GlassStyle? style;

  // Set by a GlassSettings nearer than the page's own amount; null where the glass takes its page's.
  final double? amount;

  final bool glass;

  @override
  bool updateShouldNotify(_Settings old) =>
      old.style != style || old.amount != amount || old.glass != glass;
}

/// The style of the glass at [context]: as its [GlassSettings] or its page has it, or [GlassStyle.standard].
GlassStyle pageStyle(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Settings>()?.style ??
    GlassStyle.standard;

/// How tinted the glass at [context] is where a [GlassSettings] nearer than its page says so; null where it is as the page has it.
double? settingsAmount(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Settings>()?.amount;

/// Whether the parts at [context] are glass ([GlassSettings.glass]).
bool isGlass(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Settings>()?.glass ?? true;
