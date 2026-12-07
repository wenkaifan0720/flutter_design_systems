// The small marks: the LED, the pigment's words, shape marks, monograms, icon wells, the engraved rule, the look's mark.
// Objects keep their round shape here: nothing in this file holds a sentence.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'helpers/icon_slot.dart';

import 'frames.dart';
import 'component_themes.dart';
import 'shapes.dart';
import 'helpers/geometry.dart';
import 'helpers/part_layout.dart';
import 'theme.dart';
import 'helpers/moulded.dart';
import 'styled.dart';
import 'helpers/relief.dart';

class _Paint extends CustomPainter {
  _Paint(this.fn, this.key);
  final void Function(Canvas, Size) fn;
  final Object key;
  @override
  void paint(Canvas canvas, Size size) => fn(canvas, size);
  @override
  bool shouldRepaint(_Paint o) => o.key != key;
}

/// A paint of a size of its own, keyed by what it draws. Internal to the look's parts.
Widget neumorphicPaint(
  double? w,
  double? h,
  Object key,
  void Function(Canvas, Size) fn,
) {
  final paint = CustomPaint(painter: _Paint(fn, key));
  return w != null && h != null
      ? neumorphicOwnSize(width: w, height: h, child: paint)
      : SizedBox(width: w, height: h, child: paint);
}

/// The LED: a small dome of the pigment. It means this thing is live, and nothing else. Off has no LED at all.
///
/// ```dart
/// NeumorphicLed()
/// ```
class NeumorphicLed extends StatelessWidget {
  /// Creates a [NeumorphicLed].
  const NeumorphicLed({super.key, this.style, this.size = 8})
    : assert(size > 0);

  /// The indicator diameter in logical pixels.
  final double size;

  /// The part's own style, over the theme's [NeumorphicThemeData.markStyle].
  ///
  /// Reads only `fill`, `minimumSize`, `maximumSize` and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final box = neumorphicSizeOf(look, Size.square(size));
    final tone = look.backgroundColor;
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(box.width, box.height, (c, box, tone, flat), (
      canvas,
      s,
    ) {
      neumorphicPaintLed(
        canvas,
        s.center(Offset.zero),
        s.shortestSide / 2,
        c,
        flat: flat,
        tone: tone,
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('size', size, defaultValue: 8));
  }
}

/// An LED at [at], for a part that paints its own.
void neumorphicPaintLed(
  Canvas canvas,
  Offset at,
  double r,
  NeumorphicColors c, {
  bool flat = false,
  Color? tone,
}) {
  // An app's own colour lights the LED: its glow and its dome in that colour, lit as the pigment's are.
  final glow = tone == null ? c.ledGlow : tone.withValues(alpha: c.ledGlow.a);
  final hi = tone == null
      ? c.pigmentHi
      : Color.lerp(tone, const Color(0xFFFFFFFF), .3)!;
  if (!flat) canvas.drawCircle(at, r + 3, neumorphicFillPaint(glow));
  final box = Rect.fromCircle(center: at, radius: r);
  canvas.drawCircle(
    at,
    r,
    Paint()
      ..isAntiAlias = true
      ..shader = neumorphicRadialGradient(
        box,
        c.litAcross(.35),
        .35,
        [hi, tone ?? c.pigment],
        const [0, .7],
      ),
  );
}

/// Text in the pigment: this is on, now, running. The one way a page writes in it. Say what's live in the text themselves
/// ('On, 30%', 'Since 19:45'), and only for what's live.
///
/// ```dart
/// NeumorphicLiveText('On, 30%', icon: Icon(NeumorphicGlyphs.flame))
/// ```
class NeumorphicLiveText extends StatelessWidget {
  /// Creates a [NeumorphicLiveText].
  const NeumorphicLiveText(
    this.text, {
    super.key,
    this.style,
    this.icon,
    this.large = false,
    this.led = false,
    bool onTint = false,
    @Deprecated('Use onTint. This was deprecated in neumorphism_ui 4.1.0.')
    bool? lit,
  }) : onTint = lit ?? onTint;

  /// The text displayed by this indicator.
  final String text;

  /// The same as [text].
  @Deprecated('Use text. This was deprecated in neumorphism_ui 4.1.0.')
  String get words => text;

  /// The glyph displayed with the content.
  final Widget? icon;

  /// A caption's size, not a micro's.
  final bool large;

  /// An LED before the text.
  final bool led;

  /// Standing on a tint of the pigment: a deeper text colour.
  final bool onTint;

  /// Standing on a wash of the pigment: a deeper ink.
  @Deprecated('Use onTint. This was deprecated in neumorphism_ui 4.1.0.')
  bool get lit => onTint;

