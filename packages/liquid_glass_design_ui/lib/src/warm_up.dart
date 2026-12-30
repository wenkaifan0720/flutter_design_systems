import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Matrix4;

import 'page_shadow.dart';
import 'programs.dart';
import 'stops.dart';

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

  // At two pixels a point, as on a screen: what is drawn to scale has programs of its own. So do cuts of up to 256 pixels and larger ones.
  static const _scale = 2.0,
      _large = ui.Rect.fromLTWH(4.2, 4.2, 200, 150),
      _small = ui.Rect.fromLTWH(4.2, 4.2, 90, 45),
      _within = ui.Rect.fromLTWH(10.2, 10.2, 30, 15),
      _menu = ui.Rect.fromLTWH(20, 20, 160, 120);

  static const _black = ui.Color(0xFF000000),
      _half = ui.Color(0x80000000),
      _round = ui.Radius.circular(20),
      _oval = ui.Radius.elliptical(20, 24);

  /// The drawings. [image] is any picture.
  static List<WarmUpDrawing> drawings(ui.Image image) => web
      ? _inBrowser(image)
      : wanted
      ? _elsewhere(image)
      : const [];

  // One program or two each, so that none can be felt. Metal makes a program ready for each way of blending when it is first drawn with, some
  // milliseconds on a phone, and does so for a picture beside the page as well as for the page.
  static List<WarmUpDrawing> _elsewhere(ui.Image image) {
    const spot = ui.Rect.fromLTWH(0, 0, 8, 8);
    ui.Paint fill(ui.Color color) => ui.Paint()..color = color;
    ui.Paint shade(ui.Color color) =>
        ui.Paint()
          ..shader = _shade(spot.topLeft, spot.bottomLeft, [color, color]);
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
    const touched = [GlassProgram.lens, GlassProgram.glass];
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
        (c) => c.drawRSuperellipse(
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

  static List<WarmUpDrawing> _inBrowser(ui.Image image) {
    final fill = ui.Paint()..color = _black,
        line = ui.Paint()
          ..color = _black
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 1.5,
        faint = ui.Paint()..color = _half,
        whole = ui.Paint();

    void curve(ui.Canvas c, ui.Paint paint) => c.drawRSuperellipse(
      ui.RSuperellipse.fromRectAndRadius(_within, const ui.Radius.circular(6)),
      paint,
    );

    // The line between two rows, thinner than a pixel's edges.
    void hair(ui.Canvas c) => c.drawLine(
      const ui.Offset(10, 10),
      const ui.Offset(60, 10),
      ui.Paint()
        ..color = _black
        ..strokeWidth = .33,
    );

    // Rounded at some corners only.
    void tab(ui.Canvas c) => c.drawRRect(
      ui.RRect.fromRectAndCorners(
        _within,
        topLeft: const ui.Radius.circular(6),
      ),
      fill,
    );

    void disc(ui.Canvas c, double wide) => c
      ..drawRect(_within, fill)
      ..drawPath(
        ui.Path()..addRRect(
          ui.RRect.fromRectAndRadius(
            ui.Rect.fromLTWH(10, 10, wide, 20),
            const ui.Radius.circular(10),
          ),
        ),
        ui.Paint()
          ..color = _half
          ..blendMode = ui.BlendMode.modulate,
      );

    // What fades is drawn on a layer first, and the layer then laid down with [paint]. Of one thing alone the engine makes no layer.
    void layer(ui.Canvas c, ui.Paint paint) => c
      ..saveLayer(_within, paint)
      ..drawRect(_within, fill)
      ..drawCircle(_within.center, 4, faint)
      ..restore();

    void shaded(ui.Canvas c, GlassProgram program) =>
        _shaded(c, program, image, _within);

    // How far it reaches decides on the program, in pixels: these are all there are, and beyond the last the picture is made smaller, in which
    // its size counts too.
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

    // Its size decides on the program too, by whether its blur just fills a picture of 256 or 512 pixels.
    void shadow(ui.Canvas c, ui.Rect of, double sigma) => c.drawRSuperellipse(
      ui.RSuperellipse.fromRectAndRadius(of, _round),
      ui.Paint()
        ..color = _half
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, sigma),
    );

    // Several shapes of many curves: the engine lays out a page's icons and signs together.
    void icons(ui.Canvas c) {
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

    // What was drawn before and is laid down again as a shader, as an image filter's result is.
    void captured(ui.Canvas c, ui.Paint paint) => c.drawRect(
      _within,
      paint
        ..isAntiAlias = false
        ..shader = ui.ImageShader(
          image,
          ui.TileMode.clamp,
          ui.TileMode.clamp,
          Matrix4.identity().storage,
        ),
    );

    // What a page draws of which no more than half a pixel is in the picture, as when it begins to come in from the side. It is cut in the
    // shader then, though most of it is rounded away.
    void aside(ui.Canvas c, void Function() draw) {
      final edge = size.width / _scale;
      c
        ..save()
        ..clipRect(
          ui.Rect.fromLTWH(edge - .5 / _scale, 0, 40, 80),
          doAntiAlias: false,
        )
        ..translate(edge - 20, 0);
      draw();
      c.restore();
    }

    // A bar's sign out of its blur. One of 61 pixels fills a picture of 64 with its blur, and there is a program for that way and for the other.
    void sharpening(ui.Canvas c, ui.Size of, double sigma) => c.drawImageRect(
      image,
      ui.Offset.zero & of,
      const ui.Offset(20.15, 20.1) & of / _scale,
      ui.Paint()
        ..filterQuality = ui.FilterQuality.medium
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: sigma / _scale,
          sigmaY: sigma / _scale,
          tileMode: ui.TileMode.decal,
        ),
    );

    // The round corners of a sheet or a popover, round what is cut to a card's or a list's. They are ovals as it is pulled, and those at
    // the foot are others than those at the head on a phone.
    void onSheet(
      ui.Canvas c,
      ui.Radius head,
      ui.Radius foot,
      void Function() draw,
    ) {
      c
        ..save()
        ..clipRRect(
          ui.RRect.fromRectAndCorners(
            _large,
            topLeft: head,
            topRight: head,
            bottomLeft: foot,
            bottomRight: foot,
          ),
        );
      draw();
      c.restore();
    }

    void most(ui.Canvas c) => c.drawPath(
      ui.Path()
        ..addRSuperellipse(ui.RSuperellipse.fromRectAndRadius(_large, _round)),
      fill,
    );

    void corner(ui.Canvas c) => c.drawPath(
      ui.Path()..addPolygon([
        _within.topLeft,
        _within.topRight,
        _within.bottomLeft,
      ], true),
      fill,
    );

    void graph(ui.Canvas c) => c.drawPath(
      ui.Path()
        ..moveTo(10, 10)
        ..lineTo(40, 30)
        ..quadraticBezierTo(60, 80, 90, 20),
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = .4,
    );

    // A colour in a round picture.
    void face(ui.Canvas c) => c
      ..save()
      ..clipRRect(
        ui.RRect.fromRectAndRadius(
          const ui.Rect.fromLTWH(12.2, 12.2, 20, 20),
          const ui.Radius.circular(10),
        ),
      )
      ..drawCircle(const ui.Offset(22.2, 22.2), 10, fill)
      ..restore();

    void Function(ui.Canvas) cut(ui.Rect to, void Function(ui.Canvas) draw) =>
        (c) => _cut(c, to, () => draw(c));

    // A sign of a bar's as another page comes: it goes through a blur, [sigma] in pixels, and the words that ask for some take their tone from
    // what is under them.
    void sign(ui.Canvas c, double sigma, {bool words = false}) =>
        c.drawImageRect(
          image,
          const ui.Rect.fromLTWH(0, 0, 64, 64),
          ui.Rect.fromLTWH(20.3, 20.2, words ? 62 : 24, 24),
          ui.Paint()
            ..color = _half
            ..blendMode = words ? ui.BlendMode.difference : ui.BlendMode.srcOver
            ..filterQuality = ui.FilterQuality.medium
            ..imageFilter = sigma == 0
                ? null
                : ui.ImageFilter.blur(
                    sigmaX: sigma / _scale,
                    sigmaY: sigma / _scale,
                    tileMode: ui.TileMode.decal,
                  ),
        );

    // The soft shadow at the edge of a page that comes.
    void edge(ui.Canvas c, double at) => c.drawRect(
      ui.Rect.fromLTWH(10 + at, 10, 18, 40),
      ui.Paint()
        ..shader = _shade(ui.Offset(10 + at, 0), ui.Offset(28 + at, 0), const [
          ui.Color(0x00000000),
          ui.Color(0x06000000),
        ]),
    );

    // A page that comes out of a card or a button, which is cut to its own outline on the way, a path.
    void page(ui.Canvas c, ui.Rect to, double corner, void Function() draw) {
      c
        ..save()
        ..clipPath(_outline(to, corner));
      draw();
      c.restore();
    }

    // What another sheet leaves to see of a small one.
    void uncovered(ui.Canvas c, void Function() draw) {
      c
        ..save()
        ..clipPath(
          _outline(const ui.Rect.fromLTWH(30, 30, 200, 150), 20)
            ..addRect(_large)
            ..fillType = ui.PathFillType.evenOdd,
        );
      _cut(c, _small, draw);
      c.restore();
    }

    // The shadow round it.
    void shadowOfPage(ui.Canvas c, ui.Rect to, double corner) {
      final picture = PageShadow.picture();
      PageShadow.draw(c, picture, to, _outline(to, corner), size: .4, dark: .3);
      picture.dispose();
    }

    // What of a page fades under its bar.
    void fading(ui.Canvas c, ui.Color color) => c.drawRect(
      _large,
      ui.Paint()
        ..color = color
        ..shader = _shade(_large.topLeft, _large.bottomLeft, const [
          ui.Color(0xCCFFFFFF),
          ui.Color(0x00FFFFFF),
        ]),
    );

    // Words that take their tone from what is under them.
    void toned(ui.Canvas c) => _words(c, ui.BlendMode.difference);

    // And words that keep a colour of their own there. They are taken off their layer again, as the page would show them.
    void hued(ui.Canvas c) => c
      ..saveLayer(_within, ui.Paint()..blendMode = ui.BlendMode.color)
      ..drawRect(_within, fill)
      ..drawRect(_within.inflate(4), ui.Paint()..blendMode = ui.BlendMode.clear)
      ..restore();

    // A picture in a colour, as toned words are where they fade.
    void tinted(ui.Canvas c, double at) => c.drawImage(
      image,
      ui.Offset(at, at),
      ui.Paint()
        ..colorFilter = const ui.ColorFilter.mode(_half, ui.BlendMode.srcIn),
    );

    // What goes under a bar, blurred there, is laid down again.
    void faintly(ui.Canvas c, double at, ui.Color color) => c.drawImage(
      image,
      ui.Offset(at, at),
      ui.Paint()
        ..color = color
        ..colorFilter = _faintly,
    );

    // A field's shade on the glass it lies on, which goes by its size too.
    void field(ui.Canvas c, double height) => c.drawPath(
      ui.Path()..addRSuperellipse(
        ui.RSuperellipse.fromRectAndRadius(
          ui.Rect.fromLTWH(10.2, 10.2, 330, height),
          _round,
        ),
      ),
      ui.Paint()
        ..color = _black
        ..blendMode = ui.BlendMode.difference,
    );

    // A panel as it grows out of the round button it comes from, as it is drawn on the page: there its cut is a round rectangle, or a circle
    // while it is still round, and the programs are those of its corners at the page's own scale, so these are drawn at it. In it fade the
    // button's sign and the panel's words, in a layer of their own as they blur; toned words fade apart from them in theirs; and a filled field
    // takes its step in the light and in the dark, as high as on a phone and on a desktop. What lies in the layers is clear, so that nothing shows.
    final dpr =
        ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? _scale;
    ui.RRect round(ui.Rect box) =>
        ui.RRect.fromRectAndRadius(box, const ui.Radius.circular(24));
    // The same cut where its sides lie between pixels and its corners come out not quite equal: a round rectangle of nine parts.
    ui.RRect ninePart(ui.Rect box) => ui.RRect.fromRectAndCorners(
      box,
      topLeft: const ui.Radius.circular(24),
      topRight: const ui.Radius.elliptical(24.01, 24),
      bottomLeft: const ui.Radius.elliptical(24, 24.01),
      bottomRight: const ui.Radius.circular(24.01),
    );
    // A switch's track on its way, on the page and at its scale: a phone's switch in seven colours along it, laid under the page, which leaves it
    // as it is. No two are alike, or they would be drawn as one.
    void switching(ui.Canvas c) {
      const box = ui.Rect.fromLTWH(20, 20, 63, 28);
      c
        ..save()
        ..scale(dpr / _scale)
        ..drawRSuperellipse(
          ui.RSuperellipse.fromRectAndRadius(box, const ui.Radius.circular(14)),
          ui.Paint()
            ..blendMode = ui.BlendMode.dstOver
            ..shader = _shade(box.centerLeft, box.centerRight, [
              for (var i = 0; i <= 6; i++) ui.Color.fromARGB(1, i * 40, 0, 0),
            ]),
        )
        ..restore();
    }

    void Function(ui.Canvas) unfolding(
      ui.RRect cut,
      void Function(ui.Canvas) draw,
    ) => (c) {
      c
        ..save()
        ..scale(dpr / _scale)
        ..clipRRect(cut);
      draw(c);
      c.restore();
    };
    final clear = ui.Paint()
      ..color = const ui.Color(0x00000000)
      ..blendMode = ui.BlendMode.src;
    void blurredOut(ui.Canvas c) => c
      ..saveLayer(null, ui.Paint()..color = _half)
      ..saveLayer(
        null,
        ui.Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: 3,
            sigmaY: 3,
            tileMode: ui.TileMode.decal,
          ),
      )
      ..drawRect(const ui.Rect.fromLTWH(26, 26, 36, 36), clear)
      ..restore()
      ..restore();
    void tonedApart(ui.Canvas c) => c
      ..saveLayer(null, ui.Paint()..color = _half)
      ..translate(40.33, 72.5)
      ..saveLayer(
        const ui.Rect.fromLTWH(-17, -17, 70, 51),
        ui.Paint()
          ..colorFilter = const ui.ColorFilter.mode(_black, ui.BlendMode.srcIn),
      )
      ..drawRect(const ui.Rect.fromLTWH(0, 0, 36, 17), clear)
      ..restore()
      ..restore();
    void Function(ui.Canvas) step(double high, ui.BlendMode blend) =>
        (c) => c.drawPath(
          ui.Path()..addRSuperellipse(
            ui.RSuperellipse.fromRectAndRadius(
              ui.Rect.fromLTWH(40, 72, 200, high),
              ui.Radius.circular(high / 2),
            ),
          ),
          ui.Paint()
            ..color = _black
            ..blendMode = blend,
        );

    // Going back into its button, all of it is cut by the circle the button is to it, with its words and field in it.
    void wordsAt(ui.Canvas c, ui.Offset at, ui.BlendMode blend) {
      final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 17))
        ..pushStyle(
          ui.TextStyle(
            foreground: ui.Paint()
              ..color = _black
              ..blendMode = blend,
          ),
        )
        ..addText('New list');
      final words = builder.build()
        ..layout(const ui.ParagraphConstraints(width: 200));
      c.drawParagraph(words, at);
      words.dispose();
    }

    ui.RRect circle(ui.Rect box) =>
        ui.RRect.fromRectAndRadius(box, ui.Radius.circular(box.width / 2));
    void blurredAlone(ui.Canvas c) => c
      ..saveLayer(
        null,
        ui.Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: 1.1,
            sigmaY: 1.1,
            tileMode: ui.TileMode.decal,
          ),
      )
      ..drawRect(const ui.Rect.fromLTWH(26, 26, 36, 36), clear)
      ..restore();
    void coloured(ui.Canvas c) {
      const all = ui.Rect.fromLTWH(0, 0, 100, 90);
      c
        ..saveLayer(
          all,
          ui.Paint()
            ..colorFilter = const ui.ColorFilter.mode(
              _black,
              ui.BlendMode.srcIn,
            ),
        )
        ..drawRect(all, ui.Paint()..color = _black)
        ..restore();
    }

    return [
      for (final (draw, onPage) in <(void Function(ui.Canvas), bool)>[
        // A page scrolled: what goes under a bar is blurred there, small, and laid down faintly.
        for (final at in const [.25, 0.0])
          ((c) => faintly(c, at, _black), false),
        // Under a bar's edge the page's colours are made stronger, and its blur's.
        ((c) => faintly(c, 0, _half), false),
        ((c) => _shaded(c, .blur, image, _within, _faintly), false),
        (
          (c) => blurred(
            c..scale(1.07),
            const ui.Rect.fromLTWH(20, 20, 24, 24),
            5,
          ),
          false,
        ),
        (
          (c) => blurred(c, const ui.Rect.fromLTWH(20.3, 20.2, 40, 40), 7),
          false,
        ),
        // A page that comes in from the side.
        for (final color in const [_black, _half])
          ((c) => aside(c, () => faintly(c, .25, color)), false),
        ((c) => aside(c, () => shaded(c, .blur)), false),
        ((c) => aside(c, () => c.drawRect(_within, fill)), false),
        // Its bar's signs, in and out of their blur.
        for (final sigma in const [.7, 1.4, 2.7])
          for (final of in const [ui.Size(61, 47), ui.Size(47, 61)])
            ((c) => sharpening(c, of, sigma), false),
        // The longest, a lens: a sheet has it, and what goes to another tab.
        ((c) => shaded(c, .lens), false),
        // Another tab: the page that comes. Words on the page itself count twice: the browser's canvas stands the other way up than a picture,
        // and what looks at the colours under it has programs of its own there.
        (toned, true),
        ((c) => curve(c, line), false),
        ((c) => layer(c, faint), false),
        // A button pressed: a pane, and the light under a finger, at whole pixels and between them.
        ((c) => shaded(c, .glass), false),
        for (final at in const [0.0, .25])
          ((c) => _lit(c, image, ui.Rect.fromLTWH(at, at, 8, 8)), false),
        // One that stays on: the disc under its sign or its word, which takes a share of the glass it lies on.
        for (final wide in const [20.0, 40.0]) ((c) => disc(c, wide), false),
        // A switch on its way between off and on: its track goes from one colour to the other.
        (switching, true),
        // Another page: its icons, panes that flow together, as its buttons do, its edge, and the bars' signs, which change through a blur. More
        // people open a page first than a menu. Panes that flow together are the longest of all; a button that turns into a panel has them too.
        (icons, false),
        (graph, false),
        (hued, true),
        ((c) => shaded(c, .group), false),
        for (final at in const [0.0, .25]) ((c) => edge(c, at), false),
        for (final sigma in const [15.0, 10.0, 6.0, 3.0, 1.5, 0.0]) ...[
          ((c) => sign(c, sigma), false),
          ((c) => sign(c, sigma, words: true), true),
        ],
        // A panel as it grows out of its button, on the page: round still, on whole pixels and between them, then wider and higher, its cut
        // of equal corners and of nearly equal ones.
        for (final box in const [
          ui.Rect.fromLTWH(20, 20, 48, 48),
          ui.Rect.fromLTWH(20.37, 20.37, 48, 48),
          ui.Rect.fromLTWH(20, 20, 51.53, 50.41),
        ])
          (unfolding(round(box), blurredOut), true),
        for (final box in const [
          ui.Rect.fromLTWH(20, 20, 159.02, 124.31),
          ui.Rect.fromLTWH(20, 20, 244.81, 183.29),
        ])
          for (final cut in [round(box), ninePart(box)]) ...[
            (unfolding(cut, blurredOut), true),
            (unfolding(cut, tonedApart), true),
            for (final high in const [48.0, 28.0])
              for (final blend in const [
                ui.BlendMode.difference,
                ui.BlendMode.plus,
              ])
                (unfolding(cut, step(high, blend)), true),
          ],
        // Back into its button: the panel's words and field in the circle it goes into, the button still nearly round, and a cut that is
        // all of a layer in a colour. Not here: the picture a lens takes of the words on its row, as one may when the panel closes on a
        // desktop, is made with a program of its own the first time. Making it ahead would take a lens's own picture of a page, more than a
        // few lines, so it is left.
        for (final high in const [48.0, 28.0])
          for (final blend in const [
            ui.BlendMode.difference,
            ui.BlendMode.plus,
          ])
            (
              unfolding(
                circle(const ui.Rect.fromLTWH(50, 20, 180, 180)),
                step(high, blend),
              ),
              true,
            ),
        // Its words where that circle crosses them: on the page laid under it, which leaves it as it is, and in a picture.
        (
          unfolding(
            circle(const ui.Rect.fromLTWH(50, 20, 180, 180)),
            (c) => wordsAt(c, const ui.Offset(60, 40), ui.BlendMode.dstOver),
          ),
          true,
        ),
        (
          unfolding(
            circle(const ui.Rect.fromLTWH(4, 4, 100, 100)),
            (c) => wordsAt(c, const ui.Offset(8, 20), ui.BlendMode.srcOver),
          ),
          false,
        ),
        for (final draw in [blurredAlone, blurredOut])
          (
            unfolding(
              ninePart(const ui.Rect.fromLTWH(20, 20, 48.02, 48.02)),
              draw,
            ),
            true,
          ),
        (
          unfolding(
            round(const ui.Rect.fromLTWH(4, 4, 90.04, 76.93)),
            coloured,
          ),
          false,
        ),
        // A menu: what lies on it comes out of a blur, and the button's shadow grows to the menu's. That takes six programs, which come by twos
        // and threes as the blur grows.
        for (final sigma in const [2.0, 3.0, 8.0])
          (
            (c) => shadow(c, const ui.Rect.fromLTWH(4.2, 4.2, 40, 53), sigma),
            false,
          ),
        for (final foot in const [_round, _oval])
          (
            (c) => onSheet(
              c,
              _round,
              foot,
              () => _cut(c, _large, () => layer(c, whole)),
            ),
            false,
          ),
        (cut(_large, toned), true),
        (cut(_large, most), false),
        ((c) => blurred(c, _menu, 9), false),
        for (final (of, sigma) in const [
          (ui.Rect.fromLTWH(30, 30, 300, 90), 9.0),
          (_large, 12.0),
        ])
          ((c) => shadow(c, of, sigma), false),
        (cut(_small, (c) => curve(c, fill)), false),
        for (final draw in [
          (ui.Canvas c) => layer(c, whole),
          (ui.Canvas c) => shaded(c, .still),
          (ui.Canvas c) => shaded(c, .bar),
          (ui.Canvas c) => c.drawCircle(_within.center, 4, line),
          corner,
          (ui.Canvas c) => c.drawRect(_within, fill),
        ])
          (cut(_large, draw), false),
        // The other long one, a tail. A tap that comes meanwhile waits for it, so what the first taps take is before it.
        ((c) => shaded(c, .tail), false),
        // A tab's cards and rows.
        (cut(_small, _words), false),
        (cut(_small, toned), true),
        ((c) => onSheet(c, _round, _round, () => layer(c, whole)), false),
        for (final draw in [_words, hair, tab]) (cut(_large, draw), false),
        ((c) => c.drawCircle(_within.center, 4, line), false),
        (tab, false),
        (hair, false),
        (cut(_small, (c) => layer(c, whole)), false),
        for (final sigma in const [4.0, 2.7, 1.4, 1.0, .6, .3])
          ((c) => blurred(c, _menu, sigma), false),
        // On glass with a tail, and a chart as small as a word.
        (toned, false),
        (cut(_small, graph), false),
        // The other cards and rows.
        for (final draw in [
          (ui.Canvas c) => curve(c, fill),
          (ui.Canvas c) => layer(c, faint),
          (ui.Canvas c) => c.drawCircle(_within.center, 4, fill),
        ])
          (cut(_large, draw), false),
        ((c) => curve(c, fill), false),
        (face, false),
        (cut(_small, face), false),
        ((c) => c.drawOval(_within, line), false),
        ((c) => shaded(c, .words), false),
        // The light on a button without glass, round and not.
        ((c) => c.drawCircle(_within.center, 4, _light()), false),
        ((c) => curve(c, _light()), false),
        // A sheet: all that lies on it is cut to its glass.
        (
          (c) => onSheet(
            c,
            _oval,
            _oval,
            () => _cut(c, _large, () => layer(c, whole)),
          ),
          false,
        ),
        // One that another sheet covers in part: that part of its glass isn't drawn.
        for (final p in const <GlassProgram>[.glass, .still])
          ((c) => uncovered(c, () => _shaded(c, p, image, _small)), false),
        for (final (head, foot) in const [
          (_round, _round),
          (_oval, _oval),
          (_round, _oval),
        ])
          (
            (c) => onSheet(
              c,
              head,
              foot,
              () => _cut(c, _large, () => captured(c, ui.Paint())),
            ),
            false,
          ),
        (cut(_large, cut(_small, _words)), false),
        ((c) => captured(c, ui.Paint()..color = _half), false),
        (cut(_large, (c) => shaded(c, .glass)), false),
        // A button that comes or goes: a small thing out of a blur, and in a colour.
        (
          (c) => blurred(
            c..scale(1.07),
            const ui.Rect.fromLTWH(20, 20, 24, 21.5),
            5,
          ),
          false,
        ),
        for (final at in const [0.0, .25]) ((c) => tinted(c, at), false),
        // A sheet that comes out of a button or a card: what lies on it is a picture on the way, its words are one in a colour, a field on it has
        // its shade, and the button's sign is drawn from its outline, as words of this size are.
        (
          (c) => _words(
            c
              ..scale(12)
              ..translate(-9, -12),
          ),
          false,
        ),
        (
          (c) => onSheet(
            c..scale(1.5),
            _round,
            _round,
            () => c.drawImage(image, ui.Offset.zero, whole),
          ),
          false,
        ),
        for (final to in const [_large, _small]) ...[
          (cut(to, (c) => tinted(c, .25)), false),
          (
            cut(
              to,
              (c) => layer(
                c,
                ui.Paint()
                  ..colorFilter = const ui.ColorFilter.mode(
                    _half,
                    ui.BlendMode.srcIn,
                  ),
              ),
            ),
            false,
          ),
        ],
        for (final onPage in const [true, false])
          for (final height in const [44.0, 140.0]) ...[
            ((c) => field(c, height), onPage),
            (cut(_large, (c) => field(c, height)), onPage),
          ],
        // A page that comes out of a card or a button: its shadow, what it grows out of, itself while it is faint, and its bar's edge.
        for (final to in const [_small, _large])
          for (final corner in const [3.0, 48.0])
            ((c) => shadowOfPage(c, to, corner), false),
        for (final to in const [_small, _large]) ...[
          (
            (c) => page(
              c,
              to,
              48,
              () => layer(
                c
                  ..translate(6.3, 5.2)
                  ..scale(.7),
                faint,
              ),
            ),
            false,
          ),
          for (final color in const [_black, _half])
            ((c) => page(c, to, 48, () => fading(c, color)), false),
        ],
        ((c) => page(c, _large, 3, () => c.drawRect(_large, fill)), false),
        (
          (c) => page(
            c,
            _large,
            48,
            () => c.drawImageRect(
              image,
              const ui.Rect.fromLTWH(0, 0, 64, 64),
              const ui.Rect.fromLTWH(20.3, 30.2, 45, 45),
              ui.Paint()
                ..color = _half
                ..filterQuality = ui.FilterQuality.medium,
            ),
          ),
          false,
        ),
        (
          (c) => page(
            c,
            _large,
            48,
            () => c.drawImageRect(
              image,
              const ui.Rect.fromLTWH(0, 0, 64, 64),
              _large,
              ui.Paint()..filterQuality = ui.FilterQuality.low,
            ),
          ),
          false,
        ),
        // What a context menu lifts, cut to its outline: a preview faint as it comes, a photograph in it, which is drawn smaller than it is. What
        // is held is cut to a rectangle at first.
        for (final to in const [_small, _large])
          for (final color in const [_black, _half])
            (
              (c) =>
                  page(c, to, 20, () => captured(c, ui.Paint()..color = color)),
              false,
            ),
        ((c) => page(c, _small, 20, () => c.drawRect(_small, fill)), false),
        for (final draw in [most, _words])
          (
            (c) {
              c
                ..save()
                ..clipPath(ui.Path()..addRect(_within));
              draw(c);
              c.restore();
            },
            false,
          ),
        // The glass in it, small at first and then large, what goes under its bar, and the button's words as they get larger.
        for (final p in const <GlassProgram>[.glass, .still])
          (cut(_small, (c) => shaded(c, p)), false),
        for (final to in const [_small, _large])
          (cut(to, (c) => shaded(c, .lens)), false),
        for (final (at, color) in const [
          (.25, _black),
          (.25, _half),
          (0.0, _half),
        ])
          (cut(_large, (c) => faintly(c, at, color)), false),
        ((c) => faintly(c, .25, _half), false),
        ((c) => _words(c..scale(6.1)), false),
        // A chosen segment's words on a sheet, and what is round there.
        (cut(_small, cut(_within, _words)), false),
        (cut(_small, (c) => c.drawCircle(_within.center, 4, fill)), false),
        // A pane that rests, and the blur of the page.
        for (final p in const <GlassProgram>[.still, .blur])
          ((c) => shaded(c, p), false),
        for (final to in const [_small, _large])
          (cut(to, (c) => shadow(c, _large, 12)), false),
      ])
        (
          program: null,
          draw: (c) {
            c.scale(_scale);
            draw(c);
            // The browser leaves out what is drawn last under a page that covers it all. The second looks at the first, which keeps that.
            if (onPage) draw(c);
          },
          onPage: onPage,
        ),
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
    ..shader = ui.Gradient.radial(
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

  static void _cut(ui.Canvas c, ui.Rect to, void Function() draw) {
    c
      ..save()
      ..clipRSuperellipse(ui.RSuperellipse.fromRectAndRadius(to, _round));
    draw();
    c.restore();
  }

  // As all gradients here are: see [spreadStops].
  static ui.Gradient _shade(ui.Offset from, ui.Offset to, List<ui.Color> of) {
    final (:colors, :stops) = spreadStops(of);
    return ui.Gradient.linear(from, to, colors, stops);
  }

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
    c.drawParagraph(word, _within.topLeft);
    word.dispose();
  }
}
