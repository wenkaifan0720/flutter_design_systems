import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing, RawPalette;

import 'glass.dart';
import 'page.dart' show OneFrame;
import 'tones.dart';

/// How words on glass stand against it.
///
/// Words in the [primary] tone are in full ink: black on light glass, white on dark. The [secondary] and [tertiary] tones are not colours of
/// their own: they are a fixed step darker (light glass) or lighter (dark glass) than whatever the glass shows under each letter, so they keep
/// the same contrast with it over a white page, a dark one or a photograph. With more contrast the step is larger; with reduced transparency
/// the glass is nearly opaque and the step is the usual one.
///
/// Off glass they are the platform's plain grey labels. Give words a tone with [DefaultGlassTextTone].
enum GlassTextTone {
  /// Full ink, for what is read first: titles, names, the words of a button.
  primary,

  /// For what is read next: a subtitle, a value, a caption, a message under a title, words that stand in for what is to be typed.
  secondary,

  /// For what is read last: a hint, a note, a footer.
  tertiary,
}

/// Gives the words under it a [GlassTextTone].
///
/// Put it on the glass, over the words that take the tone. They keep their size, weight and font; a colour set on the words themselves is set
/// aside, since the tone is a step from the glass and not a colour. An [Icon] beside them gets a grey as strong as the tone, unless it has a
/// colour of its own.
///
/// ```dart
/// Glass(
///   shape: const GlassShape.rounded(20),
///   child: Column(
///     children: [
///       const Text('Lisbon'),
///       DefaultGlassTextTone(tone: GlassTextTone.secondary, child: const Text('Sunny, 24°')),
///     ],
///   ),
/// )
/// ```
///
/// To fade toned words in or out, change [opacity]. An [Opacity] or a [FadeTransition] around them draws them apart from the glass while it
/// runs, so that they show as a flat grey until it ends.
class DefaultGlassTextTone extends StatelessWidget {
  /// Gives [child]'s words the [tone].
  const DefaultGlassTextTone({
    super.key,
    required this.tone,
    this.opacity = 1,
    required this.child,
  });

  /// The tone of the words.
  final GlassTextTone tone;

  /// How much of the tone there is, from 0 (none: the words don't show) to 1.
  final double opacity;

  /// What holds the words.
  final Widget child;

  @override
  Widget build(BuildContext context) => SoftGlassTextTone(
    tone: tone,
    opacity: opacity,
    icons: true,
    child: child,
  );
}

/// A [DefaultGlassTextTone] whose words can also be blurred, by [blur] points, while they come or go. Not exported.
class SoftGlassTextTone extends StatelessWidget {
  /// Gives [child]'s words the [tone].
  const SoftGlassTextTone({
    super.key,
    required this.tone,
    this.opacity = 1,
    this.blur = 0,
    this.ground,
    this.icons = false,
    this.reads = false,
    required this.child,
  });

  /// Whether the tone is as with more contrast, at least 4.5 to 1 on the glass, for words that have to be read before one answers.
  final bool reads;

  /// The tone of the words.
  final GlassTextTone tone;

  /// How much of the tone there is.
  final double opacity;

  /// How blurred they are.
  final double blur;

  /// The opaque colour under them, where it is known; see [glassStepPaint].
  final Color? ground;

  /// Whether icons get a colour as strong as the tone.
  final bool icons;

  /// What holds the words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final way = WordsWay.of(context);
    return way == null || GlassWords.of(context) == null || ground != null
        ? _build(context, opacity, blur)
        : ValueListenableBuilder(
            valueListenable: way,
            builder: (context, now, _) => _build(
              context,
              opacity * now.clear,
              blur + now.blur,
              itself: true,
            ),
          );
  }

  // With [itself] the words fade by themselves, as a step from the glass does, and not in a layer.
  Widget _build(
    BuildContext context,
    double opacity,
    double blur, {
    bool itself = false,
  }) {
    final words = GlassWords.of(context);
    return TonesChange(
      brightness: words?.brightness,
      builder: (context, dark, strong) => Toned(
        on: words != null && ground == null,
        itself: itself,
        child: DefaultTextStyle.merge(
          style: glassTextStyle(
            tone,
            dark,
            reads ? 1 : strong,
            opacity: opacity,
            blur: blur,
            ground: ground,
            onGlass: words != null,
            ink: words == null ? pageInk(context) : fullInk,
          ),
          child: !icons
              ? child
              : IconTheme.merge(
                  // An icon theme holds a colour and no paint: the label's, which over plain glass comes to the same step.
                  data: IconThemeData(
                    color: glassTextStyle(
                      tone,
                      dark,
                      strong,
                      opacity: opacity,
                      onGlass: false,
                      ink: words == null ? pageInk(context) : fullInk,
                    ).color,
                  ),
                  child: child,
                ),
        ),
      ),
    );
  }
}

