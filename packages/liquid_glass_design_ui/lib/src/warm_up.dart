import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Matrix4;

import 'points.dart';
import 'programs.dart';
import 'squircle.dart';
import 'ramp.dart';

/// One drawing, for a canvas of a pixel a point, and which of the package's shaders has to be loaded for it first. One that is `onPage` has
/// other programs on the page itself than in a picture, so it is drawn there. Nothing of it shows: it is black taken from a colour, which
/// leaves that colour.
typedef WarmUpDrawing = ({
  GlassProgram? program,
  void Function(ui.Canvas canvas) draw,
  bool onPage,
});

/// What the parts of this package come to draw, as short drawings of a few programs each, those that are needed soonest first.
///
/// A browser compiles a program when something is first drawn with it, and nothing moves while it does: a twentieth of a second for a small
/// one, a sixth for a large one. Which program a drawing takes depends on what is drawn (words, a fill, a curve, a picture), on what cuts it
/// (nothing, a card's corners, a sheet's) and on how it is blended. So each of these draws one such pair.
///
/// An app on iOS or a desktop brings its shaders compiled. There they are small ones: each shader once, the blurs what lies on a menu comes
/// out of, the light under a finger, and what the first scroll, menu, sheet, page and switch draw that nothing before them did. On Android
/// there are none: some of its graphics drivers can stand still over them.
abstract final class WarmUp {
  /// Whether the app is in a browser. A test may say so.
  static var web = kIsWeb;

  /// Whether there are any.
  static bool get wanted =>
      web || defaultTargetPlatform != TargetPlatform.android;

  /// How large the drawings are, in pixels.
  static ui.Size get size =>
      web ? const ui.Size(720, 320) : const ui.Size(64, 64);

  // At two pixels a point, as on a screen: what is drawn to scale has programs of its own.
  static const _scale = 2.0;

  static const _black = ui.Color(0xFF000000), _half = ui.Color(0x80000000);

  /// The drawings. [image] is any picture.
  static List<WarmUpDrawing> drawings(ui.Image image) => web
      ? _inBrowser(image)
      : wanted
      ? _elsewhere(image)
      : const [];

  /// Those of nearly every first page in a browser: its glass, words, icons and fills.
  static List<WarmUpDrawing> firstPage(ui.Image image) =>
      _inBrowser(image, first: true);

  // One program or two each, so that none can be felt. Metal makes a program ready for each way of blending when it is first drawn with, some
  // milliseconds on a phone, and does so for a picture beside the page as well as for the page.
  static List<WarmUpDrawing> _elsewhere(ui.Image image) {
    const spot = ui.Rect.fromLTWH(0, 0, 8, 8);
    ui.Paint fill(ui.Color color) => ui.Paint()..color = color;
    ui.Paint shade(ui.Color color) =>
        ui.Paint()
          ..shader = Ramp.linear(spot.topLeft, spot.bottomLeft, [color, color]);
    void Function(ui.Canvas) layer(ui.Paint paint) =>
        (c) => c
          ..saveLayer(spot, paint)
          ..drawRect(spot, fill(_black))
          ..drawCircle(spot.center, 2, fill(_half))
          ..restore();
    void Function(ui.Canvas) blur(double sigma, [ui.TileMode? tile]) =>
        (c) => c.drawImage(
          image,
          ui.Offset.zero,
          ui.Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: tile,
            ),
        );