  /// The part's own style, over the theme's [NeumorphicThemeData.labelStyle].
  ///
  /// Reads only `foreground`, `textStyle` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.labelStyle,
    ], NeumorphicStatesScope.of(context));
    final ink =
        look.foregroundColor ?? (onTint ? c.pigmentTextOnTint : c.pigmentText);
    final type = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: large ? FontWeight.w600 : FontWeight.w700)
        .merge(look.textStyle)
        .copyWith(color: ink);
    final parts = [
      if (led) const NeumorphicLed(),
      if (icon != null)
        neumorphicIconSlot(
          icon,
          size: look.iconSize ?? (large ? 16 : 14),
          color: ink,
        ),
      Text(text, style: type.tabular),
    ];
    return NeumorphicFitRow(
      fill: parts.length - 1,
      shrink: true,
      gap: led ? 8 : 4,
      children: parts,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('large', large, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('led', led, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('onTint', onTint, defaultValue: false));
  }
}

/// Three shapes that tell things apart without a hue, so the pigment stays free for live: a solid dot, a ring, a half.
/// Geometric category marks, distinguishable without colour.
enum NeumorphicMarkShape {
  /// A filled circular mark.
  solid,

  /// An outlined circular mark.
  ring,

  /// A half-filled circular mark.
  half,
}

/// A kind told apart by shape: a calendar, a category, a source. Never by colour.
///
/// ```dart
/// NeumorphicShapeMark(NeumorphicMarkShape.ring)
/// ```
class NeumorphicShapeMark extends StatelessWidget {
  /// Creates a [NeumorphicShapeMark].
  const NeumorphicShapeMark(this.shape, {super.key, this.style, this.size = 10})
    : assert(size > 0);

  /// The geometric mark used to distinguish this category.
  final NeumorphicMarkShape shape;

  /// The square mark size in logical pixels.
  final double size;

  /// The part's own style, over the theme's [NeumorphicThemeData.markStyle].
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize` and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final ink = look.foregroundColor ?? c.textSecondary;
    final box = neumorphicSizeOf(look, Size.square(size));
    return neumorphicPaint(box.width, box.height, (ink, shape, box), (
      canvas,
      s,
    ) {
      final mid = s.center(Offset.zero);
      final r = s.shortestSide / 2;
      switch (shape) {
        case NeumorphicMarkShape.solid:
          canvas.drawCircle(mid, r, neumorphicFillPaint(ink));
        case NeumorphicMarkShape.ring:
          canvas.drawCircle(mid, r - 1, neumorphicStrokePaint(ink, 2));
        case NeumorphicMarkShape.half:
          canvas.drawCircle(mid, r - 1, neumorphicStrokePaint(ink, 2));
          canvas.drawPath(
            Path()
              ..addArc(Rect.fromCircle(center: mid, radius: r), 1.5708, 3.14159)
              ..close(),
            neumorphicFillPaint(ink),
          );
      }
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<NeumorphicMarkShape>('shape', shape))
      ..add(DoubleProperty('size', size, defaultValue: 10));
  }
}

/// Initials on a raised round cap: a person. [led]: they're here, or it's live.
///
/// ```dart
/// NeumorphicMonogram('MA', led: true)
/// ```
class NeumorphicMonogram extends StatelessWidget {
  /// Creates a [NeumorphicMonogram].
  const NeumorphicMonogram(
    this.initials, {
    super.key,
    this.size = 36,
    this.led = false,
    this.style,
  }) : assert(size > 0);

  /// Cap and initials before the avatar component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// The initials shown when no usable image is available.
  final String initials;

  /// The surface diameter in logical pixels.
  final double size;

  /// Whether to show the live indicator.
  final bool led;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([style, t.avatarStyle], const {});
    final words = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700, color: t.colors.textSecondary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final measure = TextPainter(
      text: TextSpan(text: initials, style: words),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    var diameter = size.clamp(
      math.max(measure.width, measure.height) + 8,
      double.infinity,
    );
    var shape = look.shape;
    final pad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 4);
    diameter = math.max(
      diameter,
      math.max(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 0),
    );
    if (shape is NeumorphicCircleBorder) {
      diameter = math.max(
        diameter,
        math.max(
              measure.width + pad.horizontal,
              measure.height + pad.vertical,
            ) *
            math.sqrt2,
      );
    } else if (shape != null) {
      final inset = shape.dimensions.resolve(Directionality.of(context));
      diameter = math.max(
        diameter,
        math.max(
          measure.width + pad.horizontal + inset.horizontal,
          measure.height + pad.vertical + inset.vertical,
        ),
      );
    }
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    measure.dispose();
    return neumorphicOwnSize(
      width: diameter,
      height: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          NeumorphicSurface(
            style: style,
            themeStyle: t.avatarStyle,
            shape: shape,
            cast: NeumorphicSurfaceLevel.part,
            round: true,
            child: Center(
              child: Padding(
                padding: pad,
                child: Text(initials, maxLines: 1, style: words),
              ),
            ),
          ),
          if (led)
            const PositionedDirectional(
              end: -1,
              bottom: 0,
              child: NeumorphicLed(),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 36))
      ..add(DiagnosticsProperty<bool>('led', led, defaultValue: false));
  }
}

