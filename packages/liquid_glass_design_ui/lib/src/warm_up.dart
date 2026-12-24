import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Matrix4;

import 'programs.dart';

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
/// An app on iOS or a desktop brings its shaders compiled. There they are a few small ones: each shader once, the blurs what lies on a menu
/// comes out of, and the light under a finger. On Android there are none: some of its graphics drivers can stand still over them.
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

  static List<WarmUpDrawing> _elsewhere(ui.Image image) {
    const spot = ui.Rect.fromLTWH(0, 0, 8, 8);
    return [
      for (final program in GlassProgram.values)
        (
          program: program,
          draw: (c) => _shaded(c, program, image, spot),
          onPage: false,
        ),
      for (final draw in <void Function(ui.Canvas)>[
        for (final sigma in const [9.0, 4.0, 3.0, 2.0, 1.0, .6, .3])
          (c) => c.drawImage(
            image,
            ui.Offset.zero,
            ui.Paint()
              ..imageFilter = ui.ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: ui.TileMode.decal,
              ),
          ),
        for (final at in const [0.0, .5])
          (c) => _lit(c, image, spot.translate(at, at)),
      ])
        (program: null, draw: draw, onPage: false),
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

    // Words that take their tone from what is under them.
    void toned(ui.Canvas c) => _words(c, ui.BlendMode.difference);

    return [
      for (final (draw, onPage) in <(void Function(ui.Canvas), bool)>[
        // A page scrolled: what goes under a bar is blurred there, small, and laid down faintly.
        for (final at in const [.25, 0.0])
          (
            (c) => c.drawImage(
              image,
              ui.Offset(at, at),
              ui.Paint()
                ..colorFilter = const ui.ColorFilter.matrix([
                  ...[1, 0, 0, 0, 0],
                  ...[0, 1, 0, 0, 0],
                  ...[0, 0, 1, 0, 0],
                  ...[0, 0, 0, .5, 0],
                ]),
            ),
            false,
          ),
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
        // The other long ones: panes that flow together, and a tail. A tap that comes meanwhile waits for one of them, so what the first taps take
        // is before them.
        for (final p in const <GlassProgram>[.group, .tail])
          ((c) => shaded(c, p), false),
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
        (graph, false),
        (cut(_small, graph), false),
        // The other cards and rows.
        for (final draw in [
          (ui.Canvas c) => curve(c, fill),
          (ui.Canvas c) => layer(c, faint),
          (ui.Canvas c) => c.drawCircle(_within.center, 4, fill),
        ])
          (cut(_large, draw), false),
        ((c) => curve(c, fill), false),
        (icons, false),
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
        for (final at in const [0.0, .25])
          (
            (c) => c.drawImage(
              image,
              ui.Offset(at, at),
              ui.Paint()
                ..colorFilter = const ui.ColorFilter.mode(
                  _half,
                  ui.BlendMode.srcIn,
                ),
            ),
            false,
          ),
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
    ui.Rect to,
  ) {
    final shader = GlassPrograms.of(program)!.fragmentShader();
    for (var k = 0; k < program.pictures; k++) {
      shader.setImageSampler(k, image, filterQuality: ui.FilterQuality.low);
    }
    c.drawRect(to, GlassPrograms.paint(shader));
    shader.dispose();
  }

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

  static void _cut(ui.Canvas c, ui.Rect to, void Function() draw) {
    c
      ..save()
      ..clipRSuperellipse(ui.RSuperellipse.fromRectAndRadius(to, _round));
    draw();
    c.restore();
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