    WarmUpDrawing plain(void Function(ui.Canvas) draw) =>
        (program: null, draw: draw, onPage: false);
    WarmUpDrawing shaded(GlassProgram program) => (
      program: program,
      draw: (c) => _shaded(c, program, image, spot),
      onPage: false,
    );
    // A page with a tinted button is likely to have that pressed first, which takes glass.frag.
    final touched = GlassPrograms.has(.tinted)
        ? const [GlassProgram.glass, GlassProgram.lens]
        : const [GlassProgram.lens, GlassProgram.glass];
    return [
      ...touched.map(shaded),
      // The edge under a bar as something first goes beneath it: a picture of the page with its colours turned, a veil, and light.
      plain(
        (c) => c.drawImage(
          image,
          ui.Offset.zero,
          ui.Paint()..colorFilter = _faintly,
        ),
      ),
      plain((c) => c.drawRect(spot, fill(_half))),
      plain(
        (c) => c.drawRect(spot, fill(_half)..blendMode = ui.BlendMode.plus),
      ),
      for (final program in GlassProgram.values)
        if (!touched.contains(program)) shaded(program),
      for (final sigma in const [9.0, 4.0, 3.0, 2.0, 1.0, .6, .3])
        plain(blur(sigma, ui.TileMode.decal)),
      for (final at in const [0.0, .5])
        plain((c) => _lit(c, image, spot.translate(at, at))),
      // A first menu: words in a colour of their own on its glass, words that take their tone from it, in light and in dark, and the widest blur.
      plain(
        layer(
          ui.Paint()
            ..colorFilter = const ui.ColorFilter.mode(
              _half,
              ui.BlendMode.srcIn,
            ),
        ),
      ),
      plain(layer(ui.Paint()..blendMode = ui.BlendMode.color)),
      plain(layer(ui.Paint()..blendMode = ui.BlendMode.difference)),
      plain((c) => _words(c, ui.BlendMode.plus)),
      plain(blur(14)),
      // A first sheet, page and switch: fills and shades, solid and not, the shadow around, and what is cut to a shape.
      plain((c) => c.drawPath(_outline(spot, 3), fill(_black))),
      plain((c) => c.drawRect(spot, shade(_black))),
      plain((c) => c.drawRect(spot, shade(_half))),
      plain(
        (c) => Squircle.draw(
          c,
          ui.RSuperellipse.fromRectAndRadius(spot, const ui.Radius.circular(3)),
          fill(_half)
            ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 2),
        ),
      ),
      plain(
        (c) => c
          ..clipPath(_outline(spot, 3))
          ..drawImage(image, ui.Offset.zero, ui.Paint()),
      ),
    ];
  }

  // What the parts of this package are made of, in the order in which somebody comes to need it: on a page that scrolls and a tab, on a menu,
  // on a sheet, on a page that comes and goes; then what fewer parts have. Skia has a program or two for each. Which it takes goes by what is
  // drawn (words, a fill, a curve, a picture), by the round corners it is cut to, and, for what takes its colour from what lies under it, by
  // whether that is the page itself.
  //
  // `site/tool/warm_up_test.mjs` tells which programs the parts draw with that none of these makes, and which that these make nothing draws with.
  static List<WarmUpDrawing> _inBrowser(ui.Image image, {bool first = false}) {
    const it = ui.Rect.fromLTWH(10.2, 10.2, 30, 15), middle = ui.Offset(18, 18);
    final fill = ui.Paint()..color = _black,
        faint = ui.Paint()..color = _half,
        whole = ui.Paint(),
        line = ui.Paint()
          ..color = _black
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 1.5;

    // Fills and lines.
    void box(ui.Canvas c) => c.drawRect(it, fill);
    void disc(ui.Canvas c) => c.drawCircle(middle, 7.5, fill);
    void ring(ui.Canvas c) => c.drawCircle(middle, 7.5, line);
    void oval(ui.Canvas c) => c.drawOval(it, line);
    // Rounded at some corners only, as the first and the last row of a card.
    void row(ui.Canvas c) => c.drawRRect(
      ui.RRect.fromRectAndCorners(it, topLeft: const ui.Radius.circular(6)),
      fill,
    );
    ui.Path squircle([ui.Rect of = it, double corner = 6]) => Squircle.path(
      ui.RSuperellipse.fromRectAndRadius(of, ui.Radius.circular(corner)),
    );
    void shape(ui.Canvas c) => c.drawPath(squircle(), fill);
    void outline(ui.Canvas c) => c.drawPath(squircle(), line);
    // The line between two rows, thinner than a pixel.
    void hair(ui.Canvas c) => c.drawLine(
      it.topLeft,
      it.topRight,
      ui.Paint()
        ..color = _black
        ..strokeWidth = .33,
    );
    void arc(ui.Canvas c, double sweep) => c.drawArc(
      ui.Rect.fromCircle(center: middle, radius: 7),
      -1.5,
      sweep,
      false,
      ui.Paint()
        ..color = _black
        ..style = ui.PaintingStyle.stroke
        ..strokeCap = ui.StrokeCap.round
        ..strokeWidth = 2.5,
    );
    // A chart's line, straight and not.
    final thread = ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = .4;
    ui.Path straight() => ui.Path()
      ..moveTo(10, 10)
      ..lineTo(40, 30)
      ..lineTo(50, 12);
    void thin(ui.Canvas c) => c.drawPath(straight(), thread);
    void graph(ui.Canvas c) =>
        c.drawPath(straight()..quadraticBezierTo(60, 80, 90, 20), thread);
    // A pie's wedge. What isn't convex and has more than 256 pixels either way Skia cuts into triangles.
    void wedge(ui.Canvas c) => c.drawPath(
      ui.Path()
        ..moveTo(75, 75)
        ..arcTo(
          ui.Rect.fromCircle(center: const ui.Offset(75, 75), radius: 70),
          -1.5,
          4,
          false,
        )
        ..close(),
      fill,
    );
    // The line round a field, a pixel wide.
    void frame(ui.Canvas c) => c.drawPath(
      squircle(const ui.Rect.fromLTWH(10.2, 10.2, 200, 90), 22),
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 1 / _scale,
    );
    // Signs, of curves and of lines: Skia lays out all of a page's in one picture.
    void sign(ui.Canvas c) => c.drawPath(
      ui.Path()
        ..moveTo(12, 11)
        ..lineTo(26, 18)
        ..lineTo(12, 25)
        ..lineTo(17, 18)
        ..close(),
      fill,
    );
    void signs(ui.Canvas c) {
      sign(c);
      for (var i = 0; i < 6; i++) {
        final path = ui.Path()..moveTo(85, 45);
        for (var k = 1; k <= 60; k++) {
          final a = k * math.pi / 30, r = k.isEven ? 40 : 32;
          path.quadraticBezierTo(
            45 + 40 * math.cos(a - .1),
            45 + 40 * math.sin(a - .1),
            45 + r * math.cos(a),
            45 + r * math.sin(a),
          );
        }
        c
          ..drawPath(path, fill)
          ..translate(16, 0);
      }
    }

    // Colours that run into each other, at whole pixels and between them.
    ui.Paint shade([ui.BlendMode blend = ui.BlendMode.srcOver]) => ui.Paint()
      ..blendMode = blend
      ..shader = Ramp.linear(it.topLeft, it.bottomLeft, const [_black, _half]);
    void shaded(ui.Canvas c, [double at = .2]) =>
        c.drawRect(it.translate(at - .2, at - .2), shade());
    void track(ui.Canvas c) => c.drawPath(squircle(), shade());

    // What fades is drawn on a layer first, and the layer then laid down with [paint]. Of one thing alone the engine makes no layer.
    void layer(ui.Canvas c, ui.Paint paint) => c
      ..saveLayer(it, paint)
      ..drawRect(it, fill)
      ..drawCircle(it.center, 4, faint)
      ..restore();

    // What a lens leaves of the words it lies on (see [LayerCut]).
    void around(ui.Canvas c) => c
      ..saveLayer(it.inflate(4), whole)
      ..drawRect(it, fill)
      ..drawPath(squircle(), ui.Paint()..blendMode = ui.BlendMode.dstOut)
      ..restore();

    // The shadow of a page that comes out of a card: a picture in nine parts.
    void stretched(ui.Canvas c) => c.drawImageNine(
      image,
      const ui.Rect.fromLTWH(20, 20, 1, 1),
      it.inflate(8),
      ui.Paint()
        ..color = _half
        ..filterQuality = ui.FilterQuality.low,
    );

    // How far a blur reaches decides on its program, in pixels: these are all there are (see [Soft]), and beyond the last the picture is made
    // smaller, in which its size counts too.
    void blurred(ui.Canvas c, ui.Rect to, double sigma) => c
      ..saveLayer(
        to,
        ui.Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: sigma / _scale,
            sigmaY: sigma / _scale,
            tileMode: ui.TileMode.decal,
          ),
      )
      ..drawRect(to.deflate(4), fill)
      ..drawCircle(to.center, 3, fill)
      ..restore();
    void cleared(ui.Canvas c) => c.drawImageRect(
      image,
      const ui.Rect.fromLTWH(0, 0, 64, 64),
      const ui.Rect.fromLTWH(20.3, 20.2, 24, 24),
      ui.Paint()
        ..color = _half
        ..filterQuality = ui.FilterQuality.medium
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: 15 / _scale,
          sigmaY: 15 / _scale,
          tileMode: ui.TileMode.decal,
        ),
    );
    void shadow(
      ui.Canvas c,
      double sigma, [
      ui.Size of = const ui.Size(40, 53),
    ]) => c.drawRRect(
      ui.RRect.fromRectAndRadius(
        const ui.Offset(20.2, 20.2) & of,
        const ui.Radius.circular(20),
      ),
      ui.Paint()
        ..color = _half
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, sigma / _scale),
    );
    void roundShadow(ui.Canvas c) => c.drawCircle(
      const ui.Offset(40, 40),
      12,
      ui.Paint()
        ..color = _half
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4),
    );

    // What goes under a bar's edge, laid down again faintly.
    void faintly(ui.Canvas c, ui.Color color) => c.drawImage(
      image,
      ui.Offset.zero,
      ui.Paint()
        ..color = color
        ..colorFilter = _faintly,
    );
    // A picture in one colour, as words are that come or go.
    void tinted(ui.Canvas c) => c.drawImage(
      image,
      ui.Offset.zero,
      ui.Paint()
        ..colorFilter = const ui.ColorFilter.mode(_half, ui.BlendMode.srcIn),
    );
    // What was drawn before, laid down again as a shader, as an image filter's result is.
    void captured(ui.Canvas c) => c.drawRect(
      it,
      ui.Paint()
        ..color = _half
        ..isAntiAlias = false
        ..shader = ui.ImageShader(
          image,
          ui.TileMode.clamp,
          ui.TileMode.clamp,
          Matrix4.identity().storage,
        ),
    );

    // What takes its tone from what lies under it: a field, a sign, words; and words that keep a colour of their own there. These are taken off
    // their layer again, as the page would show them.
    final tone = ui.Paint()
      ..color = _black
      ..blendMode = ui.BlendMode.difference;
    void tonedShape(ui.Canvas c) => c.drawPath(squircle(), tone);
    void tonedDisc(ui.Canvas c) => c.drawCircle(middle, 7.5, tone);
    void tonedWords(ui.Canvas c) => _words(c, ui.BlendMode.difference);
    void hued(ui.Canvas c) => c
      ..saveLayer(it, ui.Paint()..blendMode = ui.BlendMode.color)
      ..drawRect(it, fill)
      ..drawRect(it.inflate(4), ui.Paint()..blendMode = ui.BlendMode.clear)
      ..restore();

    void Function(ui.Canvas) glass(GlassProgram program) =>
        (c) => _shaded(c, program, image, it);

    // Cut to round corners. Skia has a program for those of up to 64 pixels and another for larger ones. In the small picture of the page that
    // glass reads they are small. A card's are large where a point has three pixels and small where it has two, a sheet's are large on both.
    // What lies clear of the corners isn't cut, so these begin at one.
    final dpr = pixelsToAPoint();
    void Function(ui.Canvas) within(
      double corner,
      void Function(ui.Canvas) draw,
    ) => (c) {
      c
        ..save()
        ..clipRRect(
          Squircle.edge(
            ui.RRect.fromRectAndRadius(
              it.topLeft & const ui.Size(200, 130),
              ui.Radius.circular(corner / _scale),
            ),
          ),
        );
      draw(c);
      c.restore();
    };
    void Function(ui.Canvas) small(void Function(ui.Canvas) draw) =>
        within(40, draw);
    void Function(ui.Canvas) card(void Function(ui.Canvas) draw) =>
        within(26 * dpr, draw);
    void Function(ui.Canvas) sheet(void Function(ui.Canvas) draw) =>
        within(38 * dpr, draw);
    // A round picture or button.
    void Function(ui.Canvas) round(void Function(ui.Canvas) draw) => (c) {
      c
        ..save()
        ..clipRRect(
          ui.RRect.fromRectAndRadius(
            it.topLeft & const ui.Size(16, 16),
            const ui.Radius.circular(8),
          ),
        );
      draw(c);
      c.restore();
    };

    // The wheel of a date: its rows lie on a drum.
    void Function(ui.Canvas) drum(void Function(ui.Canvas) draw) => (c) {
      c
        ..save()
        ..transform(
          (Matrix4.identity()
                ..setEntry(3, 2, .002)
                ..rotateX(.6))
              .storage,
        );
      draw(c);
      c.restore();
    };

    // The loupe over a field, an oval: its shadow, which is outside it alone, its ring, and what it shows, larger, on a layer cut to it. It is
    // Flutter's own, whose corners Skia finds all alike, as it does where they are given in pixels; and of more than 64 of them, or not, by the
    // screen.
    final loupe = ui.RRect.fromRectAndRadius(
          ui.Rect.fromLTWH(30, 30, 80 * dpr, 47.5 * dpr),
          ui.Radius.elliptical(28.5 * dpr, 23.75 * dpr),
        ),
        // The corners of one side a hair narrower, as Skia makes them where it reckons them itself.
        narrower = ui.Radius.elliptical(
          loupe.trRadiusX * .999,
          loupe.trRadiusY,
        ),
        uneven = ui.RRect.fromRectAndCorners(
          loupe.outerRect,
          topLeft: loupe.tlRadius,
          bottomLeft: loupe.blRadius,
          topRight: narrower,
          bottomRight: narrower,
        ),
        outside = ui.Paint()
          ..color = _half
          ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.outer, 7 * dpr);
    void Function(ui.Canvas) looking(void Function(ui.Canvas) draw) =>
        (c) => draw(c..scale(1 / _scale));
    void Function(ui.Canvas) inLoupe(ui.Paint paint, [ui.RRect? cut]) =>
        looking(
          (c) => c
            ..save()
            ..clipRRect(cut ?? loupe)
            ..saveLayer(loupe.outerRect, paint)
            ..drawRect(loupe.outerRect, fill)
            ..drawCircle(loupe.center, 9, fill)
            ..restore()
            ..restore(),
        );
    void larger(ui.Canvas c) => c
      ..saveLayer(
        it,
        ui.Paint()
          ..imageFilter = ui.ImageFilter.compose(
            inner: ui.ImageFilter.matrix(
              Matrix4.diagonal3Values(1.25, 1.25, 1).storage,
              filterQuality: ui.FilterQuality.high,
            ),
            // Without a blur after it Skia would not enlarge it with care, as it does what lies under the loupe.
            outer: ui.ImageFilter.blur(
              sigmaX: 2 / _scale,
              sigmaY: 2 / _scale,
              tileMode: ui.TileMode.decal,
            ),
          ),
      )
      ..drawRect(it, fill)
      ..drawCircle(it.center, 4, fill)
      ..restore();

    WarmUpDrawing beside(
      void Function(ui.Canvas) draw, [
      GlassProgram? program,
    ]) =>
        (program: program, draw: (c) => draw(c..scale(_scale)), onPage: false);
    WarmUpDrawing onPage(void Function(ui.Canvas) draw) => (
      program: null,
      draw: (c) {
        draw(c..scale(_scale));
        // The browser leaves out what is drawn last under a page that covers it all. The second looks at the first, which keeps that.
        draw(c);
      },
      onPage: true,
    );
    WarmUpDrawing pane(GlassProgram program) => beside(glass(program), program);

    if (first) {
      return [
        pane(.lens),
        pane(.still),
        pane(.blur),
        for (final draw in [_words, sign, signs, shape, row]) beside(draw),
      ];
    }

    return [
      // The longest: a lens, touched glass, and glass that flows together, as bars do from one page to the next.
      for (final program in const [
        GlassProgram.lens,
        GlassProgram.glass,
        GlassProgram.group,
      ])
        pane(program),
      // A page scrolled, and another tab: what fades, what a lens leaves of the words it crosses, soft shadows, rings and arcs.
      beside((c) => layer(c, faint)),
      beside(around),
      beside((c) => shadow(c, 6)),
      beside(roundShadow),
      beside((c) => shaded(c, 0)),
      for (final draw in [shaded, outline, ring, row, hair]) beside(draw),
      for (final sweep in const [1.2, 4.2]) beside((c) => arc(c, sweep)),
      // A menu: what lies on it comes out of a blur, and so do a bar's signs.
      pane(.words),
      // Two are of a width that fills its picture from side to side, the first once that is made smaller: there Skia has a program of its own.
      for (final (sigma, width) in const [
        (9.0, 122.0),
        (3.68, 160.0),
        (2.32, 160.0),
        (2.32, 64.0),
      ])
        beside((c) => blurred(c, ui.Rect.fromLTWH(20, 20, width, 120), sigma)),
      beside(
        (c) =>
            blurred(c..scale(1.07), const ui.Rect.fromLTWH(20, 20, 24, 24), 5),
      ),
      // Words that arrive one after another clear out of a blur as well. Glass over them reads them from a smaller picture of the page, in which
      // the blur has the reaches that [Soft] leaves out on the page itself.
      for (final sigma in const [3.0, .9, .6, .3])
        beside(
          (c) => blurred(c, const ui.Rect.fromLTWH(20, 20, 64, 24), sigma),
        ),
      beside(cleared),
      // The widest shadow and the narrowest, and two of a box so large that Skia stretches a smaller one's.
      for (final sigma in const [16.0, 2.0]) beside((c) => shadow(c, sigma)),
      for (final sigma in const [2.0, 8.0])
        beside((c) => shadow(c, sigma, const ui.Size(120, 90))),
      // What takes its tone from the page, in the light.
      for (final draw in [tonedShape, tonedWords, tonedDisc, hued])
        onPage(draw),
      // A sheet, its cards, and what they cut.
      beside(oval),
      beside(sheet((c) => layer(c, whole))),
      beside(card((c) => layer(c, faint))),
      beside(card(glass(.lens)), .lens),
      for (final draw in [shape, _words, box]) beside(card(draw)),
      onPage(sheet(tonedShape)),
      // A page and its cards as glass over them reads them, and the edge under its bar as it goes. Where a point has two pixels, a thin curve is
      // less than one wide and has a program of its own.
      for (final draw in [
        box,
        disc,
        row,
        shape,
        shaded,
        signs,
        _words,
        dpr > 2 ? thin : graph,
      ])
        beside(small(draw)),
      onPage(small(tonedWords)),
      for (final draw in [disc, row, box]) beside(round(draw)),
      beside(stretched),
      for (final color in const [_black, _half])
        beside((c) => faintly(c, color)),
      for (final draw in [tinted, graph, wedge, track, frame]) beside(draw),
      beside((c) => _words(c..scale(6.1))),
      // What a first page has, for an app whose own has none of it.
      pane(.still),
      pane(.tinted),
      pane(.blur),
      for (final draw in [_words, sign, signs, shape]) beside(draw),
      // A finger on a field.
      beside(looking((c) => c.drawRRect(loupe, outside))),
      for (final edge in [loupe, uneven])
        beside(looking((c) => c.drawDRRect(edge, edge.deflate(2), fill))),
      beside(inLoupe(whole)),
      beside(inLoupe(faint)),
      beside(inLoupe(whole, uneven)),
      beside(larger),
      // What comes out of a blur by itself, and on glass that opens from a button.
      beside(captured),
      beside(card(captured)),
      // The wheel of a date.
      for (final draw in [_words, sign, signs, box]) beside(drum(draw)),
      beside((c) => c.drawRect(it, shade(ui.BlendMode.dstIn))),
      // On glass that is held or grows, and what is cut there.
      for (final draw in [tonedShape, tonedWords]) beside(draw),
      beside(sheet(glass(.glass)), .glass),
      beside(small((c) => layer(c, whole))),
      // A popover with its tail, and a bar.
      pane(.tail),
      pane(.bar),
      // Blurs and shadows that fill their picture from top to bottom, or from side to side, as they are or once it is made smaller. Of the words
      // of an answer, and of the sizes that something goes through as it grows, one in a hundred does, or one in five hundred.
      for (final (sigma, of) in const [
        (2.32, ui.Size(64, 39)),
        (15.0, ui.Size(162, 70)),
        (15.0, ui.Size(69, 80)),
      ])
        beside((c) => blurred(c, const ui.Offset(20, 20) & of, sigma)),
      for (final of in const [ui.Size(80, 39.5), ui.Size(39.5, 80)])
        beside((c) => shadow(c, 8, of)),
    ];
  }

  static void _shaded(
    ui.Canvas c,
    GlassProgram program,
    ui.Image image,
    ui.Rect to, [
    ui.ColorFilter? tone,
  ]) {
    final shader = GlassPrograms.of(program)!.fragmentShader();
    for (var k = 0; k < program.pictures; k++) {
      shader.setImageSampler(k, image, filterQuality: ui.FilterQuality.low);
    }
    c.drawRect(to, GlassPrograms.paint(shader)..colorFilter = tone);
    shader.dispose();
  }

  static const _faintly = ui.ColorFilter.matrix([
    ...[1, 0, 0, 0, 0],
    ...[0, 1, 0, 0, 0],
    ...[0, 0, 1, 0, 0],
    ...[0, 0, 0, .5, 0],
  ]);

  static ui.Paint _light() => ui.Paint()
    ..shader = Ramp.radial(
      const ui.Offset(4, 4),
      4,
      [for (var i = 0; i <= 12; i++) ui.Color.fromRGBO(255, 255, 255, i / 12)],
      [for (var i = 0; i <= 12; i++) i / 12],
    );

  static void _lit(ui.Canvas c, ui.Image image, ui.Rect to) => c
    ..saveLayer(null, ui.Paint())
    ..drawImage(image, ui.Offset.zero, ui.Paint())
    ..drawRect(to, _light()..blendMode = ui.BlendMode.srcATop)
    ..restore();

  static ui.Path _outline(ui.Rect to, double corner) => ui.Path()
    ..addRSuperellipse(
      ui.RSuperellipse.fromRectAndRadius(to, ui.Radius.circular(corner)),
    );

  static void _words(ui.Canvas c, [ui.BlendMode? blend]) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 17))
      ..pushStyle(
        ui.TextStyle(
          foreground: ui.Paint()
            ..color = _black
            ..blendMode = blend ?? ui.BlendMode.srcOver,
        ),
      )
      ..addText('Aa');
    final word = builder.build()
      ..layout(const ui.ParagraphConstraints(width: 100));
    c.drawParagraph(word, const ui.Offset(10.2, 10.2));
    word.dispose();
  }
}