/// How clear and how blurred what it holds is on its way, for the toned words in it: they stay on the glass, and fade and blur by themselves.
/// Not exported.
class WordsWay extends InheritedWidget {
  /// Tells it to [child].
  const WordsWay({super.key, required this.now, required super.child});

  /// How clear it is, 0 to 1, and how blurred, in points.
  final ValueListenable<({double clear, double blur})> now;

  /// The one round [context], if any.
  static ValueListenable<({double clear, double blur})>? of(
    BuildContext context,
  ) => context.dependOnInheritedWidgetOfExactType<WordsWay>()?.now;

  @override
  bool updateShouldNotify(WordsWay old) => old.now != now;
}

/// Marks what lies on a glass, with the glass's own light or dark.
class GlassWords extends InheritedWidget {
  /// Marks [child] as lying on glass.
  const GlassWords({
    super.key,
    this.brightness,
    this.panel = false,
    required super.child,
  });

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// Whether the glass is a large pane of a style's material (see GlassPanel): words on it are as light or dark as [brightness] says, and
  /// take the tones Apple keeps for more contrast, which read well (our own rule).
  final bool panel;

  /// The glass [context] lies on, if any.
  static GlassWords? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassWords>();

  @override
  bool updateShouldNotify(GlassWords old) =>
      old.brightness != brightness || old.panel != panel;
}

// The steps from the glass, in levels of 255: light, dark, light with more contrast, dark with more contrast (words' cores against the glass
// beside them over 18 flat pages and three photographs, regular and clear glass alike, each channel on its own and stopping at 0 and 255; the
// same steps as without the setting). With more contrast both go to 137 and 117, past Apple's (132 and 108, 106 and 83 for the third): the least
// that keeps words readable on light glass of any grey from 200 to 255 and dark glass of any from 0 to 70.
const _secondStep = (-102.0, 77.0, -137.0, 117.0),
    _thirdStep = (-76.0, 51.0, -137.0, 117.0);

// Off glass: the plain labels.
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
const _third = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

/// The style of words in [tone] between light (0) and dark (1) and plain and more contrast (0 to 1), [opacity] of the way there. On glass
/// they can be blurred by [blur] points. Primary words are in the [ink].
///
/// On glass a step is drawn as a difference from what lies under the words where it darkens and added to it where it lightens, so that in
/// between the two it goes through no step at all, as a cross-fade of the two does. Words drawn on their own layer above the glass (under an
/// [Opacity], say) lose the glass and show as a flat grey.
TextStyle glassTextStyle(
  GlassTextTone tone,
  double dark,
  double strong, {
  double opacity = 1,
  double blur = 0,
  Color? ground,
  bool onGlass = true,
  Tones ink = fullInk,
}) {
  final steps = switch (tone) {
    GlassTextTone.primary => null,
    GlassTextTone.secondary => _secondStep,
    GlassTextTone.tertiary => _thirdStep,
  };
  if (steps == null || !onGlass) {
    final color = switch (tone) {
      GlassTextTone.primary => ink,
      GlassTextTone.secondary => _second,
      GlassTextTone.tertiary => _third,
    }.at(dark, strong);
    return TextStyle(
      color: color.withValues(alpha: color.a * opacity.clamp(0, 1)),
    );
  }
  return TextStyle(
    foreground: glassStepPaint(
      steps,
      dark,
      strong,
      opacity: opacity,
      blur: blur,
      ground: ground,
    ),
  );
}

