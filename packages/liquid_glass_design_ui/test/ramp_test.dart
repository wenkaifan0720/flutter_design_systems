@Tags(['alone'])
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/ramp.dart';

const _size = Size(180, 90);

Future<Uint8List> _drawn(ui.Shader shader) async {
  final rec = ui.PictureRecorder();
  ui.Canvas(rec).drawRect(Offset.zero & _size, ui.Paint()..shader = shader);
  final picture = rec.endRecording(),
      image = await picture.toImage(_size.width.toInt(), _size.height.toInt());
  picture.dispose();
  final data = await image.toByteData();
  image.dispose();
  return data!.buffer.asUint8List();
}

int _apart(Uint8List a, Uint8List b) {
  var most = 0;
  for (var i = 0; i < a.length; i++) {
    most = math.max(most, (a[i] - b[i]).abs());
  }
  return most;
}

void main() {
  final own = Ramp.own;
  setUp(() => Ramp.own = true);
  tearDown(() => Ramp.own = own);

  // First of all, as the shader stays for all the others.
  testWidgets('ramp: a gradient sees to its shader by itself', (t) async {
    const it = GlassLinearGradient(colors: [_black, _white]);
    expect(it.createShader(Offset.zero & _size), _flutters);
    await t.runAsync(() async {
      for (var i = 0; i < 100 && !Ramp.ready; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(it.createShader(Offset.zero & _size), isNot(_flutters));
  });

  // What the parts have: a veil, a light, a switch's track, a chart's fill, and more colours than it takes.
  final some = <String, (List<Color>, List<double>?)>{
    'two colours': (const [Color(0xFF102040), Color(0xFFE0D0B0)], null),
    'one that gets clear': (const [Color(0xFF000000), Color(0x00000000)], null),
    'three at places of their own': (
      const [Color(0xE6FFFFFF), Color(0xDEFFFFFF), Color(0x20208040)],
      const [0, .6, 1],
    ),
    'some that begin and end within': (
      const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FF8000)],
      const [.2, .5, .8],
    ),
    'a step': (
      const [
        Color(0xFF2060C0),
        Color(0xFF2060C0),
        Color(0xFFC06020),
        Color(0xFFC06020),
      ],
      const [0, .5, .5, 1],
    ),
    // Flutter takes it as at the one before.
    'a stop below the one before': (
      const [
        Color(0xFF2060C0),
        Color(0xFFE0D0B0),
        Color(0xFFC02060),
        Color(0xFF106040),
      ],
      const [0, .8, .2, 1],
    ),
    'stops beyond the ends': (
      const [Color(0xFF102040), Color(0xFFE0D0B0), Color(0xFFC06020)],
      const [-.5, .3, 1.4],
    ),
    'thirteen': (
      [for (var i = 0; i <= 12; i++) Color.fromRGBO(255, 255, 255, i / 12)],
      null,
    ),
    'sixteen': (
      [for (var i = 0; i < 16; i++) Color.fromRGBO(i * 17, 40, 90, 1)],
      null,
    ),
  };

  for (final MapEntry(key: name, value: (colors, stops)) in some.entries) {
    testWidgets('ramp: $name look as Flutter\'s, along a line and round', (
      t,
    ) async {
      await t.runAsync(() async {
        await Ramp.load();
        expect(Ramp.ready, isTrue);
        const from = Offset(10, 20), to = Offset(160, 70);
        final all =
            stops ??
            [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
        // A step has its two sides on either side of a line that may lie half a pixel off: it isn't looked at there.
        final step = name == 'a step' || name == 'a stop below the one before';
        for (final (mine, flutters) in [
          (
            Ramp.linear(from, to, colors, stops),
            ui.Gradient.linear(from, to, colors, all),
          ),
          (
            Ramp.radial(const Offset(80, 40), 70, colors, stops),
            ui.Gradient.radial(const Offset(80, 40), 70, colors, all),
          ),
        ]) {
          final a = await _drawn(mine), b = await _drawn(flutters);
          if (step) {
            var off = 0;
            for (var i = 0; i < a.length; i++) {
              if ((a[i] - b[i]).abs() > 2) off++;
            }
            expect(off / a.length, lessThan(.02));
          } else {
            expect(_apart(a, b), lessThanOrEqualTo(2));
          }
        }
      });
    });
  }

  // The middle of the 65th pixel lies on the step to the last digit.
  testWidgets('ramp: on a step it has the colour Flutter has', (t) async {
    await t.runAsync(() async {
      await Ramp.load();
      const at = 64.5 / 128;
      for (final stops in const [
        [0.0, at, at, 1.0],
        [0.0, 1.0, at, 1.0],
        [at, at, at, 1.0],
        // Just past it, and two that are all but one.
        [0.0, at + 5e-6, at + 5e-6, 1.0],
        [0.0, at + 1e-6, at + 3e-6, 1.0],
      ]) {
        const colors = [
          Color(0xFF2060C0),
          Color(0xFF20C060),
          Color(0xFFC06020),
          Color(0xFFE0E0E0),
        ];
        for (final (mine, flutters) in [
          (
            Ramp.linear(Offset.zero, const Offset(128, 0), colors, stops),
            ui.Gradient.linear(
              Offset.zero,
              const Offset(128, 0),
              colors,
              stops,
            ),
          ),
          (
            Ramp.radial(const Offset(0, .5), 128, colors, stops),
            ui.Gradient.radial(const Offset(0, .5), 128, colors, stops),
          ),
        ]) {
          final a = await _drawn(mine), b = await _drawn(flutters);
          for (var i = 0; i < 128 * 4; i++) {
            expect(
              a[i],
              moreOrLessEquals(b[i].toDouble(), epsilon: 2),
              reason: '$stops, at ${i ~/ 4}',
            );
          }
        }
      }
    });
  });

  // No angle leads to the point it turns round. A graphics chip gives that the middle of the gradient, as Skia's own shader has it.
  testWidgets('ramp: a sweep has a colour in its very middle', (t) async {
    await t.runAsync(() async {
      await Ramp.load();
      final all = await _drawn(
        Ramp.sweep(const Offset(80.5, 40.5), const [
          Color(0xFFC00000),
          Color(0xFF00C000),
          Color(0xFF0000C0),
        ]),
      );
      final i = (40 * _size.width.toInt() + 80) * 4;
      expect(all.sublist(i, i + 4), [0, closeTo(192, 1), 0, 255]);
    });
  });

  // Every kind, drawn here and by Flutter, which take the same.
  final kinds = <String, List<_Make>>{
    'along a line': [
      for (final make in [Ramp.linear, ui.Gradient.linear])
        (colors, stops, tile, matrix) => make(
          const Offset(50, 20),
          const Offset(110, 50),
          colors,
          stops,
          tile,
          matrix,
        ),
    ],
    for (final (name, radius, focal, focalRadius) in const [
      ('out from a point', 35.0, null, 0.0),
      ('out from a focus', 35.0, Offset(68, 32), 0.0),
      ('out from a circle within', 35.0, Offset(74, 36), 9.0),
      ('out from a circle round its middle', 35.0, Offset(80, 40), 9.0),
      ('from one circle to a larger one', 30.0, Offset(30, 50), 8.0),
      ('from one circle to one as large', 16.0, Offset(30, 50), 16.0),
      ('in from a larger circle', 9.0, Offset(74, 36), 35.0),
    ])
      name: [
        for (final make in [Ramp.radial, ui.Gradient.radial])
          (colors, stops, tile, matrix) => make(
            const Offset(80, 40),
            radius,
            colors,
            stops,
            tile,
            matrix,
            focal,
            focalRadius,
          ),
      ],
    for (final (name, from, to) in const [
      ('all the way round a point', 0.0, math.pi * 2),
      ('a part of the way round a point', .6, 2.9),
    ])
      name: [
        for (final make in [Ramp.sweep, ui.Gradient.sweep])
          (colors, stops, tile, matrix) =>
              make(const Offset(80, 40), colors, stops, tile, from, to, matrix),
      ],
  };
  // Turned, stretched, leant and moved.
  final laid =
      (Matrix4.translationValues(24, -9, 0)
            ..rotateZ(.4)
            ..setEntry(0, 1, -.7))
          .storage;
  for (final MapEntry(key: name, value: [mine, flutters]) in kinds.entries) {
    testWidgets('ramp: it looks as Flutter\'s $name', (t) async {
      await t.runAsync(() async {
        await Ramp.load();
        for (final tile in TileMode.values) {
          for (final matrix in [null, laid]) {
            for (final (colors, stops) in [
              some['two colours']!,
              some['three at places of their own']!,
              (
                [
                  for (var i = 0; i < 64; i++)
                    HSVColor.fromAHSV(1, i * 5, .7, .9).toColor(),
                ],
                [for (var i = 0; i < 64; i++) i / 63],
              ),
            ]) {
              final it = mine(colors, stops, tile, matrix);
              expect(it, isNot(_flutters));
              final a = await _drawn(it),
                  b = await _drawn(flutters(colors, stops, tile, matrix));
              // Where it begins anew or ends, the line may lie a pixel off in a few places.
              var off = 0;
              for (var i = 0; i < a.length; i++) {
                if ((a[i] - b[i]).abs() > 2) off++;
              }
              expect(
                off / a.length,
                lessThan(.0005),
                reason: '$tile, ${colors.length} colours, $matrix',
              );
            }
          }
        }
      });
    });
  }

  testWidgets('ramp: what it doesn\'t take is drawn by Flutter', (t) async {
    await t.runAsync(Ramp.load);
    const a = Offset.zero, b = Offset(9, 0), two = [_black, _white];
    final many = [for (var i = 0; i < 65; i++) Color(0xFF000000 + i)];
    final leaning = (Matrix4.identity()..setEntry(3, 0, .01)).storage,
        flat = Matrix4.diagonal3Values(1, 0, 1).storage;
    for (final it in [
      Ramp.linear(a, b, many),
      Ramp.radial(a, 9, many),
      Ramp.sweep(a, many),
      Ramp.linear(a, a, two),
      Ramp.radial(a, 0, two),
      for (final space in [ui.ColorSpace.displayP3, ui.ColorSpace.extendedSRGB])
        Ramp.linear(a, b, [
          _black,
          Color.from(alpha: 1, red: .9, green: .5, blue: .2, colorSpace: space),
        ]),
      for (final matrix in [leaning, flat])
        Ramp.linear(a, b, two, null, TileMode.clamp, matrix),
    ]) {
      expect(it, _flutters);
    }
    expect(Ramp.linear(a, b, many.take(64).toList()), isNot(_flutters));
    // It says so as Flutter does.
    expect(() => Ramp.linear(a, b, two, [0, .5, 1]), throwsArgumentError);
  });

  testWidgets('ramp: apps for phones and desktops have Flutter\'s own', (
    t,
  ) async {
    await t.runAsync(Ramp.load);
    Ramp.own = own;
    expect((Ramp.own, Ramp.ready), (false, false));
    const two = [Color(0xFF000000), Color(0xFFFFFFFF)];
    expect(Ramp.linear(Offset.zero, const Offset(9, 0), two), _flutters);
    expect(
      const GlassLinearGradient(colors: two).createShader(Offset.zero & _size),
      _flutters,
    );
  });

  // Each beside Flutter's of the same name.
  const colors = [Color(0xFFFF9500), Color(0xFF5856D6), Color(0x4000C7BE)],
      stops = [.1, .4, 1.0];
  final named = <(Gradient, Gradient)>[
    for (final tile in TileMode.values)
      for (final transform in [null, const GradientRotation(.7)]) ...[
        (
          GlassLinearGradient(
            begin: AlignmentDirectional.topStart,
            end: Alignment.center,
            colors: colors,
            stops: stops,
            tileMode: tile,
            transform: transform,
          ),
          LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: Alignment.center,
            colors: colors,
            stops: stops,
            tileMode: tile,
            transform: transform,
          ),
        ),
        (
          GlassRadialGradient(
            center: AlignmentDirectional.centerStart,
            radius: .6,
            colors: colors,
            stops: stops,
            tileMode: tile,
            focal: const AlignmentDirectional(-.8, .2),
            focalRadius: .1,
            transform: transform,
          ),
          RadialGradient(
            center: AlignmentDirectional.centerStart,
            radius: .6,
            colors: colors,
            stops: stops,
            tileMode: tile,
            focal: const AlignmentDirectional(-.8, .2),
            focalRadius: .1,
            transform: transform,
          ),
        ),
        (
          GlassSweepGradient(
            center: const AlignmentDirectional(-.5, 0),
            startAngle: .3,
            endAngle: 4,
            colors: colors,
            stops: stops,
            tileMode: tile,
            transform: transform,
          ),
          SweepGradient(
            center: const AlignmentDirectional(-.5, 0),
            startAngle: .3,
            endAngle: 4,
            colors: colors,
            stops: stops,
            tileMode: tile,
            transform: transform,
          ),
        ),
      ],
  ];
  testWidgets('ramp: a gradient of ours is Flutter\'s of its name', (t) async {
    await t.runAsync(() async {
      await Ramp.load();
      for (final (mine, flutters) in named) {
        for (final way in TextDirection.values) {
          const box = Rect.fromLTWH(12, 6, 150, 80);
          Future<Uint8List> of(Gradient it) =>
              _drawn(it.createShader(box, textDirection: way));
          final a = await of(mine), b = await of(flutters);
          var off = 0;
          for (var i = 0; i < a.length; i++) {
            if ((a[i] - b[i]).abs() > 2) off++;
          }
          expect(off / a.length, lessThan(.0005), reason: '$mine, $way');
          // And in every way but in what draws it.
          Ramp.own = false;
          expect(_apart(await of(mine), b), 0, reason: '$mine, $way');
          Ramp.own = true;
        }
      }
    });
  });

  testWidgets('ramp: a gradient stays one as it changes', (t) async {
    await t.runAsync(Ramp.load);
    const box = Rect.fromLTWH(0, 0, 180, 90);
    for (final (mine, flutters) in named) {
      for (final (it, its) in [
        (Gradient.lerp(null, mine, .3), Gradient.lerp(null, flutters, .3)),
        (Gradient.lerp(mine, null, .3), Gradient.lerp(flutters, null, .3)),
        (
          Gradient.lerp(mine.fromColor(_white), mine, .3),
          Gradient.lerp(flutters.fromColor(_white), flutters, .3),
        ),
        (
          Gradient.lerp(mine, mine.fromColor(_white), .3),
          Gradient.lerp(flutters, flutters.fromColor(_white), .3),
        ),
        (mine.scale(.5), flutters.scale(.5)),
        (mine.withOpacity(.5), flutters.withOpacity(.5)),
      ]) {
        expect(it.runtimeType, mine.runtimeType);
        expect(
          it!.createShader(box, textDirection: TextDirection.rtl),
          isNot(_flutters),
        );
        // All of it but its name.
        expect('$it', 'Glass$its');
      }
    }
  });
}

typedef _Make = ui.Shader Function(
  List<Color> colors,
  List<double>? stops,
  TileMode tile,
  Float64List? matrix,
);

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);
final _flutters = isA<ui.Gradient>();
