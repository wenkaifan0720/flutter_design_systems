import 'dart:ui' as ui;

import 'programs.dart';
import 'stops.dart';

const _black = ui.Color(0xFF000000), _half = ui.Color(0x80000000);

/// Draws something.
typedef Draw = void Function(ui.Canvas c);

ui.RRect _rr(ui.Rect r, double k) =>
    ui.RRect.fromRectAndRadius(r, ui.Radius.circular(k));
ui.RSuperellipse _se(ui.Rect r, double k) =>
    ui.RSuperellipse.fromRectAndRadius(r, ui.Radius.circular(k));

void _words(
  ui.Canvas c,
  ui.Offset at, {
  double size = 17,
  ui.BlendMode blend = ui.BlendMode.srcOver,
  ui.Color color = _black,
}) {
  final b = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: size))
    ..pushStyle(
      ui.TextStyle(
        foreground: ui.Paint()
          ..color = color
          ..blendMode = blend,
      ),
    )
    ..addText('Aa');
  final p = b.build()..layout(const ui.ParagraphConstraints(width: 400));
  c.drawParagraph(p, at);
  p.dispose();
}

void _glass(ui.Canvas c, GlassProgram program, ui.Image image, ui.Rect to) {
  final shader = GlassPrograms.of(program)!.fragmentShader();
  for (var k = 0; k < program.pictures; k++) {
    shader.setImageSampler(k, image, filterQuality: ui.FilterQuality.low);
  }
  c.drawRect(to, GlassPrograms.paint(shader));
  shader.dispose();
}