/// Paints a step of [steps] (light, dark, light and dark with more contrast) from what lies under it; see [glassTextStyle].
///
/// To darken what lies under it by a step the renderer needs a copy of the screen, in every frame, which takes a phone longer than all the
/// rest of a long list. Where what lies there is one opaque colour, [ground], a darker step is painted in the colour it comes to instead.
Paint glassStepPaint(
  (double, double, double, double) steps,
  double dark,
  double strong, {
  double opacity = 1,
  double blur = 0,
  Color? ground,
}) {
  double lerp(double a, double b, double t) => a + (b - a) * t;
  final step = lerp(
        lerp(steps.$1, steps.$2, dark),
        lerp(steps.$3, steps.$4, dark),
        strong,
      ),
      level = step.abs().round().clamp(0, 255);
  final paint = Paint()
    ..maskFilter = blur > .05 ? MaskFilter.blur(BlurStyle.normal, blur) : null;
  // A lighter step is a sum, which any renderer draws as it goes.
  if (ground == null || step >= 0) {
    return paint
      ..color = Color.fromARGB(
        (255 * opacity.clamp(0, 1)).round(),
        level,
        level,
        level,
      )
      ..blendMode = step < 0 ? BlendMode.difference : BlendMode.plus;
  }
  final grey = level / 255, there = opacity.clamp(0.0, 1.0);
  // Over a light grey it is a share of the step's own grey: a browser draws the edges of letters by how light their ink is.
  if (ground.g > 2 * grey && ground.r == ground.g && ground.b == ground.g) {
    return paint
      ..color = Color.from(
        alpha: grey / (ground.g - grey) * there,
        red: grey,
        green: grey,
        blue: grey,
      );
  }
  // A difference goes back up past black.
  double to(double channel) => (channel - grey).abs();
  return paint
    ..color = Color.from(
      alpha: there,
      red: to(ground.r),
      green: to(ground.g),
      blue: to(ground.b),
    );
}

/// The steps of tertiary words, for a glyph drawn in that tone; see [glassStepPaint].
const glassTertiaryStep = _thirdStep;

// Coloured words on glass keep their hue while their shade follows the glass under them (Apple's red of a command that destroys something,
// in menus and alerts over white, grey, near-black and two photographs): in the light .38 of the glass's shade and 20 levels, in the dark .54 of it
// and 117, as a grey of 32 at .62 over the glass and white at .46 would leave it.
const _shadeLight = (32 / 255, .62), _shadeDark = (1.0, .46);

// The same with more contrast, where words have to read on an answer's fill (ours): .22 of the glass's shade in the light, in the dark .26 of it and
// 189. On fills of 160 to 214 and of 58 to 82, which pages from black to white make, that is 4.5 to 1 and more; Apple's red for more contrast,
// 220, 13, 36 and 255, 122, 126, has 2 to 3.5 and 3.1 to 4.5 there.
const _readsLight = (0.0, .78), _readsDark = (1.0, .74);

// How light plain glass is over a white page in the light, and over a black one in the dark.
const _plainGlass = (254 / 255, 32 / 255);

// A colour's shade, as the colour blend reads it.
double _shadeOf(Color c) => .3 * c.r + .59 * c.g + .11 * c.b;

// [c] at shade [l], as the colour blend sets it: its hue and colourfulness kept as far as the channels allow.
Color _withShade(Color c, double l) {
  final d = l - _shadeOf(c);
  var rgb = [c.r + d, c.g + d, c.b + d];
  final low = rgb.reduce(math.min), high = rgb.reduce(math.max);
  if (low < 0) rgb = [for (final v in rgb) l + (v - l) * l / (l - low)];
  if (high > 1) {
    rgb = [for (final v in rgb) l + (v - l) * (1 - l) / (high - l)];
  }
  return Color.from(alpha: c.a, red: rgb[0], green: rgb[1], blue: rgb[2]);
}