/// A glyph in a small pressed round well. [live] sets the pigment in it: this thing is on. Off, it's a text colour glyph.
/// The glyph grows with the reader's text, and the well round it.
///
/// ```dart
/// NeumorphicIconWell(Icon(NeumorphicGlyphs.lock), live: true)
/// ```
class NeumorphicIconWell extends StatelessWidget {
  /// Creates a [NeumorphicIconWell].
  const NeumorphicIconWell(
    this.icon, {
    super.key,
    this.live = false,
    this.size = 44,
    this.square = false,
    this.style,
  }) : assert(size > 0);

  /// Mark surface before the icon-button component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// The glyph displayed with the content.
  final Widget icon;

  /// Whether to emphasize the active state with the pigment colour.
  final bool live;

  /// The square surface size in logical pixels.
  final double size;

  /// A square well on the control radius, for something like art: what's playing, a kind of file.
  final bool square;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    final look = neumorphicStyleOf(
      [style, t.iconButtonStyle],
      {if (live) WidgetState.selected},
    );
    // The glyph grows with the reader's text, as the words beside it do, and the well grows round it, keeping its
    // ring: at twice the text a 20 glyph is 40, in a 64 well.
    final base = look.iconSize ?? size * .46;
    final glyph = MediaQuery.textScalerOf(context).scale(base);
    final diameter = math.max(
      math.max(size, glyph + size - base),
      math.max(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 0),
    );
    var shape = look.shape ?? (square ? null : t.shapes.circle());
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    return neumorphicOwnSize(
      width: diameter,
      height: diameter,
      child: NeumorphicSurface(
        style: style,
        themeStyle: t.iconButtonStyle,
        shape: shape,
        states: {if (live) WidgetState.selected},
        cast: NeumorphicSurfaceLevel.groove,
        round: !square,
        radius: square ? t.shapes.control : null,
        live: live,
        child: Center(
          child: neumorphicIconSlot(
            icon,
            size: glyph,
            color: look.foregroundColor ?? (live ? c.pigment : c.textSecondary),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(DoubleProperty('size', size, defaultValue: 44))
      ..add(DiagnosticsProperty<bool>('square', square, defaultValue: false));
  }
}

/// The brand's mark: a raised round cap with a pressed material dimple.
/// Accent colour is reserved for actions and explicit live state.
///
/// ```dart
/// NeumorphicBrandMark(size: 36)
/// ```
class NeumorphicBrandMark extends StatelessWidget {
  /// Creates a [NeumorphicBrandMark].
  const NeumorphicBrandMark({super.key, this.style, this.size = 36})
    : assert(size > 0);

  /// The square dimple motif size in logical pixels.
  final double size;

  /// The part's own style, over the theme's [NeumorphicThemeData.markStyle].
  ///
  /// Reads only `fill`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final box = neumorphicSizeOf(look, Size.square(size));
    final relief = neumorphicElevation(t, look);
    final fill = look.backgroundColor;
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(
      box.width,
      box.height,
      (c, box, relief, fill, flat),
      (canvas, s) {
        final mid = s.center(Offset.zero);
        final k = s.shortestSide / 36;
        neumorphicPaintCast(
          canvas,
          Path()..addOval(Offset.zero & s),
          NeumorphicDraw.part,
          c,
          flat: flat,
          base: fill,
          elevation: relief,
        );
        neumorphicPaintPressed(
          canvas,
          Path()..addOval(Rect.fromCircle(center: mid, radius: 8 * k)),
          c,
          light: (const Offset(-2, -2), 4),
          dark: (const Offset(2, 2), 4),
          flat: flat,
          base: fill,
          // The dimple keeps the relief's own pair: an app's shadows are the cap's.
          elevation: NeumorphicReliefDepth(
            depth: relief.depth,
            strength: relief.strength,
            blur: relief.blur,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('size', size, defaultValue: 36));
  }
}

/// The look's mark with no pigment: a small moat and dome in the wall. It stands in for a picture and waits with a
/// page.
///
/// ```dart
/// NeumorphicMark(size: 44)
/// ```
class NeumorphicMark extends StatelessWidget {
  /// Creates a [NeumorphicMark].
  const NeumorphicMark({super.key, this.style, this.size = 44})
    : assert(size > 0);

  /// The square inset mark size in logical pixels.
  final double size;

  /// The part's own style, over the theme's [NeumorphicThemeData.markStyle].
  ///
  /// Reads only `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.markStyle,
    ], NeumorphicStatesScope.of(context));
    final box = neumorphicSizeOf(look, Size.square(size));
    final relief = neumorphicElevation(t, look);
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(box.width, box.height, (c, box, relief, flat), (
      canvas,
      s,
    ) {
      neumorphicPaintDimple(
        canvas,
        s.center(Offset.zero),
        s.shortestSide / 2,
        c,
        flat: flat,
        elevation: relief,
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('size', size, defaultValue: 44));
  }
}

/// A moat and a dome at [at], in the wall's colours alone.
void neumorphicPaintDimple(
  Canvas canvas,
  Offset at,
  double r,
  NeumorphicColors c, {
  bool flat = false,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  final outer = Rect.fromCircle(center: at, radius: r);
  // The moat takes the relief; an app's own shadows are the dome's, the mark's raised face.
  final moat = NeumorphicReliefDepth(
    depth: elevation.depth,
    strength: elevation.strength,
    blur: elevation.blur,
  );
  neumorphicPaintPressed(
    canvas,
    Path()..addOval(outer),
    c,
    light: (const Offset(-2, -2), 5),
    dark: (const Offset(2, 2), 5),
    flat: flat,
    elevation: moat,
  );
  if (flat) canvas.drawCircle(at, r - .5, neumorphicStrokePaint(c.quiet, 1));
  final dome = Rect.fromCircle(center: at, radius: r * .58);
  neumorphicPaintDome(
    canvas,
    dome,
    c,
    flat: flat,
    light: 3,
    dark: 4,
    elevation: elevation,
  );
}

/// A glossy dome in [box]: a knob's cap, a gauge's centre. Its shadow is small and soft, and doesn't need the wall's.
void neumorphicPaintDome(
  Canvas canvas,
  Rect box,
  NeumorphicColors c, {
  bool flat = false,
  double light = 3,
  double dark = 4,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  neumorphicPaintRaised(
    canvas,
    Path()..addOval(box),
    c,
    light: (Offset(-light, -light), light * 2.3),
    dark: (Offset(dark, dark), dark * 2.5),
    lightColor: c.highlightSoft,
    surface: neumorphicRadialGradient(
      box,
      c.litAcross(.34),
      .28,
      [c.domeLight, c.domeMid, c.domeDark],
      const [0, .5, 1],
    ),
    flat: flat,
    elevation: elevation,
  );
  if (flat) canvas.drawOval(box.deflate(.5), neumorphicStrokePaint(c.quiet, 1));
}

/// The only line in the look: a 1 px crease over a 1 px catch-light, cut into the wall. Rows draw it themselves.
///
/// ```dart
/// NeumorphicEngraved()
/// ```
class NeumorphicEngraved extends StatelessWidget {
  /// Creates a [NeumorphicEngraved].
  const NeumorphicEngraved({super.key, this.style});

  /// The part's own style, over the theme's [NeumorphicThemeData.dividerStyle].
  ///
  /// Reads only `side`.
  final NeumorphicStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.dividerStyle,
    ], NeumorphicStatesScope.of(context));
    // A style's side is the crease: its width and its colour; the catch-light under it stays the wall's.
    final side = look.side;
    final width = side?.width ?? neumorphicRuleWidth;
    final crease = side?.color;
    final flat = NeumorphicFlatScope.of(context);
    return neumorphicPaint(null, 2 * width, (c, flat, width, crease), (
      canvas,
      s,
    ) {
      neumorphicPaintEngraved(
        canvas,
        Offset.zero,
        s.width,
        c,
        flat: flat,
        thickness: width,
        crease: crease,
      );
    });
  }
}

/// An engraved line from [at], [width] long.
void neumorphicPaintEngraved(
  Canvas canvas,
  Offset at,
  double width,
  NeumorphicColors c, {
  bool flat = false,
  double thickness = 1,
  Color? crease,
}) {
  canvas.drawRect(
    at & Size(width, thickness),
    neumorphicFillPaint(crease ?? (flat ? c.quiet : c.crease)),
  );
  if (!flat) {
    canvas.drawRect(
      (at + Offset(0, thickness)) & Size(width, thickness),
      neumorphicFillPaint(c.innerHighlight),
    );
  }
}