/// TRIAL: everything the parts are made of, within every way they are cut, by a number. [Ahead] names those that Stint's walk needs. The parts
/// themselves should say what they draw with; then this file goes.
List<(String, Draw, bool)> extra(ui.Image image) {
  final fill = ui.Paint()..color = _black;
  // From the corner of the cut on, so that it cuts.
  const box = ui.Rect.fromLTWH(4.2, 4.2, 52.4, 31.3), mid = ui.Offset(30, 20);
  final line = ui.Paint()
    ..color = _black
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.5;
  final arc = ui.Paint()
    ..color = _black
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = ui.StrokeCap.round;
  ui.Paint shade(int stops, bool clear) {
    final more = stops <= 3
        ? (
            colors: [
              for (var i = 0; i < stops; i++)
                ui.Color.fromARGB(clear ? 255 - i * 12 : 255, i * 12, 0, 0),
            ],
            stops: [for (var i = 0; i < stops; i++) i / (stops - 1)],
          )
        : spreadStops([
            for (var i = 0; i < stops; i++)
              ui.Color.fromARGB(clear ? 255 - i * 12 : 255, i * 12, 0, 0),
          ]);
    return ui.Paint()
      ..shader = ui.Gradient.linear(
        box.centerLeft,
        box.centerRight,
        more.colors,
        more.stops,
      );
  }

  ui.Paint light(int stops) => ui.Paint()
    ..shader = ui.Gradient.radial(
      mid,
      20,
      [
        for (var i = 0; i < stops; i++)
          ui.Color.fromRGBO(255, 255, 255, i / stops),
      ],
      [for (var i = 0; i < stops; i++) i / (stops - 1)],
    );
  ui.Paint soft(double sigma, [ui.BlendMode blend = ui.BlendMode.srcOver]) =>
      ui.Paint()
        ..color = _half
        ..blendMode = blend
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, sigma);
  final things = <String, Draw>{
    'fill': (c) => c.drawRect(box, fill),
    'fill sharp': (c) => c.drawRect(
      box,
      ui.Paint()
        ..color = _black
        ..isAntiAlias = false,
    ),
    'hair': (c) =>
        c.drawRect(const ui.Rect.fromLTWH(4.2, 6.1, 50.3, .33), fill),
    'turned fill': (c) => c
      ..save()
      ..translate(20, 6)
      ..rotate(.3)
      ..drawRect(const ui.Rect.fromLTWH(-9, -4, 34.4, 19.3), fill)
      ..restore(),
    'round': (c) => c.drawRRect(_rr(box, 6), fill),
    'round toned': (c) => c.drawRRect(
      _rr(box, 6),
      ui.Paint()
        ..color = _half
        ..blendMode = ui.BlendMode.difference,
    ),
    'round plus': (c) => c.drawRRect(
      _rr(box, 6),
      ui.Paint()
        ..color = _half
        ..blendMode = ui.BlendMode.plus,
    ),
    'round line': (c) => c.drawRRect(_rr(box, 6), line),
    'round face': (c) =>
        c.drawDRRect(_rr(box, 8), _rr(box.deflate(1.5), 6.5), fill),
    'superellipse': (c) => c.drawRSuperellipse(_se(box, 6), fill),
    'superellipse line': (c) => c.drawRSuperellipse(_se(box, 6), line),
    'disc': (c) => c.drawCircle(const ui.Offset(14, 12), 9, fill),
    'disc toned': (c) => c.drawCircle(
      const ui.Offset(14, 12),
      9,
      ui.Paint()
        ..color = _half
        ..blendMode = ui.BlendMode.difference,
    ),
    'ring': (c) => c.drawCircle(const ui.Offset(14, 12), 9, line),
    'ring toned': (c) => c.drawCircle(
      const ui.Offset(14, 12),
      9,
      ui.Paint()
        ..color = _half
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..blendMode = ui.BlendMode.difference,
    ),
    'oval': (c) => c.drawOval(box, fill),
    'oval line': (c) => c.drawOval(box, line),
    'short arc': (c) =>
        c.drawArc(const ui.Rect.fromLTWH(4.2, 4.2, 20, 20), 0, 2, false, arc),
    'long arc': (c) =>
        c.drawArc(const ui.Rect.fromLTWH(4.2, 4.2, 20, 20), 0, 5, false, arc),
    'curve': (c) => c.drawPath(
      ui.Path()
        ..moveTo(5, 5)
        ..quadraticBezierTo(40, 60, 50, 12)
        ..close(),
      fill,
    ),
    'tick': (c) => c.drawPath(
      ui.Path()
        ..moveTo(5, 8)
        ..quadraticBezierTo(16, 26, 20, 22)
        ..lineTo(28, 12),
      arc,
    ),
    'bent': (c) => c.drawPath(
      ui.Path()
        ..moveTo(5, 8)
        ..lineTo(20, 22)
        ..lineTo(38, 12),
      arc,
    ),
    'straight': (c) =>
        c.drawLine(const ui.Offset(4.2, 8), const ui.Offset(40, 22), arc),
    for (final stops in [2, 3, 6, 12, 20])
      for (final clear in [false, true]) ...{
        'shade $stops $clear': (c) => c.drawRect(
          const ui.Rect.fromLTWH(5, 5, 52, 31),
          shade(stops, clear),
        ),
        'shade $stops $clear smooth': (c) =>
            c.drawRect(box, shade(stops, clear)),
        'shaded superellipse $stops $clear': (c) =>
            c.drawRSuperellipse(_se(box, 6), shade(stops, clear)),
      },
    'shade plus': (c) =>
        c.drawRect(box, shade(2, true)..blendMode = ui.BlendMode.plus),
    for (final stops in [2, 6, 13]) ...{
      'lit disc $stops': (c) =>
          c.drawCircle(const ui.Offset(14, 12), 9, light(stops)),
      'lit superellipse $stops': (c) =>
          c.drawRSuperellipse(_se(box, 6), light(stops)),
      'lit fill $stops': (c) =>
          c.drawRect(box, light(stops)..blendMode = ui.BlendMode.plus),
    },
    'picture': (c) => c.drawImage(image, const ui.Offset(4, 4), ui.Paint()),
    'picture faint': (c) =>
        c.drawImage(image, const ui.Offset(4, 4), ui.Paint()..color = _half),
    'picture smooth': (c) => c.drawImageRect(
      image,
      const ui.Rect.fromLTWH(0, 0, 64, 64),
      box,
      ui.Paint()..filterQuality = ui.FilterQuality.low,
    ),
    'picture smooth faint': (c) => c.drawImageRect(
      image,
      const ui.Rect.fromLTWH(0, 0, 64, 64),
      box,
      ui.Paint()
        ..color = _half
        ..filterQuality = ui.FilterQuality.low,
    ),
    'picture fine': (c) => c.drawImageRect(
      image,
      const ui.Rect.fromLTWH(0, 0, 64, 64),
      box,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    ),
    'picture fine faint': (c) => c.drawImageRect(
      image,
      const ui.Rect.fromLTWH(0, 0, 64, 64),
      box,
      ui.Paint()
        ..color = _half
        ..filterQuality = ui.FilterQuality.medium,
    ),
    'layer': (c) => c
      ..saveLayer(box, ui.Paint())
      ..drawRect(box, fill)
      ..restore(),
    'layer faint': (c) => c
      ..saveLayer(box, ui.Paint()..color = _half)
      ..drawRect(box, fill)
      ..restore(),
    'layer tinted': (c) => c
      ..saveLayer(
        box,
        ui.Paint()
          ..colorFilter = const ui.ColorFilter.mode(_half, ui.BlendMode.srcIn),
      )
      ..drawRect(box, fill)
      ..restore(),
    'layer plus': (c) => c
      ..saveLayer(box, ui.Paint()..blendMode = ui.BlendMode.plus)
      ..drawRect(box, fill)
      ..restore(),
    for (final sigma in [.4, 1.0, 1.7, 2.6, 5.0])
      'layer blurred $sigma': (c) => c
        ..saveLayer(
          box,
          ui.Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: ui.TileMode.decal,
            ),
        )
        ..drawRect(box, fill)
        ..restore(),
    'words': (c) => _words(c, const ui.Offset(5, 3)),
    'words faint': (c) => _words(c, const ui.Offset(5, 3), color: _half),
    'words toned': (c) =>
        _words(c, const ui.Offset(5, 3), blend: ui.BlendMode.difference),
    'words plus': (c) =>
        _words(c, const ui.Offset(5, 3), blend: ui.BlendMode.plus),
    'words small': (c) => _words(c, const ui.Offset(5, 3), size: 6),
    'words small toned': (c) => _words(
      c,
      const ui.Offset(5, 3),
      size: 6,
      blend: ui.BlendMode.difference,
    ),
    'words small plus': (c) =>
        _words(c, const ui.Offset(5, 3), size: 6, blend: ui.BlendMode.plus),
    'words large': (c) => _words(c, const ui.Offset(4, -20), size: 40),
    'words larger': (c) => _words(c, const ui.Offset(4, -20), size: 60),
    'words huge': (c) => _words(c, const ui.Offset(4, -30), size: 110),
    'disc shadow': (c) => c.drawCircle(const ui.Offset(16, 16), 12, soft(3.2)),
    'round shadow': (c) => c.drawRRect(_rr(box, 9), soft(2.9)),
    'round shadow wide': (c) => c.drawRRect(_rr(box, 9), soft(9.4)),
    'fill shadow': (c) => c.drawRect(box, soft(3.1)),
    for (final sigma in [.3, .7, 1.1, 1.6, 7.0])
      'superellipse shadow $sigma': (c) =>
          c.drawRSuperellipse(_se(box, 9), soft(sigma)),
    for (final p in GlassProgram.values)
      p.name: (c) => _glass(c, p, image, box),
  };
  final cuts = <String, Draw>{
    '': (c) {},
    'in rect': (c) => c.clipRect(const ui.Rect.fromLTWH(6.3, 6.3, 44.7, 25.6)),
    'in round': (c) =>
        c.clipRRect(_rr(const ui.Rect.fromLTWH(4.2, 4.2, 200, 150), 20)),
    'in small round': (c) =>
        c.clipRRect(_rr(const ui.Rect.fromLTWH(4.2, 4.2, 50, 28), 9)),
    'in circle': (c) =>
        c.clipRRect(_rr(const ui.Rect.fromLTWH(4.2, 4.2, 30, 30), 15)),
    'in ellipses': (c) => c.clipRRect(
      ui.RRect.fromRectAndRadius(
        const ui.Rect.fromLTWH(4.2, 4.2, 200, 150),
        const ui.Radius.elliptical(20, 24),
      ),
    ),
    'in superellipse': (c) => c.clipRSuperellipse(
      _se(const ui.Rect.fromLTWH(4.2, 4.2, 200, 150), 20),
    ),
    'in small superellipse': (c) =>
        c.clipRSuperellipse(_se(const ui.Rect.fromLTWH(4.2, 4.2, 50, 28), 9)),
    'in two': (c) => c
      ..clipRSuperellipse(_se(const ui.Rect.fromLTWH(4.2, 4.2, 200, 150), 20))
      ..clipRSuperellipse(_se(const ui.Rect.fromLTWH(5.2, 5.2, 50, 28), 9)),
    'in round and superellipse': (c) => c
      ..clipRRect(_rr(const ui.Rect.fromLTWH(4.2, 4.2, 200, 150), 20))
      ..clipRSuperellipse(_se(const ui.Rect.fromLTWH(5.2, 5.2, 50, 28), 9)),
  };
  return [
    for (final MapEntry(key: cut, value: clip) in cuts.entries)
      for (final MapEntry(key: name, value: draw) in things.entries)
        (
          cut.isEmpty ? name : '$name $cut',
          (c) {
            c
              ..save()
              ..scale(2);
            clip(c);
            draw(c);
            c.restore();
          },
          false,
        ),
  ];
}