/// [colour] for words or a sign on a style's large pane at [context], [dark] from 0 to 1 (see GlassWords.panel): the nearest tone of its own
/// hue that reads well on the palest such a pane is in the light, a luminance of .62, and on the darkest in the dark, .035 (shaders/pane.glsl keeps
/// it within those), with [over] laid on it, as an alert's answer's fill, with a little to spare for the light on the glass.
/// Anywhere else [colour] itself.
Color onPane(BuildContext context, Color colour, double dark, [Color? over]) {
  if (!(GlassWords.of(context)?.panel ?? false)) return colour;
  final pane = dark > .5 ? const Color(0xFF333333) : const Color(0xFFCFCFCF);
  return RawPalette.readableTone(
    colour,
    on: [over == null ? pane : Color.alphaBlend(over, pane)],
    ratio: 5,
  );
}

/// Words and marks in [colour] on glass, as the red of a command that destroys something: they keep the colour's hue and colourfulness
/// while their shade follows the glass under them, darker over darker glass and lighter over lighter.
///
/// What [builder] builds in the colour is drawn twice: in a grey that takes the glass part of the way to its shade, and then as the colour's
/// hue and colourfulness alone, over that grey. With more contrast the grey is the colour's own shade, so that it shows as the colour itself.
/// Off glass it is the colour.
class ColourOnGlass extends StatelessWidget {
  /// Shows [builder]'s words and marks in [colour].
  const ColourOnGlass({
    super.key,
    required this.colour,
    this.opacity = 1,
    this.over,
    this.reads = false,
    required this.builder,
  });

  /// Whether with more contrast the shade goes on following the glass, deeper in the light and paler in the dark, so that the words have 4.5 to 1
  /// on an answer's fill whatever is under it. Else they are in the colour itself, as Apple's.
  final bool reads;

  /// The colour, in light and dark mode and with more contrast.
  final Tones colour;

  /// What lies between the glass and the words, as the fill of an alert's answer: on a style's large pane the colour stays readable on
  /// that too (see onPane).
  final Color? over;

  /// How much of it there is, from 0 to 1: .3 for a command that does nothing.
  final double opacity;

  /// Builds the words and marks in an ink.
  final Widget Function(Color ink) builder;

  /// Whether words on glass are being drawn apart from it, as a menu's while it unfolds: coloured words then show as they do on the glass
  /// over a white page in light mode and a black one in dark mode.
  static bool apart = false;

  @override
  Widget build(BuildContext context) {
    final words = GlassWords.of(context);
    return TonesChange(
      brightness: words?.brightness,
      builder: (context, dark, strong) {
        final c = onPane(context, colour.at(dark, strong), dark, over);
        if (words == null) return builder(c.withValues(alpha: c.a * opacity));
        double lerp(double a, double b, double t) => a + (b - a) * t;
        // A style's pane has a colour of its own that reads.
        final follows = reads && !words.panel;
        final level = lerp(
              lerp(_shadeLight.$1, _shadeDark.$1, dark),
              follows ? lerp(_readsLight.$1, _readsDark.$1, dark) : _shadeOf(c),
              strong,
            ),
            alpha = lerp(
              lerp(_shadeLight.$2, _shadeDark.$2, dark),
              follows ? lerp(_readsLight.$2, _readsDark.$2, dark) : 1,
              strong,
            );
        final page = lerp(_plainGlass.$1, _plainGlass.$2, dark),
            plain = _withShade(c, level * alpha + page * (1 - alpha));
        return Toned(
          on: true,
          child: _Hue(
            plain: plain.withValues(alpha: opacity),
            shade: Color.from(
              alpha: alpha * opacity,
              red: level,
              green: level,
              blue: level,
            ),
            opacity: opacity,
            child: builder(c.withValues(alpha: 1)),
          ),
        );
      },
    );
  }
}

// Paints its child as a [plain] colour, and twice more for the glass: in [shade], and then as the hue and colourfulness of its own colours
// over what lies under it. The glass shows the second unless the words are drawn apart from it.
class _Hue extends SingleChildRenderObjectWidget {
  const _Hue({
    required this.plain,
    required this.shade,
    required this.opacity,
    super.child,
  });

  final Color plain, shade;
  final double opacity;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHue(plain, shade, opacity);

  @override
  void updateRenderObject(BuildContext context, _RenderHue renderObject) =>
      renderObject
        ..plain = plain
        ..shade = shade
        ..opacity = opacity;
}

class _RenderHue extends RenderProxyBox {
  _RenderHue(this._plain, this._shade, this._opacity);

  Color _plain;
  set plain(Color value) {
    if (value == _plain) return;
    _plain = value;
    markNeedsPaint();
  }

  Color _shade;
  set shade(Color value) {
    if (value == _shade) return;
    _shade = value;
    markNeedsPaint();
  }

  double _opacity;
  set opacity(double value) {
    if (value == _opacity) return;
    _opacity = value;
    markNeedsPaint();
  }

  final _layer = LayerHandle<_HueLayer>(),
      _apart = LayerHandle<OffsetLayer>(),
      _on = LayerHandle<OffsetLayer>();

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void dispose() {
    _layer.layer = null;
    _apart.layer = null;
    _on.layer = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    // What paints on layers of its own can't be painted over again this way: it shows as it is.
    if (child.needsCompositing) return context.paintChild(child, offset);
    // A glyph may reach a little past its box.
    final bounds = (offset & size).inflate(size.shortestSide);
    void tinted(PaintingContext context, Paint paint) {
      context.canvas.saveLayer(bounds, paint);
      context.paintChild(child, offset);
      context.canvas.restore();
    }

    context.pushLayer(_layer.layer ??= _HueLayer(), (context, _) {
      context.pushLayer(
        _apart.layer ??= OffsetLayer(),
        (context, _) => tinted(
          context,
          Paint()..colorFilter = ColorFilter.mode(_plain, BlendMode.srcIn),
        ),
        offset,
      );
      context.pushLayer(_on.layer ??= OffsetLayer(), (context, _) {
        tinted(
          context,
          Paint()..colorFilter = ColorFilter.mode(_shade, BlendMode.srcIn),
        );
        tinted(
          context,
          Paint()
            ..blendMode = BlendMode.color
            ..color = Color.fromRGBO(0, 0, 0, _opacity),
        );
      }, offset);
    }, offset);
  }
}

// Shows one of its two children: the coloured words as they are on glass, or the plain ones while they are drawn apart from it.
class _HueLayer extends ContainerLayer {
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) =>
      (ColourOnGlass.apart ? firstChild : lastChild)?.addToScene(builder);
}

/// Tells the glass that toned words lie on it, so that where it fades its words apart from itself it keeps them on it.
/// Keeps [child] on the glass itself where the glass fades what lies on it apart from itself, as toned words and what lies on a
/// [GlassStepFill]; see [GlassToned]. Not exported.
class Toned extends SingleChildRenderObjectWidget {
  /// Keeps [child] on the glass when [on].
  const Toned({super.key, required this.on, this.itself = false, super.child});

  /// Whether it is kept there, and whether its words fade by themselves ([WordsWay]).
  final bool on, itself;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      GlassToned(on: on)..itself = itself;

  @override
  void updateRenderObject(BuildContext context, GlassToned renderObject) =>
      renderObject
        ..on = on
        ..itself = itself;
}

/// Whether words in [it] take their tone from the glass under it: those can't be drawn on a layer apart from it.
bool isToned(RenderObject it) {
  if (it is GlassToned && it.on) return true;
  var toned = false;
  it.visitChildren((inner) => toned = toned || isToned(inner));
  return toned;
}

/// Marks toned words to the glass they lie on while they are there; see [glassTextStyle].
class GlassToned extends RenderProxyBox implements RawPaintsNothing {
  /// Marks its child when [on].
  GlassToned({bool on = true}) : _on = on;

  /// Whether the words lie on glass.
  bool get on => _on;
  bool _on;
  set on(bool value) {
    if (value == _on) return;
    _on = value;
    if (attached) {
      value ? _mark() : _unmark();
    }
  }

  /// Whether its words fade by themselves ([WordsWay]).
  bool itself = false;

  RenderObject? _pane;

  void _mark() => _pane = markToned(this);

  void _unmark() {
    unmarkToned(_pane);
    _pane = null;
  }

  // Whether nothing is in [it] but words that are a step from the glass. A picture, a bar or a sign in a colour of its own doesn't fade by itself.
  static bool _onlySteps(RenderObject it) {
    if (it is RenderParagraph) {
      if (it.text.style?.foreground == null) return false;
    } else if (it is! RenderFlex &&
        it is! RenderShiftedBox &&
        it is! RenderConstrainedBox &&
        it is! RenderSemanticsAnnotations &&
        it is! RawPaintsNothing) {
      return false;
    }
    var only = true;
    it.visitChildren((inner) => only = only && _onlySteps(inner));
    return only;
  }

  final _layer = LayerHandle<GlassToneLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (_on) _mark();
  }

  @override
  void detach() {
    _unmark();
    super.detach();
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }

  // On glass the words have a layer of their own, which the glass can leave out of the light that falls on its words and add on their own.
  @override
  void paint(PaintingContext context, Offset offset) {
    if (_pane == null || child == null) return super.paint(context, offset);
    context.pushLayer(
      (_layer.layer ??= GlassToneLayer())
        ..itself = itself && _onlySteps(child!)
        ..plain = _plain,
      super.paint,
      offset,
    );
  }

  // Apart from the glass there is nothing for the words to be a step from: they show in the shade that the step comes to over plain glass, a share
  // of black in the light and of white in the dark, as coloured words do. Beside them nothing else may be in it, which would take that shade too.
  ui.ColorFilter? _plain() {
    final child = this.child;
    if (child == null || !_onlySteps(child)) return null;
    final ink = _inkOf(child);
    if (ink == null) return null;
    final (ground, to) = switch (ink.blendMode) {
      BlendMode.difference => (_plainGlass.$1, 0.0),
      BlendMode.plus => (1 - _plainGlass.$2, 255.0),
      _ => (0.0, 0.0),
    };
    if (ground == 0) return null;
    return ui.ColorFilter.matrix([
      for (var i = 0; i < 3; i++) ...[0, 0, 0, 0, to],
      0, 0, 0, ink.color.r / ground, 0, //
    ]);
  }

  static Paint? _inkOf(RenderObject it) {
    if (it is RenderParagraph) return it.text.style?.foreground;
    Paint? ink;
    it.visitChildren((inner) => ink ??= _inkOf(inner));
    return ink;
  }
}

/// Paints [painter] under [child] as a step from the glass it lies on, as a filled field does (see [glassStepPaint]): the glass keeps it on
/// itself where it fades what lies on it apart from itself, as it does toned words. [child] is painted as it is. Off glass, or where it isn't
/// [toned], [painter] is painted as a [CustomPaint] paints it.
class GlassStepFill extends SingleChildRenderObjectWidget {
  /// Paints [painter] under [child].
  const GlassStepFill({
    super.key,
    required this.painter,
    this.toned = true,
    super.child,
  });

  /// What paints the fill.
  final GlassStep painter;

  /// Whether the fill is a step from the glass under it.
  final bool toned;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStepFill(painter, toned);

  @override
  void updateRenderObject(BuildContext context, _RenderStepFill renderObject) =>
      renderObject
        ..painter = painter
        ..toned = toned;
}

class _RenderStepFill extends RenderProxyBox {
  _RenderStepFill(this._painter, this._toned);

  GlassStep _painter;
  set painter(GlassStep value) {
    if (identical(value, _painter)) return;
    final old = _painter;
    _painter = value;
    if (value.runtimeType != old.runtimeType || value.shouldRepaint(old)) {
      markNeedsPaint();
    }
  }

  bool _toned;
  set toned(bool value) {
    if (value == _toned) return;
    _toned = value;
    if (attached) value ? _mark() : _unmark();
    markNeedsPaint();
  }

  RenderObject? _pane;

  void _mark() => _pane = markToned(this);

  void _unmark() {
    unmarkToned(_pane);
    _pane = null;
  }

  final _layer = LayerHandle<GlassStepLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (_toned) _mark();
  }

  @override
  void detach() {
    _unmark();
    super.detach();
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }

  // As a CustomPaint's painter, the fill takes the touches that fall on it.
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_pane != null) {
      context.addLayer(
        (_layer.layer ??= GlassStepLayer())
          ..painter = _painter
          ..size = size
          ..offset = offset,
      );
    } else {
      _layer.layer = null;
      final canvas = context.canvas
        ..save()
        ..translate(offset.dx, offset.dy);
      _painter.paint(canvas, size);
      canvas.restore();
    }
    super.paint(context, offset);
  }
}

/// A fill a step from the glass under it, which it can paint at a share of its step.
abstract class GlassStep extends CustomPainter {
  /// A const constructor for those that extend it.
  const GlassStep();

  /// The same fill at [strength] of its step, 0 to 1.
  GlassStep at(double strength);

  /// What it paints where an app fades it in a layer of its own, which has no glass for a step to be a step from: itself unless told.
  GlassStep get apart => this;
}

/// A step fill, painted anew each frame at the strength its glass gives it: a step that fades, which no layer of its own can give, since a
/// layer starts from nothing and the step would be a step from that.
class GlassStepLayer extends GlassToneLayer {
  /// What paints the fill.
  late GlassStep painter;

  /// How large it is.
  late Size size;

  /// Where it lies.
  Offset offset = Offset.zero;
  ui.Picture? _picture;

  // Whether something between it and the glass draws what it holds in a layer of its own, as an app's Opacity does while it fades and as the
  // rows of glass that unfolds are drawn while it moves.
  bool get _apart {
    for (Layer? up = parent; up != null && up is! GlassLayer; up = up.parent) {
      if (up is OpacityLayer && up.alpha != 255 ||
          up is ColorFilterLayer ||
          up is ImageFilterLayer ||
          up is ShaderMaskLayer ||
          up is OwnWordsLayer && up.draws) {
        return true;
      }
    }
    return false;
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (GlassToneLayer.hidden) return;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..translate(offset.dx, offset.dy);
    final strength = GlassToneLayer.strength,
        fill = strength < 1 ? painter.at(strength) : painter;
    (_apart ? fill.apart : fill).paint(canvas, size);
    _picture?.dispose();
    builder.addPicture(Offset.zero, _picture = recorder.endRecording());
  }

  @override
  void dispose() {
    _picture?.dispose();
    _picture = null;
    super.dispose();
  }
}

/// What lies on glass and draws all it holds itself while it moves or fades, as a menu's rows while the menu folds up. Toned words in it are
/// part of that drawing: the glass doesn't take them out of it to add them alone, where they would show at their full strength.
abstract class OwnWordsLayer extends ContainerLayer with OneFrame {
  /// Whether it does so now; at rest its words lie on the glass as any do.
  bool get draws;

  /// Runs [draw], in which toned words are drawn at their own strength like the rest.
  void withToned(VoidCallback draw) {
    final hidden = GlassToneLayer.hidden, strength = GlassToneLayer.strength;
    GlassToneLayer.hidden = false;
    GlassToneLayer.strength = 1;
    draw();
    GlassToneLayer.hidden = hidden;
    GlassToneLayer.strength = strength;
  }
}

/// Toned words on glass; see [GlassToned].
class GlassToneLayer extends ContainerLayer with OneFrame {
  /// Whether toned words are left out where they are added, while the glass adds the rest of its words under a layer of their own.
  static bool hidden = false;

  /// How strong toned words and fills are where they are added alone while what lies on their glass fades in or out, 0 to 1: words take
  /// it as their opacity, a step fill as the share of its step.
  static double strength = 1;

  /// Whether its words fade by themselves ([WordsWay]).
  bool itself = false;

  /// What turns its words into their shade on plain glass, for where they are drawn apart from the glass ([ColourOnGlass.apart]).
  ValueGetter<ui.ColorFilter?>? plain;

  /// How much of [strength] such words give themselves, 0 to 1.
  static double way = 1;

  // Added anew each frame, so that the glass can leave the words out or add them alone.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (hidden) return;
    final there = itself && way > 0 ? strength / way : strength,
        faded = there < 1;
    if (faded) {
      forOneFrame(builder, builder.pushOpacity((255 * there).round()));
    }
    final plain = ColourOnGlass.apart ? this.plain?.call() : null;
    if (plain != null) forOneFrame(builder, builder.pushColorFilter(plain));
    addChildrenToScene(builder);
    if (plain != null) builder.pop();
    if (faded) builder.pop();
  }
}
